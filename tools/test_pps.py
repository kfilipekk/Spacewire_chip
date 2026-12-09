#sub nanosecond time synthesis on the model, white rabbit in miniature: a
#master and a slave chip on a cable, the master's time over tt_ping and
#tt_echo, then both drive a pulse on uo[2] at the master's second with
#pps_out, the slave's whole clocks by its deadline and the rest by the dtc
#(host/pps.py). the slave times its own pulse through the loop back and
#corrects the code. run at three corners, the tap and the dtc's inverters
#scaled together, the slave's dtc and tdc calibrated again at each

import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
from dtc_cal import LOOP, measure, skew  # noqa: E402
from iss import DTC_UNIT, PERIOD_PS, Chip  # noqa: E402
from pps import Pps, place  # noqa: E402
from tdc_cal import TdcCal  # noqa: E402
from test_dtc_cal import Host  # noqa: E402
from test_programs import load  # noqa: E402
from timing import two_way  # noqa: E402

TX, RX = 4, 0     #uo[2] out, ui[4] in
PAD_PS = 3810     #out and in pads and the board, both ways
#the measured mean taps, and inverters in proportion, a quarter tap as in
#the sims
CORNERS = {"fast": (92, 23), "typ": (139, 35), "slow": (221, 55)}
CABLES = (1250, 23470, 51000, 101000)  #ps, about 0.25 to 20 m
GAP = 300         #clocks between the model's seconds


def ring_codes(tap):
    #the codes ring edges at every ps of a clock make on a line of even taps
    return [o // tap for o in range(tap, PERIOD_PS + tap)]


class Corner:
    #a corner's silicon: its tdc table from the ring and its dtc weights from
    #the eight bursts, both taken once on a chip of its own
    def __init__(self, name):
        self.name = name
        self.tap, self.inv = CORNERS[name]
        codes = ring_codes(self.tap)
        self.cal = max(codes)
        self.recip = (1 << 16) // self.cal
        tc = TdcCal(codes, clock_hz=1e12 / PERIOD_PS)
        self.fix = lambda s: tc.fix(s, self.recip)
        h = Host(self.chip())
        ps = lambda code, rise: tc.ps(code)
        self.dtc = measure(h.read, h.write, ps=ps)
        sk = skew(h.read, h.write, ps=lambda k, code, rise: tc.ps(code))
        self.trim = sk[2] - sk[1]

    def chip(self, tb0=0):
        c = Chip()
        c.tap_ps, c.inv_ps, c.cal, c.tb0 = self.tap, self.inv, self.cal, tb0
        return c

    def node(self, name, tb0):
        #engine 0 on the exchange, engine 1 on the pulse, channel 1 on the
        #cable and channel 2 on the loop back
        c = self.chip(tb0)
        c.tdc_pin[1:] = [RX, LOOP]
        load(c, 0, name, set_base=TX)
        load(c, 1, "pps_out", set_base=TX)
        return c


class Link:
    #src's uo[2], dtc and all, onto dst's in pin delay_ps on. skew is where
    #dst's clock edges sit, in clocks after src's
    def __init__(self, src, dst, delay_ps, skew=0.0, jitter=0.0, seed=1):
        self.src, self.dst = src, dst
        self.delay, self.skew, self.jitter = delay_ps, skew, jitter
        self.rng = random.Random(seed)
        self.sent = 0

    def update(self):
        for ps, lvl, _ in self.src.dtc_edges[self.sent:]:
            t = round(ps - self.skew * PERIOD_PS + self.delay + self.rng.gauss(0, self.jitter))
            self.dst.wave.edge(RX, (t + 0.5) / PERIOD_PS, lvl)
        self.sent = len(self.src.dtc_edges)


def step(chips, links):
    for c in chips:
        c.step()
    for ln in links:
        ln.update()


def exchange(a, b, links, n, fix):
    #n pings from a, each answered by b: (offset, delay) in clocks, averaged
    got = [[], []]
    sent = 0
    while len(got[0]) < 2 * n:
        if sent < n and not a.eng[0].tx and len(got[0]) == 2 * sent:
            a.push_tx(0, 30 << 8)
            sent += 1
        step((a, b), links)
        for c, g in zip((a, b), got):
            v = c.pop_rx(0)
            if v is not None:
                g.append(v)
    while len(got[1]) < 2 * n:
        step((a, b), links)
        v = b.pop_rx(0)
        if v is not None:
            got[1].append(v)
    ga, gb = got
    return [two_way(t1, t2, t3, t4, fix, fix) for t1, t4, t2, t3 in zip(ga[::2], ga[1::2], gb[::2], gb[1::2])]


def trial(cor, cable, skew_clk, tb0, seconds=4, n=32, jitter=100.0, seed=1):
    #errors of the slave's pulse against the master's, ps, each second, and
    #of the offset the exchange gave
    a, b = cor.node("tt_ping", 1000), cor.node("tt_echo", 1000 + tb0)
    b.push_tx(0, 40 << 8)
    links = [Link(a, b, cable, skew_clk, jitter, seed), Link(b, a, cable, -skew_clk, jitter, seed + 1)]
    off = sum(o for o, _ in exchange(a, b, links, n, cor.fix)) / n
    off_err = (off - (tb0 - skew_clk)) * PERIOD_PS
    #the last answer's pin back down, then both exchanges stopped
    for _ in range(20):
        step((a, b), links)
    for c in (a, b):
        c.eng[0].enabled = False
    pps = Pps(cor.dtc, cor.trim)
    sec = ((a.n + a.tb0 + GAP) & 0xFFFFFF) << 8
    errs = []
    for k in range(seconds):
        dl, frac = place(sec, off)
        on, code = pps.pick(frac)
        dl += on << 8
        ka, kb = len(a.dtc_edges), len(b.dtc_edges)
        a.host_write(0x802F, 0)
        b.host_write(0x802F, code)
        a.push_tx(1, sec)
        b.push_tx(1, dl)
        st = None
        while st is None:
            step((a, b), links)
            a.pop_rx(1)
            st = b.pop_rx(1)
        pps.back(code, st, cor.fix)
        ea = next(ps for ps, lvl, _ in a.dtc_edges[ka:] if lvl)
        eb = next(ps for ps, lvl, _ in b.dtc_edges[kb:] if lvl)
        errs.append(eb + skew_clk * PERIOD_PS - ea)
        for _ in range(GAP // 2):
            step((a, b), links)
        sec = (sec + (GAP << 8)) & 0xFFFFFFFF
    return errs, off_err


def stats(xs):
    m = sum(xs) / len(xs)
    return m, (sum(x * x for x in xs) / len(xs)) ** 0.5, max(abs(x) for x in xs)


def test_pps_at_three_corners():
    #four cables, six trials each at a random phase and timebase between the
    #clocks, 100 ps of jitter on the cable and 16 exchanges averaged. the
    #first second has the weights alone, the fourth the loop back too. the
    #dtc's unit puts a floor of a unit over root 12 under the rms
    for name in CORNERS:
        cor = Corner(name)
        unit = DTC_UNIT * cor.inv
        rng = random.Random(4)
        first, last, offs = [], [], []
        for i, cable in enumerate(CABLES):
            for j in range(6):
                errs, off = trial(cor, PAD_PS + cable, rng.random(), rng.randrange(1, 1 << 22),
                                  n=16, seed=10 * i + j)
                first.append(errs[0])
                last.append(errs[-1])
                offs.append(off)
        o, c, x = stats(first), stats(last), stats(offs)
        print(f"{name}: tap {cor.tap} unit {unit} ps, weights alone {o[0]:+.0f} mean {o[1]:.1f} rms,"
              f" looped {c[0]:+.0f} mean {c[1]:.1f} rms {c[2]:.0f} worst, offset {x[1]:.0f} rms,"
              f" floor {unit / math.sqrt(12):.0f}")
        assert abs(c[0]) < cor.tap / 2 + 30, c
        assert c[1] < unit / math.sqrt(12) + cor.tap / 2, c
        assert c[2] < unit / 2 + cor.tap, c
        assert c[1] <= o[1] + 5 and x[1] < 30, (o, c, x)
