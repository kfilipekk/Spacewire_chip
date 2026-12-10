#v3.1 core features on the python model: 16-bit sigma-delta vcxo dac,
#hardware debugger (single-step + 6-bit pc breakpoint), pin 19 coincidence

import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "isa"))
import isa  # noqa: E402
from iss import Chip, Waveform  # noqa: E402
from pasm import assemble  # noqa: E402


def load_src(chip, e, src, **cfg):
    p = assemble(src)
    chip.load(e, p.words)
    c = p.config()
    c.update(cfg)
    chip.config(e, **c)
    return p


def test_dac_manual_duty_cycle():
    cases = [(0, 256, 0), (0x4000, 1024, 256), (0x8000, 1024, 512),
             (12345, 65536, 12345), (0xFFFF, 65536, 65535)]
    for val, nclk, want in cases:
        chip = Chip()
        chip.host_write(0x801C, val)
        chip.host_write(0x801D, 1)  #dac_en=1, dac_auto=0
        chip.step()  #host writes land at end of clock 0
        assert chip.host_read(0x801C) == val
        assert chip.host_read(0x801D) == 1
        ones = 0
        for _ in range(nclk):
            chip.step()
            ones += chip.uo7()
        assert ones == want, (hex(val), ones, want)


def test_dac_off_passes_pin9_and_clears_acc():
    chip = Chip()
    chip.out = 1 << 9
    assert chip.uo7() == 1
    chip.out = 0
    assert chip.uo7() == 0
    #enable briefly, then disable: acc and out reset to 0 and pin 9 takes over
    chip.host_write(0x801C, 0x8000)
    chip.host_write(0x801D, 1)
    chip.run(4)
    assert chip.dac_en
    chip.out = 1 << 9
    chip.host_write(0x801D, 0)
    chip.step()
    assert not chip.dac_en
    chip.step()
    assert chip.dac_acc == 0 and chip.dac_out == 0 and chip.uo7() == 1


def test_dac_auto_latches_engine0_y_on_irq7():
    prog = """
    .wrap_target
        pull block
        out y, 32
        irq 7
    .wrap
    """
    chip = Chip()
    load_src(chip, 0, prog)
    chip.push_tx(0, 0x1234A000)
    chip.host_write(0x801D, 0b11)  #dac_en=1, dac_auto=1
    chip.start(0)
    chip.run(10)
    assert chip.dac_val == 0xA000
    #check duty cycle over 1024 clocks matches 0xa000 / 0x10000 = 5/8 = 640
    ones = 0
    for _ in range(1024):
        chip.step()
        ones += chip.uo7()
    assert ones == 640, ones


def test_dac_auto_ignores_engine1_and_host_precedence():
    prog = """
    .wrap_target
        set y, 27
        irq 7
        jmp 2
    .wrap
    """
    #engine 1 irq 7 must not latch dac_val
    chip = Chip()
    load_src(chip, 1, prog)
    chip.dac_val = 0x1111
    chip.dac_auto = True
    chip.start(1)
    chip.run(10)
    assert chip.dac_val == 0x1111

    #dac_auto=False ignores engine 0 irq 7
    chip = Chip()
    load_src(chip, 0, prog)
    chip.dac_val = 0x2222
    chip.dac_auto = False
    chip.start(0)
    chip.run(10)
    assert chip.dac_val == 0x2222

    #simultaneous host write to 0x801c takes precedence over dac_auto
    chip = Chip()
    load_src(chip, 0, prog)
    chip.dac_auto = True
    chip.start(0)
    chip.run(2)  #clock 0: live=0; clock 1: pc=0 set y,27 -> pc=1
    assert chip.eng[0].pc == 1 and chip.eng[0].y == 27
    #clock 2 executes irq 7 at pc=1; write 0x801c on that same clock
    chip.host_write(0x801C, 0x5555)
    chip.step()
    assert chip.dac_val == 0x5555


def test_debugger_single_step():
    prog = """
    .wrap_target
        set x, 1
        set x, 2
        set x, 3
        set y, 7
    .wrap
    """
    chip = Chip()
    load_src(chip, 0, prog)
    #stopped: stays at pc=0 across idle clocks
    chip.run(5)
    assert chip.eng[0].pc == 0 and chip.eng[0].x == 0

    #single-step via host_write 0x801e executes exactly 1 clock then stops
    chip.host_write(0x801E, 1)
    chip.step()  #write lands at end of clock -> live=True
    assert chip.eng[0].pc == 0
    chip.step()  #executes pc=0 (set x, 1) -> pc=1, live=False
    assert chip.eng[0].pc == 1 and chip.eng[0].x == 1
    chip.run(8)  #stays stopped
    assert chip.eng[0].pc == 1 and chip.eng[0].x == 1

    #step_eng direct helper steps 1 clock each call
    chip.step_eng(1)
    chip.run(5)
    assert chip.eng[0].pc == 2 and chip.eng[0].x == 2
    chip.step_eng(1)
    chip.run(5)
    assert chip.eng[0].pc == 3 and chip.eng[0].x == 3
    chip.step_eng(1)
    chip.run(5)
    assert chip.eng[0].pc == 0 and chip.eng[0].y == 7


def test_debugger_breakpoint_halt_step_and_resume():
    prog = """
    .wrap_target
        set x, 10
        set x, 11
        set x, 12
        set x, 31
        set y, 5
    .wrap
    """
    chip = Chip()
    load_src(chip, 0, prog)
    chip.breakpoint(0, 3, True)
    assert chip.host_read(0x8111) == (3 | (1 << 8))
    chip.start(0)
    chip.run(20)
    #halted BEFORE executing pc=3 (set x, 31)
    assert chip.eng[0].pc == 3
    assert chip.eng[0].x == 12
    assert not chip.eng[0].enabled
    assert chip.bp_hits() == 1
    assert chip.host_read(0x801E) == 1
    assert chip.host_read(0x8111) == (3 | (1 << 8) | (1 << 9))
    assert chip.host_irq() == 1

    #single-step across the armed breakpoint executes pc=3 cleanly
    chip.step_eng(1)
    assert chip.bp_hits() == 0 and chip.host_irq() == 0
    chip.run(5)
    assert chip.eng[0].pc == 4 and chip.eng[0].x == 31 and chip.bp_hits() == 0

    #resume with breakpoint still armed: wraps around and hits pc=3 again
    chip.host_write(0x8016, 1)
    chip.run(20)
    assert chip.eng[0].pc == 3 and chip.eng[0].x == 12 and chip.eng[0].y == 5
    assert chip.bp_hits() == 1 and chip.host_irq() == 1

    #disabling breakpoint clears bp_hit and lets it run past pc=3
    chip.breakpoint(0, 3, False)
    assert chip.bp_hits() == 0
    chip.start(0, 3)
    chip.run(2)
    assert chip.eng[0].pc == 4 and chip.eng[0].x == 31 and chip.bp_hits() == 0
    chip.run(5)
    assert chip.eng[0].enabled and chip.bp_hits() == 0


def test_debugger_breakpoint_at_start_pc():
    prog = """
        set x, 9
        set x, 10
    """
    chip = Chip()
    load_src(chip, 0, prog)
    chip.breakpoint(0, 0, True)
    chip.start(0, 0)
    chip.run(10)
    assert chip.eng[0].pc == 0 and chip.eng[0].x == 0
    assert chip.bp_hits() == 1 and not chip.eng[0].enabled


def test_debugger_breakpoint_tmr_broadcast():
    prog = """
    .wrap_target
        set x, 1
        set x, 2
        set x, 3
    .wrap
    """
    chip = Chip()
    chip.tmr = True
    for e in range(3):
        load_src(chip, e, prog)
    chip.host_write(0x8111, 2 | (1 << 8))
    chip.step()
    chip.resync(0, run=True)
    chip.run(15)
    assert chip.bp_hits() == 0b111
    assert [e.pc for e in chip.eng] == [2, 2, 2]
    assert [e.x for e in chip.eng] == [2, 2, 2]


def test_pin19_coincidence_and_vs_xor():
    #drive all 4 combinations on pins 0 and 1
    combos = [(0, 0), (0, 1), (1, 0), (1, 1)]
    for mode_and in (False, True):
        w = Waveform()
        for i, (a, b) in enumerate(combos):
            w.edge(0, 2 + 4 * i, a)
            w.edge(1, 2 + 4 * i, b)
        chip = Chip(w)
        chip.host_write(0x8017, 0 | (1 << 8) | (int(mode_and) << 15))
        chip.step()
        assert chip.host_read(0x8017) == (0 | (1 << 8) | (int(mode_and) << 15))
        chip.run(24)
        for i, (a, b) in enumerate(combos):
            p = chip.trace[2 + 4 * i + 2]
            got = (p >> isa.XOR) & 1
            want = (a & b) if mode_and else (a ^ b)
            assert got == want, (mode_and, (a, b), got, want)
