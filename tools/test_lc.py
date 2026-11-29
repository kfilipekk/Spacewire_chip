#the line code unit and the nco loop on the model

import os
import random
import sys

sys.path.insert(0, os.path.dirname(__file__))
from iss import NENG, Chip, Waveform  # noqa: E402
from pasm import assemble  # noqa: E402

TX = 4


def load(chip, e, src, **cfg):
    prog = assemble(src)
    chip.load(e, prog.words)
    c = prog.config()
    c.update(cfg)
    chip.config(e, **c)
    chip.start(e)


def run(chip, clocks, feed=(), e=0):
    feed, got = list(feed), []
    for _ in range(clocks):
        if feed and chip.push_tx(e, feed[0]):
            feed.pop(0)
        chip.step()
        for k in range(NENG):
            v = chip.pop_rx(k)
            if v is not None:
                got.append((k, v))
    return got


CRC_TX = """
.program crc_tx
    pull block
    mov x, osr
    lc load
.wrap_target
    pull block
    set y, 7
bit:
    out pins, 1
    jmp y--, bit
    lc read
    mov isr, x
    push
.wrap
"""


def crc_of(data, init, **cfg):
    chip = Chip()
    load(chip, 0, CRC_TX, out_base=TX, lc_out=True, **cfg)
    chip.dirs |= 1 << TX
    msb = cfg.get("lc_msb")
    words = [init] + [(b << 24) if msb else b for b in data]
    got = run(chip, 40 * len(data), words)
    return got[-1][1]


def test_crc16_usb_lsb_first():
    #crc-16/usb: reflected 0x8005, init and xorout ffff
    crc = crc_of(b"123456789", 0xFFFF, lc_poly=0xA001, out_right=True)
    assert crc ^ 0xFFFF == 0xB4C8, hex(crc)


def test_crc15_can_msb_first():
    #crc-15/can: 0x4599 msb first, kept at the top of the register
    crc = crc_of(b"123456789", 0, lc_poly=0x4599 << 17, lc_msb=True, out_right=False)
    assert crc >> 17 == 0x059E, hex(crc >> 17)


def test_crc5_usb():
    #crc-5/usb: reflected 0x05, init and xorout 1f, check value 19
    crc = crc_of(b"123456789", 0x1F, lc_poly=0x14, out_right=True)
    assert crc ^ 0x1F == 0x19, hex(crc)


USB_TX = """
.program usb_tx
    lc reset
.wrap_target
    pull block
    set y, 7
bit:
    wait tick
    out pins, 1
    jmp f, stuff
next:
    jmp y--, bit
.wrap
stuff:
    wait tick
    stuff
    jmp next
"""

USB_RX = """
.program usb_rx
    lc reset
    set stsel, 4        ; the loop follows edges on the rx pin
    set edge, 3
    wait 0 pin 0
.wrap_target
    set y, 7
bit:
    wait tick
    in pins, 1
    jmp f, unstuff
next:
    jmp y--, bit
    in null, 24
    push
.wrap
unstuff:
    wait tick
    stuff in
    jmp next
"""


def usb_line(data):
    #reference: nrzi, a 0 after six 1s, the wire idle high
    line, run, out = 1, 0, []
    for byte in data:
        for i in range(8):
            b = (byte >> i) & 1
            line ^= 1 - b
            out.append(line)
            run = run + 1 if b else 0
            if run == 6:
                line ^= 1
                out.append(line)
                run = 0
    return out


def test_nrzi_and_stuffing_loop_back():
    bit = 8
    lc = dict(lc_nrzi=True, lc_ones=True, lc_stuff=6)
    data = bytes([0x80, 0xC3, 0xFF, 0xFF, 0x00, 0x7E, 0x3F])
    chip = Chip()
    load(chip, 0, USB_TX, out_base=TX, nco_inc=(1 << 32) // bit, lc_out=True, **lc)
    load(chip, 1, USB_RX, in_base=TX, nco_inc=(1 << 32) // bit, lc_in=True,
         pll_on=True, pll_p=0, **lc)
    chip.dirs |= 1 << TX
    chip.out |= 1 << TX  #idle high
    ticks = []
    feed = list(data)
    got = []
    for n in range(bit * 8 * (len(data) + 3)):
        if feed and chip.push_tx(0, feed[0]):
            feed.pop(0)
        chip.step()
        if chip.eng[0].tick:
            ticks.append(n)
        v = chip.pop_rx(1)
        if v is not None:
            got.append(v)
    want = usb_line(data)
    line = [(chip.trace[n + bit // 2] >> TX) & 1 for n in ticks[:len(want)]]
    assert line == want
    assert bytes(got[:len(data)]) == data, [hex(g) for g in got]


SAMPLER = """
.program sampler
    set edge, 3         ; stsel 0 is the pin already
    wait 0 pin 0
    sync half
.wrap_target
    wait tick
    in pins, 1
    push iffull
.wrap
"""


def recover(fast, **pll):
    #a long nrz stream, no start bits to resync on, from a sender off by fast
    rng = random.Random(5)
    bit = 20
    bits = [0] + [rng.randrange(2) for _ in range(255)]
    w = Waveform(init=1)
    t, lvl = 30.0, 1
    for b in bits:
        if b != lvl:
            w.edge(0, t, b)
            lvl = b
        t += bit / (1 + fast)
    chip = Chip(w)
    load(chip, 0, SAMPLER, in_base=0, nco_inc=(1 << 32) // bit, push_thresh=32,
         in_right=False, **pll)
    got = [v for _, v in run(chip, int(t) + 2 * bit)]
    rx = [(v >> (31 - i)) & 1 for v in got for i in range(32)]
    return bits, rx, chip.eng[0]


def test_loop_recovers_a_fast_clock():
    bits, rx, e = recover(0.03, pll_on=True, pll_p=2, pll_i=8)
    assert rx[:len(bits) - 8] == bits[:len(bits) - 8]
    #the rate it settled on, against the sender's
    inc = ((1 << 32) // 20 + e.adj) & 0xFFFFFFFF
    assert abs(inc / ((1 << 32) / 20) - 1.03) < 0.003, inc / ((1 << 32) / 20)


def test_phase_alone_slips_at_three_percent():
    #without the integral path a long run with no edges drifts out of the bit
    bits, rx, _ = recover(0.03, pll_on=True, pll_p=2)
    assert rx[:len(bits) - 8] != bits[:len(bits) - 8]
