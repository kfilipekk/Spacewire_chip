#spacewire time codes with no jitter per hop, on the model. programs/spw_tc
#sends a code on a deadline on the d and s pins spw_tx_yield sends data on,
#and programs/spw_tc_stamp stamps its first strobe edge at the far end, to a
#tap. two chips alike, each with all three, on a cable each way: the edges
#one makes go into the other's waveform the cable's delay later, so its
#tdc times them as any outside edge (as in test_timing.py). the master's
#seconds come from a pps on ui[3] stamped by tdc channel 0. host/spw_time.py
#turns sends and stamps into the slave's clock less the master's, one way
#and two way, and the slave puts its own tick, uo[2] through the dtc, at the
#master's second as test_pps.py does. against that, stock time codes through
#the link layer (spw_link, spw_ltx, host/spw_link.py) wander by bits

import functools
import os
import random
import sys

sys.path.insert(0, os.path.dirname(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
from dtc_cal import LOOP, measure, skew  # noqa: E402
from iss import PERIOD_PS, TAP_PS, Chip, Waveform  # noqa: E402
from pps import Pps, place  # noqa: E402
import spw_time  # noqa: E402
from spw_time import LEAD, TX_LAT  # noqa: E402
from tdc_cal import TdcCal  # noqa: E402
from test_dtc_cal import Host  # noqa: E402
from test_programs import load, program, spw_bits, spw_decode, spw_tx_words, strip_nulls  # noqa: E402

NCO = (1 << 32) // 6 + 1   #a tick every 6 clocks, 10 mbit/s
TX, TICK, RX = 10, 4, 0    #d and s out on uio[1:0], the tick on uo[2], d and s in on ui[5:4]
PPS = 18
PAD_PS = 3810              #out and in pads and the board, as test_timing.py
GAP = 1400                 #clocks between the model's seconds
Q = 24                     #clocks from the pps's stamp to the master's tick


def ring_codes(tap):
    return [o // tap for o in range(tap, PERIOD_PS + tap)]


class Silicon:
    #the model's tdc table from the ring and its dtc weights from the bursts,
    #taken once on a chip of its own, as test_pps.py does at each corner
    def __init__(self):
        codes = ring_codes(TAP_PS)
        self.cal = max(codes)
        self.recip = (1 << 16) // self.cal
        tc = TdcCal(codes, clock_hz=1e12 / PERIOD_PS)
        self.fix = lambda s: tc.fix(s, self.recip)
        c = Chip()
        c.cal = self.cal
        h = Host(c)
        self.dtc = measure(h.read, h.write, ps=lambda code, rise: tc.ps(code))
        sk = skew(h.read, h.write, ps=lambda k, code, rise: tc.ps(code))
        self.trim = sk[2] - sk[1]


@functools.lru_cache(None)
def silicon():
    return Silicon()


def node(tb0=0, wave=None):
    #a time node: the stamper on engine 0, the code on 1, data on 2.
    #channel 1 on strobe, channel 2 on the dtc's output for the tick
    c = Chip(wave)
    c.cal, c.tb0 = silicon().cal, tb0
    c.xor_pins = (RX, RX + 1)
    c.tdc_pin[1:] = [RX + 1, LOOP]
    load(c, 0, "spw_tc_stamp", in_base=RX, jmp_pin=RX)
    load(c, 1, "spw_tc", out_base=TX, out_count=2, lc_out=True, lc_diff=True,
         set_base=TICK, fjoin_tx=True)
    load(c, 2, "spw_tx_yield", out_base=TX, out_count=2, lc_out=True, lc_diff=True,
         jmp_pin=TICK, in_base=TICK, nco_inc=NCO)
    c.dirs |= 3 << TX
    return c


class Wire:
    #src's d and s pins onto dst's two in pins, delay_ps on. skew is where
    #dst's clock edges sit, in clocks after src's. a pin changes on the clock
    #edge after the step that set it, which is src.n once it has stepped
    def __init__(self, src, dst, delay_ps, skew=0.0, jitter=0.0, seed=1, out=TX, inp=RX):
        self.src, self.dst, self.out, self.inp = src, dst, out, inp
        self.delay, self.skew, self.jitter = delay_ps, skew, jitter
        self.rng = random.Random(seed)
        self.last = (src.out >> out) & 3

    def update(self):
        v = (self.src.out >> self.out) & 3
        ch, self.last = v ^ self.last, v
        for k in range(2):
            if ch >> k & 1:
                t = round((self.src.n - self.skew) * PERIOD_PS + self.delay + self.rng.gauss(0, self.jitter))
                self.dst.wave.edge(self.inp + k, (t + 0.5) / PERIOD_PS, v >> k & 1)


def step(chips, wires):
    for c in chips:
        c.step()
    for w in wires:
        w.update()


def edges(chip, base=TX):
    #(clock the pad changed on, d and s) for each change. the trace samples
    #a clock after, what was driven over the clock before
    tr = chip.trace
    return [(n - 1, (tr[n] >> base) & 3) for n in range(1, len(tr)) if (tr[n] ^ tr[n - 1]) >> base & 3]


def stats(xs):
    m = sum(xs) / len(xs)
    return m, (sum(x * x for x in xs) / len(xs)) ** 0.5, max(abs(x) for x in xs)


def test_programs_fit_and_the_code_word():
    words = {p: len(program(p).words) for p in ("spw_tx", "spw_tx_yield", "spw_tc", "spw_tc_stamp")}
    assert words == {"spw_tx": 15, "spw_tx_yield": 19, "spw_tc": 32, "spw_tc_stamp": 30}, words
    #a null, the code and a null back to even parity, as spw_bits sends them
    for t in (0x00, 0x15, 0x3F, 0xC1, 0xFF):
        want = spw_bits(["null", ("time", t), "null"])[0][:30]
        got = spw_time.code_word(t)
        assert [(got >> i) & 1 for i in range(30)] == want and got >> 30 == 0, hex(t)


def test_code_leaves_on_the_deadline():
    #one chip, data words from the host as fast as the fifo takes them and a
    #code each second, the tick at a random phase against the data. the
    #code's first edge, strobe rising, is TX_LAT clocks after the deadline
    #every time, the data comes through around it, and between edges there
    #are 6 to 31 clocks: no bit faster than 10 mbit/s, no gap near the
    #850 ns disconnect
    rng = random.Random(5)
    gaps, spread = [], []
    for trial in range(24):
        c = node(rng.randrange(1 << 24))
        msg = [rng.randrange(256) for _ in range(rng.randrange(20, 60))]
        data = spw_tx_words(msg)
        secs = []
        t0 = c.tb0 + 300 + rng.randrange(400)
        for k in range(2):
            sec = ((t0 + k * 900) & 0xFFFFFF) << 8
            secs.append(sec)
        pushed = 0
        for n in range(5000):
            if data and c.push_tx(2, data[0]):
                data.pop(0)
            if pushed < 2 and not c.eng[1].tx and (c.out >> TICK & 1) == 0:
                for w in spw_time.words(secs[pushed], 0x20 + pushed):
                    assert c.push_tx(1, w)
                pushed += 1
            c.step()
        got, gap = spw_decode(c.trace, TX, TX + 1)
        codes = [g for g in got if isinstance(g, tuple)]
        assert codes == [("time", 0x20), ("time", 0x21)], got
        assert strip_nulls([g for g in got if not isinstance(g, tuple)]) == msg
        ed = edges(c)
        for sec in secs:
            d = ((sec >> 8) + LEAD - c.tb0) & 0xFFFFFF
            first = [n - d for n, v in ed if 0 <= n - d < 40][0]
            assert first == TX_LAT and dict(ed)[d + TX_LAT] == 0b10, (trial, first)
            #the null before it, its 8 bits spread to the deadline
            i = [n for n, v in ed].index(d + TX_LAT)
            spread += [b[0] - a[0] for a, b in zip(ed[i - 8:i], ed[i - 7:i + 1])]
        gaps += gap
    print(f"bits {min(gaps)} to {max(gaps)} clocks apart over {len(gaps)} bits, the null before"
          f" a code {min(spread)} to {max(spread)}")
    assert min(gaps) == 6 and max(gaps) <= 31 and min(spread) >= 6, (min(gaps), max(gaps), min(spread))


def pps_wave(t0, seconds):
    #the master's gps: a pulse a second at a fraction of a clock
    w = Waveform()
    for k in range(seconds + 1):
        w.edge(PPS, t0 + k * GAP, 1)
        w.edge(PPS, t0 + k * GAP + 60, 0)
    return w


def run_pair(cable, skew_clk, tb0, seconds, jitter, seed):
    #master a and slave b a cable apart each way, skew_clk and tb0 between
    #their clocks. each second both send a code from their tick, the master
    #at its pps, the slave where the mean of its offsets so far puts the
    #master's second. gives per second: two way offset and delay error, the
    #one way offset error with the path taken as the pads alone, and from the
    #second on the slave's tick less the master's, all ps
    si = silicon()
    pps_frac = random.Random(seed).random()
    w = pps_wave(200 + pps_frac, seconds)
    a, b = node(1000, w), node(1000 + tb0)
    wires = [Wire(a, b, cable, skew_clk, jitter, seed), Wire(b, a, cable, -skew_clk, jitter, seed + 1)]
    true = tb0 - skew_clk
    path = cable / PERIOD_PS
    nominal = PAD_PS / PERIOD_PS
    pps = Pps(si.dtc, si.trim)
    off, offs = None, []
    hits = 0
    rows = []
    for k in range(seconds):
        #the master's second: Q clocks after its pps's rising edge's stamp
        while a.host_read(0x8023) == hits or not a.host_read(0x8022) >> 8 & 1:
            step((a, b), wires)
        hits = a.host_read(0x8023)
        st = a.host_read(0x8020) | (a.host_read(0x8021) << 16)
        m = (((st >> 8) + Q) & 0xFFFFFF) << 8
        if off is None:
            #anywhere near the master's, for the first exchange
            s, code = (m + ((tb0 + 37) << 8)) & 0xFFFFFFFF, 0
        else:
            s, frac = place(m, off)
            on, code = pps.pick(frac)
            s = (s + (on << 8)) & 0xFFFFFFFF
        a.host_write(0x802F, 0)
        b.host_write(0x802F, code)
        for c, sec in ((a, m), (b, s)):
            for wd in spw_time.words(sec, k):
                assert c.push_tx(1, wd)
        ka, kb = len(a.dtc_edges), len(b.dtc_edges)
        ga, gb = [], []
        loop = None
        while len(ga) < 2 or len(gb) < 2 or loop is None:
            step((a, b), wires)
            for c, g in ((a, ga), (b, gb)):
                v = c.pop_rx(0)
                if v is not None:
                    g.append(v)
            if loop is None and len(b.dtc_edges) > kb and b.n * PERIOD_PS > b.dtc_edges[kb][0] + 10 * PERIOD_PS:
                loop = b.host_read(0x8028) | (b.host_read(0x8029) << 16)
                assert b.host_read(0x802A) >> 8 & 1
        assert ga[0] >> 24 == k and gb[0] >> 24 == k, (ga, gb)
        t1, t2 = spw_time.sent(m), gb[1]
        t3, t4 = spw_time.sent(s), ga[1]
        o, d = spw_time.two_way(t1, t2, t3, t4, si.fix, si.fix)
        one = spw_time.one_way(m, t2, nominal, si.fix)
        row = [(o - true) * PERIOD_PS, (d - path) * PERIOD_PS, (one - true) * PERIOD_PS, None]
        if off is not None:
            ea = next(ps for ps, lvl, _ in a.dtc_edges[ka:] if lvl)
            eb = next(ps for ps, lvl, _ in b.dtc_edges[kb:] if lvl)
            row[3] = eb + skew_clk * PERIOD_PS - ea
            pps.back(code, loop, si.fix)
        rows.append(row)
        offs.append(o)
        off = sum(offs) / len(offs)
    return rows


@functools.lru_cache(None)
def pair_runs(jitter=100.0, seconds=6):
    #20 cables of 1 to 100 ns on the pads, each with its own phase and
    #timebase between the clocks, jitter ps rms on every edge
    rng = random.Random(7)
    rows = []
    for i in range(20):
        cable = PAD_PS + rng.uniform(1000, 100000)
        rows += [(cable,) + tuple(r) for r in
                 run_pair(cable, rng.random(), rng.randrange(1, 1 << 22), seconds, jitter, 10 * i)]
    return rows


def test_one_way_and_two_way_offset():
    #single codes, no averaging. one way needs the path, which it takes as
    #the pads alone, so it is off by the cable; two way finds both
    for jitter, (lim_rms, lim_worst) in ((0.0, (80, 200)), (100.0, (150, 400))):
        rows = pair_runs(jitter, 6 if jitter else 3)
        two = stats([r[1] for r in rows])
        dly = stats([r[2] for r in rows])
        one = [r[3] for r in rows]
        b = stats([r[3] - (r[0] - PAD_PS) for r in rows])   #less the cable it did not know
        print(f"jitter {jitter:.0f} ps: two way offset {two[0]:+.0f} mean {two[1]:.0f} rms {two[2]:.0f}"
              f" worst ps, delay {dly[0]:+.0f} mean {dly[1]:.0f} rms ps; one way off by"
              f" {min(one) / 1000:.2f} to {max(one) / 1000:.2f} ns, and with the cable known"
              f" {b[0]:+.0f} mean {b[1]:.0f} rms ps, {len(rows)} codes each way")
        assert abs(two[0]) < 30 and two[1] < lim_rms and two[2] < lim_worst, two
        assert abs(dly[0]) < 30 and dly[1] < lim_rms, dly
        assert b[1] < 1.5 * lim_rms and min(one) > 900, (b, min(one))


def test_pulse_at_the_masters_second():
    #the slave's tick through the dtc at the master's second, from the
    #second second on, against the master's at code 0, as test_pps.py scores
    rows = [r for r in pair_runs() if r[4] is not None]
    allp = stats([r[4] for r in rows])
    print(f"slave's tick less the master's {allp[0]:+.0f} mean {allp[1]:.0f} rms"
          f" {allp[2]:.0f} worst ps over {len(rows)} seconds")
    assert abs(allp[0]) < 60 and allp[1] < 120 and allp[2] < 300, allp


def char_starts(trace, d, s):
    #each character on a pin trace and the clock its first bit went out on,
    #framed from the first bit as spw_decode does
    bits, when, prev = [], [], 0
    for n, v in enumerate(trace):
        if ((v >> d) ^ (v >> s)) & 1 != prev:
            bits.append((v >> d) & 1)
            when.append(n - 1)
            prev ^= 1
    out, k = [], 0
    while k + 4 <= len(bits):
        f = bits[k + 1]
        body = bits[k + 2:k + (4 if f else 10)]
        out.append((when[k], tuple(body) if f else sum(b << i for i, b in enumerate(body))))
        k += 2 + len(body)
    return out


def test_stock_time_codes_wander():
    #the link layer as it stands: the host hands spw_ltx a code at the
    #second (SpwLinkHost.times) and it goes out ahead of fcts and data but
    #behind the word already going and what the fifo holds. idle, and with
    #a packet always queued
    from test_spw_link import Bench
    rng = random.Random(9)
    spread = {}
    for busy in (False, True):
        b = Bench()
        assert b.run(4000, b.both_run)
        late = []
        for k in range(30):
            if busy:
                b.host.queue = list(range(1, 200))
            b.run(rng.randrange(300, 400))
            sec = b.chip.n
            b.host.times.append(k)
            b.run(400)
            ch = char_starts(b.chip.trace, 4, 5)
            esc = [n for (n, c), (_, t) in zip(ch, ch[1:]) if c == (1, 1) and t == k and n >= sec]
            late.append(esc[0] - sec)
        assert ("time", 29) in b.ref.got and b.both_run()
        spread[busy] = (min(late), max(late))
    (a, z), (c, w) = spread[False], spread[True]
    print(f"stock codes leave {a} to {z} clocks after the second idle, {c} to {w} with data:"
          f" {(z - a) / 6:.1f} and {(w - c) / 6:.1f} bit periods of wander")
    assert (z - a) / 6 > 6 and (w - c) / 6 > 10, spread
