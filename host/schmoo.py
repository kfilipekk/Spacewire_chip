#a margin schmoo: the skew between two lines into a receiver, set in whole
#clocks by two engines' start deadlines and the rest by uo[2]'s dtc
#(dtc_cal.py), swept until the receiver's errors cross half. runs under
#cpython and micropython.
#
#a skew is the ps the second line is late on the first, which leaves on
#uo[2]: the second started k clocks after the first and code c on the dtc
#make k clocks less code 0's delay after the clock (base) less delay(c)


def setting(cal, skew):
    #(k, code, the skew they make) nearest a skew in ps
    p = cal.period_ps
    k = -int(-(skew + cal.base) // p)
    code = cal.best(k * p - cal.base - skew)
    return k, code, k * p - cal.base - cal.delay(code)


def cliff(points, level=0.5):
    #where a rate first climbs past level along points [(skew, rate)] in
    #the order swept, linear between the two either side
    for (s0, r0), (s1, r1) in zip(points, points[1:]):
        if r0 < level <= r1:
            return s0 + (s1 - s0) * (level - r0) / (r1 - r0)
    return None


def search(cal, rate, start, way, level=0.5):
    #rate(k, code) is the receiver's error rate at a setting. from start ps
    #a clock at a time, way 1 or -1, until it reaches level, then 8 units at
    #a time across that clock and a unit at a time across those 8. gives
    #the skew it crosses at and every point taken, (skew, rate)
    p = cal.period_ps
    unit = cal.w[6] / 64
    seen = {}

    def at(s):
        k, code, got = setting(cal, s)
        if (k, code) not in seen:
            seen[(k, code)] = (got, rate(k, code))
        return seen[(k, code)]

    s = start
    while at(s)[1] < level:
        s += way * p
    lo = s - way * p
    for step, span in ((8 * unit, p), (unit, 8 * unit)):
        pts = [at(lo + way * step * i) for i in range(int(span / step) + 2)]
        pts.sort(key=lambda q: way * q[0])
        i = next(i for i, q in enumerate(pts) if q[1] >= level)
        lo = pts[max(0, i - 1)][0]
    pts.sort(key=lambda q: way * q[0])
    return cliff(pts, level), sorted(seen.values())
