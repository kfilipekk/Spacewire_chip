#per tap calibration against a made up line: uneven taps, ring edges at
#random phase, codes and stamps as the rtl makes them

import bisect
import os
import random
import sys

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
sys.path.insert(0, os.path.dirname(__file__))
from iss import PERIOD_PS, SRC_RING, Chip, Waveform  # noqa: E402
from tdc_cal import (  # noqa: E402
    TdcCal,
    background_cal,
    code_of,
    collect,
    combine_interleaved,
    interleave,
    stamp_interleaved,
)

PERIOD = 16666.0
TAPS = 192
TB = 1000 * 256  #the clock stamps are taken on, 24.8


def line(seed, tap=90.0, spread=0.2):
    rng = random.Random(seed)
    return [tap * (1 + rng.uniform(-spread, spread)) for _ in range(TAPS)]


def starts(taps):
    #where each tap starts, ps from the line's input, and where the last ends
    b = [0.0]
    for d in taps:
        b.append(b[-1] + d)
    return b


def code(b, t):
    #taps an edge t ps before the sample has run past. one still in the
    #first tap shows the clock after
    if t < b[1]:
        t += PERIOD
    return bisect.bisect_right(b, t) - 1


def rtl_stamp(c, recip):
    return TB - 3 * 256 - min(255, (c * recip) >> 8)


def errors(est, b, hist):
    #each code's time against its bin's middle, the mean taken off as no
    #code density sees it, weighted by hits: rms and worst in ps
    n = sum(hist)
    mid = lambda c: (b[c] + min(b[c + 1], b[1] + PERIOD)) / 2
    e = {c: est(c) - mid(c) for c in range(len(hist)) if hist[c]}
    m = sum(e[c] * hist[c] for c in e) / n
    rms = (sum((e[c] - m) ** 2 * hist[c] for c in e) / n) ** 0.5
    return rms, max(abs(e[c] - m) for c in e)


def test_per_tap_beats_scalar():
    taps = line(7)
    b = starts(taps)
    assert b[-1] > b[1] + PERIOD, "the line is short of a clock"
    rng = random.Random(1)
    codes = [code(b, rng.uniform(0, PERIOD)) for _ in range(500_000)]
    cal = max(codes)  #what the ring leaves in the chip
    recip = (1 << 16) // cal
    tc = TdcCal(codes)
    #both as ps before the clock the stamp was taken on
    scalar = lambda c: (TB - 3 * 256 - rtl_stamp(c, recip)) / 256 * PERIOD
    fixed = lambda c: (((TB - 3 * 256) << 8) - tc.correct(rtl_stamp(c, recip), recip)) / 65536 * PERIOD
    s_rms, s_max = errors(scalar, b, tc.hist)
    c_rms, c_max = errors(fixed, b, tc.hist)
    print(f"scalar rms {s_rms:.1f} max {s_max:.1f}, per tap rms {c_rms:.1f} max {c_max:.1f} ps")
    assert c_rms < s_rms / 3
    assert c_max < min(taps)
    #and the raw code path agrees with the stamp path
    assert abs(tc.ps(100) - fixed(100)) < 1


def test_code_from_frac():
    for cal in range(32, 256):
        recip = (1 << 16) // cal
        for c in range(1, TAPS + 1):
            f = min(255, (c * recip) >> 8)
            if f < 255:
                assert code_of(f, recip) == c


def test_collect():
    #a fake chip: the code register and hit count over successive reads,
    #the count not moving on the second
    seen = iter([(0x105, 1), (0x105, 1), (0x007, 2), (0x109, 3)])

    def read(addr, n):
        if n == 1:
            assert addr == 0x8020 + 4 + 3
            return [0]
        assert addr == 0x8020 + 4 + 2
        return list(next(seen))
    assert collect(read, 3) == ([5, 9], [7])


def _interleave_sweep(tap_ps, n_edges=200):
    #sweep rising edges across a sub-clock range into ch1 with interleave on
    #and measure single-channel vs interleaved quantization error in ps
    w = Waveform()
    clk_hz = 1e12 / PERIOD_PS
    cal_exact = PERIOD_PS / tap_ps
    edges_ps = []
    for i in range(n_edges):
        #keep edges away from the clock boundary so ch1 and ch2 share one clock
        #and vary phase uniformly across many taps
        off_ps = 2.5 * tap_ps + (i + 0.37) / n_edges * (PERIOD_PS - 5 * tap_ps)
        clk = 10 + 12 * i
        t_clk = clk - off_ps / PERIOD_PS
        w.edge(0, t_clk, 1)
        w.edge(0, t_clk + 5.0, 0)
        edges_ps.append((clk, int(t_clk * PERIOD_PS)))

    c = Chip(w)
    c.tap_ps = tap_ps
    c.inv_ps = tap_ps // 4
    c.cal = int(PERIOD_PS // tap_ps)
    c.tdc_pin[1] = 0
    interleave(c, True)
    c.step()
    assert c.tdc_interleave
    c.run(12 * n_edges + 30)

    h1 = {n: (val, cd) for n, hs in c.tdc_hits.items() for k, lvl, val, cd in hs if k == 1 and lvl == 1}
    h2 = {n: (val, cd) for n, hs in c.tdc_hits.items() for k, lvl, val, cd in hs if k == 2 and lvl == 1}
    assert len(h1) == n_edges and len(h2) == n_edges

    e1, e12, est_s = [], [], []
    for (clk, edge_ps), n1 in zip(edges_ps, sorted(h1)):
        s1, c1 = h1[n1]
        s2, c2 = h2[n1]
        assert c1 - c2 in (0, 1), (c1, c2)
        true_dt = clk * PERIOD_PS - edge_ps
        t1 = (c1 + 0.5) * tap_ps
        t12 = combine_interleaved(c1, c2, cal_exact, clock_hz=clk_hz)
        e1.append(t1 - true_dt)
        e12.append(t12 - true_dt)
        #also verify stamp_interleaved agrees closely with true edge time
        si = stamp_interleaved(s1, s2, half_offset_ps=tap_ps / 2.0, clock_hz=clk_hz)
        est_s.append((si / 65536.0) * PERIOD_PS - edge_ps)

    rms = lambda xs: (sum(x * x for x in xs) / len(xs)) ** 0.5
    return rms(e1), max(abs(x) for x in e1), rms(e12), max(abs(x) for x in e12), rms(est_s)


def test_interleaved_halves_quantization_error():
    #check fast (92 ps), typ (140 ps), sim (180 ps), and slow (220 ps) corners
    for name, tap_ps in (("fast", 92), ("typ", 140), ("sim", 180), ("slow", 220)):
        s_rms, s_max, i_rms, i_max, st_rms = _interleave_sweep(tap_ps)
        print(f"{name} ({tap_ps} ps): single rms {s_rms:.1f} max {s_max:.1f}, "
              f"interleaved rms {i_rms:.1f} max {i_max:.1f} ps (stamp rms {st_rms:.1f})")
        assert i_rms < s_rms * 0.55, (name, s_rms, i_rms)
        assert i_max < s_max * 0.55, (name, s_max, i_max)
        assert abs(i_rms - (tap_ps / 2.0) / (12 ** 0.5)) < tap_ps * 0.03


def test_interleaved_clock_boundary():
    #edge 1.2 taps before a clock edge: ch1 catches code 1 on clock n,
    #ch2 catches code ~cal on clock n+1; stamp_interleaved still combines them
    tap_ps = 180
    clk_hz = 1e12 / PERIOD_PS
    w = Waveform()
    t_edge = 20 - (1.2 * tap_ps) / PERIOD_PS
    w.edge(0, t_edge, 1)
    c = Chip(w)
    c.tap_ps = tap_ps
    c.cal = PERIOD_PS // tap_ps
    c.tdc_pin[1] = 0
    interleave(c, True)
    c.run(40)
    h1 = [(n, val, cd) for n, hs in sorted(c.tdc_hits.items()) for k, lvl, val, cd in hs if k == 1 and lvl == 1]
    h2 = [(n, val, cd) for n, hs in sorted(c.tdc_hits.items()) for k, lvl, val, cd in hs if k == 2 and lvl == 1]
    assert len(h1) == 1 and len(h2) == 1
    (n1, s1, c1), (n2, s2, c2) = h1[0], h2[0]
    assert c1 == 1 and n2 == n1 + 1 and c2 >= c.cal
    si = stamp_interleaved(s1, s2, half_offset_ps=tap_ps / 2.0, clock_hz=clk_hz)
    edge_ps = int(t_edge * PERIOD_PS)
    assert abs((si / 65536.0) * PERIOD_PS - edge_ps) < tap_ps


def test_background_ch2_ring_cal_while_ch1_live():
    #ch2 runs the ring with bg_cal=1 to calibrate a drifted/fast corner
    #(tap_ps=140 -> cal=119, starting from wrong cal=50 so cmask bypass is
    #exercised too) while ch1 stamps live external pulses with zero drops
    tap_ps = 140
    want_cal = PERIOD_PS // tap_ps
    w = Waveform()
    n_pulses = 40
    for i in range(n_pulses):
        t = 100.37 + 450.13 * i
        w.edge(0, t, 1)
        w.edge(0, t + 20.0, 0)

    c = Chip(w)
    c.tap_ps = tap_ps
    c.cal = 50
    c.tdc_pin[1] = 0
    background_cal(c, True)
    c.step()
    assert c.bg_cal and not c.tdc_interleave and c.tdc_pin[2] == SRC_RING
    #run past one full 16384-clock window plus divider settle (36 clocks)
    c.run(20000)

    assert want_cal <= c.cal <= want_cal + 1, (c.cal, want_cal)
    assert c.host_read(0x802C) == c.cal
    assert c.host_read(0x802E) == (1 << 16) // c.cal
    #every rising and falling edge on ch1 was captured with zero drops
    assert c.tdc_count[1] == 2 * n_pulses, c.tdc_count[1]
    #turning off background_cal clears bg_cal and stops the ring
    background_cal(c, False)
    c.step()
    assert not c.bg_cal and c.tdc_pin[2] == 0 and not c._ring_on()


def test_ctrl_helpers_preserve_pulse_bit():
    #interleave() and background_cal() must mask bit 15 so pulse never flips
    c = Chip()
    c.host_write(0x802F, 0x8000)  #set pulse = 1
    c.step()
    assert c.pulse == 1
    interleave(c, True)
    c.step()
    assert c.pulse == 1 and c.tdc_interleave
    background_cal(c, True)
    c.step()
    assert c.pulse == 1 and c.bg_cal and not c.tdc_interleave
    background_cal(c, False)
    c.step()
    assert c.pulse == 1 and not c.bg_cal
