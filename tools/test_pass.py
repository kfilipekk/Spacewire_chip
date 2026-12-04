#one satellite pass on the model with everything that runs together running
#together. the chip runs off a cheap crystal 25 ppm fast that warms 3 more
#(as test_gps), a receiver puts out a pps with 20 ns of jitter and its
#sawtooth, and two antennas half a wavelength apart east to west share one
#lo down to a 1 mhz if. all three engines at once:
#
#  engine 0  pps_stamp   tdc channel 0, the pps pin
#  engine 1  freq_count  tdc channel 1 and pin 0, the east antenna's if
#  engine 2  aoa_phase   tdc channels 1 and 2, east then west
#
#freq_count and aoa_phase both stamp channel 1, and can: each engine has a
#stamp unit of its own, and a channel's stamp goes out to every engine whose
#stsel picks it (src/vhdl/engine.vhdl), so both get every east edge.
#test_lockstep's one_pass_three_engines runs the three on the rtl, scaled.
#
#snapshots as test_gps: ten minutes is 3.6e10 clocks, so the model runs
#only around each pps edge and each gate, with the timebase started where
#the crystal has it (tb0). a stamp is the timebase at an edge less its
#fraction, so a short run stamps what one long run would. every 15 s a gate
#runs from just before a pulse through 1000 if cycles with all three
#programs, the host reading aoa words every 5 us. the programs restart each
#run, which is the host restarting a gate.
#
#the host then puts the pps through host/discipline.py, the gates through
#the gps rate into doppler in hz and fits the pass with
#host/interferometer.py, and the phases pick the side and the bearing. the
#same for a pass east of the station and its mirror west

import bisect
import functools
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
import interferometer as ifm  # noqa: E402
from discipline import Discipline, wrap24  # noqa: E402
from iss import Chip, Waveform  # noqa: E402
from isa import PINS  # noqa: E402
from test_gps import F0, LEAD, PPS, count, receiver  # noqa: E402
from test_programs import program  # noqa: E402
from test_timing import CAL, FIX  # noqa: E402

A, B = 0, 1               #east and west antennas' if, comparator outputs
F_IF, CYCLES = 1e6, 1000
TCA, MAX_EL = 300.637, 60.0
GATES = [15 * k for k in range(41)]
JITTER = 150e-12          #an if edge, rms
READ = 300                #clocks between the host's aoa reads
EW, D_LAMBDA = (1.0, 0.0, 0.0), 0.5
M32 = 0xFFFFFFFF
ENGINES = [(0, "pps_stamp", {}), (1, "freq_count", dict(in_base=A)), (2, "aoa_phase", {})]


class Wave(Waveform):
    #the same waveform, word() only looking at pins that move
    def word(self, t):
        v = self.init & ((1 << PINS) - 1)
        for p, lst in self.tr.items():
            i = bisect.bisect_right(lst, (t, 2))
            lvl = lst[i - 1][1] if i else (self.init >> p) & 1
            v = (v & ~(1 << p)) | (lvl << p)
        return v


def doppler(u):
    return ifm.leo(u, TCA, MAX_EL)[0]


def phase(u, side):
    #rf phase west behind east at utc u
    d, v = ifm.leo(u, TCA, MAX_EL, side)
    return 2 * math.pi * D_LAMBDA * sum(a * b for a, b in zip(v, EW))


PROGS = {}


def snap(wave, tb0, engines):
    chip = Chip(wave)
    chip.tb0 = tb0
    chip.tdc_pin[1:] = [A, B]
    chip.cal = CAL
    for e, name, cfg in engines:
        p = PROGS.setdefault(name, program(name))
        chip.load(e, p.words)
        c = p.config()
        c.update(cfg)
        chip.config(e, **c)
        chip.start(e)
    return chip


def pps_run(edge):
    n = count(edge)
    tb0 = int(n) - LEAD
    w = Wave()
    w.edge(PPS, n - tb0, 1)
    chip = snap(w, tb0, ENGINES[:1])
    for _ in range(LEAD + 20):
        chip.step()
    return chip.pop_rx(0)


@functools.lru_cache(maxsize=None)
def pulses():
    #every pulse of the pass with its stamp, shared by both passes
    return [(k, q, edge, pps_run(edge)) for k, q, edge in receiver()]


def gate_run(edge, side, seed):
    #a pulse, then both antennas' if through a 1 ms gate. the doppler is a
    #line over the gate and the phase too. east's edges and jitter are the
    #same for either side, west's lag by the phase. gives the three
    #engines' words and the truth
    n = count(edge)
    tb0 = int(n) - LEAD
    w = Wave()
    w.edge(PPS, n - tb0, 1)
    d0 = doppler(edge)
    dd = doppler(edge + 0.5) - doppler(edge - 0.5)
    p0 = phase(edge, side)
    dp = phase(edge + 0.5, side) - phase(edge - 0.5, side)
    f = F_IF + d0
    ra, rb = random.Random(seed), random.Random(seed + 7919)
    xs, ea = [], []
    for j in range(CYCLES + 40):
        for half in (0, 0.5):
            c = j + 0.37 + half
            x = c / f
            for _ in range(2):
                x = (c - dd * x * x / 2) / f
            lvl = 1 if half == 0 else 0
            xa = x + ra.gauss(0, JITTER)
            lag = (p0 + dp * x) / (2 * math.pi) / (f + dd * x)
            w.edge(A, count(edge + xa) - tb0, lvl)
            w.edge(B, count(edge + x + lag + rb.gauss(0, JITTER)) - tb0, lvl)
            if lvl:
                xs.append(x)
                ea.append(xa)
    chip = snap(w, tb0, ENGINES)
    chip.push_tx(1, CYCLES - 1)
    words = []
    while len(chip.eng[1].rx) < 2:
        chip.step()
        if chip.n % READ == 0:
            v = chip.pop_rx(2)
            if v is not None:
                words.append(v)
    t0, t1 = chip.eng[1].rx
    #the edges counted, from where the first stamp lands among them
    first = wrap24(t0 / 256 - tb0)
    j = min(range(len(ea)), key=lambda i: abs(count(edge + ea[i]) - tb0 - first))
    mid = edge + (xs[j] + xs[j + CYCLES]) / 2
    truth = dict(dop=d0 + dd * (xs[j] + xs[j + CYCLES]) / 2, first=edge + ea[j],
                 mid=mid, phi=phase(mid, side), u=ifm.leo(mid, TCA, MAX_EL, side)[1])
    return dict(pps=chip.pop_rx(0), t0=t0, t1=t1, words=words, truth=truth)


@functools.lru_cache(maxsize=None)
def run_pass(side):
    edges = {k: edge for k, q, edge, s in pulses()}
    return {k: gate_run(edges[k], side, k) for k in GATES}


def disciplined():
    d = Discipline(F0)
    for k, q, edge, s in pulses():
        d.add(s, k, q)
    return d


class Nominal:
    #before discipline: 60 mhz taken as it is, utc set once from the first
    #pulse
    def __init__(self):
        k, q, edge, s = pulses()[0]
        self.u0, self.raw0 = k, s / 256

    def rate(self, u):
        return F0

    def stamp_utc(self, stamp, utc):
        guess = (utc - self.u0) * F0
        return self.u0 + (guess + wrap24(stamp / 256 - self.raw0 - guess)) / F0


def fixed(stamp):
    #a channel 1 stamp per tap corrected, still 24.8
    return stamp + FIX(stamp) * 256


def measure(host, side):
    #per gate: utc of its middle, doppler in hz, phase, the first edge's
    #utc, then the pass fit, the side and the bearing at each gate
    out = []
    for k in GATES:
        g = run_pass(side)[k]
        t0, t1 = g["t0"], g["t1"]
        guess = k + 0.0005
        span = ((t1 - t0) & M32) / 256 + FIX(t1) - FIX(t0)
        mid = t0 + (((t1 - t0) & M32) // 2)
        dop = CYCLES * host.rate(guess) / span - F_IF
        phi = ifm.phase([ifm.offset(w, FIX) for w in g["words"]], span / CYCLES)
        out.append(dict(u=host.stamp_utc(mid, guess), dop=dop, phi=phi,
                        first=host.stamp_utc(fixed(t0), guess), truth=g["truth"]))
    times = [m["u"] for m in out]
    tca, el = ifm.fit_pass(times, [m["dop"] for m in out])
    got, res = ifm.side(times, [m["phi"] for m in out], tca, el, EW, D_LAMBDA)
    for m in out:
        m["az"], m["el"] = ifm.bearing(m["u"], m["phi"], tca, el, got, EW, D_LAMBDA)
        m["taz"], m["tel"] = ifm.az_el(m["truth"]["u"])
    return dict(gates=out, tca=tca, max_el=el, side=got, res=res)


@functools.lru_cache(maxsize=None)
def result(side, before=False):
    return measure(Nominal() if before else disciplined(), side)


def rms(v):
    return math.sqrt(sum(x * x for x in v) / len(v))


def angle(a, b):
    return abs((a - b + 180) % 360 - 180)


def test_three_engines_share_the_chip():
    #every gate ran all three programs: channel 0's stamp of the pulse is
    #what pps_stamp alone gives, freq_count and aoa_phase both took channel
    #1, and the east antenna's stamps are the same to the bit either side
    stamps = {k: s for k, q, edge, s in pulses()}
    east, west = run_pass(1), run_pass(-1)
    for k in GATES:
        e, w = east[k], west[k]
        assert e["pps"] == w["pps"] == stamps[k], k
        assert (e["t0"], e["t1"]) == (w["t0"], w["t1"])
        assert len(e["words"]) > 150 and len(w["words"]) > 150
    rate = 60e6 / READ * 1e-3
    print(f"aoa words a gate {min(len(g['words']) for g in east.values())} of {rate:.0f} reads")


def test_doppler_on_the_gps_clock():
    #before: the crystal taken as 60 mhz, the curve 25 to 28 hz low and the
    #fit puts closest approach most of a second early. after: the gps rate,
    #each reading to the tap and the edge jitter, 150 ps on each of two
    #edges over 1 ms is 0.21 hz rms, and the fitted curve through all 41 to
    #about 0.05 hz, closest approach to a fraction of a millisecond
    for before in (True, False):
        r = result(1, before)
        errs = [m["dop"] - m["truth"]["dop"] for m in r["gates"]]
        fit = [ifm.leo(m["truth"]["mid"], r["tca"], r["max_el"])[0] - m["truth"]["dop"] for m in r["gates"]]
        worst, dt = max(map(abs, errs)), r["tca"] - TCA
        print(f"{'before' if before else 'after'}: doppler worst {worst:.3f} hz, rms {rms(errs):.3f},"
              f" fitted curve worst {max(map(abs, fit)):.3f}, tca {dt * 1e3:+.2f} ms,"
              f" max el {r['max_el'] - MAX_EL:+.4f} deg")
        if before:
            assert 24 < worst < 30 and abs(dt) > 0.4
        else:
            assert rms(errs) < 0.25 and worst < 0.6 and max(map(abs, fit)) < 0.1
            assert abs(dt) < 0.002 and abs(r["max_el"] - MAX_EL) < 0.01
    #the mirror's doppler is the same, reading for reading
    e, w = result(1), result(-1)
    assert [m["dop"] for m in e["gates"]] == [m["dop"] for m in w["gates"]]
    assert e["tca"] == w["tca"]


def test_side_and_bearing():
    #the phases fit the right side to a few mrad and the mirror to over a
    #radian. bearing on the doppler track, the cone round the baseline
    #nearest it, against the true direction. before discipline the side is
    #still right, phase is a ratio of two chip times, but the track is
    #most of a second early
    for side in (1, -1):
        for before in (False, True):
            r = result(side, before)
            g = r["gates"]
            az = max(angle(m["az"], m["taz"]) for m in g)
            el = max(abs(m["el"] - m["tel"]) for m in g)
            ph = max(abs(math.degrees(ifm.wrap(m["phi"] - m["truth"]["phi"], 2 * math.pi))) for m in g)
            name = ("east" if side == 1 else "west") + (" before" if before else "")
            print(f"{name}: side {r['side']:+d}, rms {r['res'][side]:.4f} against {r['res'][-side]:.3f} rad,"
                  f" phase {ph:.4f}, az {az:.4f}, el {el:.4f} deg")
            assert r["side"] == side and r["res"][side] < 0.01 and r["res"][-side] > 0.5
            if not before:
                assert ph < 0.03 and az < 0.02 and el < 0.02, (ph, az, el)
            else:
                assert az > 0.1


def test_stamps_to_utc():
    #the first if edge of each gate, stamped on channel 1 and per tap
    #corrected, dated in utc against when it came
    for side in (1, -1):
        e = [m["first"] - m["truth"]["first"] for m in result(side)["gates"]]
        print(f"side {side:+d}: if stamp to utc rms {rms(e) * 1e9:.1f} ns, worst {max(map(abs, e)) * 1e9:.1f} ns")
        assert rms(e) < 6e-9 and max(map(abs, e)) < 15e-9
    e = [m["first"] - m["truth"]["first"] for m in result(1, True)["gates"]]
    assert max(map(abs, e)) > 10e-3
