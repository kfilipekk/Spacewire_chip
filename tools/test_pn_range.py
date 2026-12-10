#deep-space ccsds/gold-style pn-code ranging on the model: engine 0 generates
#a 127-chip maximal-length m-sequence autonomously via the hardware line-code
#lfsr and drives uo[2] at sub-clock chip deadlines via dtc_auto (~136 ps),
#while engine 1 stamps both edges of the return waveform on tdc channel 1.
#host cross-correlation recovers centimeter-grade range even under 1-2 ns rms
#edge jitter, demonstrating sqrt(N) processing gain over single-pulse ranging

import bisect
import os
import random
import sys

sys.path.insert(0, os.path.dirname(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
from dtc_cal import auto, measure  # noqa: E402
from iss import DTC_UNIT, INV_PS, M32, PERIOD_PS, SRC_DTC, Chip, dtc_ps  # noqa: E402
from pasm import assemble  # noqa: E402
from test_dtc_cal import Host  # noqa: E402

HERE = os.path.dirname(__file__)
PROGS = os.path.join(HERE, "..", "programs")
TX_SRC = open(os.path.join(PROGS, "pn_range.pasm")).read()
RX_SRC = open(os.path.join(PROGS, "pn_range_rx.pasm")).read()

TX_PIN = 4          #uo[2], through dtc
IDLE_PIN = 5        #uo[3], out-only held low so in pins, 1 steps lfsr with b=0
RX_PIN = 0          #ui[4], return waveform input to tdc ch1
POLY_M7 = 0x60      #x^7 + x + 1 in galois form, period 127 chips
SEED = 1
CHIP_CLKS = 15.37   #3.90 mchip/s, non-integer clocks to exercise dtc_auto
EPOCHS = 4          #4 * 127 = 508 chips (~256 transitions)
LAT = 4             #clocks from deadline t to edge on uo[2]
UNIT_PS = DTC_UNIT * INV_PS
C_MM_PER_PS = 0.299792458       #one-way speed of light, mm/ps
C_HALF_MM_PER_PS = C_MM_PER_PS / 2.0  #two-way radar/ranging factor, mm/ps


def mseq_galois(poly=POLY_M7, seed=SEED, length=127):
    #reference galois lfsr matching tools/iss.py _lc_data with lc_msb=False, b=0
    s = seed
    out = []
    for _ in range(length):
        out.append(s & 1)
        fb = s & 1
        s = (s >> 1) ^ (poly if fb else 0)
    return out


def rms(xs):
    return (sum(x * x for x in xs) / len(xs)) ** 0.5


def setup_ranging(chip, tdc_src=RX_PIN, poly=POLY_M7, auto_on=True, units=None):
    #calibrate dtc_auto on engine 0 (or reuse measured units), load pn_range and pn_range_rx
    h = Host(chip)
    if units is None:
        units = measure(h.read, h.write).units()
    if auto_on:
        auto(h.write, units)
    else:
        chip.host_write(0x802F, 0)
        chip.step()
    chip.host_write(0x8010, 0)
    chip.run(16)
    chip.tdc_pin[1] = tdc_src

    tx_prog = assemble(TX_SRC)
    chip.load(0, tx_prog.words)
    tx_cfg = tx_prog.config()
    tx_cfg.update(out_base=TX_PIN, out_count=1, out_right=True,
                  in_base=IDLE_PIN, lc_in=True, lc_out=False,
                  lc_msb=False, lc_poly=poly)
    chip.config(0, **tx_cfg)

    rx_prog = assemble(RX_SRC)
    chip.load(1, rx_prog.words)
    chip.config(1, **rx_prog.config())
    return units


class TurnaroundChannel:
    #simulated deep-space turnaround channel: arbitrary fractional propagation
    #delay plus per-edge gaussian timing jitter onto rx_pin
    def __init__(self, chip, delay_ps, jitter_ps=0.0, seed=1):
        self.chip = chip
        self.delay_ps = delay_ps
        self.jitter_ps = jitter_ps
        self.rng = random.Random(seed)
        self.sent = len(chip.dtc_edges)
        self.last_t = -1.0

    def update(self):
        for ps, lvl, _ in self.chip.dtc_edges[self.sent:]:
            j = self.rng.gauss(0.0, self.jitter_ps) if self.jitter_ps else 0.0
            t_clk = (ps + self.delay_ps + j + 0.5) / PERIOD_PS
            if t_clk <= self.last_t:
                t_clk = self.last_t + 1e-4
            self.chip.wave.edge(RX_PIN, t_clk, lvl)
            self.last_t = t_clk
        self.sent = len(self.chip.dtc_edges)


def unwrap_stamps_ps(stamps, t0_24_8):
    #unwrap 24.8 timestamps relative to t0_24_8 into picoseconds after t0
    out = []
    acc = 0
    prev = t0_24_8
    for s in stamps:
        d = (s - prev) & M32
        if d >= 0x80000000:
            d -= 1 << 32
        acc += d
        prev = s
        out.append(acc / 256.0 * PERIOD_PS)
    return out


def reconstruct_level(edge_ps, t_ps, init_lvl=-1):
    #bipolar {-1, +1} return waveform reconstructed from rx edge timestamps
    idx = bisect.bisect_right(edge_ps, t_ps)
    return init_lvl if (idx & 1) == 0 else -init_lvl


def correlate_range_ps(rx_rel_ps, chip_ps, chips, cal_ps):
    #two-stage host pn-code ranging estimator from rx edge timestamps:
    #1) coarse 1/4-chip cross-correlation of the reconstructed bipolar waveform
    #against the known pn code to resolve integer-chip lag unambiguously
    #2) fine vernier tracking across all matched pn transitions for sqrt(N) gain
    L = len(chips)
    bipolar = [1 if c else -1 for c in chips]
    per_ps = L * chip_ps

    #subtract calibrated hardware latency from rx timestamps
    rx = [t - cal_ps for t in rx_rel_ps]
    assert len(rx) >= 16

    #stage 1: coarse cross-correlation over one full code period (4x oversampled)
    osr = 4
    dt = chip_ps / osr
    t_start = rx[0] + 0.5 * dt
    t_end = rx[-1] - 0.5 * dt
    n_samp = max(L * osr, int((t_end - t_start) / dt))
    #limit coarse search window to at most 2 periods for speed
    n_samp = min(n_samp, 2 * L * osr)
    r_samp = [reconstruct_level(rx, t_start + i * dt) for i in range(n_samp)]

    best_lag = 0
    best_corr = -1e18
    second_corr = -1e18
    for lag in range(L * osr):
        #sample known code at (t_start + i*dt - lag*dt)
        s = 0
        t0_chip = (t_start - lag * dt) / chip_ps
        for i in range(n_samp):
            ci = int(t0_chip + i / osr) % L
            s += r_samp[i] * bipolar[ci]
        if s > best_corr:
            second_corr = best_corr
            best_corr = s
            best_lag = lag
        elif s > second_corr:
            second_corr = s

    lag_mod_ps = best_lag * dt
    #resolve integer code period from first received edge (chip 0 is a 0->1 edge)
    k_per = round((rx[0] - lag_mod_ps) / per_ps)
    tau_coarse = k_per * per_ps + lag_mod_ps

    #generate expected tx transition times (polarity +1 for rising, -1 for falling)
    n_chips_tot = int((rx[-1] - tau_coarse) / chip_ps) + 4
    tx_edges = []
    prev_c = 0
    for m in range(n_chips_tot):
        c = chips[m % L]
        if c != prev_c:
            tx_edges.append((m * chip_ps, 1 if c else -1))
            prev_c = c

    #stage 2: match each rx edge to its corresponding tx transition of same polarity
    offsets = []
    tx_times = [t for t, _ in tx_edges]
    for k, t_rx in enumerate(rx):
        pol = 1 if (k & 1) == 0 else -1
        t_pred = t_rx - tau_coarse
        idx = bisect.bisect_left(tx_times, t_pred)
        best_err = None
        for j in (idx - 1, idx, idx + 1):
            if 0 <= j < len(tx_edges) and tx_edges[j][1] == pol:
                err = t_rx - tx_edges[j][0]
                if best_err is None or abs(err - tau_coarse) < abs(best_err - tau_coarse):
                    best_err = err
        if best_err is not None and abs(best_err - tau_coarse) < 0.45 * chip_ps:
            offsets.append(best_err)

    assert len(offsets) >= 16, len(offsets)
    tau_fine = sum(offsets) / len(offsets)
    #also compute single-pulse estimate (first edge only) for processing gain comparison
    tau_single = rx[0]
    return tau_fine, tau_single, len(offsets), best_corr / n_samp


def run_ranging(delay_ps, jitter_ps=0.0, epochs=EPOCHS, chip_clks=CHIP_CLKS,
                loopback=False, auto_on=True, seed=1, units=None):
    #run engine 0 (pn_range) and engine 1 (pn_range_rx) on the model
    chip = Chip()
    units = setup_ranging(chip, tdc_src=SRC_DTC if loopback else RX_PIN,
                          auto_on=auto_on, units=units)

    chip_24_8 = round(chip_clks * 256)
    chip_ps = chip_24_8 / 256.0 * PERIOD_PS
    chip.push_tx(0, chip_24_8)
    chip.push_tx(0, SEED)

    chan = None if loopback else TurnaroundChannel(chip, delay_ps, jitter_ps, seed=seed)
    edge_start = len(chip.dtc_edges)
    chip.start(0)
    chip.start(1)

    n_chips = epochs * 127
    extra_clks = int((delay_ps if not loopback else 0) / PERIOD_PS) + 120
    total_clks = int(n_chips * (chip_24_8 / 256.0)) + extra_clks

    t0_24_8 = None
    rx_stamps = []
    for _ in range(total_clks):
        chip.step()
        if chan:
            chan.update()
        if t0_24_8 is None:
            v0 = chip.pop_rx(0)
            if v0 is not None:
                t0_24_8 = v0
        v1 = chip.pop_rx(1)
        if v1 is not None:
            rx_stamps.append(v1)

    assert t0_24_8 is not None
    tx_edges = chip.dtc_edges[edge_start:]
    return t0_24_8, rx_stamps, tx_edges, chip_ps, chip.tb0


def measure_loopback_cal_ps(chip_clks=CHIP_CLKS):
    #measure fixed hardware tx+rx latency and dtc units via internal loopback
    chip = Chip()
    units = setup_ranging(chip, tdc_src=SRC_DTC)
    t0, rx_stamps, _, chip_ps, _ = run_ranging(0.0, epochs=2, chip_clks=chip_clks,
                                               loopback=True, units=units)
    chips = mseq_galois()
    rx_rel = unwrap_stamps_ps(rx_stamps, t0)
    tau, _, _, _ = correlate_range_ps(rx_rel, chip_ps, chips, cal_ps=0.0)
    return tau, units


def test_program_sizes_and_wcet():
    tx = assemble(TX_SRC)
    rx = assemble(RX_SRC)
    print(f"pn_range: {len(tx.words)} words, pn_range_rx: {len(rx.words)} words")
    assert len(tx.words) <= 32
    assert len(rx.words) <= 32
    assert len(tx.timing) == 1
    assert len(rx.timing) == 1


def test_lfsr_sequence_and_dtc_auto():
    #verify engine 0's hardware lfsr produces the exact 127-chip m-sequence
    #and dtc_auto places fractional-period chip edges within half a dtc unit
    chips = mseq_galois()
    t0, _, tx_edges_on, chip_ps, tb0 = run_ranging(0.0, epochs=2, loopback=True, auto_on=True)
    t0_off, _, tx_edges_off, _, tb0_off = run_ranging(0.0, epochs=2, loopback=True, auto_on=False)

    #expected transition indices in 2 epochs of 127 chips (starting from pin 4 = 0)
    expected = []
    prev = 0
    for m in range(2 * 127):
        c = chips[m % 127]
        if c != prev:
            expected.append((m, c))
            prev = c

    assert len(tx_edges_on) >= len(expected)
    lead = dtc_ps(0)
    errs_on = []
    for (ps, lvl, _), (m, c) in zip(tx_edges_on, expected):
        assert lvl == c, (m, lvl, c)
        want = (((t0 / 256.0) - tb0 + LAT) * PERIOD_PS + m * chip_ps + lead)
        errs_on.append(ps - want)

    errs_off = []
    for (ps, lvl, _), (m, c) in zip(tx_edges_off, expected):
        assert lvl == c
        want = (((t0_off / 256.0) - tb0_off + LAT) * PERIOD_PS + m * chip_ps + lead)
        errs_off.append(ps - want)

    m_off = sum(errs_off) / len(errs_off)
    spread_off = rms([e - m_off for e in errs_off])
    print(f"pn tx 127-chip lfsr ({1e6 / chip_ps:.2f} mchip/s): "
          f"dtc_auto ON {rms(errs_on):.1f} ps rms ({max(map(abs, errs_on)):.1f} ps worst) | "
          f"OFF {spread_off:.0f} ps rms")
    assert rms(errs_on) < UNIT_PS / 2
    assert spread_off > 3000.0


def test_internal_loopback_calibration():
    #calibrated internal loopback reads 0.0 cm within sub-centimeter error
    cal_ps, units = measure_loopback_cal_ps()
    t0, rx_stamps, _, chip_ps, _ = run_ranging(0.0, epochs=EPOCHS, loopback=True, units=units)
    chips = mseq_galois()
    rx_rel = unwrap_stamps_ps(rx_stamps, t0)
    tau, _, n_edges, corr = correlate_range_ps(rx_rel, chip_ps, chips, cal_ps)
    err_cm_2way = abs(tau) * C_HALF_MM_PER_PS / 10.0
    print(f"loopback cal {cal_ps:.1f} ps (units={units}): residual {tau:+.1f} ps "
          f"({err_cm_2way:.3f} cm two-way), n_edges={n_edges}, norm_corr={corr:.3f}")
    assert abs(tau) < 60.0
    assert err_cm_2way < 1.0
    assert corr > 0.95


def test_deep_space_turnaround_jitter_sweep():
    #sweep heavy gaussian edge jitter (0 to 2000 ps rms, up to 11x worse than
    #a single 180 ps tdc tap) across 12 monte carlo trials per level, proving
    #<5 cm rms range error and ~sqrt(N) processing gain over single-pulse ranging
    cal_ps, units = measure_loopback_cal_ps()
    chips = mseq_galois()
    true_delay_ps = 2_345_678.0  #2.345678 us two-way (~351.6 m range)

    for j_ps in (0.0, 500.0, 1000.0, 2000.0):
        n_trials = 1 if j_ps == 0.0 else 12
        pn_errs = []
        single_errs = []
        n_edges_list = []
        for k in range(n_trials):
            t0, rx_stamps, _, chip_ps, _ = run_ranging(
                true_delay_ps, jitter_ps=j_ps, epochs=EPOCHS, seed=100 + int(j_ps) + k,
                units=units,
            )
            rx_rel = unwrap_stamps_ps(rx_stamps, t0)
            tau_pn, tau_single, n_edges, _ = correlate_range_ps(rx_rel, chip_ps, chips, cal_ps)
            pn_errs.append(tau_pn - true_delay_ps)
            single_errs.append(tau_single - true_delay_ps)
            n_edges_list.append(n_edges)

        rms_pn_ps = rms(pn_errs)
        rms_single_ps = rms(single_errs)
        cm_2way = rms_pn_ps * C_HALF_MM_PER_PS / 10.0
        cm_1way = rms_pn_ps * C_MM_PER_PS / 10.0
        single_cm_2way = rms_single_ps * C_HALF_MM_PER_PS / 10.0
        gain = rms_single_ps / max(1e-6, rms_pn_ps)
        mean_edges = sum(n_edges_list) / len(n_edges_list)
        print(f"jitter {j_ps:4.0f} ps: pn {rms_pn_ps:6.1f} ps rms "
              f"({cm_2way:.2f} cm 2-way / {cm_1way:.2f} cm 1-way) vs "
              f"single-pulse {rms_single_ps:6.1f} ps ({single_cm_2way:.2f} cm 2-way), "
              f"gain {gain:.1f}x (N={mean_edges:.0f}, sqrt(N)={mean_edges**0.5:.1f})")
        assert cm_2way < 5.0
        assert cm_1way < 5.0
        if j_ps >= 1000.0:
            #prove substantial processing gain over single-pulse ranging
            assert gain > 8.0


def test_arbitrary_fractional_delays():
    #recover arbitrary fractional delays spanning multi-chip lags under 1 ns jitter
    cal_ps, units = measure_loopback_cal_ps()
    chips = mseq_galois()
    delays_ps = [412_345.0, 1_876_912.0, 7_654_321.0, 19_432_876.0]
    errs_ps = []
    for idx, d_ps in enumerate(delays_ps):
        t0, rx_stamps, _, chip_ps, _ = run_ranging(d_ps, jitter_ps=1000.0, epochs=EPOCHS,
                                                   seed=500 + idx, units=units)
        rx_rel = unwrap_stamps_ps(rx_stamps, t0)
        tau_pn, _, n_edges, corr = correlate_range_ps(rx_rel, chip_ps, chips, cal_ps)
        err = tau_pn - d_ps
        errs_ps.append(err)
        print(f"delay {d_ps / 1e6:7.4f} us ({d_ps * C_HALF_MM_PER_PS / 1000:.2f} m): "
              f"err {err:+6.1f} ps ({abs(err) * C_HALF_MM_PER_PS / 10:.2f} cm 2-way), "
              f"edges={n_edges}, corr={corr:.3f}")
        assert abs(err) * C_HALF_MM_PER_PS / 10.0 < 5.0
        assert corr > 0.90
    print(f"multi-delay rms (1 ns jitter): {rms(errs_ps):.1f} ps "
          f"({rms(errs_ps) * C_HALF_MM_PER_PS / 10:.2f} cm 2-way)")
