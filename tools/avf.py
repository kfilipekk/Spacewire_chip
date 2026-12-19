#architectural vulnerability from the gate level campaign in docs/seu_gl.csv:
#the share of injected faults that put a wrong level on an output, and the
#share that do it silently, by mode, fault kind and region, with wilson 95%
#intervals. regions and cell counts come from tools/seu_campaign.py's labels
#
#python3 tools/avf.py              the tables, as markdown
#python3 tools/avf.py --json       the same numbers as json
#python3 tools/avf.py --budget     output errors a year against an upset rate
import argparse
import csv
import json
import math
import os
import sys
from collections import Counter

import seu_campaign as sc

MODES = ("tmr", "plain")
KINDS = ("seu", "set", "set_edge")
#the label regions, the three engines taken together
GROUP = {"eng0": "engines", "eng1": "engines", "eng2": "engines"}
ORDER = ["engines", "shared", "pins", "voter", "tmr", "host", "dac", "dbg",
         "reset", "clock", "time", "insync", "irq", "unloaded"]
STATE = ("dfrbpq", "dlhrq", "lgcp")


def region(lab, cell):
    #a kept cell the labels missed (the trims' inverters) is counted apart
    r = lab.get(cell, {}).get("region", "unlabelled")
    return GROUP.get(r, r)


def load():
    #the labels belong to the netlist the campaign ran on: rebuilding them
    #here from a default netlist would label a different chip
    if not os.path.exists(os.path.join(sc.BUILD, "labels.json")):
        sys.exit("no labels: run tools/seu_campaign.py report --synth <synthesis netlist> first")
    lab = sc.labels()
    rows = [r for r in sc.rows_of(sc.CSV) if r["kind"] != "none"]
    return lab, rows


def rate(rs):
    n = len(rs)
    wrong = sum(r["outcome"] in sc.WRONG for r in rs)
    #silent: wrong pins, no flag, the host port answers and every byte went
    #out. lost: no flag, the port answers, fewer bytes decode. neither
    #raises anything on the chip, so unflagged is both
    silent = sum(r["outcome"] == "sdc" for r in rs)
    lost = sum(r["outcome"] == "lost" for r in rs)
    hang = sum(r["outcome"] in ("hang", "error") for r in rs)
    #v3.3: a host that checks the write count (0x8007) sees what left it short
    hidden = sum(r["outcome"] in ("sdc", "lost") and r.get("wcnt_ok", "1") != "0" for r in rs)
    return dict(n=n, wrong=wrong, silent=silent, lost=lost, unflagged=silent + lost, hang=hang,
                hidden=hidden, hidden_ci=sc.wilson(hidden, n),
                wrong_ci=sc.wilson(wrong, n), silent_ci=sc.wilson(silent, n),
                unflagged_ci=sc.wilson(silent + lost, n))


def cell_counts(lab):
    cs = sc.cells(os.path.join(sc.BUILD, "nl.v"))
    allc, state = Counter(), Counter()
    for inst, v in lab.items():
        if not v.get("region"):
            continue
        g = GROUP.get(v["region"], v["region"])
        allc[g] += 1
        if any(t in cs[inst][0] for t in STATE):
            state[g] += 1
    kinds = Counter()
    for typ, _ in cs.values():
        for t in STATE:
            if t in typ:
                kinds[t] += 1
    return allc, state, kinds


def pc(k, n, ci):
    return f"{k}/{n} = {100 * k / n:.2f}% ({100 * ci[0]:.2f}-{100 * ci[1]:.2f})" if n else "-"


def tables(lab, rows):
    out = {"class": {}, "region": {}}
    for m in MODES:
        for k in KINDS:
            out["class"][f"{m} {k}"] = rate([r for r in rows if r["mode"] == m and r["kind"] == k])
    regs = [g for g in ORDER if any(region(lab, r["cell"]) == g for r in rows)]
    for g in regs:
        for m in MODES:
            for k in KINDS + ("all",):
                rs = [r for r in rows if r["mode"] == m and (k == "all" or r["kind"] == k)
                      and region(lab, r["cell"]) == g]
                out["region"][f"{g} {m} {k}"] = rate(rs)
    allc, state, kinds = cell_counts(lab)
    out["cells"] = dict(allc)
    out["state"] = dict(state)
    out["kinds"] = dict(kinds)
    out["regions"] = regs
    #upsets by what was flipped: flops, latches (program and configuration),
    #clock gates
    for t in STATE:
        for m in MODES:
            out["class"][f"{m} seu {t}"] = rate([r for r in rows if r["mode"] == m
                                                 and r["kind"] == "seu" and r["type"].startswith(t)])
    return out


def show(t):
    print("by mode and fault kind: wrong = any output wrong; unflagged = wrong with no flag "
          "and the host port still answering, either wrong data with every byte out (silent) "
          "or fewer than the four bytes decoded (lost); hang = the host port stopped answering\n")
    print("| mode | fault | runs | wrong | unflagged | silent | lost | hang | unflagged with the count checked |")
    print("| --- | --- | --- | --- | --- | --- | --- | --- | --- |")
    for key, v in t["class"].items():
        m, k = key.split(" ", 1)
        print(f"| {m} | {k} | {v['n']} | {pc(v['wrong'], v['n'], v['wrong_ci'])} | "
              f"{pc(v['unflagged'], v['n'], v['unflagged_ci'])} | "
              f"{pc(v['silent'], v['n'], v['silent_ci'])} | {v['lost']} | {v['hang']} | "
              f"{pc(v['hidden'], v['n'], v['hidden_ci'])} |")
    ncell = sum(t["cells"].values())
    nstate = sum(t["state"].values())
    print(f"\nby region, seu: {nstate} state elements, {ncell} cells labelled\n")
    print("| region | cells | share | state | share | mode | seu wrong | seu unflagged | all kinds wrong |")
    print("| --- | --- | --- | --- | --- | --- | --- | --- | --- |")
    for g in t["regions"]:
        c, s = t["cells"].get(g, 0), t["state"].get(g, 0)
        for m in MODES:
            v = t["region"][f"{g} {m} seu"]
            a = t["region"][f"{g} {m} all"]
            head = (f"| {g} | {c} | {100 * c / ncell:.1f}% | {s} | {100 * s / nstate:.1f}% "
                    if m == "tmr" else "| | | | | ")
            print(head + f"| {m} | {pc(v['wrong'], v['n'], v['wrong_ci'])} | "
                  f"{pc(v['unflagged'], v['n'], v['unflagged_ci'])} | "
                  f"{pc(a['wrong'], a['n'], a['wrong_ci'])} |")
    #the chip's seu avf again, each region's measured rate weighted by its
    #share of the state elements, a check on the sampling
    for m in MODES:
        w = sum(t["state"].get(g, 0) / nstate * t["region"][f"{g} {m} seu"]["wrong"]
                / t["region"][f"{g} {m} seu"]["n"]
                for g in t["regions"] if t["region"][f"{g} {m} seu"]["n"])
        print(f"\n{m} seu wrong, regions weighted by state elements: {100 * w:.2f}%", end="")
    print()
    print("\nstate elements by kind: " + ", ".join(f"{k} {n}" for k, n in sorted(t["kinds"].items())))


#the upset rate a bit a day is not known for this process, so it is swept
#over decades, not quoted. one engine's state elements, flops, latches and
#clock gates, are what a scrub and resync bring back into step
LAMBDAS = (1e-9, 1e-8, 1e-7, 1e-6)
SCRUB = (("1 h", 1 / 24), ("1 day", 1), ("30 days", 30), ("never (1 yr)", 365.25))
YEAR = 365.25


def two_of_three(r, t):
    #chance that two or more of three engines are out of step by the end
    #of a repair interval t, each going out at rate r
    p = 1 - math.exp(-r * t)
    return 3 * p * p * (1 - p) + p ** 3


def budget(t):
    n = sum(t["kinds"].values())
    ne = t["state"]["engines"] // 3
    print(f"N = {n} state elements, N_e = {ne} an engine; rates are events a year\n")
    a = {m: t["class"][f"{m} seu"] for m in MODES}

    def rng(lam, v, key):
        k = v[key]
        lo, hi = v[key + "_ci"]
        u = lam * n * YEAR
        return f"{u * k / v['n']:.2g} ({u * lo:.2g}-{u * hi:.2g})"
    print("| lambda /bit/day | upsets on chip | plain wrong | plain unflagged | tmr wrong | tmr unflagged |")
    print("| --- | --- | --- | --- | --- | --- |")
    for lam in LAMBDAS:
        print(f"| {lam:.0e} | {lam * n * YEAR:.2g} | {rng(lam, a['plain'], 'wrong')} | "
              f"{rng(lam, a['plain'], 'unflagged')} | {rng(lam, a['tmr'], 'wrong')} | "
              f"{rng(lam, a['tmr'], 'unflagged')} |")
    print("\ntmr, two engines out of step before a scrub and resync, f_d = 1 "
          "(every upset leaves its engine out of step, the worst case)\n")
    print("| lambda /bit/day | " + " | ".join(f"T = {name}" for name, _ in SCRUB) + " |")
    print("|---" * (len(SCRUB) + 1) + "|")
    for lam in LAMBDAS:
        r = lam * ne
        print(f"| {lam:.0e} | " + " | ".join(f"{two_of_three(r, d) * YEAR / d:.2g}"
                                            for _, d in SCRUB) + " |")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--budget", action="store_true")
    a = ap.parse_args()
    t = tables(*load())
    if a.budget:
        budget(t)
    elif a.json:
        print(json.dumps(t, indent=1))
    else:
        show(t)


if __name__ == "__main__":
    main()
