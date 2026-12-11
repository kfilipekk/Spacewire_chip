#cosmic-ray muon telescope / dual-spad lidar (programs/muon_tot.pasm) on the
#cycle exact model: pin 19 hardware AND dark-count rejection, rising-to-falling
#time-over-threshold (tot) energy proxy, and ~70 ps interleaved ch1/ch2
#time-of-flight (tof) and direction discrimination.

import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "isa"))
import isa  # noqa: E402
from iss import M32, PERIOD_PS, TAP_PS, Chip, Waveform  # noqa: E402
from pasm import assemble  # noqa: E402
from tdc_cal import code_of, combine_interleaved, interleave, stamp_interleaved  # noqa: E402

HERE = os.path.dirname(__file__)
MUON_SRC = open(os.path.join(HERE, "..", "programs", "muon_tot.pasm")).read()
DET_A = 0        #top scintillator / spad a on ui[4] -> tdc ch1 (+ ch2 interleaved)
DET_B = isa.PPS  #bottom scintillator / spad b on ui[3] -> tdc ch0
CLK_HZ = 1e12 / PERIOD_PS


def rms(xs):
    return math.sqrt(sum(x * x for x in xs) / len(xs))


def setup_telescope(wave, tap_ps=TAP_PS, use_interleave=True):
    chip = Chip(wave)
    chip.tap_ps = tap_ps
    chip.inv_ps = tap_ps // 4
    chip.cal = PERIOD_PS // tap_ps
    chip.tdc_pin[1] = DET_A
    chip.ch0 = 0  #tdc ch0 on pin 18 (isa.PPS = DET_B)
    #pin 19 = DET_A AND DET_B (0x8017 bit 15 = 1)
    chip.host_write(0x8017, DET_A | (DET_B << 8) | (1 << 15))
    interleave(chip, use_interleave)
    chip.step()
    assert chip.x_and and chip.xor_pins == (DET_A, DET_B)
    assert chip.tdc_interleave == use_interleave

    #engine 0: ch0 (det b), engine 1: ch1 (det a), engine 2: ch2 (det a +half-tap)
    for e, ch in ((0, 32), (1, 33), (2, 34)):
        prog = assemble(MUON_SRC, defines={"CH": ch})
        chip.load(e, prog.words)
        chip.config(e, **prog.config())
        chip.start(e)
    return chip


def run_capture(chip, clocks):
    #drain all 3 engines' rx fifos as coincidences arrive (2 words per event)
    out = [[], [], []]
    for _ in range(clocks):
        chip.step()
        for e in range(3):
            v = chip.pop_rx(e)
            if v is not None:
                out[e].append(v)
    #pair each engine's words into (t_rise, tot)
    events = []
    for e in range(3):
        assert len(out[e]) % 2 == 0, (e, len(out[e]))
        events.append([(out[e][i], out[e][i + 1]) for i in range(0, len(out[e]), 2)])
    return events


def test_fits_single_bank():
    prog = assemble(MUON_SRC)
    assert len(prog.words) <= 32, len(prog.words)
    print(f"muon_tot: {len(prog.words)} words")


def test_dark_count_rejection():
    #40 single-detector dark counts (20 on det a, 20 on det b, non-overlapping)
    #must be 100% rejected by pin 19 hardware AND with zero fifo traffic
    rng = random.Random(11)
    w = Waveform()
    t = 20.0
    n_dark = 40
    for i in range(n_dark):
        pin = DET_A if i % 2 == 0 else DET_B
        t_rise = t + rng.uniform(0.0, 1.0)
        tot_clk = rng.uniform(35e3, 110e3) / PERIOD_PS
        w.edge(pin, t_rise, 1)
        w.edge(pin, t_rise + tot_clk, 0)
        t += 20.0

    chip = setup_telescope(w, tap_ps=140, use_interleave=True)
    ev = run_capture(chip, int(t) + 40)
    total_false = sum(len(x) for x in ev)
    print(f"dark counts injected={n_dark}, false triggers={total_false}, rejection=100.0%")
    assert total_false == 0, [len(x) for x in ev]


def _run_muon_stream(tap_ps, n_muons=48, n_dark=40, seed=42):
    rng = random.Random(seed)
    w = Waveform()
    truth = []
    t = 25.0
    dark_done = 0
    for k in range(n_muons):
        #inject single-detector dark counts before real coincidences to verify
        #both 100% rejection and stale-stamp flushing on pin 19 trigger
        if dark_done < n_dark:
            pin = DET_A if dark_done % 2 == 0 else DET_B
            td = t + rng.uniform(0.0, 1.0)
            wd = rng.uniform(35e3, 90e3) / PERIOD_PS
            w.edge(pin, td, 1)
            w.edge(pin, td + wd, 0)
            dark_done += 1
            t += 18.0

        #genuine muon coincidence: downward (+tof) or upward (-tof)
        downward = (k % 2 == 0)
        tof_mag_ps = rng.uniform(400.0, 6000.0)
        tof_ps = tof_mag_ps if downward else -tof_mag_ps
        tot_a_ps = rng.uniform(36000.0, 120000.0)
        tot_b_ps = rng.uniform(36000.0, 120000.0)

        t_a_clk = t + rng.uniform(0.0, 1.0)
        t_b_clk = t_a_clk + tof_ps / PERIOD_PS
        t_a_fall = t_a_clk + tot_a_ps / PERIOD_PS
        t_b_fall = t_b_clk + tot_b_ps / PERIOD_PS

        w.edge(DET_A, t_a_clk, 1)
        w.edge(DET_A, t_a_fall, 0)
        w.edge(DET_B, t_b_clk, 1)
        w.edge(DET_B, t_b_fall, 0)

        #true quantized-to-ps edge times as tools/iss.py generates them
        ta_r_ps = int(t_a_clk * PERIOD_PS)
        ta_f_ps = int(t_a_fall * PERIOD_PS)
        tb_r_ps = int(t_b_clk * PERIOD_PS)
        tb_f_ps = int(t_b_fall * PERIOD_PS)
        truth.append(dict(
            downward=downward,
            ta_r=ta_r_ps, tb_r=tb_r_ps,
            tot_a=ta_f_ps - ta_r_ps,
            tot_b=tb_f_ps - tb_r_ps,
            tof=tb_r_ps - ta_r_ps,
        ))
        t += 26.0

    chip = setup_telescope(w, tap_ps=tap_ps, use_interleave=True)
    ev0, ev1, ev2 = run_capture(chip, int(t) + 60)
    assert len(ev0) == n_muons and len(ev1) == n_muons and len(ev2) == n_muons, (
        len(ev0), len(ev1), len(ev2), n_muons)

    tot_s_err, tot_i_err, tot_b_err = [], [], []
    edge_s_err, edge_i_err = [], []
    tof_s_err, tof_i_err = [], []
    dir_ok = 0

    recip = chip.recip
    cal_exact = PERIOD_PS / tap_ps

    def decode_single(s):
        #recover exact raw tdc code from 24.8 stamp (host/tdc_cal.py code_of)
        f = (-s) & 0xFF
        sn = ((s + f) & M32) >> 8
        c = code_of(f, recip)
        return sn, c, sn * PERIOD_PS - (c + 0.5) * tap_ps

    def decode_interleaved(s1, s2):
        sn1, c1, _ = decode_single(s1)
        _, c2, _ = decode_single(s2)
        dt = combine_interleaved(c1, c2, cal_exact, clock_hz=CLK_HZ)
        return sn1 * PERIOD_PS - dt

    for (s0_r, tot0), (s1_r, tot1), (s2_r, tot2), tr in zip(ev0, ev1, ev2, truth):
        #single-channel estimates from recovered exact tdc tap codes
        _, _, t_b_est = decode_single(s0_r)
        _, _, t_b_f = decode_single((s0_r + tot0) & M32)
        _, _, t_a_s = decode_single(s1_r)
        s1_f = (s1_r + tot1) & M32
        s2_f = (s2_r + tot2) & M32
        _, _, t_a_f_s = decode_single(s1_f)
        tot_a_s = t_a_f_s - t_a_s
        tot_b_s = t_b_f - t_b_est

        #interleaved ch1+ch2 estimates (halves det a tap width: ~70 ps typ / 90 ps sim)
        t_a_i = decode_interleaved(s1_r, s2_r)
        t_a_f_i = decode_interleaved(s1_f, s2_f)
        tot_a_i = t_a_f_i - t_a_i

        #cross-check stamp_interleaved helper agrees within 1 tap
        si_r = stamp_interleaved(s1_r, s2_r, half_offset_ps=tap_ps / 2.0, clock_hz=CLK_HZ)
        assert abs((si_r / 65536.0) * PERIOD_PS - 0.5 * tap_ps - t_a_i) < tap_ps

        tot_s_err.append(tot_a_s - tr["tot_a"])
        tot_i_err.append(tot_a_i - tr["tot_a"])
        tot_b_err.append(tot_b_s - tr["tot_b"])
        edge_s_err.append(t_a_s - tr["ta_r"])
        edge_i_err.append(t_a_i - tr["ta_r"])

        tof_s = t_b_est - t_a_s
        tof_i = t_b_est - t_a_i
        tof_s_err.append(tof_s - tr["tof"])
        tof_i_err.append(tof_i - tr["tof"])
        if (tof_i > 0) == tr["downward"]:
            dir_ok += 1

    return dict(
        n_muons=n_muons, n_dark=n_dark, dir_ok=dir_ok,
        tot_s_rms=rms(tot_s_err), tot_i_rms=rms(tot_i_err), tot_b_rms=rms(tot_b_err),
        edge_s_rms=rms(edge_s_err), edge_i_rms=rms(edge_i_err),
        tof_s_rms=rms(tof_s_err), tof_i_rms=rms(tof_i_err),
    )


def test_muon_coincidence_tot_and_interleaved_tof():
    #typical (140 ps tap -> 70 ps interleaved) and sim (180 ps -> 90 ps) corners
    for name, tap_ps in (("typ", 140), ("sim", 180)):
        r = _run_muon_stream(tap_ps=tap_ps, n_muons=48, n_dark=40)
        print(f"{name:3s} (tap={tap_ps} ps): dark_rej=100% ({r['n_dark']}/{r['n_dark']}), "
              f"dir={r['dir_ok']}/{r['n_muons']}, "
              f"edge rms single={r['edge_s_rms']:.1f} inter={r['edge_i_rms']:.1f} ps, "
              f"tot rms single={r['tot_s_rms']:.1f} inter={r['tot_i_rms']:.1f} ps, "
              f"tof rms single={r['tof_s_rms']:.1f} inter={r['tof_i_rms']:.1f} ps")
        assert r["dir_ok"] == r["n_muons"]
        #interleaved ch1+ch2 halves det a edge and tot quantization error
        assert r["edge_i_rms"] < r["edge_s_rms"] * 0.60, r
        assert r["tot_i_rms"] < r["tot_s_rms"] * 0.60, r
        #dual-detector tof (ch0 vs ch1+ch2) also beats single-channel (ch0 vs ch1)
        assert r["tof_i_rms"] < r["tof_s_rms"], r
        assert r["tot_i_rms"] < 55.0, r
        assert r["tof_i_rms"] < 75.0, r


def test_interleaved_across_pvt_corners():
    for name, tap_ps in (("fast", 92), ("typ", 140), ("slow", 220)):
        r = _run_muon_stream(tap_ps=tap_ps, n_muons=40, n_dark=30, seed=99)
        print(f"{name:4s} (tap={tap_ps} ps): "
              f"edge {r['edge_s_rms']:.1f}->{r['edge_i_rms']:.1f} ps, "
              f"tot {r['tot_s_rms']:.1f}->{r['tot_i_rms']:.1f} ps, "
              f"tof {r['tof_s_rms']:.1f}->{r['tof_i_rms']:.1f} ps, "
              f"dir={r['dir_ok']}/{r['n_muons']}")
        assert r["dir_ok"] == r["n_muons"]
        assert r["edge_i_rms"] < r["edge_s_rms"] * 0.62
        assert r["tot_i_rms"] < r["tot_s_rms"] * 0.62
        assert r["tof_i_rms"] < r["tof_s_rms"]
