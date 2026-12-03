import math
import os
import sys
#add tools and host to the path so test helpers import
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "host"))
import interferometer as ifm
from test_aoa import D_LAMBDA, EW, TCA, run_pass
#the two mirrored passes through the model
east, west = run_pass(1), run_pass(-1)
times = [r[0] for r in east]
T0, T1 = times[0], times[-1]
#doppler fit, side and per point errors
worst_ph = worst_ang = worst_az = 0.0
for run, s in ((east, 1), (west, -1)):
    tca, el = ifm.fit_pass(times, [r[4] for r in run])
    got, res = ifm.side(times, [r[5] for r in run], tca, el, EW, D_LAMBDA)
    print("side %d: picked %d, rms %.5f against %.3f rad, tca %.3f s, max el %.3f" % (s, got, res[s], res[-s], tca, el))
    for t, d, phi, u, dop, ph, offs, period in run:
        worst_ph = max(worst_ph, abs(math.degrees(ph - phi)))
        worst_ang = max(worst_ang, abs(ifm.angle(ph, D_LAMBDA) - math.degrees(math.acos(u[0]))))
        az, e = ifm.bearing(t, ph, tca, el, s, EW, D_LAMBDA)
        worst_az = max(worst_az, abs((az - ifm.az_el(u)[0] + 180) % 360 - 180))
maxdop = max(abs(r[4] - r[1]) for r in east)
print("doppler %.2f hz, phase %.4f, angle %.4f, az %.4f deg" % (maxdop, worst_ph, worst_ang, worst_az))
#dense true curves
DN = 241
dts = [T0 + (T1 - T0) * i / (DN - 1) for i in range(DN)]
dop = [ifm.leo(t, TCA)[0] for t in dts]
ph_e = [math.degrees(2 * math.pi * D_LAMBDA * ifm.leo(t, TCA, 60.0, 1)[1][0]) for t in dts]
ph_w = [-p for p in ph_e]
#svg layout, two panels sharing x
W, H = 800, 600
ML, MR = 70, 780
DT, DB = 30, 250
PT, PB = 300, 540
DMIN, DMAX = -4000.0, 4000.0
PMIN, PMAX = -100.0, 100.0
def xmap(t):
    return ML + (t - T0) / (T1 - T0) * (MR - ML)
def dmap(d):
    return DB - (d - DMIN) / (DMAX - DMIN) * (DB - DT)
def pmap(v):
    return PB - (v - PMIN) / (PMAX - PMIN) * (PB - PT)
xticks = [-300, -200, -100, 0, 100, 200, 300]
dticks = [-3000, -2000, -1000, 0, 1000, 2000, 3000]
pticks = [-90, -45, 0, 45, 90]
p = []
p.append('<?xml version="1.0" encoding="UTF-8"?>')
p.append('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d">' % (W, H))
p.append('<rect x="0" y="0" width="%d" height="%d" fill="white"/>' % (W, H))
p.append('<text x="%d" y="18" font-size="14" text-anchor="middle">a pass east and its mirror west: one doppler curve, opposite phases</text>' % ((ML + MR) // 2))
def panel(top, bot, ymap, yticks):
    for v in yticks:
        y = ymap(v)
        p.append('<line x1="%d" y1="%.1f" x2="%d" y2="%.1f" stroke="lightgray"/>' % (ML, y, MR, y))
    for t in xticks:
        x = xmap(t)
        p.append('<line x1="%.1f" y1="%d" x2="%.1f" y2="%d" stroke="lightgray"/>' % (x, top, x, bot))
    p.append('<line x1="%d" y1="%.1f" x2="%d" y2="%.1f" stroke="black"/>' % (ML, ymap(0), MR, ymap(0)))
    p.append('<rect x="%d" y="%d" width="%d" height="%d" fill="none" stroke="black"/>' % (ML, top, MR - ML, bot - top))
    for t in xticks:
        x = xmap(t)
        p.append('<line x1="%.1f" y1="%d" x2="%.1f" y2="%d" stroke="black"/>' % (x, bot, x, bot + 5))
        p.append('<text x="%.1f" y="%d" font-size="11" text-anchor="middle">%d</text>' % (x, bot + 18, t))
    for v in yticks:
        y = ymap(v)
        p.append('<line x1="%d" y1="%.1f" x2="%d" y2="%.1f" stroke="black"/>' % (ML - 5, y, ML, y))
        p.append('<text x="%d" y="%.1f" font-size="11" text-anchor="end">%d</text>' % (ML - 8, y + 4, v))
def line(ys, ymap, color):
    pts = ["%.1f,%.1f" % (xmap(t), ymap(v)) for t, v in zip(dts, ys)]
    p.append('<polyline points="%s" fill="none" stroke="%s" stroke-width="2"/>' % (" ".join(pts), color))
#doppler panel: one true curve, both passes' chip readings on it
panel(DT, DB, dmap, dticks)
line(dop, dmap, "blue")
for e, w in zip(east, west):
    p.append('<circle cx="%.1f" cy="%.1f" r="5.5" fill="none" stroke="black" stroke-width="1.5"/>' % (xmap(w[0]), dmap(w[4])))
    p.append('<circle cx="%.1f" cy="%.1f" r="3" fill="red"/>' % (xmap(e[0]), dmap(e[4])))
p.append('<text x="18" y="%d" font-size="12" text-anchor="middle" transform="rotate(-90 18 %d)">doppler (Hz)</text>' % ((DT + DB) // 2, (DT + DB) // 2))
p.append('<line x1="%d" y1="%d" x2="%d" y2="%d" stroke="blue" stroke-width="2"/>' % (ML + 12, DB - 54, ML + 42, DB - 54))
p.append('<text x="%d" y="%d" font-size="12">true, either pass</text>' % (ML + 48, DB - 50))
p.append('<circle cx="%d" cy="%d" r="3" fill="red"/>' % (ML + 27, DB - 34))
p.append('<text x="%d" y="%d" font-size="12">chip, east pass</text>' % (ML + 48, DB - 30))
p.append('<circle cx="%d" cy="%d" r="5.5" fill="none" stroke="black" stroke-width="1.5"/>' % (ML + 27, DB - 14))
p.append('<text x="%d" y="%d" font-size="12">chip, west pass, the same readings</text>' % (ML + 48, DB - 10))
#phase panel: east above, west below
panel(PT, PB, pmap, pticks)
line(ph_e, pmap, "blue")
line(ph_w, pmap, "darkorange")
for run in (east, west):
    for r in run:
        p.append('<circle cx="%.1f" cy="%.1f" r="3" fill="red"/>' % (xmap(r[0]), pmap(math.degrees(r[5]))))
p.append('<text x="18" y="%d" font-size="12" text-anchor="middle" transform="rotate(-90 18 %d)">phase, b behind a (deg)</text>' % ((PT + PB) // 2, (PT + PB) // 2))
p.append('<text x="%.1f" y="%.1f" font-size="12" fill="blue">pass east of the station</text>' % (xmap(-280), pmap(48)))
p.append('<text x="%.1f" y="%.1f" font-size="12" fill="darkorange">pass west of the station</text>' % (xmap(-280), pmap(-42)))
p.append('<text x="%d" y="%d" font-size="12">chip, 200 offsets in each 1 ms gate, 150 ps jitter an edge</text>' % (ML + 12, PT + 18))
p.append('<text x="%.1f" y="%.1f" font-size="12" text-anchor="middle">worst phase %.3f deg, angle to baseline %.3f, bearing %.3f</text>' % (xmap(150), pmap(5), worst_ph, worst_ang, worst_az))
p.append('<text x="%d" y="%d" font-size="12" text-anchor="middle">time (s), closest approach at %.1f s</text>' % ((ML + MR) // 2, PB + 34, TCA))
p.append('</svg>')
here = os.path.dirname(os.path.abspath(__file__))
out = os.path.join(here, "..", "docs", "aoa.svg")
open(out, "w").write("\n".join(p) + "\n")
print("wrote docs/aoa.svg")
