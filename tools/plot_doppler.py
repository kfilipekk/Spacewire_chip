import os
import sys
#add tools to the path so test helpers import
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from orbit import leo_doppler
from test_programs import count_freq
#chip and pass constants
CLOCK = 60e6
F_IF = 1e6
N = 1000
T0 = -300.0
T1 = 300.0
M = 41
#time points from -300s to +300s
times = [T0 + (T1 - T0) * k / (M - 1) for k in range(M)]
#true doppler at each point
truth = [leo_doppler(t) for t in times]
#chip readings through the reciprocal counter
meas = [count_freq((F_IF + d) / CLOCK, N) * CLOCK - F_IF for d in truth]
#per point error in hz
errs = [m - d for m, d in zip(meas, truth)]
maxerr = max(abs(e) for e in errs)
#zero crossing gives the time of closest approach
k = next(i for i in range(M - 1) if meas[i] > 0 >= meas[i + 1])
tca = times[k] + (times[k + 1] - times[k]) * meas[k] / (meas[k] - meas[k + 1])
print("maxerr %.3f hz" % maxerr)
print("tca %.3f s" % tca)
print("ends %.1f %.1f hz" % (truth[0], truth[-1]))
#dense true curve for the line
DN = 241
dts = [T0 + (T1 - T0) * i / (DN - 1) for i in range(DN)]
dop = [leo_doppler(t) for t in dts]
#svg layout, two panels sharing x
W, H = 800, 500
ML, MR, MT, MB = 70, 780, 30, 310
EL, ER, ET, EB = 70, 780, 380, 460
YMIN, YMAX = -4000.0, 4000.0
#nice error range from fixed steps
steps = [0.1, 0.2, 0.25, 0.5, 1.0, 2.0]
ylim = next(s for s in steps if s >= maxerr * 1.1)
def xmap(t):
    return ML + (t - T0) / (T1 - T0) * (MR - ML)
def ymap(d):
    return MB - (d - YMIN) / (YMAX - YMIN) * (MB - MT)
def emap(e):
    mid = (ET + EB) / 2.0
    half = (EB - ET) / 2.0 - 4.0
    return mid - e / ylim * half
#tick lists
xticks = [-300, -200, -100, 0, 100, 200, 300]
yticks = [-3000, -2000, -1000, 0, 1000, 2000, 3000]
eticks = [-ylim, 0.0, ylim]
p = []
p.append('<?xml version="1.0" encoding="UTF-8"?>')
p.append('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d">' % (W, H))
p.append('<rect x="0" y="0" width="%d" height="%d" fill="white"/>' % (W, H))
p.append('<text x="%d" y="18" font-size="14" text-anchor="middle">doppler pass, 145.825 mhz beacon on 1 mhz IF, 60 mhz clock</text>' % ((ML + MR) // 2))
#main grid and axes
for v in yticks:
    y = ymap(v)
    p.append('<line x1="%d" y1="%.1f" x2="%d" y2="%.1f" stroke="lightgray"/>' % (ML, y, MR, y))
for t in xticks:
    x = xmap(t)
    p.append('<line x1="%.1f" y1="%d" x2="%.1f" y2="%d" stroke="lightgray"/>' % (x, MT, x, MB))
p.append('<line x1="%d" y1="%.1f" x2="%d" y2="%.1f" stroke="black"/>' % (ML, ymap(0), MR, ymap(0)))
p.append('<rect x="%d" y="%d" width="%d" height="%d" fill="none" stroke="black"/>' % (ML, MT, MR - ML, MB - MT))
#true curve as one path
pts = ["%.1f,%.1f" % (xmap(t), ymap(d)) for t, d in zip(dts, dop)]
p.append('<polyline points="%s" fill="none" stroke="blue" stroke-width="2"/>' % " ".join(pts))
#chip points as dots
for t, m in zip(times, meas):
    p.append('<circle cx="%.1f" cy="%.1f" r="3" fill="red"/>' % (xmap(t), ymap(m)))
#main ticks and labels
for t in xticks:
    x = xmap(t)
    p.append('<line x1="%.1f" y1="%d" x2="%.1f" y2="%d" stroke="black"/>' % (x, MB, x, MB + 5))
    p.append('<text x="%.1f" y="%d" font-size="11" text-anchor="middle">%d</text>' % (x, MB + 18, t))
for v in yticks:
    y = ymap(v)
    p.append('<line x1="%d" y1="%.1f" x2="%d" y2="%.1f" stroke="black"/>' % (ML - 5, y, ML, y))
    p.append('<text x="%d" y="%.1f" font-size="11" text-anchor="end">%d</text>' % (ML - 8, y + 4, v))
p.append('<text x="18" y="170" font-size="12" text-anchor="middle" transform="rotate(-90 18 170)">doppler (Hz)</text>')
#legend
p.append('<line x1="%d" y1="%d" x2="%d" y2="%d" stroke="blue" stroke-width="2"/>' % (ML + 12, MT + 14, ML + 42, MT + 14))
p.append('<text x="%d" y="%d" font-size="12">true</text>' % (ML + 48, MT + 18))
p.append('<circle cx="%d" cy="%d" r="4" fill="red"/>' % (ML + 27, MT + 34))
p.append('<text x="%d" y="%d" font-size="12">chip, 1000 cycle gate</text>' % (ML + 48, MT + 38))
#error panel grid and box
for v in eticks:
    y = emap(v)
    p.append('<line x1="%d" y1="%.1f" x2="%d" y2="%.1f" stroke="lightgray"/>' % (EL, y, ER, y))
p.append('<rect x="%d" y="%d" width="%d" height="%d" fill="none" stroke="black"/>' % (EL, ET, ER - EL, EB - ET))
epts = ["%.1f,%.1f" % (xmap(t), emap(e)) for t, e in zip(times, errs)]
p.append('<polyline points="%s" fill="none" stroke="red" stroke-width="1.5"/>' % " ".join(epts))
for t, e in zip(times, errs):
    p.append('<circle cx="%.1f" cy="%.1f" r="2.5" fill="red"/>' % (xmap(t), emap(e)))
for t in xticks:
    x = xmap(t)
    p.append('<line x1="%.1f" y1="%d" x2="%.1f" y2="%d" stroke="black"/>' % (x, EB, x, EB + 5))
    p.append('<text x="%.1f" y="%d" font-size="11" text-anchor="middle">%d</text>' % (x, EB + 18, t))
for v in eticks:
    y = emap(v)
    p.append('<line x1="%d" y1="%.1f" x2="%d" y2="%.1f" stroke="black"/>' % (EL - 5, y, EL, y))
    p.append('<text x="%d" y="%.1f" font-size="11" text-anchor="end">%.2g</text>' % (EL - 8, y + 4, v))
p.append('<text x="%d" y="%d" font-size="12" text-anchor="middle">time (s)</text>' % ((EL + ER) // 2, EB + 34))
p.append('<text x="18" y="420" font-size="12" text-anchor="middle" transform="rotate(-90 18 420)">error (Hz)</text>')
p.append('<text x="%d" y="%d" font-size="12">error, max %.2f Hz</text>' % (EL + 12, ET + 16, maxerr))
p.append('</svg>')
here = os.path.dirname(os.path.abspath(__file__))
out = os.path.join(here, "..", "docs", "doppler.svg")
open(out, "w").write("\n".join(p) + "\n")
print("wrote docs/doppler.svg")
