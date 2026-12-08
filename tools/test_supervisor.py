#supervision on the model: scrub, latch fix, drift against fault
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
sys.path.insert(0, os.path.dirname(__file__))
from supervisor import Supervisor
import iss
from iss import Chip
from test_iss import load, uart_decode
from pasm import assemble

TX, BIT = 10, 24
UART = """\n.program uart_tx\n.side_set 1 opt\n.wrap_target\n    pull block side 1\n    wait tick\n    set x, 7 side 0\nbit:\n    wait tick\n    out pins, 1\n    jmp x--, bit\n    wait tick\n    nop side 1\n    wait tick\n.wrap\n"""


def make_chip():
    #tmr uart on all three, returns chip, words, cfg
    prog = assemble(UART)
    cfg = prog.config()
    cfg.update(dict(out_base=TX, side_base=TX, nco_inc=(1 << 32) // BIT))
    chip = Chip()
    chip.tmr = True
    for e in range(3):
        chip.load(e, prog.words)
        chip.config(e, **cfg)
        chip.start(e)
    chip.dirs |= 1 << TX
    return chip, list(prog.words), dict(cfg)


def make_sup(chip, words, cfg, **kw):
    #fast schedule for the test
    d = dict(scrub_every=4, cal_every=6, tick_clocks=120, ncodes=200,
             nburst=2, max_step=0.08, persist_window=10, persist_count=3)
    d.update(kw)
    return Supervisor(chip, words, cfg, **d)


def drain_decode(chip, frm):
    #bytes from trace tail
    return uart_decode(chip.trace[frm:], TX, BIT)


def test_fault_scrubbed_and_outputs_continue():
    #upset one engine state, ticks scrub and resync, new bytes still go out
    chip, words, cfg = make_chip()
    sup = make_sup(chip, words, cfg)
    for ch in b"Hi":
        chip.push_tx(0, ch)
    for _ in range(3):
        sup.tick()
    chip.eng[1].osr ^= 1 << 4
    scr0 = sup.scrubs
    for _ in range(8):
        sup.tick()
        if sup.scrubs > scr0:
            break
    assert sup.scrubs > scr0, sup.telemetry()
    assert chip.fault == 0, (chip.fault, chip.seu)
    assert chip.seu >= 1
    n = len(chip.trace)
    for ch in b"hi":
        chip.push_tx(0, ch)
    for _ in range(6):
        sup.tick()
    got = drain_decode(chip, n)
    assert got[:2] == b"hi", got
    t = sup.telemetry()
    assert t["mode"] in ("tmr", "plain")
    assert isinstance(sup.telemetry_line(), str)


def test_latch_upset_found_by_readback():
    #flip an unused program latch, periodic readback rewrites it
    chip, words, cfg = make_chip()
    sup = make_sup(chip, words, cfg)
    for _ in range(2):
        sup.tick()
    assert len(words) < 28
    chip.mem[1][25] ^= 1 << 3
    scr0 = sup.scrubs
    for _ in range(8):
        sup.tick()
    assert chip.mem[1][25] == 0, (chip.mem[1][25], len(words))
    assert sup.scrubs > scr0
    #readback fixed it without a persistent call
    assert sup.hard == 0, sup.telemetry()


def test_common_drift_tracked_single_flagged():
    #slow +2% on all delays reads as drift, one line alone as fault
    chip, words, cfg = make_chip()
    sup = make_sup(chip, words, cfg, ncodes=300, cal_every=12)
    for _ in range(12):
        sup.tick()
    assert sup.last_good is not None
    r0 = iss.RING_HALF_PS
    t0, i0 = chip.tap_ps, chip.inv_ps
    try:
        steps = 12
        for i in range(1, steps + 1):
            f = 1.0 + 0.02 * i / steps
            chip.tap_ps = int(round(t0 * f))
            chip.inv_ps = int(round(i0 * f))
            iss.RING_HALF_PS = int(round(r0 * f))
            sup.tick()
    finally:
        iss.RING_HALF_PS = r0
        chip.tap_ps, chip.inv_ps = t0, i0
    assert abs(sup.drift - 0.02) < 0.015, sup.telemetry()
    assert sup.consistent, sup.telemetry()
    assert sup.channels == [0, 1, 2], sup.telemetry()
    #one channel 5% slow looks inconsistent and flags that line
    base = dict(sup.last_good)
    bad = dict(base)
    bad["tap_ps"] = list(base["tap_ps"])
    bad["tap_ps"][0] *= 1.05
    bad["time"] = base["time"] + 1.0
    d = sup.health.drift(bad)
    assert not d["consistent"], d
    real = sup.health.snapshot
    try:
        sup.health.snapshot = lambda: bad
        sup._cal_step()
        sup.health.snapshot = lambda: bad
        sup._cal_step()
    finally:
        sup.health.snapshot = real
    assert sup.chan_flag == 0, sup.telemetry()
    assert 0 not in sup.channels, sup.telemetry()
    t = sup.telemetry()
    assert "channels" in t and "drift" in t and "upsets_hour" in t
    print(sup.telemetry_line())
