#1-bit radio-astronomy phase correlator on the model: pin 19 computes
#antenna A (pin 0) XOR antenna B (pin 1) via register 0x8017 (bit 15 = 0),
#and programs/correlator.pasm samples pin 19 every 3 clocks (20 ms/s at
#60 mhz) over a deterministic gps-disciplined integration gate (wait time).
#verifies van vleck's 1-bit correlation relations for both squared vhf if
#tones (E[A XOR B] = |phi| / pi) and correlated broadband gaussian noise
#(rho = sin((pi/2) * (1 - 2 * p_xor)))

import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(__file__))
from iss import PERIOD_PS, Chip, Waveform  # noqa: E402
from pasm import assemble  # noqa: E402

HERE = os.path.dirname(__file__)
PROGS = os.path.join(HERE, "..", "programs")
CORR_SRC = open(os.path.join(PROGS, "correlator.pasm")).read()

ANT_A = 0           #ui[4]
ANT_B = 1           #ui[5]
XOR_PIN = 19        #hardware pin 19 = pin a xor pin b (0x8017 bit 15 = 0)
CLOCK_HZ = 60_000_000.0


def rms(xs):
    return (sum(x * x for x in xs) / len(xs)) ** 0.5


def run_correlator(wave, gates):
    #gates: list of (t_start_clk, n_samples). runs correlator.pasm on engine 0
    #with pin 19 = ANT_A XOR ANT_B and returns list of count_ones per gate
    chip = Chip(wave)
    chip.host_write(0x8017, ANT_A | (ANT_B << 8))  #bit 15 = 0 -> XOR
    chip.step()

    prog = assemble(CORR_SRC)
    chip.load(0, prog.words)
    cfg = prog.config()
    cfg.update(jmp_pin=XOR_PIN)
    chip.config(0, **cfg)

    chip.start(0)
    queue = [(round(t0 * 256), n) for t0, n in gates]
    qidx = 0
    #flatten words to push: (T_start, N_gate) pairs
    tx_words = [w for pair in queue for w in pair]
    out = []

    last_end = max(int(t0) + 3 * n + 60 for t0, n in gates)
    for _ in range(last_end):
        while qidx < len(tx_words) and len(chip.eng[0].tx) < chip.FIFO:
            chip.push_tx(0, tx_words[qidx])
            qidx += 1
        chip.step()
        v = chip.pop_rx(0)
        if v is not None:
            out.append(v)
            if len(out) == len(gates):
                break
    assert len(out) == len(gates), (len(out), len(gates))
    return out


def square_tone_wave(freq_hz, phi_deg, end_clk, phase0=0.17, snr_db=None, seed=1):
    #two-antenna squared vhf/decametric if waveforms with phase offset phi_deg
    #between antenna A (pin 0) and antenna B (pin 1). if snr_db is given, adds
    #independent white gaussian noise to each antenna before 1-bit slicing
    w = Waveform()
    period_clk = CLOCK_HZ / freq_hz
    if snr_db is None:
        #exact continuous-time comparator transitions for clean square waves
        for pin, ph_cyc in ((ANT_A, phase0), (ANT_B, phase0 - phi_deg / 360.0)):
            half = 0.5 * period_clk
            k = -2
            while True:
                t = (k * 0.5 - ph_cyc) * period_clk
                if t > end_clk + period_clk:
                    break
                if t >= 0.0:
                    w.edge(pin, t, 1 - (k & 1))
                k += 1
        return w

    #noisy sinusoids sampled at clock resolution (60 mhz) before 1-bit comparator
    rng = random.Random(seed)
    sigma = 1.0 / (2.0 ** 0.5 * (10.0 ** (snr_db / 20.0)))
    omega = 2.0 * math.pi / period_clk
    phi_rad = math.radians(phi_deg)
    phi0_rad = 2.0 * math.pi * phase0
    prev_a = prev_b = 0
    for n in range(int(end_clk) + 10):
        va = math.sin(omega * n + phi0_rad) + rng.gauss(0.0, sigma)
        vb = math.sin(omega * n + phi0_rad - phi_rad) + rng.gauss(0.0, sigma)
        la = 1 if va >= 0.0 else 0
        lb = 1 if vb >= 0.0 else 0
        if la != prev_a:
            w.edge(ANT_A, n + 0.1, la)
            prev_a = la
        if lb != prev_b:
            w.edge(ANT_B, n + 0.1, lb)
            prev_b = lb
    return w


def test_program_size_and_wcet():
    prog = assemble(CORR_SRC)
    print(f"correlator: {len(prog.words)} words, config {prog.config()}")
    assert len(prog.words) <= 32
    assert len(prog.timing) == 1
    assert prog.timing[0]["min"] == 3 and prog.timing[0]["max"] == 3


def test_gps_disciplined_gate_alignment():
    #verify wait time starts sampling on exact gps-disciplined deadline and
    #ignores signal outside the gate: A!=B only during the gate window
    t_start = 120
    n_gate = 200
    #wait time passes at t_start, first sample (jmp pin) executes at t_start+1,
    #seeing vis from (t_start+1 - SYNC) = t_start; last sample sees t_start + 3*(n_gate-1)
    w = Waveform()
    w.edge(ANT_A, t_start - 1.5, 1)
    w.edge(ANT_A, t_start + 3 * n_gate - 1.5, 0)
    #second gate where A == B everywhere inside the gate -> count must be 0
    t_start2 = t_start + 3 * n_gate + 40
    w.edge(ANT_A, t_start2 - 1.5, 1)
    w.edge(ANT_B, t_start2 - 1.5, 1)

    counts = run_correlator(w, [(t_start, n_gate), (t_start2, n_gate)])
    print(f"gps-disciplined gate check: gate1={counts[0]}/{n_gate}, gate2={counts[1]}/{n_gate}")
    assert counts == [n_gate, 0]


def test_vhf_phase_sweep_0_to_180():
    #sweep two-antenna vhf squared if (1.013 mhz at 60 mhz) from 0 to 180 deg
    #in 10-degree steps for both a ~1000-clock gate (333 samples) and a
    #3000-clock gate (1000 samples)
    freq_hz = 1_013_000.0
    angles = list(range(0, 181, 10))
    t_start = 60

    for label, n_gate, max_rms_deg in (
        ("999-clock gate (333 samples)", 333, 1.5),
        ("3000-clock gate (1000 samples)", 1000, 0.8),
    ):
        errs = []
        for phi in angles:
            end_clk = t_start + 3 * n_gate + 60
            w = square_tone_wave(freq_hz, phi, end_clk, phase0=0.17)
            cnt = run_correlator(w, [(t_start, n_gate)])[0]
            p_xor = cnt / n_gate
            phi_est = 180.0 * p_xor
            errs.append(phi_est - phi)
        rms_deg = rms(errs)
        worst_deg = max(map(abs, errs))
        print(f"vhf 1.013 mhz sweep (0..180 deg, 10-deg steps), {label}: "
              f"rms {rms_deg:.3f} deg, worst {worst_deg:.3f} deg")
        assert rms_deg < max_rms_deg


def test_noisy_vhf_interferometer():
    #two-antenna vhf if with additive gaussian noise before the 1-bit
    #comparators (15 db and 25 db snr), swept across 10..170 deg
    freq_hz = 1_013_000.0
    angles = list(range(10, 171, 20))
    t_start = 60
    n_gate = 1000  #3000 clocks (50 us)

    for snr_db, max_rms_deg in ((25.0, 2.0), (15.0, 6.0)):
        errs = []
        for idx, phi in enumerate(angles):
            end_clk = t_start + 3 * n_gate + 60
            w = square_tone_wave(freq_hz, phi, end_clk, phase0=0.23,
                                 snr_db=snr_db, seed=300 + int(snr_db) + idx)
            cnt = run_correlator(w, [(t_start, n_gate)])[0]
            phi_est = 180.0 * (cnt / n_gate)
            errs.append(phi_est - phi)
        rms_deg = rms(errs)
        print(f"noisy vhf if (snr {snr_db:4.1f} db, {n_gate} samples): "
              f"phase rms {rms_deg:.2f} deg, worst {max(map(abs, errs)):.2f} deg")
        assert rms_deg < max_rms_deg


def test_van_vleck_gaussian_noise_correlation():
    #correlated broadband gaussian radio-astronomy noise into 1-bit comparators:
    #recover correlation coefficient rho via van vleck's arcsine law
    #rho = sin((pi/2) * (1 - 2 * p_xor))
    t_start = 60
    n_gate = 2000  #6000 clocks (100 us)
    rhos = [-0.9, -0.6, -0.3, 0.0, 0.3, 0.6, 0.9]
    errs = []

    for idx, rho in enumerate(rhos):
        rng = random.Random(700 + idx)
        w = Waveform()
        prev_a = prev_b = 0
        s_orth = (1.0 - rho * rho) ** 0.5
        #update noise every 3 clocks (matching correlator sample rate, independent samples)
        end_clk = t_start + 3 * n_gate + 30
        for n in range(0, end_clk, 3):
            ga = rng.gauss(0.0, 1.0)
            gb = rho * ga + s_orth * rng.gauss(0.0, 1.0)
            la = 1 if ga >= 0.0 else 0
            lb = 1 if gb >= 0.0 else 0
            if la != prev_a:
                w.edge(ANT_A, n + 0.1, la)
                prev_a = la
            if lb != prev_b:
                w.edge(ANT_B, n + 0.1, lb)
                prev_b = lb
        cnt = run_correlator(w, [(t_start, n_gate)])[0]
        p_xor = cnt / n_gate
        rho_est = math.sin(0.5 * math.pi * (1.0 - 2.0 * p_xor))
        errs.append(rho_est - rho)
        print(f"van vleck gaussian rho={rho:+.2f}: p_xor={p_xor:.4f}, "
              f"rho_est={rho_est:+.4f}, err={rho_est - rho:+.4f}")

    rms_rho = rms(errs)
    print(f"van vleck gaussian rms rho error ({n_gate} samples): {rms_rho:.4f}")
    assert rms_rho < 0.04
