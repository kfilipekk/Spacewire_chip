#a spacewire margin schmoo on the model: two engines send the same
#characters with spw_tx_at, data from the first on uo[2] through the dtc and
#strobe from the second, started k clocks apart, so the skew between them
#is set in whole clocks and calibrated dtc units both ways (host/schmoo.py).
#a receiver with a setup and hold window and jitter (spw_ref.Window) takes
#them, and the sweep finds where it breaks

import os
import random
import sys

sys.path.insert(0, os.path.dirname(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
from dtc_cal import measure  # noqa: E402
from iss import DTC_UNIT, INV_PS, PERIOD_PS, TAP_PS, Chip  # noqa: E402
from schmoo import search  # noqa: E402
from spw_ref import Window  # noqa: E402
from tdc_cal import TdcCal  # noqa: E402
from test_dtc_cal import Host  # noqa: E402
from test_pps import ring_codes  # noqa: E402
from test_programs import load, spw_tx_words  # noqa: E402

BIT = 6                    #clocks a bit, 10 mbit/s
D, S = 4, 7                #data from engine 0's pair on 4, strobe from engine 1's on 6
UNIT_PS = DTC_UNIT * INV_PS
#the receiver: setup and hold of its flop, its clock's delay inside, and
#jitter on every edge. data has to sit still from 0.9 to 1.9 ns after an
#edge of d xor s
SETUP, HOLD, CLK, JITTER = 600, 400, 1500, 60


def calibrate():
    #the dtc's weights from the eight bursts, per tap corrected
    codes = ring_codes(TAP_PS)
    tc = TdcCal(codes, clock_hz=1e12 / PERIOD_PS)
    chip = Chip()
    chip.cal = max(codes)
    h = Host(chip)
    return measure(h.read, h.write, ps=lambda code, rise: tc.ps(code))


def message(n, seed=2):
    rng = random.Random(seed)
    return [rng.randrange(256) for _ in range(n)]


def send(code, k, chars, start=40):
    #both engines on the same words, the second k clocks after the first, the
    #dtc on code. gives data (uo[2], through the dtc) and strobe (pin 7) as
    #[(ps, level)], each bit sent as (ps, the line that moved, d or s, data)
    #off the first engine's own pair, and where both have sent every bit
    chip = Chip()
    chip.dtc = code
    for e, base in ((0, 4), (1, 6)):
        load(chip, e, "spw_tx_at", out_base=base, out_count=2, lc_out=True, lc_diff=True,
             nco_inc=(1 << 32) // BIT)
    t0 = start + max(0, -k)
    chip.push_tx(0, t0 << 8)
    chip.push_tx(1, (t0 + k) << 8)
    words = [spw_tx_words(chars), spw_tx_words(chars)]
    strobe, sent = [], []
    clocks = t0 + abs(k) + BIT * 12 * (len(chars) + 4)
    for _ in range(clocks):
        for e in (0, 1):
            if words[e] and chip.push_tx(e, words[e][0]):
                words[e].pop(0)
        was = chip.out
        chip.step()
        ch = was ^ chip.out
        t = chip.n * PERIOD_PS
        if ch >> S & 1:
            strobe.append((t, chip.out >> S & 1))
        if ch >> D & 3:
            sent.append((t, "d" if ch >> D & 1 else "s", chip.out >> D & 1))
    end = (clocks - abs(k) - 2 * BIT) * PERIOD_PS
    return [(t, lvl) for t, lvl, _ in chip.dtc_edges], strobe, sent, end


class Bench:
    #the receiver on the chip's lines, error rates per setting
    def __init__(self, chars, rx, draws=4):
        self.chars, self.rx, self.draws = chars, rx, draws
        self.runs = {}

    def run(self, k, code):
        #per bit: sent, and the errors over the draws of jitter
        if (k, code) not in self.runs:
            d, s, sent, end = send(code, k, self.chars)
            n = sum(1 for t, _, _ in sent if t < end)
            want = [lvl for _, _, lvl in sent[:n]]
            bad = [0] * n
            for _ in range(self.draws):
                got = self.rx.bits(d, s)
                for i in range(n):
                    bad[i] += got[i] != want[i]
            kind = [line for _, line, _ in sent[:n]]
            self.runs[(k, code)] = kind, bad
        return self.runs[(k, code)]

    def rate(self, at_risk):
        #errors over the bits at_risk(kind, i) picks
        def f(k, code):
            kind, bad = self.run(k, code)
            idx = [i for i in range(1, len(kind) - 1) if at_risk(kind, i)]
            return sum(bad[i] for i in idx) / (len(idx) * self.draws)
        return f

    def ber(self, k, code):
        kind, bad = self.run(k, code)
        return sum(bad) / (len(bad) * self.draws)


#strobe late: a bit clocked by strobe with data moving at the next one, its
#hold. data late by over a bit: strobe's next edge comes first and clocks
#the bit data moved for, its setup
HOLD_RISK = lambda kind, i: kind[i] == "s" and kind[i + 1] == "d"
SETUP_RISK = lambda kind, i: kind[i] == "d" and kind[i + 1] == "s"


def test_schmoo_finds_the_window():
    #three receivers, data to sit still over [clk - setup, clk + hold]
    #after an edge of d xor s. strobe late breaks a bit less the far end of
    #that, data late a bit and its near end
    cal = calibrate()
    bit = BIT * PERIOD_PS
    for setup, hold, clk in ((SETUP, HOLD, CLK), (300, 900, 2500), (1000, 200, 1200)):
        bench = Bench(message(30), Window(setup, hold, clk, JITTER, seed=clk))
        late, _ = search(cal, bench.rate(HOLD_RISK), 0, 1)
        early, _ = search(cal, bench.rate(SETUP_RISK), 0, -1)
        a, b = -early - bit, bit - late
        print(f"window {clk - setup} to {clk + hold} ps: strobe late breaks at {late / 1000:.3f} ns,"
              f" data late at {-early / 1000:.3f}, found {a:.0f} to {b:.0f} ps")
        assert abs(a - (clk - setup)) < UNIT_PS, a
        assert abs(b - (clk + hold)) < UNIT_PS, b
