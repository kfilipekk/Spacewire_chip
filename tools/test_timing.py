#time transfer on the model: a cable meter, and two way time transfer
#between two chips as ptp and spacecraft time distribution do it, with
#programs/tt_ping and tt_echo and host/timing.py.
#
#the tdc only times edges in a chip's waveform, so a cable puts each edge
#one chip makes into the other's waveform as it is made. a pin changes on
#the clock edge after the step that set it, so an edge set in step n leaves
#at clock n + 1 and lands the delay later, ahead of any step that can see
#it. the far tdc then times it as any outside edge, to a tap, and nothing
#is rounded to the clock. test_lockstep.py checks the leaving clock on the rtl

import os
import random
import sys

sys.path.insert(0, os.path.dirname(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
from iss import PERIOD_PS, TAP_PS, Chip  # noqa: E402
from tdc_cal import TdcCal  # noqa: E402
from test_programs import load  # noqa: E402
from timing import flight, length, two_way  # noqa: E402

TX, RX = 4, 0     #uo[2] out, ui[4] in, timed by tdc channel 1
PAD_PS = 3810     #out and in pads and the board, both ways
#the codes the ring gives the model's line, one edge at every ps of a clock.
#the longest is what the chip keeps as taps a clock
CODES = [o // TAP_PS for o in range(TAP_PS, PERIOD_PS + TAP_PS)]
CAL = max(CODES)
RECIP = (1 << 16) // CAL


class Cable:
    #src's out pin to dst's in pin, delay_ps on. skew is where dst's clock
    #edges sit, in clocks after src's, so dst can run off a clock of its own.
    #jitter, gaussian in ps, dithers the tdc for averaging
    def __init__(self, src, dst, delay_ps, skew=0.0, jitter=0.0, seed=1):
        self.src, self.dst = src, dst
        self.delay, self.skew, self.jitter = delay_ps, skew, jitter
        self.rng = random.Random(seed)
        self.last = 0

    def update(self):
        lvl = (self.src.out >> TX) & 1
        if lvl == self.last:
            return
        self.last = lvl
        t = round((self.src.n - self.skew) * PERIOD_PS + self.delay + self.rng.gauss(0, self.jitter))
        #half a ps on, so the model's int(t * PERIOD_PS) gives the ps back
        self.dst.wave.edge(RX, (t + 0.5) / PERIOD_PS, lvl)


def node(name, tb0=0):
    chip = Chip()
    chip.tb0 = tb0
    chip.tdc_pin[1] = RX
    chip.cal = CAL
    chip.dirs |= 1 << TX
    load(chip, 0, name, set_base=TX)
    return chip


def tdc_fix():
    #per tap calibration from the ring's codes, as on silicon
    tc = TdcCal(CODES, clock_hz=1e12 / PERIOD_PS)
    return lambda s: tc.fix(s, RECIP)


FIX = tdc_fix()


def run(chips, cables, clocks, feed=None):
    #steps the chips together, the cables after each step. feed(chip) gives
    #a word to push to engine 0 when its fifo is empty, or None
    got = [[] for _ in chips]
    for _ in range(clocks):
        for c in chips:
            if feed and not c.eng[0].tx:
                v = feed(c)
                if v is not None:
                    c.push_tx(0, v)
            c.step()
        for cab in cables:
            cab.update()
        for c, g in zip(chips, got):
            v = c.pop_rx(0)
            if v is not None:
                g.append(v)
    return got


def pinger(pings, lead=20):
    left = [pings]

    def feed(chip):
        if not left[0]:
            return None
        left[0] -= 1
        return lead << 8
    return feed


def meter(delay_ps, pings=1, jitter=0.0, seed=1, fix=FIX):
    #round trips through a cable looped back to the same chip, in clocks
    chip = node("tt_ping")
    cab = Cable(chip, chip, delay_ps, jitter=jitter, seed=seed)
    got, = run([chip], [cab], 40 * pings + 40, pinger(pings))
    assert len(got) == 2 * pings, got
    return [flight(s, b, fix) for s, b in zip(got[::2], got[1::2])]


def meter_wave(delay_ps):
    #one ping's waveform, for the model side of the rtl lockstep
    chip = node("tt_ping")
    chip.push_tx(0, 20 << 8)
    cab = Cable(chip, chip, delay_ps)
    for _ in range(60):
        chip.step()
        cab.update()
    return chip.wave


def ps(clocks):
    return clocks * PERIOD_PS


def test_cable_meter_single_shot():
    #one ping each: a reference with no cable takes off the pads, then two
    #cables 240 ps apart. each shot is to half a tap
    ref = meter(PAD_PS)[0]
    got = []
    for cable in (23470, 23710):
        rt = meter(PAD_PS + cable)[0]
        got.append(ps(rt - ref))
        m = length(rt, ref, PERIOD_PS * 1e-12)
        print(f"{cable} ps: {got[-1]:.0f} ps, {m:.4f} m, error {got[-1] - cable:+.0f} ps")
        assert abs(ps(rt) - PAD_PS - cable) < TAP_PS / 2 + 1
    assert abs(got[1] - got[0] - 240) < TAP_PS


def test_cable_meter_over_a_clock_of_phases():
    #a delay at every 37 ps of a clock: per tap corrected it is never more
    #than half a tap out, the chip's own scaling is up to 310 ps late
    errs, raw = [], []
    for d in range(20000, 20000 + PERIOD_PS, 37):
        errs.append(ps(meter(d)[0]) - d)
        raw.append(ps(meter(d, fix=None)[0]) - d)
    print(f"per tap {min(errs):+.0f} to {max(errs):+.0f} ps, scalar {min(raw):+.0f} to {max(raw):+.0f}")
    assert max(abs(e) for e in errs) < TAP_PS / 2 + 1
    assert abs(sum(errs) / len(errs)) < 5
    assert 0 < min(raw) and max(raw) < 2 * TAP_PS


def test_cable_meter_dithered_to_a_tenth_of_a_tap():
    #100 ps rms of jitter on the edge dithers the tap, and 64 pings average
    #to a few ps: 23.47 against 23.71 ns is 24 mm of cable at 0.66 c
    jit, n = 100.0, 64
    mean = lambda d, seed: sum(meter(d, n, jit, seed)) / n
    ref = mean(PAD_PS, 1)
    got = {}
    for cable in (23470, 23710):
        rt = mean(PAD_PS + cable, 2)
        got[cable] = length(rt, ref, PERIOD_PS * 1e-12)
        err = ps(rt - ref) - cable
        print(f"{cable} ps: {got[cable]:.4f} m, error {err:+.1f} ps")
        assert abs(err) < 30, err
    true = length(23710 / PERIOD_PS, 23470 / PERIOD_PS, PERIOD_PS * 1e-12)
    assert abs(got[23710] - got[23470] - true) < 0.006, got


def exchange(delay_ps, skew, tb0, back_ps=None, n=4, jitter=0.0):
    #master tt_ping on a, slave tt_echo on b, b's clock skew clocks behind
    #and its timebase tb0 on. gives (offset, delay) in clocks per exchange
    a, b = node("tt_ping", 1000), node("tt_echo", 1000 + tb0)
    b.push_tx(0, 40 << 8)  #turnaround
    ab = Cable(a, b, delay_ps, skew=skew, jitter=jitter, seed=5)
    ba = Cable(b, a, delay_ps if back_ps is None else back_ps, skew=-skew, jitter=jitter, seed=6)
    sent = [0]

    def feed(c):
        if c is a and sent[0] < n:
            sent[0] += 1
            return 30 << 8
        return None
    ga, gb = run([a, b], [ab, ba], 120 * n, feed)
    assert len(ga) == len(gb) == 2 * n, (ga, gb)
    return [two_way(t1, t2, t3, t4, FIX, FIX)
            for t1, t4, t2, t3 in zip(ga[::2], ga[1::2], gb[::2], gb[1::2])]


def test_two_way_offset_and_delay():
    #b's timebase 123456 clocks on and its clock edges a fraction of a
    #clock late, so its time less a's is 123456 - skew clocks. both come
    #back to under a tap, single shot
    worst = [0.0, 0.0]
    for skew in (0.0, 0.37, 0.81):
        for d in (PAD_PS + 23470, PAD_PS + 1250, PAD_PS + 101000):
            for off, dl in exchange(d, skew, 123456):
                eo, ed = ps(off - (123456 - skew)), ps(dl) - d
                worst = [max(worst[0], abs(eo)), max(worst[1], abs(ed))]
    print(f"worst offset error {worst[0]:.0f} ps, delay {worst[1]:.0f} ps")
    assert worst[0] < TAP_PS / 2 and worst[1] < TAP_PS / 2, worst


def test_two_way_averaged():
    #with 100 ps of jitter each way, 64 exchanges average to tens of ps
    d = PAD_PS + 23470
    for skew in (0.0, 0.37, 0.81):
        got = exchange(d, skew, 123456, n=64, jitter=100.0)
        eo = ps(sum(o for o, _ in got) / len(got) - (123456 - skew))
        ed = ps(sum(dl for _, dl in got) / len(got)) - d
        print(f"skew {skew}: offset error {eo:+.1f} ps, delay {ed:+.1f} ps")
        assert abs(eo) < 25 and abs(ed) < 25, (eo, ed)


def test_two_way_asymmetry_is_half_in_the_offset():
    #what two way transfer cannot see: a path longer one way puts half the
    #difference into the offset, as in ptp
    d, extra = PAD_PS + 23470, 2000
    for off, dl in exchange(d + extra, 0.37, 5000, back_ps=d, n=1):
        assert abs(ps(off - (5000 - 0.37)) - extra / 2) < TAP_PS / 2, off
        assert abs(ps(dl) - (d + extra / 2)) < TAP_PS / 2, dl
