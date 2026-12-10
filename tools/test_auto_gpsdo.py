#autonomous single-chip white rabbit / ocxo gpsdo (programs/auto_gpsdo.pasm)
#tested on the cycle exact model with a closed-loop vcxo + rc low-pass filter
#plant driven directly by uo[7]'s 16-bit sigma-delta dac bitstream. zero host
#spi traffic during acquisition and tracking.

import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "isa"))
import isa  # noqa: E402
from dtc_cal import auto, measure  # noqa: E402
from iss import DTC_UNIT, INV_PS, PERIOD_PS, TAP_PS, Chip, Waveform, dtc_ps  # noqa: E402
from pasm import assemble  # noqa: E402
from tdc_cal import TdcCal  # noqa: E402
from test_dtc_cal import Host  # noqa: E402

HERE = os.path.dirname(__file__)
GPSDO_SRC = open(os.path.join(HERE, "..", "programs", "auto_gpsdo.pasm")).read()
TX = 4       #uo[2] locked output pulse through dtc
LAT = 4      #clocks from t to uo[2] rising edge before dtc lead
CORNERS = {"fast": (92, 23), "typ": (139, 34), "slow": (221, 52)}


def ring_codes(tap):
    return [o // tap for o in range(tap, PERIOD_PS + tap)]


def calibrate(chip):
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


def run_gpsdo(df0_ppm=20.0, pull_ppm=100.0, n_nom=1000, cycles=110,
              phase_off=0.37, tau_rc=250.0, dac_on=True, dtc_on=True,
              tap=TAP_PS, inv=INV_PS, jitter_ps=0.0, step_ppm=None,
              step_cycle=None, defines=None, seed=7):
    #boot and calibrate once, push nominal period and midscale dac, then run
    #the closed-loop vcxo + rc filter plant with zero host traffic
    prog = assemble(GPSDO_SRC, defines=defines)
    w = Waveform()
    chip = Chip(w)
    chip.tap_ps, chip.inv_ps = tap, inv
    cal, h = calibrate(chip)
    units = cal.units()
    if dtc_on:
        auto(h.write, units, ch0=0)
    else:
        chip.dtc_auto = False
        chip.dtc = 0
        chip.ch0 = 0

    #configure 16-bit sigma-delta vcxo dac on uo[7]
    chip.host_write(0x801C, 0x8000)
    chip.host_write(0x801D, 0b11 if dac_on else 0b01)
    chip.step()

    chip.load(0, prog.words)
    cfg = prog.config()
    cfg.update(set_base=TX, in_right=False)
    chip.config(0, **cfg)
    chip.start(0)
    chip.push_tx(0, n_nom << 8)
    chip.push_tx(0, 0x8000)

    #zero host reads, writes, or fifo pushes from here on
    start_n = chip.n
    k0 = len(chip.dtc_edges)
    rng = random.Random(seed)
    alpha = 1.0 - math.exp(-1.0 / tau_rc)
    v_ctrl = 0.5
    pull_fs = pull_ppm * 1e-6
    df0 = df0_ppm * 1e-6

    t_phys = 0.0
    t_phys_of_clk = {start_n: 0.0}
    t_ref_0 = (20.0 + phase_off) * PERIOD_PS
    t_ref_period = n_nom * PERIOD_PS
    next_k = 0
    next_ref_nom = t_ref_0
    next_ref_act = next_ref_nom + (rng.gauss(0.0, jitter_ps) if jitter_ps else 0.0)
    ref_times = []
    dac_hist = []
    v_hist = []
    df_hist = []

    total_clocks = (cycles + 4) * n_nom + 200
    for _ in range(total_clocks):
        n = chip.n
        cur_df0 = (step_ppm * 1e-6) if (step_cycle is not None and next_k >= step_cycle) else df0
        df = cur_df0 + pull_fs * (v_ctrl - 0.5)
        t_clk = PERIOD_PS / (1.0 + df)
        if t_phys <= next_ref_act < t_phys + t_clk:
            t_edge_clk = n + (next_ref_act - t_phys) / t_clk
            w.edge(isa.PPS, t_edge_clk, 1)
            w.edge(isa.PPS, t_edge_clk + 5.0, 0)
            ref_times.append(next_ref_nom)
            dac_hist.append(chip.dac_val)
            v_hist.append(v_ctrl)
            df_hist.append(df)
            next_k += 1
            next_ref_nom = t_ref_0 + next_k * t_ref_period
            next_ref_act = next_ref_nom + (rng.gauss(0.0, jitter_ps) if jitter_ps else 0.0)
        chip.step()
        v_ctrl += alpha * (chip.uo7() - v_ctrl)
        t_phys += t_clk
        t_phys_of_clk[chip.n] = t_phys

    assert not chip.hw
    assert not chip.eng[0].tx and not chip.eng[0].rx

    rises = [(ps, code) for ps, lvl, code in chip.dtc_edges[k0:] if lvl == 1]
    assert len(rises) >= cycles, (len(rises), cycles)
    assert len(ref_times) >= cycles + 1, (len(ref_times), cycles + 1)

    pipe_ps = LAT * PERIOD_PS + dtc_ps(0, inv)
    errs = []
    for k in range(cycles):
        ps, code = rises[k]
        clk = (ps - dtc_ps(code, inv)) // PERIOD_PS
        t_out = t_phys_of_clk[clk] + dtc_ps(code, inv)
        errs.append(t_out - (ref_times[k + 1] + pipe_ps))

    ss_start = int(cycles * 0.65)
    ss_errs = errs[ss_start:]
    mean, rms0, worst0, rms_raw, worst_raw = stats(ss_errs)

    final_df0 = (step_ppm * 1e-6) if step_cycle is not None else df0
    dac_target = 32768.0 - (final_df0 / pull_fs) * 65536.0
    ss_dac = dac_hist[ss_start:cycles]
    ss_df = df_hist[ss_start:cycles]
    dac_mean = sum(ss_dac) / len(ss_dac)
    freq_mean_ppb = (sum(ss_df) / len(ss_df)) * 1e9
    freq_rms_ppm = math.sqrt(sum(d * d for d in ss_df) / len(ss_df)) * 1e6

    return dict(words=len(prog.words), units=units, mean=mean, rms0=rms0,
                worst0=worst0, rms_raw=rms_raw, worst_raw=worst_raw,
                dac_target=dac_target, dac_mean=dac_mean, dac_final=chip.dac_val,
                freq_mean_ppb=freq_mean_ppb, freq_rms_ppm=freq_rms_ppm,
                errs=errs, dac_hist=dac_hist, df_hist=df_hist)


def test_fits_single_bank():
    prog = assemble(GPSDO_SRC)
    assert len(prog.words) <= 32, len(prog.words)
    print(f"auto_gpsdo: {len(prog.words)} words")


def test_vcxo_frequency_and_phase_lock():
    #initial +20 ppm and -20 ppm crystal offsets converge autonomously with
    #zero host spi traffic; dac_val tracks the exact pull code
    for df0 in (+20.0, -20.0):
        r = run_gpsdo(df0_ppm=df0, cycles=130, phase_off=0.37)
        print(f"df0={df0:+5.1f} ppm: dac_mean={r['dac_mean']:7.1f} (target {r['dac_target']:7.1f}), "
              f"freq_mean={r['freq_mean_ppb']:+6.1f} ppb, freq_rms={r['freq_rms_ppm']:.3f} ppm, "
              f"phase mean={r['mean']:+6.1f} rms0={r['rms0']:5.1f} worst_raw={r['worst_raw']:5.1f} ps")
        assert abs(r["dac_mean"] - r["dac_target"]) < 80.0, r
        assert abs(r["freq_mean_ppb"]) < 120.0, r
        assert r["freq_rms_ppm"] < 0.6, r
        assert r["rms0"] < 150.0, r
        assert r["worst_raw"] < 500.0, r


def test_dac_auto_and_dtc_auto_vs_open_loop_and_grid():
    #compare full autonomous gpsdo (dac_auto + dtc_auto ON) against:
    #1) open-loop vcxo (dac_auto OFF): unbounded frequency drift
    #2) dtc_auto OFF: frequency locks, but uo[2] snaps to the 16.7 ns clock grid
    tap, inv = CORNERS["typ"]
    full = run_gpsdo(df0_ppm=20.0, cycles=130, phase_off=0.63,
                     dac_on=True, dtc_on=True, tap=tap, inv=inv)
    open_loop = run_gpsdo(df0_ppm=20.0, cycles=130, phase_off=0.63,
                          dac_on=False, dtc_on=True, tap=tap, inv=inv)
    no_dtc = run_gpsdo(df0_ppm=20.0, cycles=130, phase_off=0.63,
                       dac_on=True, dtc_on=False, tap=tap, inv=inv)
    print(f"full ON  : freq={full['freq_mean_ppb']:+7.1f} ppb, "
          f"phase mean={full['mean']:+7.1f} rms0={full['rms0']:5.1f} worst_raw={full['worst_raw']:6.1f} ps")
    print(f"open loop: freq={open_loop['freq_mean_ppb']:+7.1f} ppb, "
          f"phase mean={open_loop['mean']:+7.1f} rms0={open_loop['rms0']:5.1f} worst_raw={open_loop['worst_raw']:6.1f} ps")
    print(f"dtc OFF  : freq={no_dtc['freq_mean_ppb']:+7.1f} ppb, "
          f"phase mean={no_dtc['mean']:+7.1f} rms0={no_dtc['rms0']:5.1f} worst_raw={no_dtc['worst_raw']:6.1f} ps")
    assert abs(full["freq_mean_ppb"]) < 120.0
    assert full["worst_raw"] < 400.0
    #open-loop stays at +20 ppm and drifts tens of nanoseconds
    assert abs(open_loop["freq_mean_ppb"] - 20000.0) < 300.0
    assert open_loop["worst_raw"] > 30000.0
    #with dtc_auto off, frequency still locks but output phase is off by ~0.63 clocks (~10.5 ns)
    assert abs(no_dtc["freq_mean_ppb"]) < 120.0
    assert abs(no_dtc["mean"]) > 5000.0
    assert no_dtc["worst_raw"] > 10 * full["worst_raw"]


def test_pvt_corners_and_freq_step():
    #re-calibrated across fast, typical, slow corners, plus mid-run thermal step
    for name, (tap, inv) in CORNERS.items():
        unit = DTC_UNIT * inv
        r = run_gpsdo(df0_ppm=-25.0, cycles=130, phase_off=0.41, tap=tap, inv=inv)
        print(f"{name:4s} (tap={tap:3d} unit={unit:3d} dtc_cal={r['units']:3d}): "
              f"freq={r['freq_mean_ppb']:+6.1f} ppb, mean={r['mean']:+6.1f} "
              f"rms0={r['rms0']:5.1f} worst_raw={r['worst_raw']:5.1f} ps")
        assert abs(r["freq_mean_ppb"]) < 150.0, (name, r)
        assert r["rms0"] < 160.0, (name, r)
        assert r["worst_raw"] < 550.0, (name, r)

    #mid-run +20 ppm -> +35 ppm crystal drift re-locks autonomously
    tap, inv = CORNERS["typ"]
    rs = run_gpsdo(df0_ppm=20.0, step_ppm=35.0, step_cycle=70, cycles=180,
                   phase_off=0.29, tap=tap, inv=inv)
    print(f"step +20->+35 ppm: dac_mean={rs['dac_mean']:7.1f} (target {rs['dac_target']:7.1f}), "
          f"freq={rs['freq_mean_ppb']:+6.1f} ppb, phase worst_raw={rs['worst_raw']:5.1f} ps")
    assert abs(rs["dac_mean"] - rs["dac_target"]) < 100.0, rs
    assert abs(rs["freq_mean_ppb"]) < 150.0, rs
    assert rs["worst_raw"] < 500.0, rs
