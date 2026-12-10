#tmr micro-thruster / adcs minimum-impulse-bit (mib) precision pulse driver
#(programs/thruster_pwm.pasm) on the cycle exact model: fractional pulse-width
#accuracy with dtc_auto on vs off, mid-pulse single-engine and pin-copy upsets
#masked in tmr mode, fault naming, seu count, and resync healing.

import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
from dtc_cal import auto, measure  # noqa: E402
from iss import DTC_UNIT, INV_PS, M32, NENG, PERIOD_PS, TAP_PS, Chip, dtc_ps  # noqa: E402
from pasm import assemble  # noqa: E402
from tdc_cal import TdcCal  # noqa: E402
from test_dtc_cal import Host  # noqa: E402

HERE = os.path.dirname(__file__)
THRUSTER_SRC = open(os.path.join(HERE, "..", "programs", "thruster_pwm.pasm")).read()
TX = 4   #uo[2] valve drive through dtc
LAT = 4  #clocks from t to uo[2] edge before dtc lead
CORNERS = {"fast": (92, 23), "typ": (139, 34), "slow": (221, 52)}


def ring_codes(tap):
    return [o // tap for o in range(tap, PERIOD_PS + tap)]


def setup_tmr_thruster(tmr=True, dtc_on=True, tap=TAP_PS, inv=INV_PS, tb0=0):
    prog = assemble(THRUSTER_SRC)
    chip = Chip()
    chip.tap_ps, chip.inv_ps, chip.tb0 = tap, inv, tb0
    codes = ring_codes(tap)
    chip.cal = max(codes)
    tc = TdcCal(codes, clock_hz=1e12 / PERIOD_PS)
    h = Host(chip)
    cal = measure(h.read, h.write, ps=lambda c, r: tc.ps(c))
    units = cal.units()
    if dtc_on:
        auto(h.write, units)
    else:
        chip.dtc_auto = False
        chip.dtc = 0
    #reset pin 4 low after dtc calibration bursts
    chip.out = 0
    chip.tmr = tmr
    for e in range(NENG) if tmr else [0]:
        chip.load(e, prog.words)
        cfg = prog.config()
        cfg.update(set_base=TX)
        chip.config(e, **cfg)
    if tmr:
        chip.resync(0, run=True)
        chip.run(3)
    else:
        chip.start(0)
        chip.run(3)
    return chip, units, prog


def extract_pulses(edges):
    #pair consecutive (rise, fall) edges on uo[2] into (t_rise_ps, width_ps)
    assert len(edges) % 2 == 0, edges
    pulses = []
    for i in range(0, len(edges), 2):
        r_ps, r_lvl, _ = edges[i]
        f_ps, f_lvl, _ = edges[i + 1]
        assert r_lvl == 1 and f_lvl == 0, (i, edges[i], edges[i + 1])
        pulses.append((r_ps, f_ps - r_ps))
    return pulses


def rms(xs):
    return math.sqrt(sum(x * x for x in xs) / len(xs))


def test_fits_single_bank():
    prog = assemble(THRUSTER_SRC)
    assert len(prog.words) <= 32, len(prog.words)
    print(f"thruster_pwm: {len(prog.words)} words")


def test_mib_pulse_width_accuracy_dtc_on_vs_off():
    #fractional mib valve widths from 50 ns to 500 ns at arbitrary sub-clock
    #start times: compare dtc_auto ON (~136 ps typ) vs dtc_auto OFF (clock grid)
    tap, inv = CORNERS["typ"]
    unit_ps = DTC_UNIT * inv
    rng = random.Random(17)
    widths_ns = [50.0 + i * (450.0 / 31) for i in range(32)]
    results = {}
    for dtc_on in (True, False):
        chip, units, _ = setup_tmr_thruster(tmr=True, dtc_on=dtc_on, tap=tap, inv=inv)
        k0 = len(chip.dtc_edges)
        start_errs, width_errs = [], []
        for w_ns in widths_ns:
            t_start_clk = chip.n + 12.0 + rng.uniform(0.0, 1.0)
            dt_clk = w_ns * 1000.0 / PERIOD_PS
            t_q8 = round(t_start_clk * 256) & M32
            dt_q8 = round(dt_clk * 256) & M32
            want_start_ps = (t_q8 / 256.0 + LAT) * PERIOD_PS + dtc_ps(0, inv)
            want_width_ps = (dt_q8 / 256.0) * PERIOD_PS
            assert chip.push_tx(0, t_q8)
            assert chip.push_tx(0, dt_q8)
            chip.run(int(dt_clk) + 28)
            pulses = extract_pulses(chip.dtc_edges[k0:])
            got_start, got_width = pulses[-1]
            start_errs.append(got_start - want_start_ps)
            width_errs.append(got_width - want_width_ps)
        assert (chip.fault, chip.seu) == (0, 0)
        results[dtc_on] = (rms(width_errs), max(abs(e) for e in width_errs),
                           rms(start_errs), max(abs(e) for e in start_errs), units)

    w_rms_on, w_max_on, s_rms_on, s_max_on, units = results[True]
    w_rms_off, w_max_off, s_rms_off, s_max_off, _ = results[False]
    print(f"typ (unit={unit_ps} ps, dtc_cal={units}): "
          f"dtc ON  width rms={w_rms_on:5.1f} worst={w_max_on:5.1f} ps (edge rms={s_rms_on:5.1f} ps)")
    print(f"typ (unit={unit_ps} ps, dtc_cal={units}): "
          f"dtc OFF width rms={w_rms_off:6.1f} worst={w_max_off:6.1f} ps (edge rms={s_rms_off:6.1f} ps)")
    assert w_rms_on < 150.0, w_rms_on
    assert w_max_on < 2.6 * unit_ps, w_max_on
    assert w_rms_off > 40 * w_rms_on, (w_rms_off, w_rms_on)


def test_tmr_masks_mid_pulse_engine_and_pin_upsets_and_resync_heals():
    #golden pulse train with no upsets, then repeat with mid-pulse single-engine
    #upsets (pc corruption, deadline corruption, and pin-copy bit flip) in tmr
    #mode: prove 0 spurious pulses, 0 ps width glitch, exact fault naming,
    #seu increment, and clean resync healing
    tap, inv = CORNERS["typ"]
    pulse_specs = [
        (16.37, 137.4),   #ns
        (18.81, 243.9),
        (15.19, 88.6),
    ]

    def run_scenario(upset_kind=None, victim=1):
        chip, _, _ = setup_tmr_thruster(tmr=True, dtc_on=True, tap=tap, inv=inv)
        k0 = len(chip.dtc_edges)
        n_ref = chip.n
        #fire first pulse, inject upset mid-pulse on pulse 1
        off0, w0_ns = pulse_specs[0]
        t0 = round((n_ref + off0) * 256) & M32
        dt0 = round((w0_ns * 1000.0 / PERIOD_PS) * 256) & M32
        chip.push_tx(0, t0)
        chip.push_tx(0, dt0)
        #run until valve is open (mid-pulse)
        chip.run(int(off0) + 6)
        assert (chip.out >> TX) & 1 == 1, "expected valve open mid-pulse"
        if upset_kind == "pc":
            #corrupt victim pc so it jumps to set pins, 0 immediately mid-pulse
            chip.eng[victim].pc = 9
        elif upset_kind == "pin":
            #flip victim's pin-out copy of uo[2] mid-pulse
            chip.upset_pin(victim, "out", TX)
        elif upset_kind == "deadline":
            #corrupt victim's T deadline so it closes valve early
            chip.eng[victim].t = (chip.eng[victim].t - (5 << 8)) & M32
        chip.run(int(w0_ns * 1000.0 / PERIOD_PS) + 20)
        p0 = extract_pulses(chip.dtc_edges[k0:])
        fault_after = chip.fault
        seu_after = chip.seu

        #heal with resync, then fire subsequent pulses cleanly
        chip.resync(0, run=True)
        chip.run(3)
        fault_healed = chip.fault
        k1 = len(chip.dtc_edges)
        for off, w_ns in pulse_specs[1:]:
            ts = round((chip.n + off) * 256) & M32
            dt = round((w_ns * 1000.0 / PERIOD_PS) * 256) & M32
            chip.push_tx(0, ts)
            chip.push_tx(0, dt)
            chip.run(int(off + w_ns * 1000.0 / PERIOD_PS) + 25)
        p_rest = extract_pulses(chip.dtc_edges[k1:])
        return dict(p0=p0, p_rest=p_rest, fault_after=fault_after,
                    seu_after=seu_after, fault_healed=fault_healed,
                    fault_final=chip.fault, seu_final=chip.seu,
                    pcs=[e.pc for e in chip.eng])

    golden = run_scenario(None)
    assert golden["fault_after"] == 0 and golden["seu_after"] == 0
    assert len(golden["p0"]) == 1 and len(golden["p_rest"]) == 2

    for kind in ("pc", "pin", "deadline"):
        for victim in (1, 2):
            r = run_scenario(kind, victim=victim)
            #zero spurious edges and 0.0 ps pulse-width glitch vs golden
            assert r["p0"] == golden["p0"], (kind, victim, r["p0"], golden["p0"])
            assert r["p_rest"] == golden["p_rest"], (kind, victim, r["p_rest"], golden["p_rest"])
            assert r["fault_after"] == (1 << victim), (kind, victim, r["fault_after"])
            assert r["seu_after"] == 1, (kind, victim, r["seu_after"])
            assert r["fault_healed"] == 0 and r["fault_final"] == 0
            assert r["seu_final"] == 1
            assert r["pcs"] == [r["pcs"][0]] * NENG
            print(f"tmr upset={kind:8s} eng={victim}: glitch=0.0 ps, "
                  f"fault=0b{r['fault_after']:03b}, seu={r['seu_after']}, resync healed=OK")


def test_unprotected_single_engine_upset_glitches_pulse():
    #contrast: without tmr, a mid-pulse pc upset truncates the valve pulse
    tap, inv = CORNERS["typ"]
    chip, _, _ = setup_tmr_thruster(tmr=False, dtc_on=True, tap=tap, inv=inv)
    k0 = len(chip.dtc_edges)
    w_ns = 300.0
    t0 = round((chip.n + 14.25) * 256) & M32
    dt0 = round((w_ns * 1000.0 / PERIOD_PS) * 256) & M32
    chip.push_tx(0, t0)
    chip.push_tx(0, dt0)
    chip.run(20)
    assert (chip.out >> TX) & 1 == 1
    chip.eng[0].pc = 9  #premature valve close
    chip.run(40)
    pulses = extract_pulses(chip.dtc_edges[k0:])
    assert len(pulses) == 1
    err_ns = abs(pulses[0][1] - w_ns * 1000.0) / 1000.0
    print(f"plain (no tmr) mid-pulse pc upset: width={pulses[0][1]/1000:.1f} ns "
          f"vs {w_ns:.1f} ns (error {err_ns:.1f} ns)")
    assert err_ns > 150.0


def test_pvt_corners_and_timebase_wraparound():
    #check fast, typ, slow corners and a pulse crossing 24.8 wraparound
    for name, (tap, inv) in CORNERS.items():
        unit = DTC_UNIT * inv
        chip, units, _ = setup_tmr_thruster(tmr=True, dtc_on=True, tap=tap, inv=inv,
                                            tb0=(1 << 24) - 250)
        k0 = len(chip.dtc_edges)
        errs = []
        for w_ns in (53.7, 118.4, 275.2, 489.6):
            t_q8 = round((chip.n + chip.tb0 + 12.43) * 256) & M32
            dt_q8 = round((w_ns * 1000.0 / PERIOD_PS) * 256) & M32
            chip.push_tx(0, t_q8)
            chip.push_tx(0, dt_q8)
            chip.run(int(w_ns * 1000.0 / PERIOD_PS) + 30)
            _, got_w = extract_pulses(chip.dtc_edges[k0:])[-1]
            errs.append(got_w - (dt_q8 / 256.0) * PERIOD_PS)
        assert (chip.fault, chip.seu) == (0, 0)
        print(f"{name:4s} wraparound (unit={unit:3d} dtc_cal={units:3d}): "
              f"width rms={rms(errs):5.1f} worst={max(abs(e) for e in errs):5.1f} ps")
        assert max(abs(e) for e in errs) < 2.0 * unit
