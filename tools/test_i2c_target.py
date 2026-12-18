#programs/i2c_target.pasm on engine 1 (paired, 64 words) against the i2c
#controller program on engine 0, on two pin pairs joined by a wired and, as
#an open drain bus is: either side pulling a line low holds it low

import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
from iss import Chip, Waveform  # noqa: E402
from test_programs import i2c_word, load  # noqa: E402

CSDA, CSCL, TSDA, TSCL = 10, 11, 12, 13
ADDR = 0x50


class Wire:
    #each pair of open drain pins is one wire: low if the chip pulls either
    def __init__(self, chip, pairs):
        self.chip, self.pairs = chip, pairs

    def drive(self, n, pad):
        c = self.chip
        low = c.dirs & c.od & ~c.out
        mask = val = 0
        for a, b in self.pairs:
            lvl = 0 if (low >> a) & 1 or (low >> b) & 1 else 1
            mask |= (1 << a) | (1 << b)
            val |= (lvl << a) | (lvl << b)
        return mask, val


def bus(addr=ADDR, reads=()):
    pins = sum(1 << p for p in (CSDA, CSCL, TSDA, TSCL))
    chip = Chip(Waveform(init=pins))
    chip.devices.append(Wire(chip, [(CSDA, TSDA), (CSCL, TSCL)]))
    load(chip, 0, "i2c", out_base=CSDA, set_base=CSDA, in_base=CSDA,
         side_base=CSCL, in_right=False)
    load(chip, 1, "i2c_target", in_base=TSDA, out_base=TSDA, set_base=TSDA,
         jmp_pin=TSDA, in_right=False, out_right=False, pair=True)
    chip.od |= pins
    chip.dirs |= pins
    chip.out |= pins
    target = [addr << 25] + [b << 24 for b in reads]
    return chip, target


def run(words, addr=ADDR, reads=(), clocks=6000):
    chip, target = bus(addr, reads)
    ctl, got, wrote, go = list(words), [], [], False
    for _ in range(clocks):
        #the controller starts once the target's fifo is full or all queued
        if target and chip.push_tx(1, target[0]):
            target.pop(0)
        elif chip.eng[1].pc:
            go = True
        if go and ctl and chip.push_tx(0, ctl[0]):
            ctl.pop(0)
        chip.step()
        v = chip.pop_rx(0)
        if v is not None:
            got.append(v & 0x1FF)
        v = chip.pop_rx(1)
        if v is not None:
            wrote.append(v & 0xFF)
    return got, wrote


def acks(got):
    return [1 - (g & 1) for g in got]


def test_write_reaches_the_target():
    got, wrote = run([i2c_word(ADDR << 1, start=True), i2c_word(0x10),
                      i2c_word(0xDE), i2c_word(0xAD, stop=True)])
    assert wrote == [0x10, 0xDE, 0xAD], wrote
    assert acks(got) == [1, 1, 1, 1], [hex(g) for g in got]


def test_read_from_the_target():
    got, wrote = run([i2c_word((ADDR << 1) | 1, start=True), i2c_word(0xFF, ack=0),
                      i2c_word(0xFF, ack=0), i2c_word(0xFF, ack=1, stop=True)],
                     reads=[0xA5, 0x3C, 0x81])
    assert wrote == []
    assert acks(got[:1]) == [1]
    assert [g >> 1 for g in got[1:]] == [0xA5, 0x3C, 0x81], [hex(g) for g in got]


def test_repeated_start_write_then_read():
    got, wrote = run([i2c_word(ADDR << 1, start=True), i2c_word(0x22),
                      i2c_word((ADDR << 1) | 1, start=True), i2c_word(0xFF, ack=1, stop=True)],
                     reads=[0x7E])
    assert wrote == [0x22], wrote
    assert acks(got[:3]) == [1, 1, 1]
    assert got[3] >> 1 == 0x7E, [hex(g) for g in got]


def test_other_address_is_not_acked():
    got, wrote = run([i2c_word(0x51 << 1, start=True), i2c_word(0x10, stop=True)])
    assert wrote == []
    assert acks(got) == [0, 0], [hex(g) for g in got]


def test_two_transactions_back_to_back():
    got, wrote = run([i2c_word(ADDR << 1, start=True), i2c_word(0x01, stop=True),
                      i2c_word(ADDR << 1, start=True), i2c_word(0x02, stop=True)])
    assert wrote == [0x01, 0x02], wrote
    assert acks(got) == [1, 1, 1, 1]
