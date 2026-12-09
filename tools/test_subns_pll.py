#autonomous sub-nanosecond hardware pll on engine 0 (programs/subns_pll.pasm)
#tested on the cycle exact model: phase and frequency lock with zero host
#traffic during acquisition and tracking, dtc auto on vs off, three pvt
#corners calibrated per corner, 24.8 timebase wraparound, and large pull-in

import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
from dtc_cal import auto, measure  # noqa: E402
from iss import DTC_UNIT, INV_PS, PERIOD_PS, TAP_PS, Chip, Waveform, dtc_ps  # noqa: E402
from pasm import assemble  # noqa: E402
from tdc_cal import TdcCal  # noqa: E402
from test_dtc_cal import Host  # noqa: E402

HERE = os.path.dirname(__file__)
PLL_SRC = open(os.path.join(HERE, "..", "programs", "subns_pll.pasm")).read()
TX, RX = 4, 0     #uo[2] out, ui[4] in on tdc channel 1
LAT = 4           #clocks from t to uo[2] rising edge before dtc lead
#routed tdc tap means and dtc inverter delays per corner (docs/architecture.md)
CORNERS = {"fast": (92, 23), "typ": (139, 34), "slow": (221, 52)}


def ring_codes(tap):
    return [o // tap for o in range(tap, PERIOD_PS + tap)]


def calibrate(chip):
    #calibrate tdc per tap table and dtc units a clock on chip
    codes = ring_codes(chip.tap_ps)
    chip.cal = max(codes)
    tc = TdcCal(codes, clock_hz=1e12 / PERIOD_PS)
    h = Host(chip)
    cal = measure(h.read, h.write, ps=lambda c, r: tc.ps(c))
    return cal, h


def stats(xs):
    m = sum(xs) / len(xs)
    rms_raw = math.sqrt(sum(x * x for x in xs) / len(xs))
    rms0 = math.sqrt(sum((x - m) ** 2 for x in xs) / len(xs))
    worst0 = max(abs(x - m) for x in xs)
    worst_raw = max(abs(x) for x in xs)
    return m, rms0, worst0, rms_raw, worst_raw


def run_pll(p_nom, p_ref, phase_off, cycles=110, dtc_on=True,
            tap=TAP_PS, inv=INV_PS, jitter_ps=0.0, tb0=0, seed=7):
    #boot and calibrate once, push only the initial nominal period, then run
    #the entire lock acquisition and tracking window with zero host traffic
    prog = assemble(PLL_SRC)
    ki = prog.defines["KI_SHIFT"]
    w = Waveform()
    chip = Chip(w)
    chip.tap_ps, chip.inv_ps, chip.tb0 = tap, inv, tb0
    cal, h = calibrate(chip)
    units = cal.units()
    if dtc_on:
        auto(h.write, units)
    else:
        chip.dtc_auto = False
        chip.dtc = 0
    chip.tdc_pin[1] = RX

    start_n = chip.n
    t0 = start_n + 6 + p_nom + phase_off
    rng = random.Random(seed)
    refs = []
    for k in range(cycles + 6):
        j = rng.gauss(0, jitter_ps) / PERIOD_PS if jitter_ps else 0.0
        tr = t0 + k * p_ref + j
        w.edge(RX, tr, 1)
        w.edge(RX, tr + 5.0, 0)
        refs.append(t0 + k * p_ref)

    chip.load(0, prog.words)
    cfg = prog.config()
    cfg.update(set_base=TX)
    chip.config(0, **cfg)
    chip.start(0)
    chip.push_tx(0, round(p_nom * 256) << ki)

    #zero host reads, writes, or fifo pushes from here on
    k0 = len(chip.dtc_edges)
    clocks = int((cycles + 3) * p_ref) + 200
    chip.run(clocks)
    assert not chip.hw
    assert not chip.eng[0].tx and not chip.eng[0].rx

    rises = [ps for ps, lvl, _ in chip.dtc_edges[k0:] if lvl == 1]
    assert len(rises) >= cycles, (len(rises), cycles)
    pipe_ps = LAT * PERIOD_PS + dtc_ps(0, inv)
    errs = [rises[k] - (int(refs[k] * PERIOD_PS) + pipe_ps) for k in range(cycles)]
    ss = errs[cycles // 2:]
    mean, rms0, worst0, rms_raw, worst_raw = stats(ss)
    #first cycle after which error stays within 500 ps of steady-state mean
    lock_k = next((k for k in range(len(errs) - 15)
                   if all(abs(e - mean) < 500 for e in errs[k:k + 15])), None)
    p_est = chip.eng[0].y / (256 * (1 << ki))
    return dict(words=len(prog.words), units=units, lock_k=lock_k,
                mean=mean, rms0=rms0, worst0=worst0,
                rms_raw=rms_raw, worst_raw=worst_raw,
                errs=errs, p_est=p_est)


def test_fits_single_bank():
    prog = assemble(PLL_SRC)
    assert len(prog.words) <= 32, len(prog.words)
    print(f"subns_pll: {len(prog.words)} words")


def test_lock_phase_and_freq_offsets():
    #lock from multi-clock plus fractional initial phase offset with +50 ppm,
    #-50 ppm, and a fractional-clock period (100.37 clocks), zero host traffic
    cases = [
        ("+50 ppm @ 1000 clk", 1000.0, 1000.05, -15.41, 100),
        ("-50 ppm @ 1000 clk", 1000.0, 999.95, 8.72, 100),
        ("frac 100.37 clk", 100.0, 100.37, -10.23, 120),
        ("frac 500.37 clk", 500.0, 500.37, 12.63, 120),
    ]
    for label, p_nom, p_ref, off, cyc in cases:
        r = run_pll(p_nom, p_ref, off, cycles=cyc)
        print(f"{label:20s}: lock={r['lock_k']:2d} cyc, mean={r['mean']:+6.1f} "
              f"rms0={r['rms0']:5.1f} worst0={r['worst0']:5.1f} "
              f"rms_raw={r['rms_raw']:5.1f} worst_raw={r['worst_raw']:5.1f} ps, "
              f"p_est={r['p_est']:.5f}")
        assert r["lock_k"] is not None and r["lock_k"] < 50, r
        assert r["rms0"] < 100.0, r
        assert r["worst0"] < 250.0, r
        assert r["worst_raw"] < 500.0, r
        assert abs(r["p_est"] - p_ref) < 0.02, (r["p_est"], p_ref)


def test_dtc_auto_on_vs_off():
    #fractional period shows sub-ns lock with auto on vs 16.7 ns clock grid off
    tap, inv = CORNERS["typ"]
    on = run_pll(500.0, 500.37, 12.63, cycles=110, dtc_on=True, tap=tap, inv=inv)
    off = run_pll(500.0, 500.37, 12.63, cycles=110, dtc_on=False, tap=tap, inv=inv)
    print(f"auto ON : lock={on['lock_k']:2d} cyc, mean={on['mean']:+7.1f} "
          f"rms0={on['rms0']:6.1f} worst0={on['worst0']:6.1f} "
          f"worst_raw={on['worst_raw']:6.1f} ps")
    print(f"auto OFF: lock={off['lock_k']}, mean={off['mean']:+7.1f} "
          f"rms0={off['rms0']:6.1f} worst0={off['worst0']:6.1f} "
          f"worst_raw={off['worst_raw']:6.1f} ps")
    assert on["lock_k"] is not None and on["lock_k"] < 45
    assert on["rms0"] < 100.0
    assert on["worst0"] < 220.0
    #with auto off edges snap to the 16.7 ns clock grid: PERIOD_PS / sqrt(12)
    grid_rms = PERIOD_PS / math.sqrt(12)
    assert abs(off["rms0"] - grid_rms) < PERIOD_PS / 15, (off["rms0"], grid_rms)
    assert off["rms0"] > 40 * on["rms0"]


def test_three_pvt_corners():
    #re-calibrate tdc and dtc at fast, typical, and slow corners
    for name, (tap, inv) in CORNERS.items():
        unit = DTC_UNIT * inv
        r = run_pll(500.0, 500.37, 12.63, cycles=120, tap=tap, inv=inv)
        print(f"{name:4s} (tap={tap:3d} unit={unit:3d} dtc_cal={r['units']:3d}): "
              f"lock={r['lock_k']:2d} cyc, mean={r['mean']:+6.1f} "
              f"rms0={r['rms0']:5.1f} worst0={r['worst0']:5.1f} "
              f"rms_raw={r['rms_raw']:5.1f} worst_raw={r['worst_raw']:5.1f} ps")
        assert r["lock_k"] is not None and r["lock_k"] < 45, (name, r)
        assert r["rms0"] < unit / math.sqrt(12) + tap / 2 + 20, (name, r)
        assert r["worst0"] < unit + tap, (name, r)
        assert r["worst_raw"] < 500.0, (name, r)


def test_timebase_wraparound():
    #24.8 timebase wraps across 0 mid-run without glitch or cycle slip
    tap, inv = CORNERS["typ"]
    r = run_pll(500.0, 500.37, -15.3, cycles=110, tap=tap, inv=inv,
                tb0=(1 << 24) - 10000)
    print(f"wraparound: lock={r['lock_k']:2d} cyc, mean={r['mean']:+6.1f} "
          f"rms0={r['rms0']:5.1f} worst0={r['worst0']:5.1f} ps")
    assert r["lock_k"] is not None and r["lock_k"] < 45, r
    assert r["rms0"] < 100.0, r
    assert r["worst0"] < 250.0, r


def test_large_pull_in_and_jitter():
    #large +/-150 clock initial phase offset with +/-500 ppm freq offset,
    #plus 100 ps rms reference jitter at typical corner
    tap, inv = CORNERS["typ"]
    for label, p_ref, off in [
        ("+150 clk, +500 ppm", 500.25, 150.4),
        ("-150 clk, -500 ppm", 499.75, -150.4),
    ]:
        r = run_pll(500.0, p_ref, off, cycles=140, tap=tap, inv=inv)
        print(f"{label:20s}: lock={r['lock_k']:2d} cyc, mean={r['mean']:+6.1f} "
              f"rms0={r['rms0']:5.1f} worst0={r['worst0']:5.1f} ps")
        assert r["lock_k"] is not None and r["lock_k"] < 60, (label, r)
        assert r["rms0"] < 100.0, (label, r)
        assert r["worst0"] < 250.0, (label, r)

    rj = run_pll(500.0, 500.025, -10.4, cycles=120, tap=tap, inv=inv, jitter_ps=100.0)
    print(f"100 ps ref jitter   : lock={rj['lock_k']:2d} cyc, mean={rj['mean']:+6.1f} "
          f"rms0={rj['rms0']:5.1f} worst0={rj['worst0']:5.1f} ps")
    assert rj["lock_k"] is not None and rj["lock_k"] < 45, rj
    assert rj["rms0"] < 150.0, rj
    assert rj["worst0"] < 400.0, rj
