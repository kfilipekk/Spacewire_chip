#a two antenna interferometer on the model: programs/aoa_phase.pasm on tdc
#channels 1 and 2 and freq_count on channel 1 at once, through the leo pass
#of the doppler test and its mirror. one lo takes both antennas to a 1 mhz
#if, so antenna b's if lags a's by the rf phase. the east antenna is a, on
#pin 0, the west b, on pin 1, half a wavelength apart, and each if edge
#has 150 ps of jitter. stamps are per tap corrected as on silicon

import functools
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
import interferometer as ifm  # noqa: E402
from iss import PERIOD_PS, Chip, Waveform  # noqa: E402
from test_programs import leo_doppler, load  # noqa: E402
from test_timing import CAL, FIX  # noqa: E402

CLOCK, F_IF = 60e6, 1e6
A, B = 0, 1
GATE = 1000          #if cycles a doppler reading, 1 ms
READ = 300           #clocks between the host's reads, 5 us of spi
JITTER = 150         #ps rms an edge
TCA = 4.7            #s, off the snapshot grid
TIMES = [-300 + 60 * k for k in range(11)]
EW, NS = (1.0, 0.0, 0.0), (0.0, 1.0, 0.0)
D_LAMBDA = 0.5       #1.03 m at 145.825 mhz


def antennas(f, lag, cycles, jitter, seed, t0=40.3):
    #two if square waves of f cycles a clock, b lag clocks behind a, every
    #edge jittered by gaussian jitter clocks
    rng = random.Random(seed)
    w = Waveform()
    for n in range(cycles):
        t = t0 + n / f
        for pin, d in ((A, 0.0), (B, lag)):
            w.edge(pin, t + d + rng.gauss(0, jitter), 1)
            w.edge(pin, t + d + 0.5 / f + rng.gauss(0, jitter), 0)
    return w


def snapshot(dop, phi, gate=GATE, jitter=JITTER, seed=1):
    #the chip on one moment of a pass: the if frequency from freq_count, and
    #the aoa words the host reads in the same gate. hz and clocks
    f = (F_IF + dop) / CLOCK
    lag = phi / (2 * math.pi) / f
    chip = Chip(antennas(f, lag, gate + 40, jitter / PERIOD_PS, seed))
    chip.tdc_pin[1:] = [A, B]
    chip.cal = CAL
    load(chip, 0, "freq_count", in_base=A)
    load(chip, 1, "aoa_phase")
    chip.push_tx(0, gate - 1)
    stamps, offs = [], []
    for n in range(int((gate + 20) / f) + 40):
        chip.step()
        v = chip.pop_rx(0)
        if v is not None:
            stamps.append(v)
        if n % READ == 0:
            v = chip.pop_rx(1)
            if v is not None:
                offs.append(ifm.offset(v, FIX))
    f_meas = gate / (((stamps[1] - stamps[0]) & 0xFFFFFFFF) / 256)
    return f_meas * CLOCK - F_IF, offs, 1 / f_meas


def truth(t, s, base=EW):
    d, u = ifm.leo(t, TCA, 60.0, s)
    return d, 2 * math.pi * D_LAMBDA * sum(a * b for a, b in zip(u, base)), u


@functools.lru_cache(None)
def run_pass(s, base=EW, times=tuple(TIMES)):
    #per snapshot: true doppler, phase and direction, then the chip's
    #doppler and phase, the period from its own doppler
    out = []
    for k, t in enumerate(times):
        d, phi, u = truth(t, s, base)
        dop, offs, period = snapshot(d, phi, seed=k)
        out.append((t, d, phi, u, dop, ifm.phase(offs, period), offs, period))
    return out


def test_pass_is_the_doppler_tests():
    for t in (-300, -61.5, 0, 17, 300):
        for s in (1, -1):
            assert abs(ifm.leo(t, 0.0, 60.0, s)[0] - leo_doppler(t)) < 1e-6


def test_wrap_and_phasor_mean():
    T = 60.0
    assert ifm.wrap(59.0, T) == -1.0 and ifm.wrap(1.0, T) == 1.0
    #either side of a whole period, at broadside, the mean is near 0
    offs = [59.9, 0.1 + T, 59.95, 60.02]
    assert abs(ifm.phase(offs, T)) < 0.01
    assert abs(ifm.phase([29.9, 30.1 - T], T)) > 3.1  #and half a turn is half a turn


def test_mirrored_passes():
    #the same doppler, to the bit, and opposite phases: doppler alone fits
    #both and phase picks the side
    east, west = run_pass(1), run_pass(-1)
    for e, w in zip(east, west):
        assert e[1] == w[1] and e[4] == w[4]
        assert abs(e[4] - e[1]) < 1.0, (e[4], e[1])
        assert abs(e[2] + w[2]) < 1e-12 and e[2] > 0
        assert e[5] > 0 > w[5]
    for run, s in ((east, 1), (west, -1)):
        times = [r[0] for r in run]
        tca, el = ifm.fit_pass(times, [r[4] for r in run])
        assert abs(tca - TCA) < 0.05 and abs(el - 60) < 0.05, (tca, el)
        got, res = ifm.side(times, [r[5] for r in run], tca, el, EW, D_LAMBDA)
        assert got == s and res[s] < 0.01 and res[-s] > 0.5, res


def test_angle_and_bearing_through_the_pass():
    #a phase is to 0.01 degrees of if, the angle to the baseline to about
    #the same, and the bearing on the doppler track to a few hundredths
    worst = [0.0] * 4
    for s in (1, -1):
        run = run_pass(s)
        tca, el = ifm.fit_pass([r[0] for r in run], [r[4] for r in run])
        for t, d, phi, u, dop, got, offs, period in run:
            assert len(offs) > 150
            worst[0] = max(worst[0], abs(math.degrees(got - phi)))
            true_ang = math.degrees(math.acos(u[0]))
            worst[1] = max(worst[1], abs(ifm.angle(got, D_LAMBDA) - true_ang))
            az, e = ifm.bearing(t, got, tca, el, s, EW, D_LAMBDA)
            taz, tel = ifm.az_el(u)
            worst[2] = max(worst[2], abs((az - taz + 180) % 360 - 180))
            worst[3] = max(worst[3], abs(e - tel))
    print("worst phase %.4f, angle %.4f, az %.4f, el %.4f degrees" % tuple(worst))
    assert worst[0] < 0.02 and worst[1] < 0.02
    assert worst[2] < 0.1 and worst[3] < 0.1


def test_broadside_crossing():
    #a north south baseline: the phase runs through 0 at closest approach,
    #where offsets come either side of a whole if period. as phasors it
    #runs straight through, a plain mean of them in the period would jump
    #half a turn. then 5 ns an edge, the noise of a 27 db signal to noise
    #in the if filter, still about 0.2 degrees over 200 offsets
    times = (TCA - 2, TCA - 1, TCA, TCA + 1, TCA + 2)
    run = run_pass(1, NS, times)
    prev = None
    for t, d, phi, u, dop, got, offs, period in run:
        assert abs(math.degrees(got - phi)) < 0.02, (t, got, phi)
        if prev is not None:
            assert got > prev
        prev = got
    t, d, phi, u, dop, got, offs, period = run[2]
    assert abs(math.degrees(phi)) < 0.01
    plain = sum(o % period for o in offs) / len(offs) / period * 360
    assert 20 < plain < 340, plain
    d, offs, period = snapshot(d, phi, jitter=5000, seed=99)
    got = ifm.phase(offs, period)
    print("broadside, 5 ns an edge: %.3f degrees" % math.degrees(got))
    assert abs(math.degrees(got)) < 0.8
