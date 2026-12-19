#heldout protocol cec: the initiator program on the model, a follower device
#that acks, vcd out and sigrok-cli's cec decoder as the judge

import os
import sys

import pytest

sys.path.insert(0, os.path.dirname(__file__))
from iss import Chip, Waveform  # noqa: E402
from pasm import assemble  # noqa: E402
from sigrok_check import (decode, flip, have_sigrok, spec, texts,  # noqa: E402
                          trace_to_vcd)
import test_programs as tp  # noqa: E402

HERE = os.path.dirname(__file__)
PIN = 10
TICK = 16  # clocks for one 0.1 ms nco tick, 160 khz model clock
CLOCK_PS = 0.1e9 / TICK  # one clock in ps

if not have_sigrok():
    pytest.skip("no sigrok-cli", allow_module_level=True)


def block(byte, eom, start=False):
    #one host word per block: bit 31 start, bits 30:23 the byte, bit 22 eom
    return (int(start) << 31) | ((byte & 0xFF) << 23) | (int(eom) << 22)


class CecFollower:
    #cec follower device on an open drain line. it samples at 1.05 ms after
    #each falling edge, sees a 1 if the line is high, and checks 2 ms after
    #the fall to tell a start bit from a 0. it drives ack low for 1.5 ms at
    #the start of the ack bit when the header destination is its address
    def __init__(self, pin, addr, tick=TICK):
        self.pin, self.addr, self.tick = pin, addr, tick
        self.prev = 1
        self.fall = None
        self.ev1 = None
        self.ev2 = None
        self.drive_from = None
        self.drive_until = None
        self.frames = []
        self.bytes = []
        self.eoms = []
        self.acks = []
        self.bits = []
        self.cur = 0
        self.bit_count = 0
        self.state = "wait"

    def holding(self, n):
        return (self.drive_from is not None and self.drive_from <= n < self.drive_until)

    def _start(self):
        self.bytes, self.eoms, self.acks = [], [], []
        self.cur, self.bit_count = 0, 0
        self.state = "bits"

    def _bit(self, bit):
        self.bits.append(bit)
        if self.state == "bits":
            self.cur = (self.cur << 1) | bit
            self.bit_count += 1
            if self.bit_count == 8:
                self.bytes.append(self.cur)
                self.cur, self.bit_count = 0, 0
                self.state = "eom"
        elif self.state == "eom":
            self.eoms.append(bit)
            dest = self.bytes[0] & 0x0F if self.bytes else -1
            ack = dest == self.addr and self.addr != 0x0F
            self.acks.append(ack)
            if ack:
                ack_start = self.fall + 24 * self.tick
                self.drive_from = ack_start
                self.drive_until = ack_start + 15 * self.tick
            if bit:
                self.frames.append((list(self.bytes), list(self.eoms), list(self.acks)))
                self.state = "wait"
            else:
                self.state = "bits"
            self.cur, self.bit_count = 0, 0

    def drive(self, n, pad):
        bus = (pad >> self.pin) & 1
        if self.drive_until is not None and n > self.drive_until:
            self.drive_from = self.drive_until = None
        if self.ev1 is not None and n >= self.ev1:
            self.ev1 = None
            if bus:
                self._bit(1)
            else:
                self.ev2 = self.fall + 20 * self.tick
        if self.ev2 is not None and n >= self.ev2:
            self.ev2 = None
            if bus:
                self._bit(0)
            else:
                self._start()
        if self.prev and not bus and not self.holding(n) and self.drive_from is None:
            self.fall = n
            self.ev1 = n + round(10.5 * self.tick)
            self.ev2 = None
        self.prev = bus
        low = self.holding(n)
        return 1 << self.pin, (0 if low else 1) << self.pin


def load_cec(chip, addr=PIN, tick=TICK):
    tp.load(chip, 0, "cec", pair=True, out_base=PIN, set_base=PIN, in_base=PIN,
            out_count=1, set_count=1, out_right=False, in_right=False,
            nco_inc=(1 << 32) // tick)
    chip.od |= 1 << addr
    chip.dirs |= 1 << addr
    chip.out |= 1 << addr


def run_cec(words, addr=4, tick=TICK, pin=PIN):
    chip = Chip(Waveform(init=1 << pin))
    dev = CecFollower(pin, addr, tick)
    chip.devices.append(dev)
    load_cec(chip, pin, tick)
    feed = list(words)
    got = []
    clocks = (45 + 240 * len(words) + 60) * tick
    for _ in range(clocks):
        if feed and chip.push_tx(0, feed[0]):
            feed.pop(0)
        chip.step()
        v = chip.pop_rx(0)
        if v is not None:
            got.append(v)
    return chip, dev, got


CEC_DEC = spec("cec", cec="line")
CEC_SHOW = "cec=bits:bytes:eom-0:eom-1:ack:nack:frames:sections:warnings"


def cec_rows(path):
    rows = {}
    for row, text, _, _ in decode(path, CEC_DEC, CEC_SHOW):
        rows.setdefault(row, []).append(text)
    return rows


HEADER = block(0x14, 0, start=True)  #initiator 1, destination 4, more blocks
DATA = block(0x36, 1)                #last block


def test_cec_sigrok_acked(tmp_path):
    chip, dev, got = run_cec([HEADER, DATA], addr=4)
    assert got == [0, 0], got  #both blocks acked, line low at the sample
    assert dev.frames == [([0x14, 0x36], [0, 1], [True, True])], dev.frames
    path = trace_to_vcd(chip.trace, {"line": PIN}, str(tmp_path / "cec.vcd"),
                        clock_ps=CLOCK_PS, unit="ns")
    rows = cec_rows(path)
    assert rows.get("Frames") == ["14:36"], rows
    assert rows.get("Bytes") == ["0x14", "0x36"], rows
    bits = rows.get("Bits", [])
    assert bits.count("ACK") == 2 and "NACK" not in bits, bits
    assert [t for t in bits if t.startswith("EOM=")] == ["EOM=N", "EOM=Y"], bits
    assert rows.get("Warnings", []) == [], rows
    sec = rows.get("Sections", [])
    assert len(sec) == 1 and "HDR: Recording_1, Playback_1" in sec[0] \
        and "OPC: STANDBY" in sec[0] and sec[0].endswith(" | R: ACK"), sec


def test_cec_sigrok_broken(tmp_path):
    #bit 7 of the header byte is 0; flip the trace high early in its low time
    #so it looks like a 1 and sigrok reads a different header
    chip, dev, got = run_cec([HEADER, DATA], addr=4)
    pin = PIN
    falls = [n for n in range(1, len(chip.trace))
             if (chip.trace[n] >> pin) & 1 == 0 and (chip.trace[n - 1] >> pin) & 1 == 1]
    bit7 = falls[1]  #the first data bit's fall, after the start bit
    rise = next(n for n in range(bit7 + 1, len(chip.trace))
                if (chip.trace[n] >> pin) & 1 == 1)
    bad = flip(chip.trace, pin, bit7 + 7 * TICK, rise)
    p = trace_to_vcd(bad, {"line": pin}, str(tmp_path / "bad.vcd"),
                     clock_ps=CLOCK_PS, unit="ns")
    rows = cec_rows(p)
    assert rows.get("Bytes") != ["0x14", "0x36"], rows
    assert rows.get("Bytes") == ["0x94", "0x36"], rows


def test_cec_follower_nacks_other_address():
    #destination 4, a follower at address 5 does not pull the ack bit:
    #the initiator reports 1 for each block and the follower sees the bytes
    chip, dev, got = run_cec([HEADER, DATA], addr=5)
    assert got == [1, 1], got
    assert dev.frames == [([0x14, 0x36], [0, 1], [False, False])], dev.frames
    assert dev.bits == [(0x14 >> (7 - i)) & 1 for i in range(8)] + [0] + \
        [(0x36 >> (7 - i)) & 1 for i in range(8)] + [1], dev.bits
