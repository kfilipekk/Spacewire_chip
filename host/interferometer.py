#a two antenna phase interferometer from programs/aoa_phase.pasm, and the
#doppler curve it breaks the mirror of. one lo takes both antennas to the
#same if, so the rf phase between them, 2 pi d cos(angle to the baseline)
#over lambda, is the if's phase between them, a time of phase over 2 pi if
#periods. a lo below the carrier keeps its sign, one above flips it.
#
#doppler gives a pass's time of closest approach and how close, but a pass
#east of the station and its mirror west make the same range, so the same
#curve. an east west baseline's phase has opposite signs on the two, and
#with it the track and a bearing a point. plain python

import math

C = 299792458.0
RE, MU = 6371e3, 3.986e14


def unpack(w):
    #time in 1/256 clock, channel 2 and channel 1 stamps' low bytes
    return w >> 16, (w >> 8) & 0xFF, w & 0xFF


def offset(w, fix=None):
    #clocks from the antenna a rise to the antenna b rise. fix(stamp) is a
    #per tap correction from tdc_cal, which reads only the low byte
    d, b, a = unpack(w)
    t = d / 256
    if fix:
        t += fix(b) - fix(a)
    return t


def wrap(x, period):
    #signed, into -period/2 to period/2
    return (x + period / 2) % period - period / 2


def phase(offsets, period):
    #b behind a as a mean phase, -pi to pi. each offset is a phasor round
    #the if period, so offsets either side of a whole period, at broadside,
    #average to near 0 and not half a turn, and the window the program
    #takes them in, a few clocks to a period and a few, does not matter
    s = sum(math.sin(2 * math.pi * o / period) for o in offsets)
    c = sum(math.cos(2 * math.pi * o / period) for o in offsets)
    return math.atan2(s, c)


def cos_angle(phi, d_lambda):
    #cos of the angle to the baseline, a to b, from the phase
    return phi / (2 * math.pi * d_lambda)


def angle(phi, d_lambda):
    #degrees from the baseline
    return math.degrees(math.acos(max(-1.0, min(1.0, cos_angle(phi, d_lambda)))))


def leo(t, tca=0.0, max_el=60.0, side=1, alt=420e3, carrier=145.825e6):
    #a circular orbit going north over the station, closest at tca with
    #elevation max_el, side 1 east of it and -1 west. doppler in hz and the
    #unit vector to it, east north up. the pass of tools/test_programs.py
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


def predict(t, tca, max_el, side, base, d_lambda, **kw):
    #the phase a baseline (unit vector, east north up) sees
    u = leo(t, tca, max_el, side, **kw)[1]
    return 2 * math.pi * d_lambda * sum(a * b for a, b in zip(u, base))


def fit_pass(times, dop, **kw):
    #tca and max elevation from doppler, gauss newton from where it crosses
    #zero. the same for either side
    k = next(i for i in range(len(dop) - 1) if dop[i] > 0 >= dop[i + 1])
    p = [times[k] + (times[k + 1] - times[k]) * dop[k] / (dop[k] - dop[k + 1]), 45.0]
    model = lambda q: [leo(t, q[0], q[1], **kw)[0] for t in times]
    for _ in range(30):
        f0 = model(p)
        r = [m - f for m, f in zip(dop, f0)]
        jac = []
        for i, h in ((0, 1e-3), (1, 1e-4)):
            q = list(p)
            q[i] += h
            jac.append([(a - b) / h for a, b in zip(model(q), f0)])
        a11 = sum(x * x for x in jac[0])
        a12 = sum(x * y for x, y in zip(*jac))
        a22 = sum(y * y for y in jac[1])
        g1 = sum(x * e for x, e in zip(jac[0], r))
        g2 = sum(y * e for y, e in zip(jac[1], r))
        det = a11 * a22 - a12 * a12
        dt, de = (a22 * g1 - a12 * g2) / det, (a11 * g2 - a12 * g1) / det
        p = [p[0] + dt, min(89.9, max(1.0, p[1] + de))]
        if abs(dt) < 1e-6 and abs(de) < 1e-7:
            break
    return p[0], p[1]


def side(times, phis, tca, max_el, base, d_lambda, **kw):
    #east (1) or west (-1): the track whose phases are nearer the measured,
    #and the rms of each in radians
    res = {}
    for s in (1, -1):
        e = [wrap(p - predict(t, tca, max_el, s, base, d_lambda, **kw), 2 * math.pi)
             for t, p in zip(times, phis)]
        res[s] = math.sqrt(sum(x * x for x in e) / len(e))
    return (1 if res[1] < res[-1] else -1), res


def bearing(t, phi, tca, max_el, s, base, d_lambda, **kw):
    #azimuth and elevation in degrees: the point on the phase's cone round
    #the baseline nearest the direction the doppler track gives
    u = leo(t, tca, max_el, s, **kw)[1]
    c = max(-1.0, min(1.0, cos_angle(phi, d_lambda)))
    ub = sum(a * b for a, b in zip(u, base))
    perp = [a - ub * b for a, b in zip(u, base)]
    n = math.sqrt(sum(a * a for a in perp))
    v = [c * b + math.sqrt(1 - c * c) * p / n for b, p in zip(base, perp)]
    return math.degrees(math.atan2(v[0], v[1])) % 360, math.degrees(math.asin(v[2]))


def az_el(u):
    return math.degrees(math.atan2(u[0], u[1])) % 360, math.degrees(math.asin(u[2]))
