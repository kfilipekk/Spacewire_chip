#static wcet and cycle timing verifier tests for tools/pasm.py

import glob
import os
import subprocess
import sys

import pytest

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "..")
PROGS = os.path.join(ROOT, "programs")
sys.path.insert(0, HERE)

from iss import Chip, Waveform  # noqa: E402
from pasm import AsmError, TimingError, assemble, check_loop, check_path, format_timing  # noqa: E402


def _run_cycles(src, start_lbl, end_lbl, setup=None, max_steps=200):
    #run src on engine 0 in tools/iss.py and return exact clocks from first fetch
    #of start_lbl until the next fetch of end_lbl (after at least one clock)
    prog = assemble(src)
    w = Waveform()
    chip = Chip(w)
    chip.load(0, prog.words)
    chip.config(0, **prog.config())
    if setup:
        setup(chip, w, prog)
    chip.start(0)
    s_pc = prog.labels[start_lbl]
    e_pc = prog.labels[end_lbl]
    t0 = None
    for _ in range(max_steps):
        e = chip.eng[0]
        if e.live and e.delay == 0:
            if t0 is None and e.pc == s_pc:
                t0 = chip.n
            elif t0 is not None and chip.n > t0 and e.pc == e_pc:
                return chip.n - t0
        chip.step()
    raise AssertionError(f"did not reach {end_lbl} from {start_lbl} in {max_steps} clocks")


def test_straight_line_and_delays():
    src = """
    .program straight
    .side_set 1 opt
    start:
        set x, 3 side 1 [2]
        mov y, x [1]
        nop
    done:
    .expect_cycles start done 6
    """
    prog = assemble(src)
    assert len(prog.timing) == 1
    r = prog.timing[0]
    assert (r["min"], r["max"], r["waits_max"]) == (6, 6, 0)
    assert check_path(prog, prog.labels["start"], prog.labels["done"]) == (6, 6, 0, 0)
    assert "exact" in format_timing(prog)


def test_asymmetric_branch_and_wrap():
    src = """
    .program branchy
    .wrap_target
    head:
        jmp pin, slow [1]
        nop
        jmp join
    slow:
        nop [3]
        nop
    join:
        set x, 1
    .wrap
    .expect_cycles head join 4 7
    .expect_cycles head head 5 8
    .max_loop head 8
    .loop_cycles head 5 8
    """
    prog = assemble(src)
    assert [(r["min"], r["max"]) for r in prog.timing] == [(4, 7), (5, 8), (5, 8), (5, 8)]
    assert check_loop(prog, prog.labels["head"]) == (5, 8, 0, 0)


def test_nested_loop_isolation():
    #inner bit loop isolated from outer byte wrap loop (pio uart_tx shape)
    src = """
    .program uart_like
    .side_set 1
    .wrap_target
    byte:
        pull block side 1 [3]
        set x, 7   side 0
    bit:
        out pins, 1 side 0 [2]
        jmp x--, bit side 0
    .wrap
    .max_loop bit 4
    .loop_cycles bit 4
    """
    prog = assemble(src)
    assert prog.timing[0]["min"] == 4 and prog.timing[0]["max"] == 4
    assert prog.timing[0]["waits_max"] == 0
    #outer loop contains inner bit loop and must be rejected as unbounded
    with pytest.raises(TimingError, match="unbounded inner cycle"):
        assemble(src + "\n.max_loop byte 20\n")


def test_rejects_unbounded_inner_cycle_in_expect_cycles():
    src = """
    .program inner_cyc
    start:
        set x, 5
    spin:
        nop
        jmp x--, spin
    end:
        nop
    .expect_cycles start end 10
    """
    with pytest.raises(TimingError, match="unbounded inner cycle"):
        assemble(src)


def test_rejects_non_loop_and_unreachable_and_bad_directives():
    no_loop = """
    .program noloop
    .wrap_target
    a:
        nop
    b:
        nop
    .wrap
    .max_loop b 5
    """
    with pytest.raises(TimingError, match="not a loop header"):
        assemble(no_loop)

    unreach = """
    .program unreach
    a:
        jmp a
    b:
        nop
    .expect_cycles a b 2
    """
    with pytest.raises(TimingError, match="no static path"):
        assemble(unreach)

    with pytest.raises(AsmError, match="unknown label"):
        assemble(".program bad\n a: nop\n .expect_cycles a nope 1\n")

    with pytest.raises(AsmError, match="min cycles"):
        assemble(".program bad\n a: nop\n .expect_cycles a a 5 2\n")

    with pytest.raises(AsmError, match="not a cycle bound"):
        assemble(".program bad\n a: nop\n .max_loop a nope\n")


def test_blocking_and_irq_wait_classification():
    src = """
    .program waits
    .wrap_target
    top:
        wait 1 gpio 0 [2]
        pull block [1]
        push noblock
        irq wait 0 [1]
        irq clear 0
    .wrap
    .max_loop top 10
    """
    prog = assemble(src)
    r = prog.timing[0]
    #3 (wait [2]) + 2 (pull [1]) + 1 (push noblock) + 3 (irq wait [1]) + 1 (irq clear) = 10
    assert (r["min"], r["max"], r["waits_min"], r["waits_max"]) == (10, 10, 3, 3)


def test_iss_crosscheck_branches_and_wrap():
    #verify static min/max match tools/iss.py clock for clock on both paths
    src = """
    .program xcheck
    .side_set 1 opt
    .wrap_target
    head:
        jmp pin, long_p [2]
        set x, 1 side 1 [1]
        jmp tail
    long_p:
        nop [3]
        mov y, x [1]
    tail:
        set y, 2 [2]
    .wrap
    .expect_cycles head tail 6 9
    .expect_cycles head head 9 12
    .max_loop head 12
    """
    prog = assemble(src)
    assert prog.timing[0]["min"] == 6 and prog.timing[0]["max"] == 9
    assert prog.timing[1]["min"] == 9 and prog.timing[1]["max"] == 12

    #pin 0 = 0 takes short path
    assert _run_cycles(src, "head", "tail") == 6
    assert _run_cycles(src, "head", "head") == 9
    #pin 0 = 1 takes long path
    def pin_hi(chip, w, _prog):
        w.init = 1
        chip.config(0, jmp_pin=0)
    assert _run_cycles(src, "head", "tail", setup=pin_hi) == 9
    assert _run_cycles(src, "head", "head", setup=pin_hi) == 12


def test_iss_crosscheck_non_stalling_waits_and_irq_wait():
    #wait [d], pull block [d], push block [d] take 1 + d clocks when ready;
    #irq wait [d] takes 2 + d clocks when cleared immediately on the same clock
    src = """
    .program wcheck
    .wrap_target
    top:
        wait 1 gpio 0 [3]
        pull block [2]
        push block [1]
        nop
    .wrap
    .loop_cycles top 10
    """
    prog = assemble(src)
    assert prog.timing[0]["min"] == 10 and prog.timing[0]["max"] == 10
    assert prog.timing[0]["waits_max"] == 3

    def ready(chip, w, _prog):
        w.init = 1
        chip.push_tx(0, 0x1234)
        chip.push_tx(0, 0x5678)

    assert _run_cycles(src, "top", "top", setup=ready) == 10

    #irq wait 0 [2] cleared on the same clock by engine 1: 2 + 2 = 4 clocks
    irq_src = """
    .program icheck
    .wrap_target
    a:
        irq wait 0 [2]
    b:
        nop
    .wrap
    .expect_cycles a b 4
    """
    clr_src = """
    .program iclr
    .wrap_target
        irq clear 0
    .wrap
    """
    prog = assemble(irq_src)
    assert prog.timing[0]["min"] == 4 and prog.timing[0]["max"] == 4

    def start_clr(chip, _w, _prog):
        cp = assemble(clr_src)
        chip.load(1, cp.words)
        chip.config(1, **cp.config())
        chip.start(1)

    assert _run_cycles(irq_src, "a", "b", setup=start_clr) == 4


def _read_prog(name):
    return open(os.path.join(PROGS, name + ".pasm")).read()


def _strip_timing(src):
    return "\n".join(
        ln for ln in src.splitlines()
        if not ln.lstrip().startswith((".expect_cycles", ".max_loop", ".loop_cycles"))
    ) + "\n"


ANNOTATED = ["spw_tx", "spw_link", "m1553_rt", "frac_clock", "subns_pll", "optical_ppm"]


@pytest.mark.parametrize("name", ANNOTATED)
def test_annotated_programs_zero_word_change(name):
    src = _read_prog(name)
    p_with = assemble(src)
    p_without = assemble(_strip_timing(src))
    assert p_with.words == p_without.words
    assert p_with.config() == p_without.config()
    assert len(p_with.timing) >= 2


def test_violation_spw_tx_extra_nop_and_delay():
    src = _read_prog("spw_tx")
    #1 extra nop in even-bit half breaks pair -> odd == 5
    bad_nop = src.replace("out y, 1", "out y, 1\n    nop", 1)
    with pytest.raises(TimingError):
        assemble(bad_nop)
    #1 extra nop in word reload breaks odd -> pair in 3..5
    bad_word = src.replace("pull noblock", "pull noblock\n    nop", 1)
    with pytest.raises(TimingError):
        assemble(bad_word)
    #adding [1] delay on mov pins breaks odd -> pair and pair loop
    bad_dly = src.replace("mov pins, sub y", "mov pins, sub y [1]", 1)
    with pytest.raises(TimingError):
        assemble(bad_dly)


def test_violation_spw_link():
    src = _read_prog("spw_link")
    #spw_link is 64 words; increasing delay on an instruction in data loop breaks max_loop 6
    bad_data = src.replace("in pins, 1              ; 35", "in pins, 1 [1]          ; 35", 1)
    with pytest.raises(TimingError):
        assemble(bad_data)
    #increasing delay in er loop breaks max_loop er 2
    bad_er = src.replace("wait tick               ; 56", "wait tick [1]           ; 56", 1)
    with pytest.raises(TimingError):
        assemble(bad_er)


def test_violation_m1553_rt():
    src = _read_prog("m1553_rt")
    bad_tx = src.replace("stuff\n    jmp x--, txbit", "stuff [1]\n    jmp x--, txbit", 1)
    with pytest.raises(TimingError):
        assemble(bad_tx)
    bad_turn = src.replace("set y, 32", "set y, 32\n    nop", 1)
    with pytest.raises(TimingError):
        assemble(bad_turn)
    bad_rx = src.replace("in pins, 1              ; the first half", "nop\n    in pins, 1              ; the first half", 1)
    with pytest.raises(TimingError):
        assemble(bad_rx)


def test_violation_frac_clock():
    src = _read_prog("frac_clock")
    bad_nop = src.replace("set pins, 1", "nop\n    set pins, 1", 1)
    with pytest.raises(TimingError):
        assemble(bad_nop)
    bad_dly = src.replace("set pins, 0", "set pins, 0 [1]", 1)
    with pytest.raises(TimingError):
        assemble(bad_dly)


def test_violation_subns_pll():
    src = _read_prog("subns_pll")
    #1 extra nop on negative branch pushes max loop from 23 to 24
    bad_nop = src.replace("sub x, osr", "nop\n    sub x, osr", 1)
    with pytest.raises(TimingError):
        assemble(bad_nop)
    #increasing pulse delay from [3] to [4] pushes loop from 19..23 to 20..24
    bad_dly = src.replace("set pins, 1 [3]", "set pins, 1 [4]", 1)
    with pytest.raises(TimingError):
        assemble(bad_dly)


def test_violation_optical_ppm():
    src = _read_prog("optical_ppm")
    bad_pw = src.replace("pulse:\n    set pins, 1 [PW]", "pulse:\n    set pins, 1 [3]", 1)
    with pytest.raises(TimingError):
        assemble(bad_pw)
    bad_sym = src.replace("add x, y                ; next frame start", "nop\n    add x, y                ; next frame start", 1)
    with pytest.raises(TimingError):
        assemble(bad_sym)


def test_all_programs_in_repo_assemble():
    paths = sorted(glob.glob(os.path.join(PROGS, "*.pasm")))
    assert len(paths) >= 30
    for path in paths:
        prog = assemble(open(path).read())
        assert 1 <= len(prog.words) <= 64, path


def test_cli_wcet_pass_and_fail(tmp_path):
    pasm_py = os.path.join(HERE, "pasm.py")
    spw_tx = os.path.join(PROGS, "spw_tx.pasm")
    r = subprocess.run([sys.executable, pasm_py, "--wcet", spw_tx],
                       capture_output=True, text=True)
    assert r.returncode == 0
    assert "timing assertions passed" in r.stderr
    assert "expect_cycles pair -> odd" in r.stderr

    #--timing alias works identically
    r2 = subprocess.run([sys.executable, pasm_py, "--timing", spw_tx],
                        capture_output=True, text=True)
    assert r2.returncode == 0
    assert r2.stderr == r.stderr

    #violating a directive causes non-zero exit even without --wcet
    bad = tmp_path / "bad.pasm"
    bad.write_text(_read_prog("frac_clock").replace("set pins, 1", "set pins, 1 [1]", 1))
    r3 = subprocess.run([sys.executable, pasm_py, str(bad)],
                        capture_output=True, text=True)
    assert r3.returncode != 0
    assert "error:" in r3.stderr
