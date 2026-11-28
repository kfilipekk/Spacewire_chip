#the protocol programs in programs/ on the model, against device models

import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
from iss import Chip, Waveform  # noqa: E402
from pasm import assemble  # noqa: E402
from test_iss import uart_decode  # noqa: E402

HERE = os.path.dirname(__file__)


def program(name):
    return assemble(open(os.path.join(HERE, "..", "programs", name + ".pasm")).read())


def load(chip, e, name, **cfg):
    prog = program(name)
    chip.load(e, prog.words)
    c = prog.config()
    c.update(cfg)
    chip.config(e, **c)
    chip.start(e)


def test_uart_tx_program():
    chip = Chip()
    tx, bit = 4, 52
    load(chip, 0, "uart_tx", out_base=tx, side_base=tx, nco_inc=(1 << 32) // bit)
    chip.dirs |= 1 << tx
    for ch in b"ok":
        chip.push_tx(0, ch)
    chip.run(30 * bit)
    assert uart_decode(chip.trace, tx, bit) == b"ok"


def test_uart_rx_survives_a_fast_sender():
    #the sender runs 2% fast against the engine's nco, the resync on every
    #start edge keeps each byte's samples mid bit
    rx, bit = 0, 64
    sent_bit = bit / 1.02
    w = Waveform(init=1 << rx)
    t = 50.0
    msg = b"\x55\xa3\x00\xff"
    for byte in msg:
        levels = [0] + [(byte >> i) & 1 for i in range(8)] + [1]
        for lvl in levels:
            w.edge(rx, t, lvl)
            t += sent_bit
        t += 3 * sent_bit
    chip = Chip(w)
    load(chip, 0, "uart_rx", in_base=rx, nco_inc=(1 << 32) // bit)
    got = []
    for _ in range(int(t) + 4 * bit):
        chip.step()
        v = chip.pop_rx(0)
        if v is not None:
            got.append(v)
    assert bytes(got) == msg, got


class SpiTarget:
    #mode 0 device: latches mosi as sck rises, moves miso on as sck falls
    def __init__(self, sck, mosi, miso, cs, replies):
        self.sck, self.mosi, self.miso, self.cs = sck, mosi, miso, cs
        self.replies = list(replies)
        self.got = []
        self.prev = None
        self.out = 0xFF
        self.cnt = 0
        self.cur = 0
        self.level = 1

    def drive(self, n, pad):
        bit = lambda p: (pad >> p) & 1
        if self.prev is not None:
            psck, pcs = (self.prev >> self.sck) & 1, (self.prev >> self.cs) & 1
            if pcs and not bit(self.cs):
                self.out = self.replies.pop(0) if self.replies else 0xFF
                self.cnt, self.cur = 0, 0
                self.level = (self.out >> 7) & 1
            elif not bit(self.cs):
                if not psck and bit(self.sck):
                    self.cur = (self.cur << 1) | bit(self.mosi)
                    self.cnt += 1
                    if self.cnt == 8:
                        self.got.append(self.cur)
                if psck and not bit(self.sck) and self.cnt < 8:
                    self.level = (self.out >> (7 - self.cnt)) & 1
        self.prev = pad
        return 1 << self.miso, self.level << self.miso


def test_spi_controller_both_ways():
    sck, mosi, cs, miso = 4, 5, 6, 0
    chip = Chip()
    dev = SpiTarget(sck, mosi, miso, cs, [0x3C, 0xA5, 0x81])
    chip.devices.append(dev)
    load(chip, 0, "spi_ctrl", side_base=sck, out_base=mosi, set_base=cs,
         in_base=miso, out_right=False, in_right=False)
    chip.dirs |= (1 << sck) | (1 << mosi) | (1 << cs)
    chip.out |= 1 << cs
    feed = [b << 24 for b in (0x9F, 0x12, 0xF0)]
    got = []
    for _ in range(400):
        if feed and chip.push_tx(0, feed[0]):
            feed.pop(0)
        chip.step()
        v = chip.pop_rx(0)
        if v is not None:
            got.append(v & 0xFF)
    assert dev.got == [0x9F, 0x12, 0xF0], dev.got
    assert got == [0x3C, 0xA5, 0x81], got


class I2cTarget:
    #a register device on open drain sda/scl. write [reg, data..] stores
    #from reg on, a read returns from the pointer. it holds sda low for an
    #ack or a 0 bit, from scl falling until the next scl fall
    def __init__(self, scl, sda, addr, regs=None):
        self.scl, self.sda, self.addr = scl, sda, addr
        self.regs = regs if regs is not None else {}
        self.prev = None
        self.low = False
        self.state = "idle"
        self.bits = self.cur = 0
        self.ptr = 0
        self.nbyte = 0
        self.read = False
        self.out = 0
        self.ack_next = False

    def drive(self, n, pad):
        scl, sda = (pad >> self.scl) & 1, (pad >> self.sda) & 1
        if self.prev is not None:
            pscl, psda = self.prev
            if pscl and scl and psda and not sda:
                self.state, self.bits, self.cur, self.nbyte = "addr", 0, 0, 0
                self.low = False
            elif pscl and scl and not psda and sda:
                self.state, self.low = "idle", False
            elif not pscl and scl and self.state in ("addr", "write"):
                self.cur = (self.cur << 1) | sda
                self.bits += 1
            elif not pscl and scl and self.state == "ackwait":
                #the controller acks to ask for another byte
                self.state = "next" if sda == 0 else "idle"
            elif pscl and not scl:
                self.low = False
                if self.state in ("addr", "write") and self.bits == 8:
                    self._byte(self.cur)
                    self.bits, self.cur = 0, 0
                elif self.state == "ack":
                    self.state = "read" if self.read else "write"
                    if self.read:
                        self._load()
                elif self.state == "next":
                    self.state = "read"
                    self._load()
                elif self.state == "read":
                    if self.bits < 8:
                        self.low = not ((self.out >> (7 - self.bits)) & 1)
                        self.bits += 1
                    else:
                        self.state = "ackwait"
        self.prev = (scl, sda)
        return 1 << self.sda, (0 if self.low else 1) << self.sda

    def _load(self):
        self.out = self.regs.get(self.ptr, 0xFF)
        self.ptr = (self.ptr + 1) & 0xFF
        self.low = not (self.out >> 7) & 1
        self.bits = 1

    def _byte(self, b):
        if self.state == "addr":
            if b >> 1 != self.addr:
                self.state = "idle"
                return
            self.read = bool(b & 1)
        elif self.nbyte == 1:
            self.ptr = b
        else:
            self.regs[self.ptr] = b
            self.ptr = (self.ptr + 1) & 0xFF
        self.nbyte += 1
        self.state, self.low = "ack", True


def i2c_word(byte, ack=1, start=False, stop=False):
    #nine bits in send order from bit 2, msb of the byte first
    w = int(start) | (int(stop) << 1)
    for i in range(8):
        w |= ((byte >> (7 - i)) & 1) << (2 + i)
    return w | (ack << 10)


def run_i2c(words, regs):
    sda, scl = 10, 11
    chip = Chip(Waveform(init=(1 << sda) | (1 << scl)))
    dev = I2cTarget(scl, sda, 0x50, regs)
    chip.devices.append(dev)
    load(chip, 0, "i2c", out_base=sda, set_base=sda, in_base=sda,
         side_base=scl, in_right=False)
    chip.od |= (1 << sda) | (1 << scl)
    chip.dirs |= (1 << sda) | (1 << scl)
    chip.out |= (1 << sda) | (1 << scl)
    got = []
    pending = list(words)
    for _ in range(6000):
        if pending and chip.push_tx(0, pending[0]):
            pending.pop(0)
        chip.step()
        v = chip.pop_rx(0)
        if v is not None:
            got.append(v & 0x1FF)
    return got, dev


def test_i2c_write_then_read_back():
    regs = {}
    got, dev = run_i2c([
        i2c_word(0x50 << 1, start=True), i2c_word(0x10),
        i2c_word(0xDE), i2c_word(0xAD, stop=True),
    ], regs)
    assert regs == {0x10: 0xDE, 0x11: 0xAD}, regs
    assert all(g & 1 == 0 for g in got), [hex(g) for g in got]  #all acked
    got, dev = run_i2c([
        i2c_word(0x50 << 1, start=True), i2c_word(0x10),
        i2c_word((0x50 << 1) | 1, start=True),
        i2c_word(0xFF, ack=0), i2c_word(0xFF, ack=1, stop=True),
    ], dict(regs))
    assert [g >> 1 for g in got[3:]] == [0xDE, 0xAD], [hex(g) for g in got]


def test_i2c_wrong_address_is_not_acked():
    got, _ = run_i2c([i2c_word(0x51 << 1, start=True, stop=True)], {})
    assert got[0] & 1 == 1


def ws2812_decode(trace, pin):
    #bits from the length of each high pulse, against the 0.6 us split
    bits, n, level = [], 0, [(v >> pin) & 1 for v in trace]
    while n < len(level):
        if level[n]:
            k = n
            while k < len(level) and level[k]:
                k += 1
            bits.append(int((k - n) / 60 > 0.6))
            n = k
        n += 1
    return bits


def test_ws2812_two_leds():
    chip = Chip()
    pin = 4
    load(chip, 0, "ws2812", side_base=pin, out_right=False, pull_thresh=24,
         nco_inc=round((1 << 32) / 25))  #60 mhz, 25 clocks a tick
    chip.dirs |= 1 << pin
    leds = [0x12A5F0, 0xFF0081]
    feed = [g << 8 for g in leds]
    for _ in range(80 * 24 * 3):
        if feed and chip.push_tx(0, feed[0]):
            feed.pop(0)
        chip.step()
    bits = ws2812_decode(chip.trace, pin)
    want = [(g >> (23 - i)) & 1 for g in leds for i in range(24)]
    assert bits == want

