#where the zero adc radio breaks in thermal noise, through tools/realistic_rf.py
#on the model. writes docs/snr.svg and prints the thresholds. about half an
#hour on one core; --quick is a few minutes and coarse
#
#  afsk     a 63 byte iss frame, bell 202 at 3 khz deviation through an fm
#           receiver with a 15 khz if, the 900 to 2500 hz audio filter and
#           a comparator with 10% of the audio rms of hysteresis, onto
#           afsk_demod and ax25_rx at 200 clocks a bit (50000 on the chip,
#           which decodes the same frames: --bit 1000 checks). snr is in the
#           15 khz if, with no fading and with rayleigh at fd 1 hz
#  doppler  a carrier on the 1 mhz if, doppler anywhere in +-3.5 khz, noise
#           in a 10 khz if filter, a comparator with 10% of the amplitude of
#           hysteresis, onto freq_count at the real 60 mhz, 1 and 10 ms gates
#
#both go on one axis of c/n0 in db-hz, snr in the if plus 10 log10 of it
#
#  . scripts/env.sh && python3 tools/plot_snr.py [--quick] [--json out.json]

import argparse
import json
import math
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(__file__))
import realistic_rf as rf  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
FM_DB = 10 * math.log10(rf.IF_FM)
CW_DB = 10 * math.log10(rf.IF_CW)


def afsk_sweep(snrs, frames, bit, **kw):
    out = []
    for s in snrs:
        ok = sum(rf.afsk_frame(s, 1000 + k, bit=bit, **kw) for k in range(frames))
        out.append((s + FM_DB, ok / frames))
        print("afsk %s %5.1f db %5.1f db-hz %d/%d" % ("fd %g" % kw["fd"] if kw else "awgn", s,
                                                      s + FM_DB, ok, frames), flush=True)
    return out


def doppler_sweep(snrs, gates, cycles):
    out = []
    for s in snrs:
        err = []
        for k in range(gates):
            d = np.random.default_rng(5000 + k).uniform(-3500, 3500)
            f = rf.if_gate(s, d, cycles=cycles, seed=7000 + k)
            err.append(1e4 if f is None else f - d)
        rms = math.sqrt(sum(e * e for e in err) / len(err))
        out.append((s + CW_DB, rms, max(map(abs, err))))
        print("doppler %d cycles %5.1f db %5.1f db-hz rms %.3f worst %.3f hz"
              % (cycles, s, s + CW_DB, rms, max(map(abs, err))), flush=True)
    return out


def crossing(pts, level, log=False):
    #the first x where y passes level, linear between points
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        a, b = (math.log10(y0), math.log10(y1)) if log else (y0, y1)
        c = math.log10(level) if log else level
        if (a - c) * (b - c) <= 0 and a != b:
            return x0 + (x1 - x0) * (c - a) / (b - a)
    return None


def theory(cn0, cycles):
    #a gate's rms from the phase noise at its two ends, 1 / sqrt(2 snr) each
    snr = 10 ** ((cn0 - CW_DB) / 10)
    return math.sqrt(2) / math.sqrt(2 * snr) / (2 * math.pi * cycles / rf.F_IF)


def svg(res, path):
    W, H = 800, 520
    L, R = 70, 780
    X0, X1 = 40.0, 100.0
    T0, T1 = 40, 220     #decode panel
    B0, B1 = 290, 470    #doppler panel
    E0, E1 = -2.0, 3.0   #log10 hz

    def xm(x):
        return L + (x - X0) / (X1 - X0) * (R - L)

    def ym(p):
        return T1 - p * (T1 - T0)

    def em(e):
        v = min(E1, max(E0, math.log10(max(e, 1e-9))))
        return B1 - (v - E0) / (E1 - E0) * (B1 - B0)

    p = ['<?xml version="1.0" encoding="UTF-8"?>',
         '<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d">' % (W, H),
         '<rect x="0" y="0" width="%d" height="%d" fill="white"/>' % (W, H),
         '<text x="425" y="18" font-size="14" text-anchor="middle">zero adc radio in thermal noise,'
         ' comparator with hysteresis, 60 mhz clock</text>',
         '<text x="425" y="34" font-size="12" text-anchor="middle">aprs frames decoded'
         ' (afsk_demod + ax25_rx), fm if 15 khz</text>',
         '<text x="425" y="284" font-size="12" text-anchor="middle">doppler error, rms'
         ' (freq_count on a 1 mhz if), if 10 khz</text>']
    for x in range(40, 101, 10):
        for a, b in ((T0, T1), (B0, B1)):
            p.append('<line x1="%.1f" y1="%d" x2="%.1f" y2="%d" stroke="lightgray"/>' % (xm(x), a, xm(x), b))
        p.append('<line x1="%.1f" y1="%d" x2="%.1f" y2="%d" stroke="black"/>' % (xm(x), B1, xm(x), B1 + 5))
        p.append('<text x="%.1f" y="%d" font-size="11" text-anchor="middle">%d</text>' % (xm(x), B1 + 18, x))
    p.append('<text x="425" y="%d" font-size="12" text-anchor="middle">c/n0, db-hz'
             ' (snr in the 15 khz if is 41.8 less, in the 10 khz if 40 less)</text>' % (B1 + 36))
    for v in (0, 0.25, 0.5, 0.75, 1.0):
        p.append('<line x1="%d" y1="%.1f" x2="%d" y2="%.1f" stroke="lightgray"/>' % (L, ym(v), R, ym(v)))
        p.append('<text x="%d" y="%.1f" font-size="11" text-anchor="end">%d%%</text>' % (L - 4, ym(v) + 4, v * 100))
    for v in range(-2, 4):
        p.append('<line x1="%d" y1="%.1f" x2="%d" y2="%.1f" stroke="lightgray"/>' % (L, em(10 ** v), R, em(10 ** v)))
        p.append('<text x="%d" y="%.1f" font-size="11" text-anchor="end">%s</text>'
                 % (L - 4, em(10 ** v) + 4, ("%g hz" % 10 ** v)))
    p.append('<line x1="%d" y1="%.1f" x2="%d" y2="%.1f" stroke="gray" stroke-dasharray="4,3"/>'
             % (L, ym(0.9), R, ym(0.9)))
    p.append('<line x1="%d" y1="%.1f" x2="%d" y2="%.1f" stroke="gray" stroke-dasharray="4,3"/>'
             % (L, em(1.0), R, em(1.0)))
    for a, b in ((T0, T1), (B0, B1)):
        p.append('<rect x="%d" y="%d" width="%d" height="%d" fill="none" stroke="black"/>' % (L, a, R - L, b - a))

    def line(pts, color, dash=""):
        d = ' stroke-dasharray="%s"' % dash if dash else ""
        p.append('<polyline points="%s" fill="none" stroke="%s" stroke-width="2"%s/>'
                 % (" ".join("%.1f,%.1f" % q for q in pts), color, d))
        for x, y in pts:
            p.append('<circle cx="%.1f" cy="%.1f" r="3" fill="%s"/>' % (x, y, color))

    line([(xm(x), ym(v)) for x, v in res["afsk"]], "blue")
    line([(xm(x), ym(v)) for x, v in res["afsk_fade"]], "darkorange")
    for key, color in (("dop1", "blue"), ("dop10", "green")):
        line([(xm(x), em(r)) for x, r, _ in res[key]], color)
    for cycles, color in ((1000, "blue"), (10000, "green")):
        pts = [(xm(x), em(theory(x, cycles))) for x in range(40, 101, 2)]
        p.append('<polyline points="%s" fill="none" stroke="%s" stroke-width="1" stroke-dasharray="2,3"/>'
                 % (" ".join("%.1f,%.1f" % q for q in pts), color))
    keys = [(L + 10, T0 + 16, "blue", "no fading", ""), (L + 10, T0 + 32, "darkorange", "rayleigh, fd 1 hz", ""),
            (R - 230, B0 + 16, "blue", "1 ms gate", ""), (R - 230, B0 + 32, "green", "10 ms gate", ""),
            (R - 230, B0 + 48, "gray", "phase noise at the two ends", "2,3")]
    for x, y, color, text, dash in keys:
        p.append('<line x1="%d" y1="%d" x2="%d" y2="%d" stroke="%s" stroke-width="2"%s/>'
                 % (x, y - 4, x + 20, y - 4, color, ' stroke-dasharray="%s"' % dash if dash else ""))
        p.append('<text x="%d" y="%d" font-size="11">%s</text>' % (x + 26, y, text))
    p.append('<text x="%d" y="%.1f" font-size="11" text-anchor="end">90%%</text>' % (R - 4, ym(0.9) - 4))
    p.append('<text x="%d" y="%.1f" font-size="11" text-anchor="end">1 hz</text>' % (R - 4, em(1.0) - 4))
    p.append("</svg>")
    open(path, "w").write("\n".join(p) + "\n")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--quick", action="store_true")
    ap.add_argument("--bit", type=int, default=200)
    ap.add_argument("--json")
    ap.add_argument("--replot", help="draw the svg from a json of an earlier run")
    o = ap.parse_args()
    if o.replot:
        res = json.load(open(o.replot))
    else:
        q = o.quick
        res = {
            "afsk": afsk_sweep(range(5, 13, 2 if q else 1), 8 if q else 40, o.bit),
            "afsk_fade": afsk_sweep(range(8, 29, 4), 6 if q else 20, o.bit, fd=1.0),
            "dop1": doppler_sweep(range(0, 61, 8 if q else 4), 6 if q else 16, 1000),
            "dop10": doppler_sweep(range(4, 41, 8 if q else 4), 3 if q else 8, 10000),
        }
        if o.json:
            json.dump(res, open(o.json, "w"))
    for key, name in (("afsk", "no fading"), ("afsk_fade", "rayleigh fd 1 hz")):
        x = crossing(res[key], 0.9)
        print("afsk %s: 90%% of frames at %s" % (name, "%.1f db-hz, %.1f db in 15 khz" % (x, x - FM_DB) if x else "-"))
    for key in ("dop1", "dop10"):
        x = crossing([(a, b) for a, b, _ in res[key]], 1.0, log=True)
        print("%s: 1 hz rms at %s" % (key, "%.1f db-hz, %.1f db in 10 khz" % (x, x - CW_DB) if x else "-"))
    svg(res, os.path.join(HERE, "..", "docs", "snr.svg"))


if __name__ == "__main__":
    main()
