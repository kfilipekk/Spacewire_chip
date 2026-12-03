#aprs from a squared afsk tone, through afsk_demod and ax25_rx on two
#engines, to a crc checked packet. the frame builder and modulator here are
#written from the ax.25 and bell 202 specs, apart from host/ax25.py
#
#bell 202 runs scaled to BIT clocks a bit, mark one cycle a bit, space
#11/6, so a frame takes seconds and not minutes. at 60 mhz 1200 baud is
#50000 clocks a bit, and the programs only see ratios: a short bit here is
#the harder case, a clock of stamp is 0.5% of a bit and not 0.002%

import os
import random
import sys

sys.path.insert(0, os.path.dirname(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
import ax25  # noqa: E402
from iss import Chip, Waveform  # noqa: E402
from test_programs import load  # noqa: E402

BIT = 200
MARK, SPACE = 1200.0, 2200.0
SPLIT = 0.67           #of a bit, the full cycle between space and mark
TONE, LEVEL = 0, 4     #the comparator's pin, and the tone level between engines


def x25(data):
    #crc-16/x.25 the long way: reflected 0x8408, init and xorout ffff
    crc = 0xFFFF
    for byte in data:
        for i in range(8):
            mix = (crc ^ (byte >> i)) & 1
            crc >>= 1
            if mix:
                crc ^= 0x8408
    return crc ^ 0xFFFF


def address(call, last=False, command=False, repeated=False):
    name, _, ssid = call.partition("-")
    field = [ord(c) << 1 for c in name.ljust(6)]
    b = 0x60 | (int(ssid or 0) << 1) | int(last)
    if command or repeated:
        b |= 0x80
    return field + [b]


def ui_frame(src, dest, path, info):
    #addresses, ui control, no layer 3, info, fcs low byte first
    body = address(dest, command=True) + address(src, last=not path)
    for i, p in enumerate(path):
        body += address(p.rstrip("*"), last=i == len(path) - 1, repeated=p.endswith("*"))
    body += [0x03, 0xF0] + list(info)
    crc = x25(body)
    return bytes(body + [crc & 0xFF, crc >> 8])


def hdlc_bits(frames, pre=8, post=2):
    #flags round each frame, bytes lsb first, a 0 stuffed after five ones
    flag = [0, 1, 1, 1, 1, 1, 1, 0]
    bits = flag * pre
    for f in frames:
        ones = 0
        for byte in f:
            for i in range(8):
                b = (byte >> i) & 1
                bits.append(b)
                ones = ones + 1 if b else 0
                if ones == 5:
                    bits.append(0)
                    ones = 0
        bits += flag * post
    return bits


def nrzi(bits, level=1):
    #a 0 changes the tone, a 1 keeps it
    out = []
    for b in bits:
        if not b:
            level ^= 1
        out.append(level)
    return out


def afsk(tones, pin=TONE, bit=BIT, shift=1.0, baud=1.0, jitter=0.0, t=20.37, seed=1):
    #a comparator on bell 202: a square wave whose phase runs on across
    #tone changes, an edge at each half cycle. shift scales the tones,
    #baud the bit rate, jitter is the rms of each edge in clocks
    rng = random.Random(seed)
    w = Waveform()
    tb = bit / baud
    phase, k = 0.0, 1  #cycles, and the next half cycle's edge
    edges = []
    for lvl in tones:
        f = (MARK if lvl else SPACE) * shift / 1200 / bit
        end = phase + f * tb
        while k / 2 <= end:
            edges.append((t + (k / 2 - phase) / f, k % 2 == 0))
            k += 1
        phase = end
        t += tb
    prev = 0.0
    for te, lvl in edges:
        te = max(prev + 0.5, te + rng.gauss(0, jitter))
        w.edge(pin, te, int(lvl))
        prev = te
    return w, t


def receive(w, end, bit=BIT, split=SPLIT, pll_p=2):
    #engine 0 demodulates onto LEVEL, engine 1 reads it there. the loop
    #follows the level's edges, phase only: a rate step of the loop is far
    #too coarse for 50000 clocks a bit
    chip = Chip(w)
    load(chip, 0, "afsk_demod", set_base=LEVEL)
    load(chip, 1, "ax25_rx", in_base=LEVEL, push_thresh=8, nco_inc=(1 << 32) // bit,
         pll_on=True, pll_p=pll_p, lc_in=True, lc_nrzi=True, lc_ones=True,
         lc_stuff=5, lc_poly=0x8408)
    chip.push_tx(0, int(split * bit * 256))
    chip.push_tx(1, 0xFFFF)
    words = []
    for _ in range(int(end) + 2 * bit):
        chip.step()
        v = chip.pop_rx(1)
        if v is not None:
            words.append(v)
    return ax25.frames(words)


def on_air(frames, **kw):
    w, end = afsk(nrzi(hdlc_bits(frames)), **kw)
    return receive(w, end, bit=kw.get("bit", BIT))


ISS = ui_frame("RS0ISS", "CQ", ["ARISS"], b"=4740.00N/12220.00W-hello from the ISS")
DIGI = ui_frame("N0CALL-7", "APRS", ["RS0ISS*", "ARISS"], b">via the ISS digipeater")


def test_frames_against_the_spec():
    assert x25(b"123456789") == ax25.fcs(b"123456789") == 0x906E  #the check value
    assert ISS[:14] == bytes([0x86, 0xA2, 0x40, 0x40, 0x40, 0x40, 0xE0,
                              0xA4, 0xA6, 0x60, 0x92, 0xA6, 0xA6, 0x60])
    assert ax25.tnc2(ax25.parse(ISS)) == "RS0ISS>CQ,ARISS:=4740.00N/12220.00W-hello from the ISS"
    assert ax25.tnc2(ax25.parse(DIGI)) == "N0CALL-7>APRS,RS0ISS*,ARISS:>via the ISS digipeater"
    bad = bytearray(ISS)
    bad[20] ^= 4
    assert ax25.parse(bytes(bad)) is None
    #no six ones inside a frame once stuffed, so only flags have them
    bits = "".join(map(str, hdlc_bits([b"\xff" * 8], pre=0, post=0)))
    assert "111111" not in bits and bits.count("0") == 12


def test_iss_aprs_from_the_tone():
    #two frames, one flag between, tones 2% off and 1% of a bit jitter
    for shift in (0.98, 1.02):
        got = on_air([ISS, DIGI], shift=shift, jitter=0.01 * BIT)
        assert got == [(ISS, True), (DIGI, True)], (shift, got)
        assert ax25.parse(got[0][0])["info"].endswith(b"hello from the ISS")


def test_a_flipped_bit_is_rejected():
    bad = bytearray(ISS)
    bad[30] ^= 0x10
    got = on_air([bytes(bad), ISS], jitter=0.01 * BIT)
    assert got == [(bytes(bad), False), (ISS, True)], got
    assert ax25.parse(got[0][0]) is None


def test_margins():
    #tones alone off by -8% and +10%, tones and baud 2% off together (a
    #sound card's clock), and 2% of a bit rms on every edge
    for kw in (dict(shift=0.92), dict(shift=1.10), dict(shift=0.98, baud=0.98),
               dict(shift=1.02, baud=1.02), dict(jitter=0.02 * BIT, seed=3)):
        assert on_air([ISS], **kw) == [(ISS, True)], kw
