#one circular orbit pass shared by the gps/aoa/pass tests and plots.
#holds what those files duplicated: the pass geometry, doppler and phase,
#and the short run chip setup. numbers match test_programs and
#host/interferometer exactly; tests assert they agree to 1e-6.
#snap merges test_gps and test_pass line by line: only the tdc pins and
#the cal differ, so they are parameters and everything else is shared.

import math

from iss import Chip  # noqa: E402
from test_programs import program  # noqa: E402

#earth, orbit and carrier, as test_programs and interferometer use them
RE, MU, C = 6371e3, 3.986e14, 299792458.0
CARRIER, ALT = 145.825e6, 420e3
#baseline east and spacing in wavelengths, both passes use these
EW = (1.0, 0.0, 0.0)
D_LAMBDA = 0.5

PROGS = {}


def leo_doppler(t, carrier=CARRIER, alt=ALT, max_el=60.0):
    #a circular orbit passing a ground station, the pass centred on t = 0:
    #doppler from the range rate. alt in m, max elevation in degrees
    re_, mu, c = 6371e3, 3.986e14, 299792458.0
    rs = re_ + alt
    w = math.sqrt(mu / rs ** 3)
    #cross track angle that gives max_el at closest approach
    el = math.radians(max_el)
    lam = math.acos(re_ * math.cos(el) / rs) - el  #earth central angle

    def pos(tt):
        a = w * tt
        return (rs * math.sin(a), rs * math.cos(a) * math.sin(lam), rs * math.cos(a) * math.cos(lam))
    g = (0.0, 0.0, re_)

    def rng(tt):
        p = pos(tt)
        return math.dist(p, g)
    h = 1e-3
    rate = (rng(t + h) - rng(t - h)) / (2 * h)
    return -carrier * rate / c


def leo(t, tca=0.0, max_el=60.0, side=1, alt=ALT, carrier=CARRIER):
    #a circular orbit going north over the station, closest at tca with
    #elevation max_el, side 1 east of it and -1 west. doppler in hz and the
    #unit vector to it, east north up. same pass as leo_doppler
    rs = RE + alt
    w = math.sqrt(MU / rs ** 3)
    el = math.radians(max_el)
    lam = math.acos(RE * math.cos(el) / rs) - el  #earth central angle

    def rel(tt):
        a = w * (tt - tca)
        return (side * rs * math.cos(a) * math.sin(lam), rs * math.sin(a),
                rs * math.cos(a) * math.cos(lam) - RE)
    h = 1e-3
    rate = (math.hypot(*rel(t + h)) - math.hypot(*rel(t - h))) / (2 * h)
    v = rel(t)
    r = math.hypot(*v)
    return -carrier * rate / C, tuple(c / r for c in v)


def doppler(u, tca, max_el=60.0, side=1, alt=ALT, carrier=CARRIER):
    #doppler in hz at utc u for a pass with closest approach tca
    return leo(u, tca, max_el, side, alt, carrier)[0]


def phase(t, tca, max_el, side, base=EW, d_lambda=D_LAMBDA, alt=ALT, carrier=CARRIER):
    #rf phase west behind east at utc t
    d, v = leo(t, tca, max_el, side, alt, carrier)
    return 2 * math.pi * d_lambda * sum(a * b for a, b in zip(v, base))


def truth(t, s, base, tca, max_el=60.0, d_lambda=D_LAMBDA, alt=ALT, carrier=CARRIER):
    #per snapshot truth: doppler, phase and direction
    d, u = leo(t, tca, max_el, s, alt, carrier)
    return d, 2 * math.pi * d_lambda * sum(a * b for a, b in zip(u, base)), u


def snap(wave, tb0, engines, pins=None, cal=None):
    #a short run with the timebase where the crystal has it. pins is one
    #pin for tdc channel 1 or a list for channels 1 on, cal a tdc cal
    chip = Chip(wave)
    chip.tb0 = tb0
    #test_gps sets one pin, test_pass a pair plus a cal
    if pins is not None:
        if isinstance(pins, (list, tuple)):
            chip.tdc_pin[1:] = list(pins)
        else:
            chip.tdc_pin[1] = pins
    if cal is not None:
        chip.cal = cal
    for e, name, cfg in engines:
        p = PROGS.setdefault(name, program(name))
        chip.load(e, p.words)
        c = p.config()
        c.update(cfg)
        chip.config(e, **c)
        chip.start(e)
    return chip


def rms(v):
    return math.sqrt(sum(x * x for x in v) / len(v))


def angle(a, b):
    return abs((a - b + 180) % 360 - 180)


def zero(ts, ds):
    #where the curve crosses zero going down, a quintic through the three
    #points each side
    k = next(i for i in range(len(ds) - 1) if ds[i] > 0 >= ds[i + 1])
    px, py = ts[k - 2:k + 4], ds[k - 2:k + 4]

    def p(t):
        s = 0.0
        for i in range(6):
            v = py[i]
            for m in range(6):
                if m != i:
                    v *= (t - px[m]) / (px[i] - px[m])
            s += v
        return s
    a, b = ts[k], ts[k + 1]
    for _ in range(60):
        m = (a + b) / 2
        a, b = (m, b) if p(m) > 0 else (a, m)
    return (a + b) / 2
