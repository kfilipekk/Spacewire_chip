#uo[2]'s dtc on the model: the host's stage weights through the loop back,
#the skew pulse, and edges at deadlines with a fraction

import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
from dtc_cal import measure, skew  # noqa: E402
from iss import (DTC_UNIT, INV_PS, M32, PERIOD_PS, SRC_DTC, TAP_PS, Chip,  # noqa: E402
                 dtc_frac, dtc_ps)
from test_iss import load  # noqa: E402

UNIT_PS = DTC_UNIT * INV_PS
UNITS = round(PERIOD_PS / UNIT_PS)  #units a clock in the sims, 62
GAP = 32  #clocks between host accesses, roughly what spi takes

#pin 4 at a deadline that steps on by y each edge, both edges stamped on
#channel 1, which loops the dtc back
SWEEP = """
.program dtc_sweep
    set stsel, 33
    set edge, 3
    pull block
    mov y, osr
    mov x, tb
.wrap_target
    add x, y
    mov t, x
    wait time
    set pins, 1
    wait stamp
    mov isr, stamp
    add x, y
    mov t, x
    wait time
    set pins, 0
    wait stamp
    mov isr, stamp
.wrap
"""
STEP = 2  #the fraction added each edge, 1/256 of a clock
Y = 20 * 256 + STEP
EDGES = 128


class Host:
    #the host's reads and writes on the model, a few clocks each
    def __init__(self, chip):
        self.chip = chip

    def write(self, addr, words):
        for i, w in enumerate(words):
            self.chip.host_write(addr + i, w)
            self.chip.step()
        self.chip.run(GAP)

    def read(self, addr, n):
        self.chip.run(GAP)
        return [self.chip.host_read(addr + i) for i in range(n)]


def test_weights_and_codes():
    chip = Chip()
    h = Host(chip)
    cal = measure(h.read, h.write)
    print("base %.0f ps, weights %s" % (cal.base, ", ".join("%.0f" % w for w in cal.w)))
    #code 0's delay to within a tap, each stage to within a tap
    assert abs(cal.base - dtc_ps(0)) < TAP_PS
    for k, w in enumerate(cal.w):
        assert abs(w - UNIT_PS * (1 << k)) < TAP_PS, (k, w)
    #the code for a delay is within half a unit and the weights' error
    for want in (1000, 5000, 16666, 30000):
        got = UNIT_PS * cal.best(want)
        assert abs(got - want) < UNIT_PS / 2 + TAP_PS, (want, got)


def test_skew_from_the_pulse():
    #the model's lines are alike, so the same pulse is the same stamp
    chip = Chip()
    h = Host(chip)
    assert skew(h.read, h.write) == [0.0, 0.0, 0.0]
    #it left on a clock edge, a clock of taps before the sample
    assert chip.tdc_last[0][2] == PERIOD_PS // TAP_PS


def sweep(units, edges=EDGES):
    #frac on and channel 1 on the loop back: the model after edges edges
    chip = Chip()
    chip.dtc, chip.frac, chip.tdc_pin[1] = units, True, SRC_DTC
    load(chip, 0, SWEEP, set_base=4)
    chip.push_tx(0, Y)
    n = 0
    while len(chip.dtc_edges) < edges or n < 30:
        chip.step()
        n = n + 1 if len(chip.dtc_edges) >= edges else 0
    return chip


def landings(chip, edges=EDGES):
    #each edge as (fraction of t, code, its delay after the clock it left
    #on, it less t), times in clocks from the channel 1 stamps
    hits = [h for n in sorted(chip.tdc_hits) for h in chip.tdc_hits[n] if h[0] == 1]
    out = []
    for i, ((ps, lvl, code), (_, rise, val, _)) in enumerate(zip(chip.dtc_edges, hits)):
        assert rise == lvl
        left = (ps - dtc_ps(code)) // PERIOD_PS
        f = (i + 1) * STEP & 255
        #wait time passes on the clock tb reaches t, a whole one sooner for
        #no fraction, and the pin leaves 3 clocks on
        t = left - 3 - (f > 0) + f / 256
        at = ((val - (chip.tb0 << 8)) & M32) / 256
        out.append((f, code, at - left, at - t))
    assert len(out) >= edges
    return out[:edges]


def climb(got):
    #units at 127 make every code from 1 up: the delay climbs with the code
    assert [c for _, c, _, _ in got] == [dtc_frac(f, 127) for f, _, _, _ in got]
    by = sorted((c, d) for _, c, d, _ in got)
    assert by[0][0] == 1 and by[-1][0] == 127
    for (c0, d0), (c1, d1) in zip(by, by[1:]):
        assert d1 >= d0, (c0, d0, c1, d1)
    span = (by[-1][1] - by[0][1]) * PERIOD_PS
    assert abs(span - 126 * UNIT_PS) < TAP_PS, span


def lands(got):
    #units a clock right, every edge lands the same time after its t: the
    #lead and 4 clocks, within the scaling's 3/4 unit, half a unit of code
    #and a tap either way
    late = [d * PERIOD_PS for _, _, _, d in got]
    assert max(late) - min(late) < 2 * (0.75 * UNIT_PS + UNIT_PS / 2 + TAP_PS)
    mid = (max(late) + min(late)) / 2
    assert abs(mid - 4 * PERIOD_PS - dtc_ps(0)) < UNIT_PS + TAP_PS
    return min(late), max(late)


def test_codes_follow_the_fraction():
    climb(landings(sweep(127)))


def test_fraction_lands_on_the_deadline():
    print("edge after t: %.0f to %.0f ps" % lands(landings(sweep(UNITS))))
