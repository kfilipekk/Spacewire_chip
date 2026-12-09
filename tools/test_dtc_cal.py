#uo[2]'s dtc on the model: the host's stage weights through the loop back,
#the skew pulse, every code timed on channel 1, and engine 0's edges at its
#deadline's fraction with auto on

import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
from dtc_cal import auto, measure, skew  # noqa: E402
from iss import DTC_UNIT, INV_PS, M32, PERIOD_PS, SRC_DTC, TAP_PS, Chip, dtc_frac, dtc_ps  # noqa: E402
from pasm import assemble  # noqa: E402
from test_iss import load  # noqa: E402

UNIT_PS = DTC_UNIT * INV_PS
UNITS = round(PERIOD_PS / UNIT_PS)  #units a clock in the sims, 93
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
    for want in (1000, 5000, 16666, 30000, 45000):
        got = UNIT_PS * cal.best(want)
        assert abs(got - want) < UNIT_PS / 2 + TAP_PS, (want, got)
    assert abs(cal.units() - PERIOD_PS / UNIT_PS) < 1, cal.units()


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
    codes = list(range(256))
    got = landings(sweep(codes))[:len(codes)]
    assert sorted(c for c, _ in got) == codes
    print("worst %.0f ps off code x unit" % climb(got))


def test_frac_codes():
    #a whole t is a whole clock, a fraction its share rounded
    assert dtc_frac(0, 93) == 93
    assert dtc_frac(128, 93) == 47
    assert dtc_frac(255, 255) == 254
    assert all(dtc_frac(f, 255) <= 255 for f in range(256))
    assert [dtc_frac(f, 0) for f in (0, 1, 255)] == [0, 0, 0]


FRAC = open(os.path.join(os.path.dirname(__file__), "..", "programs", "frac_clock.pasm")).read()
LAT = 4  #clocks from t to its edge, as wait time, set and the pin registers take


def frac_clock(half, clocks, on=True, cal=None):
    #programs/frac_clock with a half period of half 24.8 clocks: each edge
    #against its deadline, ps late after LAT clocks and the lead. the units
    #a clock measured, or cal
    chip = Chip()
    h = Host(chip)
    if on:
        auto(h.write, cal or measure(h.read, h.write).units())
    start = chip.n
    load(chip, 0, FRAC, set_base=4)
    chip.push_tx(0, half)
    ts, k = [], len(chip.dtc_edges)
    for _ in range(clocks):
        t = chip.eng[0].t
        chip.step()
        if chip.eng[0].t != t:
            ts.append(chip.eng[0].t)
    #the first t is tb itself, every one after it a deadline
    late = []
    for (ps, lvl, code), t in zip(chip.dtc_edges[k:], ts[1:]):
        late.append(ps - ((t / 256 - chip.tb0 + LAT) * PERIOD_PS + dtc_ps(0)))
    assert len(late) > clocks * 256 // half // 2, (len(late), start)
    return late


def rms(xs):
    return (sum(x * x for x in xs) / len(xs)) ** 0.5


def jitter(xs):
    #rms about the mean, the edges' spread
    m = sum(xs) / len(xs)
    return rms([x - m for x in xs])


def test_frac_clock_lands_at_t():
    #7.3 clocks a half period, the units a clock from the weights. with
    #auto each edge is its deadline to half a unit of rounding and the
    #units a clock's rounding across a clock, without it the clock grid's
    #error, up to a clock and about a third of one rms
    half = round(7.3 * 256)
    on = frac_clock(half, 1500)
    off = frac_clock(half, 1500, on=False)
    print("jitter on %.0f ps, off %.0f ps, worst on %.0f ps over %d edges" % (
        jitter(on), jitter(off), max(map(abs, on)), len(on)))
    assert max(map(abs, on)) < 1.5 * UNIT_PS, on
    assert rms(on) < UNIT_PS / 2
    #off, each edge waits for the next clock: a clock over root 12
    assert abs(jitter(off) - PERIOD_PS / 12 ** 0.5) < PERIOD_PS / 20


def test_frac_clock_every_fraction():
    #a half period of 4 clocks and 1/256: each fraction once, 0 to 255,
    #with the nearest units a clock within a unit
    half = 4 * 256 + 1
    late = frac_clock(half, 256 * 9 + 40, cal=UNITS)
    assert len(late) >= 256
    assert max(map(abs, late)) < UNIT_PS, max(map(abs, late))
