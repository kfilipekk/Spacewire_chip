#the spacewire margin schmoo through the model (tools/test_schmoo.py): the
#error rate of the bits each side can break against the skew, in dtc units
#either side of the two cliffs. writes docs/schmoo.svg, a few seconds
#
#  . scripts/env.sh && python3 tools/plot_schmoo.py

import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "host"))
from iss import PERIOD_PS  # noqa: E402
from schmoo import search, setting  # noqa: E402
from spw_ref import Window  # noqa: E402
from test_schmoo import (BIT, CLK, HOLD, HOLD_RISK, JITTER, SETUP, SETUP_RISK, UNIT_PS,  # noqa: E402
                         Bench, calibrate, message)

cal = calibrate()
bench = Bench(message(30), Window(SETUP, HOLD, CLK, JITTER), draws=16)
bit = BIT * PERIOD_PS
#each side: its rate, the way it breaks, where the set window puts it
sides = [("data late", bench.rate(SETUP_RISK), -1, -(bit + CLK - SETUP)),
         ("strobe late", bench.rate(HOLD_RISK), 1, bit - CLK - HOLD)]
panels = []
for name, rate, way, want in sides:
    found, _ = search(cal, rate, 0, way)
    pts = {}
    for i in range(-6, 7):
        k, code, got = setting(cal, found + i * UNIT_PS)
        pts[(k, code)] = (got, rate(k, code))
    pts = sorted(pts.values())
    print("%s: set %.0f ps, found %.0f ps, %+.0f" % (name, want, found, found - want))
    panels.append((name, pts, want, found))
#svg layout, two panels side by side, skew in ns
W, H = 800, 360
PW, MT, MB = 330, 40, 290
LEFT = (70, 450)
p = []
p.append('<?xml version="1.0" encoding="UTF-8"?>')
p.append('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d">' % (W, H))
p.append('<rect x="0" y="0" width="%d" height="%d" fill="white"/>' % (W, H))
p.append('<text x="%d" y="20" font-size="14" text-anchor="middle">spacewire skew schmoo, 10 mbit/s, receiver window %d to %d ps, %d ps jitter an edge</text>'
         % (W // 2, CLK - SETUP, CLK + HOLD, JITTER))
for (name, pts, want, found), ml in zip(panels, LEFT):
    mr = ml + PW
    x0 = min(s for s, _ in pts)
    x1 = max(s for s, _ in pts)
    xmap = lambda s: ml + (s - x0) / (x1 - x0) * (mr - ml)
    ymap = lambda r: MB - r * (MB - MT)
    for r in (0, 0.25, 0.5, 0.75, 1):
        y = ymap(r)
        p.append('<line x1="%d" y1="%.1f" x2="%d" y2="%.1f" stroke="lightgray"/>' % (ml, y, mr, y))
        p.append('<text x="%d" y="%.1f" font-size="11" text-anchor="end">%.2g</text>' % (ml - 8, y + 4, r))
    p.append('<rect x="%d" y="%d" width="%d" height="%d" fill="none" stroke="black"/>' % (ml, MT, PW, MB - MT))
    #ns ticks every 0.5
    t = int(x0 / 500) * 500
    while t <= x1:
        if t >= x0:
            x = xmap(t)
            p.append('<line x1="%.1f" y1="%d" x2="%.1f" y2="%d" stroke="black"/>' % (x, MB, x, MB + 5))
            p.append('<text x="%.1f" y="%d" font-size="11" text-anchor="middle">%.1f</text>' % (x, MB + 18, t / 1000))
        t += 500
    xw = xmap(want)
    p.append('<line x1="%.1f" y1="%d" x2="%.1f" y2="%d" stroke="gray" stroke-dasharray="4 3"/>' % (xw, MT, xw, MB))
    line = ["%.1f,%.1f" % (xmap(s), ymap(r)) for s, r in pts]
    p.append('<polyline points="%s" fill="none" stroke="blue" stroke-width="2"/>' % " ".join(line))
    for s, r in pts:
        p.append('<circle cx="%.1f" cy="%.1f" r="3" fill="blue"/>' % (xmap(s), ymap(r)))
    xf = xmap(found)
    p.append('<circle cx="%.1f" cy="%.1f" r="5" fill="none" stroke="red" stroke-width="2"/>' % (xf, ymap(0.5)))
    #labels on the side still at no errors
    tx, anc = (mr - 10, "end") if found < 0 else (ml + 10, "start")
    p.append('<text x="%d" y="%d" font-size="12" text-anchor="%s">%s</text>' % (tx, MT + 18, anc, name))
    p.append('<text x="%d" y="%d" font-size="11" text-anchor="%s" fill="gray">set %.3f ns</text>' % (tx, MT + 34, anc, want / 1000))
    p.append('<text x="%d" y="%d" font-size="11" text-anchor="%s" fill="red">found %.3f ns</text>' % (tx, MT + 50, anc, found / 1000))
    p.append('<text x="%d" y="%d" font-size="12" text-anchor="middle">skew, strobe on data (ns)</text>' % ((ml + mr) // 2, MB + 36))
p.append('<text x="18" y="165" font-size="12" text-anchor="middle" transform="rotate(-90 18 165)">errors in the bits at risk</text>')
p.append('</svg>')
here = os.path.dirname(os.path.abspath(__file__))
out = os.path.join(here, "..", "docs", "schmoo.svg")
open(out, "w").write("\n".join(p) + "\n")
print("wrote docs/schmoo.svg")
