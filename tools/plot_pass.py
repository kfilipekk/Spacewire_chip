import math
import os
import sys
#add tools and host to the path so test helpers import
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "host"))
import interferometer as ifm
from orbit import doppler, leo, rms
from test_pass import MAX_EL, TCA, result
#both passes through the model, after and before discipline
east, west = result(1), result(-1)
before = result(1, True)
errs = [m["dop"] - m["truth"]["dop"] for m in east["gates"]]
berrs = [m["dop"] - m["truth"]["dop"] for m in before["gates"]]
utc = [m["first"] - m["truth"]["first"] for m in east["gates"]]
worst_b = max(max(abs((m["az"] - m["taz"] + 180) % 360 - 180), abs(m["el"] - m["tel"]))
              for r in (east, west) for m in r["gates"])
print("doppler worst %.3f hz rms %.3f, before %.1f" % (max(map(abs, errs)), rms(errs), max(map(abs, berrs))))
print("tca %+.3f ms, before %+.0f ms" % ((east["tca"] - TCA) * 1e3, (before["tca"] - TCA) * 1e3))
print("side margin %.4f against %.3f rad, bearing %.4f deg" % (east["res"][1], east["res"][-1], worst_b))
print("utc rms %.1f ns worst %.1f ns" % (rms(utc) * 1e9, max(map(abs, utc)) * 1e9))
#dense truth
T0, T1 = 0.0, 600.0
DN = 241
dts = [T0 + (T1 - T0) * i / (DN - 1) for i in range(DN)]
dop = [doppler(t, TCA, MAX_EL) for t in dts]
track = {s: [ifm.az_el(leo(t, TCA, MAX_EL, s)[1]) for t in dts] for s in (1, -1)}
#svg layout: doppler on the left, the sky on the right
W, H = 880, 500
ML, MR, MT, MB = 70, 470, 40, 400
DMIN, DMAX = -4000.0, 4000.0
CX, CY, R = 680, 220, 170
def xmap(t):
    return ML + (t - T0) / (T1 - T0) * (MR - ML)
def dmap(d):
    return MB - (d - DMIN) / (DMAX - DMIN) * (MB - MT)
def sky(az, el):
    r = (90 - el) / 90 * R
    return CX + r * math.sin(math.radians(az)), CY - r * math.cos(math.radians(az))
xticks = [0, 100, 200, 300, 400, 500, 600]
dticks = [-3000, -2000, -1000, 0, 1000, 2000, 3000]
p = []
p.append('<?xml version="1.0" encoding="UTF-8"?>')
p.append('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d">' % (W, H))
p.append('<rect x="0" y="0" width="%d" height="%d" fill="white"/>' % (W, H))
p.append('<text x="%d" y="20" font-size="14" text-anchor="middle">one pass, three engines at once: doppler on the gps clock, side and bearing from two antennas</text>' % (W // 2))
#doppler panel
for v in dticks:
    y = dmap(v)
    p.append('<line x1="%d" y1="%.1f" x2="%d" y2="%.1f" stroke="lightgray"/>' % (ML, y, MR, y))
for t in xticks:
    x = xmap(t)
    p.append('<line x1="%.1f" y1="%d" x2="%.1f" y2="%d" stroke="lightgray"/>' % (x, MT, x, MB))
p.append('<line x1="%d" y1="%.1f" x2="%d" y2="%.1f" stroke="black"/>' % (ML, dmap(0), MR, dmap(0)))
p.append('<line x1="%.1f" y1="%d" x2="%.1f" y2="%d" stroke="gray" stroke-dasharray="4 3"/>' % (xmap(east["tca"]), MT, xmap(east["tca"]), MB))
p.append('<rect x="%d" y="%d" width="%d" height="%d" fill="none" stroke="black"/>' % (ML, MT, MR - ML, MB - MT))
pts = ["%.1f,%.1f" % (xmap(t), dmap(d)) for t, d in zip(dts, dop)]
p.append('<polyline points="%s" fill="none" stroke="blue" stroke-width="2"/>' % " ".join(pts))
for e, w in zip(east["gates"], west["gates"]):
    p.append('<circle cx="%.1f" cy="%.1f" r="5.5" fill="none" stroke="black" stroke-width="1.5"/>' % (xmap(w["u"]), dmap(w["dop"])))
    p.append('<circle cx="%.1f" cy="%.1f" r="3" fill="red"/>' % (xmap(e["u"]), dmap(e["dop"])))
for t in xticks:
    x = xmap(t)
    p.append('<line x1="%.1f" y1="%d" x2="%.1f" y2="%d" stroke="black"/>' % (x, MB, x, MB + 5))
    p.append('<text x="%.1f" y="%d" font-size="11" text-anchor="middle">%d</text>' % (x, MB + 18, t))
for v in dticks:
    y = dmap(v)
    p.append('<line x1="%d" y1="%.1f" x2="%d" y2="%.1f" stroke="black"/>' % (ML - 5, y, ML, y))
    p.append('<text x="%d" y="%.1f" font-size="11" text-anchor="end">%d</text>' % (ML - 8, y + 4, v))
p.append('<text x="18" y="%d" font-size="12" text-anchor="middle" transform="rotate(-90 18 %d)">doppler (Hz)</text>' % ((MT + MB) // 2, (MT + MB) // 2))
p.append('<text x="%d" y="%d" font-size="12" text-anchor="middle">utc (s), closest approach fitted %+.2f ms off</text>' % ((ML + MR) // 2, MB + 34, (east["tca"] - TCA) * 1e3))
p.append('<line x1="%d" y1="%d" x2="%d" y2="%d" stroke="blue" stroke-width="2"/>' % (ML + 12, MB - 74, ML + 42, MB - 74))
p.append('<text x="%d" y="%d" font-size="12">true, either pass</text>' % (ML + 48, MB - 70))
p.append('<circle cx="%d" cy="%d" r="3" fill="red"/>' % (ML + 27, MB - 54))
p.append('<text x="%d" y="%d" font-size="12">chip, east pass</text>' % (ML + 48, MB - 50))
p.append('<circle cx="%d" cy="%d" r="5.5" fill="none" stroke="black" stroke-width="1.5"/>' % (ML + 27, MB - 34))
p.append('<text x="%d" y="%d" font-size="12">chip, west pass, the same readings</text>' % (ML + 48, MB - 30))
p.append('<text x="%d" y="%d" font-size="12">worst %.2f Hz on gps, %.1f Hz before</text>' % (ML + 12, MB - 10, max(map(abs, errs)), max(map(abs, berrs))))
#sky panel, north up, east right, rings every 30 degrees of elevation
for el in (0, 30, 60):
    p.append('<circle cx="%d" cy="%d" r="%.1f" fill="none" stroke="%s"/>' % (CX, CY, (90 - el) / 90 * R, "black" if el == 0 else "lightgray"))
    if el:
        p.append('<text x="%d" y="%.1f" font-size="10" fill="gray">%d</text>' % (CX + 4, CY + (90 - el) / 90 * R - 4, el))
p.append('<line x1="%d" y1="%d" x2="%d" y2="%d" stroke="lightgray"/>' % (CX - R, CY, CX + R, CY))
p.append('<line x1="%d" y1="%d" x2="%d" y2="%d" stroke="lightgray"/>' % (CX, CY - R, CX, CY + R))
for name, az in (("N", 0), ("E", 90), ("S", 180), ("W", 270)):
    x, y = sky(az, -9)
    p.append('<text x="%.1f" y="%.1f" font-size="12" text-anchor="middle">%s</text>' % (x, y + 4, name))
for s, color in ((1, "blue"), (-1, "darkorange")):
    pts = ["%.1f,%.1f" % sky(az, el) for az, el in track[s] if el >= 0]
    p.append('<polyline points="%s" fill="none" stroke="%s" stroke-width="2"/>' % (" ".join(pts), color))
for r in (east, west):
    for m in r["gates"]:
        if m["el"] >= 0:
            p.append('<circle cx="%.1f" cy="%.1f" r="3" fill="red"/>' % sky(m["az"], m["el"]))
p.append('<rect x="%d" y="%d" width="6" height="6" fill="black"/>' % (CX - 3, CY - 3))
p.append('<text x="%d" y="%d" font-size="12" fill="blue">east pass, picked east</text>' % (CX + 25, CY + R + 30))
p.append('<text x="%d" y="%d" font-size="12" fill="darkorange" text-anchor="end">west pass, picked west</text>' % (CX - 25, CY + R + 30))
p.append('<text x="%d" y="%d" font-size="12" text-anchor="middle">bearings within %.3f deg, side fits %.4f rad against %.2f</text>' % (CX, CY + R + 50, worst_b, max(east["res"][1], west["res"][-1]), min(east["res"][-1], west["res"][1])))
p.append('<text x="%d" y="%d" font-size="12" text-anchor="middle">rising in the south, closest at %d deg</text>' % (CX, CY + R + 68, MAX_EL))
p.append('</svg>')
here = os.path.dirname(os.path.abspath(__file__))
out = os.path.join(here, "..", "docs", "pass.svg")
open(out, "w").write("\n".join(p) + "\n")
print("wrote docs/pass.svg")
