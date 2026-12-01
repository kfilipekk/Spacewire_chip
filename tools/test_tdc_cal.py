#per tap calibration against a made up line: uneven taps, ring edges at
#random phase, codes and stamps as the rtl makes them

import bisect
import os
import random
import sys

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
from tdc_cal import TdcCal, code_of, collect  # noqa: E402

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
