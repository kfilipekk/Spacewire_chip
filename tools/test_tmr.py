#tmr mode on the model: one program on all three engines, the pins that
#reach a pad voted 2 of 3, an upset engine named and counted once, and a
#resync that puts all three back together

import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
from iss import NENG, Chip  # noqa: E402
from test_iss import uart_decode  # noqa: E402
from test_programs import load, m1553_decode  # noqa: E402

TX, BIT = 4, 24
UART = dict(out_base=TX, side_base=TX, nco_inc=(1 << 32) // BIT)
M1553 = dict(out_right=False, set_count=2, lc_out=True, lc_msb=True, lc_poly=1 << 31,
             lc_diff=True, nco_inc=(1 << 32) // 8)


def chip_for(name, tmr, **cfg):
    chip = Chip()
    chip.tmr = tmr
    for e in range(NENG) if tmr else [0]:
        load(chip, e, name, **cfg)
    return chip


def test_m1553_tmr_pins_are_one_engines():
    traces = []
    for tmr in (False, True):
        chip = chip_for("m1553_tx", tmr, out_base=TX, set_base=TX, **M1553)
        chip.dirs = 3 << TX
        chip.push_tx(0, (1 << 16) | 0x0C22)
        chip.push_tx(0, 0xBEEF)
        chip.run(2 * 8 * 44)
        assert (chip.fault, chip.seu) == (0, 0)
        traces.append(chip.trace)
    assert traces[0] == traces[1]
    assert m1553_decode(traces[1], TX, TX + 1, 8) == [[(1, 0x0C22), (0, 0xBEEF)]]


def upset_run(tmr, at=3 * BIT + 5, e=1):
    #an osr bit flipped in one engine part way through the first byte
    chip = chip_for("uart_tx", tmr, **UART)
    chip.dirs = 1 << TX
    for ch in b"Ok":
        chip.push_tx(0, ch)
    chip.run(at)
    chip.eng[e if tmr else 0].osr ^= 1 << 4
    chip.run(26 * BIT - at)
    return chip


def test_upset_reaches_the_pins_of_one_engine():
    assert uart_decode(upset_run(False).trace, TX, BIT) != b"Ok"


def test_upset_engine_is_outvoted_named_and_counted():
    ref = upset_run(False, at=0)
    for e in range(NENG):
        chip = upset_run(True, e=e)
        assert chip.trace == ref.trace
        assert uart_decode(chip.trace, TX, BIT) == b"Ok"
        assert chip.fault == 1 << e and chip.seu == 1


def test_resync_heals():
    chip = upset_run(True)
    chip.resync(0)
    chip.run(BIT)
    assert (chip.fault, chip.seu) == (0, 1)
    pcs = [x.pc for x in chip.eng]
    assert pcs == [pcs[0]] * NENG
    n = len(chip.trace)
    for ch in b"hi":
        chip.push_tx(0, ch)
    chip.run(26 * BIT)
    assert uart_decode(chip.trace[n:], TX, BIT) == b"hi"
    assert (chip.fault, chip.seu) == (0, 1)


def test_resync_part_way_counts_nothing():
    #straight after the upset, while the engines still disagree on the pins
    #already on their way: the clock after the restart compares those, so it
    #must not count
    chip = chip_for("uart_tx", True, **UART)
    chip.dirs = 1 << TX
    chip.push_tx(0, 0x55)
    chip.run(3 * BIT)
    chip.eng[2].osr ^= 1
    for _ in range(4 * BIT):
        chip.step()
        if chip.fault:
            break
    assert chip.fault == 4 and chip.seu == 1
    chip.resync(0)
    chip.run(4 * BIT)
    assert (chip.fault, chip.seu) == (0, 1)


def test_seu_count_saturates_and_names_once():
    chip = upset_run(True)
    seu = chip.seu
    chip.push_tx(0, 0x0F)
    chip.run(3 * BIT)
    chip.eng[1].osr ^= 1
    chip.run(10 * BIT)
    assert chip.seu == seu  #already named, not counted again
    chip.resync(0)
    chip.seu = 0xFFFF
    chip.run(2)
    chip.push_tx(0, 0x0F)
    chip.run(3 * BIT)
    chip.eng[0].osr ^= 1
    chip.run(10 * BIT)
    assert chip.fault == 1 and chip.seu == 0xFFFF


def copy_run(tmr, k=1, reg="out", bit=TX, at=3 * BIT + 5):
    #a bit of one copy of the pin registers flipped part way through a byte
    chip = chip_for("uart_tx", tmr, **UART)
    chip.dirs = 1 << TX
    for ch in b"Ok":
        chip.push_tx(0, ch)
    chip.run(at)
    chip.upset_pin(k, reg, bit)
    chip.run(26 * BIT - at)
    return chip


def test_pin_copy_upset_is_outvoted_named_and_counted():
    ref = upset_run(False, at=0)
    for k in range(NENG):
        chip = copy_run(True, k)
        assert chip.trace == ref.trace
        assert chip.fault == 1 << k and chip.seu == 1


def test_pin_copy_upset_in_plain_mode_is_outvoted_unflagged():
    #all three copies are written alike, so the vote masks one in plain
    #mode too. nothing is named, and the protocol's next write heals it
    ref = upset_run(False, at=0)
    chip = copy_run(False)
    assert chip.trace == ref.trace
    assert (chip.fault, chip.seu) == (0, 0)
    assert len(set(chip.out_c)) == 1


def test_idle_pin_copy_stays_off_until_a_resync():
    #pin 9 is never written by uart_tx, so a flipped copy of it holds. the
    #pads do not see it, the fault does, and a resync rewrites the copies
    ref = upset_run(False, at=0)
    chip = copy_run(True, 2, "out", 9)
    assert chip.trace == ref.trace
    assert chip.out_c[2] != chip.out_c[0] and (chip.fault, chip.seu) == (4, 1)
    chip.resync(0)
    chip.run(BIT)
    assert len(set(chip.out_c)) == 1 and (chip.fault, chip.seu) == (0, 1)


def test_dir_and_od_copies_are_voted():
    for reg in ("dir", "od"):
        chip = copy_run(True, 0, reg, 12)
        assert uart_decode(chip.trace, TX, BIT) == b"Ok"
        assert (chip.fault, chip.seu) == (1, 1)
        assert (chip.dirs, chip.od) == (1 << TX, 0)
