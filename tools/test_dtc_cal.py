#uo[2]'s dtc on the model: the host's stage weights through the loop back,
#the skew pulse, and every code timed on channel 1

import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
from dtc_cal import measure, skew  # noqa: E402
from iss import DTC_UNIT, INV_PS, M32, PERIOD_PS, SRC_DTC, TAP_PS, Chip, dtc_ps  # noqa: E402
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
Y = 20 * 256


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


def sweep(codes):
    #channel 1 on the loop back and the code moved on after every edge: the
    #model once each code has made an edge
    chip = Chip()
    chip.dtc, chip.tdc_pin[1] = codes[0], SRC_DTC
    load(chip, 0, SWEEP, set_base=4)
    chip.push_tx(0, Y)
    n = 0
    while len(chip.dtc_edges) < len(codes) or n < 30:
        chip.step()
        k = len(chip.dtc_edges)
        if k < len(codes):
            chip.dtc = codes[k]
        n = n + 1 if k >= len(codes) else 0
    return chip


def landings(chip):
    #each edge as (code, its delay after the clock it left on), in clocks
    #from the channel 1 stamps
    hits = [h for n in sorted(chip.tdc_hits) for h in chip.tdc_hits[n] if h[0] == 1]
    out = []
    for (ps, lvl, code), (_, rise, val, _) in zip(chip.dtc_edges, hits):
        assert rise == lvl
        left = (ps - dtc_ps(code)) // PERIOD_PS
        at = ((val - (chip.tb0 << 8)) & M32) / 256
        out.append((code, at - left))
    return out


def climb(got):
    #the delay climbs with the code, a unit a step over code 0's, to a tap
    zero = [d for c, d in got if c == 0]
    assert zero
    base = sum(zero) / len(zero)
    err = 0
    for c, d in got:
        err = max(err, abs((d - base) * PERIOD_PS - c * UNIT_PS))
    assert err < TAP_PS, err
    by = sorted(got)
    for (c0, d0), (c1, d1) in zip(by, by[1:]):
        assert d1 >= d0, (c0, d0, c1, d1)
    return err


def test_every_code_climbs():
    codes = list(range(128))
    got = landings(sweep(codes))[:len(codes)]
    assert sorted(c for c, _ in got) == codes
    print("worst %.0f ps off code x unit" % climb(got))
