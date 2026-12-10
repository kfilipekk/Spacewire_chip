#per tap delays of the three tdc lines from post-route sdfs, a table a
#corner. a tap is BUFS buffers of src/tdc_line.v, its delay their A->X
#delays and the wires into them from the tap before (the first tap's input
#wire is the line's, not a tap's). an edge keeps its sense down the line, so
#rising and falling edges get a row each. with --skew a tap is instead
#where its flop sees the edge: the wire into D less the clock's arrival at
#its CLK, which is the bin the thermometer code really has.
#
#no code ends in the first tap, it only sets where the bins start, so the
#figures but the line's length are over the rest. dnl is each tap over the
#mean tap, less one, and inl the end-point fit, the running sum of dnl.
#taps/clk is how many whole taps an edge runs in a clock, one less than the
#ring's cal as codes count the first tap, short when the line ends first,
#and in brackets a clock over the mean tap.
#
#tools/tdc_taps.py [--bufs 2] [--skew] a.sdf b.sdf ...

import argparse
import os
import re

LINES = 3
TAPS = 192
PERIOD_PS = 16666

TRIP = re.compile(r"\(([-\d.]*):([-\d.]*):([-\d.]*)\)|\(\)")


def _typ(rest):
    #the typ of each triplet, rise then fall, in ps
    v = [float(m.group(2)) * 1000 if m.group(2) else None for m in TRIP.finditer(rest)]
    return (v[0], v[-1])


def parse(path):
    #wires as {to pin: (from pin, (rise, fall))}, cells as
    #{instance: (type, {(in, out): (rise, fall)})}
    wires, cells = {}, {}
    inst = ctype = None
    for line in open(path):
        s = line.strip()
        if s.startswith("(INTERCONNECT "):
            a, b, rest = s[14:].split(" ", 2)
            wires[b] = (a, _typ(rest))
        elif s.startswith("(CELLTYPE "):
            ctype = s[11:-2]
        elif s.startswith("(INSTANCE"):
            inst = s[10:-1]
            cells[inst] = (ctype, {})
        elif s.startswith("(IOPATH "):
            i, o, rest = s[8:].split(" ", 2)
            if not i.startswith("("):
                cells[inst][1][(i, o)] = _typ(rest)
    return wires, cells


def buf_name(line, tap, j, pfx=""):
    return "%su_time\\.u_line%d\\.g\\[%d\\]\\.u_dly%s" % (pfx, line, tap, "" if j == 0 else j + 1)


def clock_at(wires, cells, pin):
    #a rising clock's arrival at pin, back through the tree to the port
    t, edge = 0.0, 0
    while True:
        src, d = wires[pin]
        t += d[edge]
        if "." not in src:
            return t
        inst, out = src.rsplit(".", 1)
        ctype, paths = cells[inst]
        ins = [k for k in paths if k[1] == out]
        if len(ins) != 1:
            raise ValueError("cannot follow the clock through " + inst)
        t += paths[ins[0]][edge]
        if "inv" in ctype:
            edge ^= 1
        pin = inst + "." + ins[0][0]


def line_taps(wires, cells, line, bufs, skew=False):
    #each tap's delay in ps, a list for rising edges and one for falling
    pfx = "u_core\\." if any(k.startswith("u_core\\.") for k in cells) else ""
    flops = {}
    if skew:
        for b, (a, d) in wires.items():
            if a.endswith(".X") and b.endswith(".D") and "u_line%d\\." % line in a:
                flops[a] = (b[:-2], d)
    out = []
    for edge in (0, 1):
        taps, at = [], 0.0
        clk = [0.0] * TAPS
        for k in range(TAPS):
            for j in range(bufs):
                name = buf_name(line, k, j, pfx)
                if k or j:
                    at += wires[name + ".A"][1][edge]
                at += cells[name][1][("A", "X")][edge]
            if skew:
                flop, d = flops[name + ".X"]
                clk[k] = clock_at(wires, cells, flop + ".CLK")
                taps.append(at + d[edge] - clk[k])
            else:
                taps.append(at)
        if skew:
            #where the edges are against the mean clock, the line's start 0
            m = sum(clk) / TAPS
            taps = [b + m for b in taps]
        out.append([b - a for a, b in zip([0.0] + taps, taps)])
    return out


def stats(line):
    taps = line[1:]
    n = len(taps)
    mean = sum(taps) / n
    dnl = [t / mean - 1 for t in taps]
    inl, acc = [], 0.0
    for v in dnl:
        acc += v
        inl.append(acc)
    total, fit = 0.0, 0
    for t in taps:
        if total + t > PERIOD_PS:
            break
        total += t
        fit += 1
    return dict(mean=mean, lo=min(taps), hi=max(taps), dnl_lo=min(dnl), dnl_hi=max(dnl),
                inl=max(abs(v) for v in inl), line=sum(line) / 1000,
                fit=str(fit) if fit < n else "short", ideal=PERIOD_PS / mean)


def main():
    ap = argparse.ArgumentParser(description="per tap delays of the tdc lines from sdfs")
    ap.add_argument("sdf", nargs="+")
    ap.add_argument("--bufs", type=int, default=2, help="buffers a tap")
    ap.add_argument("--skew", action="store_true", help="taps as their flops see them")
    args = ap.parse_args()
    for path in args.sdf:
        wires, cells = parse(path)
        print(os.path.basename(path))
        print("  line edge   mean    min    max   dnl lsb        |inl| lsb  line ns  taps/clk")
        for line in range(LINES):
            for edge, taps in zip(("rise", "fall"), line_taps(wires, cells, line, args.bufs, args.skew)):
                s = stats(taps)
                print(f"  {line}    {edge}  {s['mean']:6.1f} {s['lo']:6.1f} {s['hi']:6.1f}"
                      f"  {s['dnl_lo']:+.2f}..{s['dnl_hi']:+.2f}  {s['inl']:6.2f}"
                      f"    {s['line']:6.2f}  {s['fit']:>5} ({s['ideal']:.1f})")
        print()


if __name__ == "__main__":
    main()
