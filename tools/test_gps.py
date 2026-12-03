#the chip's clock disciplined to gps on the model. a cheap crystal 25 ppm
#fast warms 3 ppm through a ten minute pass, a receiver puts out a pps with
#20 ns rms of jitter and its sawtooth, and the doppler pass of
#test_programs is counted on that clock: pps_stamp on engine 0 stamps the
#pulses on tdc channel 0, freq_count on engine 1 times the if on channel 1,
#and host/discipline.py takes the clock out of both.
#
#snapshots: ten minutes at 60 mhz is 3.6e10 clocks, far past the model.
#between measurements the engines only wait, and a stamp is the timebase at
#the edge less its fraction, so a short run started with the timebase where
#it would be (tb0, the crystal's count at that moment) stamps exactly what
#one long run would. each pulse is a run of a few tens of clocks around its
#edge, and every 15 s a gate runs from just before a pulse through 1000 if
#cycles with both programs. the programs restart each run, which is the
#host restarting a gate. outside edges are made in true time and put
#through the crystal into the chip's clocks.

import functools
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
from discipline import Discipline, wrap24  # noqa: E402
from iss import Chip, Waveform  # noqa: E402
from test_programs import leo_doppler, program  # noqa: E402

PPS, IF_PIN = 18, 0
F0 = 60e6
Y0, DY, TAU = 25e-6, 3e-6, 300.0  #25 ppm fast, warming 3 ppm, 5 minutes
N0 = 98765432109.37               #the count at utc 0
F_IF, CYCLES = 1e6, 1000
TCA = 312.637                     #closest approach, utc s
GATES = [15 * k for k in range(41)]
SECONDS = range(-30, 631)
TICK, STEP = 1 / 48e6, 0.013      #receiver clock, sawtooth a second
JITTER = 20e-9
LEAD = 16                         #clocks a run starts before its pulse


def yfrac(u):
    #the crystal's fractional frequency error at utc u
    return Y0 + DY * (1 - math.exp(-u / TAU))


def count(u):
    #the chip's timebase at utc u, in clocks
    return N0 + F0 * (u * (1 + Y0) + DY * (u - TAU * (1 - math.exp(-u / TAU))))


def receiver(seed=3):
    #pulses as (utc second, qerr, true edge): the receiver puts each out on
    #its own clock's next tick, so each is late by a sawtooth which its
    #timepulse message reports as qerr. a step of 0.013 of a tick a second
    #is a slow sawtooth, a hanging bridge, the case averaging cannot fix
    rng = random.Random(seed)
    out = []
    for k in SECONDS:
        q = TICK * (((0.2 + k * STEP) % 1) - 0.5)
        out.append((k, q, k + q + rng.gauss(0, JITTER)))
    return out


PROGS = {}


def snap(wave, tb0, engines):
    chip = Chip(wave)
    chip.tb0 = tb0
    chip.tdc_pin[1] = IF_PIN
    for e, name, cfg in engines:
        p = PROGS.setdefault(name, program(name))
        chip.load(e, p.words)
        c = p.config()
        c.update(cfg)
        chip.config(e, **c)
        chip.start(e)
    return chip


def pps_run(edge):
    #one pulse on a short run, its stamp
    n = count(edge)
    tb0 = int(n) - LEAD
    w = Waveform()
    w.edge(PPS, n - tb0, 1)
    chip = snap(w, tb0, [(0, "pps_stamp", {})])
    for _ in range(LEAD + 20):
        chip.step()
    return chip.pop_rx(0)


def doppler(u):
    return leo_doppler(u - TCA)


def gate_run(edge):
    #a pulse and a gate after it. the if's doppler is taken as a line over
    #the 1 ms, so the true mean frequency is the doppler at the gate's true
    #middle. gives the pulse's stamp, the gate's two and the truth: the
    #utc of the first edge counted and the doppler over the gate
    n = count(edge)
    tb0 = int(n) - LEAD
    w = Waveform()
    w.edge(PPS, n - tb0, 1)
    d0 = doppler(edge)
    dd = (doppler(edge + 0.5) - doppler(edge - 0.5))
    f = F_IF + d0
    xs = []
    for j in range(CYCLES + 40):
        for half in (0, 0.5):
            c = j + 0.37 + half
            x = c / f
            for _ in range(2):
                x = (c - dd * x * x / 2) / f
            w.edge(IF_PIN, count(edge + x) - tb0, 1 if half == 0 else 0)
            if half == 0:
                xs.append(x)
    chip = snap(w, tb0, [(0, "pps_stamp", {}), (1, "freq_count", dict(in_base=IF_PIN))])
    chip.push_tx(1, CYCLES - 1)
    while len(chip.eng[1].rx) < 2:
        chip.step()
    t0, t1 = chip.eng[1].rx
    pps = chip.pop_rx(0)
    #the edges counted, from where the first stamp lands among them
    first = wrap24(t0 / 256 - tb0)
    j = min(range(len(xs)), key=lambda i: abs(count(edge + xs[i]) - tb0 - first))
    truth = d0 + dd * (xs[j] + xs[j + CYCLES]) / 2
    return pps, t0, t1, edge + xs[j], truth


@functools.lru_cache(maxsize=None)
def pass_run():
    pulses = receiver()
    gates = {}
    stamps = []
    for k, q, edge in pulses:
        if k in GATES:
            g = gate_run(edge)
            gates[k] = g
            stamps.append(g[0])
        else:
            stamps.append(pps_run(edge))
    return pulses, stamps, gates


def disciplined(qerr=True, perturb=None):
    pulses, stamps, _ = pass_run()
    d = Discipline(F0)
    for (k, q, edge), s in zip(pulses, stamps):
        if perturb:
            s = s + perturb(s) * 256
        d.add(s, k, q if qerr else 0.0)
    return d


class Nominal:
    #before discipline: 60 mhz taken as it is, utc set once from the
    #first pulse
    def __init__(self):
        pulses, stamps, _ = pass_run()
        self.u0, self.raw0 = pulses[0][0], stamps[0] / 256

    def unwrap(self, stamp, utc):
        guess = (utc - self.u0) * F0
        return guess + wrap24(stamp / 256 - self.raw0 - guess)

    def stamp_utc(self, stamp, utc):
        return self.u0 + self.unwrap(stamp, utc) / F0

    def freq(self, cycles, t0, t1, utc):
        return cycles * F0 / (((t1 - t0) & 0xFFFFFFFF) / 256)


def zero(ts, ds):
    #where the curve crosses zero going down, a quintic through the three
    #points each side
    k = next(i for i in range(len(ds) - 1) if ds[i] > 0 >= ds[i + 1])
    px, py = ts[k - 2:k + 4], ds[k - 2:k + 4]

    def p(t):
        s = 0.0
        for i in range(6):
            v = py[i]
            for m in range(6):
                if m != i:
                    v *= (t - px[m]) / (px[i] - px[m])
            s += v
        return s
    a, b = ts[k], ts[k + 1]
    for _ in range(60):
        m = (a + b) / 2
        a, b = (m, b) if p(m) > 0 else (a, m)
    return (a + b) / 2


def measure(host):
    #each gate's time, doppler, error and the first edge's utc error
    _, _, gates = pass_run()
    out = []
    for k in GATES:
        _, t0, t1, first_utc, truth = gates[k]
        guess = k + 0.0005
        mid = (t0 + ((t1 - t0) & 0xFFFFFFFF) // 2) & 0xFFFFFFFF
        u = host.stamp_utc(mid, guess)
        dop = host.freq(CYCLES, t0, t1, guess) - F_IF
        out.append((u, dop, dop - truth, host.stamp_utc(t0, guess) - first_utc))
    return out


def test_clock_estimate_tracks_offset_and_drift():
    #the fit's offset against the crystal's every 5 s through the pass: 61
    #pulses with 20 ns of jitter give the rate to about 1.5e-10, and a
    #window of a minute follows the warming to a few parts in 1e9
    d = disciplined()
    errs = [d.offset(u) - yfrac(u) for u in range(-20, 621, 5)]
    worst = max(abs(e) for e in errs)
    print(f"offset {yfrac(0) * 1e6:.2f} to {yfrac(600) * 1e6:.2f} ppm, worst error {worst * 1e9:.2f} ppb")
    assert worst < 4e-9, worst
    #the phase: the counts mapped back to utc, at every pulse's true edge
    for qerr in (True, False):
        d = disciplined(qerr)
        pulses, stamps, _ = pass_run()
        e = [d.stamp_utc(s, k) - edge for (k, q, edge), s in zip(pulses, stamps)]
        print(f"qerr {qerr}: pulse to utc rms {rms(e) * 1e9:.1f} ns, worst {max(map(abs, e)) * 1e9:.1f} ns")
        assert rms(e) < 1.1 * JITTER, rms(e)


def rms(v):
    return math.sqrt(sum(x * x for x in v) / len(v))


def test_doppler_pass_before_and_after():
    #before: the chip's clock taken as 60 mhz. the whole curve sits 25 to
    #28 hz low, a fast clock counting the if slow, and closest approach
    #comes half a second early, at 56 hz/s. after: back to the tap limit,
    #0.18 hz a 1 ms gate, and closest approach to milliseconds
    res = {}
    for name, host in (("before", Nominal()), ("after", disciplined())):
        m = measure(host)
        worst = max(abs(e) for _, _, e, _ in m)
        tca = zero([u for u, *_ in m], [dp for _, dp, _, _ in m])
        res[name] = (worst, tca - TCA)
        print(f"{name}: doppler worst {worst:.3f} hz, tca {tca - TCA:+.4f} s")
    assert 24 < res["before"][0] < 30 and abs(res["before"][1]) > 0.4, res
    assert res["after"][0] < 0.3 and abs(res["after"][1]) < 0.01, res
    #the truth through the same fit is 1.5 ms out, gates 15 s apart
    tt = [k + 0.0005 for k in GATES]
    assert abs(zero(tt, [doppler(t) for t in tt]) - TCA) < 0.002


def test_stamps_to_utc():
    #the first if edge of each gate, stamped on channel 1, dated in utc.
    #after: to the averaging limit, 1.5 x 20 ns / sqrt(61), 3.8 ns rms.
    #before: the 25 ppm and the warming pile up to milliseconds
    for name, host in (("before", Nominal()), ("after", disciplined())):
        e = [err for *_, err in measure(host)]
        print(f"{name}: stamp to utc rms {rms(e) * 1e9:.1f} ns, worst {max(map(abs, e)) * 1e9:.1f} ns")
        if name == "before":
            assert max(map(abs, e)) > 10e-3
        else:
            assert rms(e) < 6e-9 and max(map(abs, e)) < 15e-9, e
    #without qerr the sawtooth, slow here, is left in, and adds to the error
    e = [err for *_, err in measure(disciplined(qerr=False))]
    print(f"no qerr: stamp to utc rms {rms(e) * 1e9:.1f} ns, worst {max(map(abs, e)) * 1e9:.1f} ns")
    assert max(map(abs, e)) < 25e-9


def test_channel_0_without_tap_calibration():
    #channel 0 has no ring, so it cannot be calibrated per tap. an inl of
    #250 ps at worst (the one buffer layout's) and the line 5% off channel
    #1's taps a clock, taken on trust, as errors on each pulse's stamp by
    #its fraction of a clock. pulses land at all phases of the clock, so
    #both come out of the rate and leave the utc offset under a nanosecond,
    #against 20 ns of pps jitter
    period = 1 / F0

    def perturb(s):
        f = (-int(s) & 0xFF) / 256
        return (250e-12 * math.sin(2 * math.pi * f) + 0.05 * f * period) / period
    base, bent = disciplined(), disciplined(perturb=perturb)
    dy = max(abs(bent.offset(u) - base.offset(u)) for u in range(0, 601, 30))
    du = max(abs(bent.to_utc(n) - base.to_utc(n)) for n in (1e9, 1.8e10, 3.6e10))
    print(f"no tap cal: rate {dy:.1e}, utc {du * 1e12:.0f} ps")
    assert dy < 1e-11 and du < 1e-9, (dy, du)


S = 1200          #a scaled second for the rtl, in clocks
S_IF = 1 / 12.3   #cycles a clock


def scaled():
    #four pulses a scaled second apart and a 200 cycle gate across them,
    #the crystal 25 ppm fast, 2.8 taps a second. true time in nominal
    #clocks, then through the crystal
    at = lambda tau: 200.37 + (1 + Y0) * tau
    w = Waveform()
    for k in range(4):
        w.edge(PPS, at(k * S), 1)
        w.edge(PPS, at(k * S + 150), 0)
    for j in range(220):
        w.edge(IF_PIN, at(-150 + j / S_IF), 1)
        w.edge(IF_PIN, at(-150 + (j + 0.5) / S_IF), 0)
    return w


def scaled_check(pps, gate):
    #the scaled run's stamps through the host: each second's count, the
    #rate and the gate before and after
    d = Discipline(S, half=10)
    for k, s in enumerate(pps):
        d.add(s, k)
    for a, b in zip(d.cnt, d.cnt[1:]):
        assert abs(b - a - Y0 * S) < 0.025, d.cnt
    y = d.offset(1.5)
    t0, t1 = gate
    raw = 200 / (((t1 - t0) & 0xFFFFFFFF) / 256) / S_IF - 1
    fixed = d.freq(200, t0, t1, 1.0) / S / S_IF - 1
    print(f"scaled: offset {y * 1e6:.1f} ppm, gate {raw * 1e6:+.1f} ppm before, {fixed * 1e6:+.1f} after")
    assert abs(y - Y0) < 4e-6, y
    assert abs(raw + Y0) < 6e-6 and abs(fixed) < 8e-6, (raw, fixed)


def test_scaled_pps_on_the_model():
    #what test_lockstep's pps_discipline_scaled runs on the rtl
    chip = Chip(scaled())
    chip.tdc_pin[1] = IF_PIN
    for e, name, cfg in [(0, "pps_stamp", {}), (1, "freq_count", dict(in_base=IF_PIN))]:
        p = program(name)
        chip.load(e, p.words)
        c = p.config()
        c.update(cfg)
        chip.config(e, **c)
        chip.start(e)
    chip.push_tx(1, 200 - 1)
    pps = []
    for _ in range(4 * S):
        chip.step()
        v = chip.pop_rx(0)
        if v is not None:
            pps.append(v)
    scaled_check(pps, chip.eng[1].rx[:2])
