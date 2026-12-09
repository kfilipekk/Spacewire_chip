#floorplan of a finished harden, every standard cell coloured by block.
#usage: plot_floorplan.py <final.def> <out.svg> [--lef cells.lef] [--png out.png]
#the netlist is flattened, so a cell's block comes from its own name, else
#the hierarchical net it drives, else the blocks of the cells it feeds,
#spread a hop a round. cell sizes from the lef, the lef from the run's
#resolved.json or the pdk
import glob
import json
import os
import re
import shutil
import subprocess
import sys
from collections import Counter, defaultdict

#blocks in legend order: key, label, colour (okabe style, colourblind checked)
BLOCKS = [
    ("eng0", "Engine 0", "#2a78d6"),
    ("eng1", "Engine 1", "#eb6834"),
    ("eng2", "Engine 2", "#1baf7a"),
    ("prog", "Program memory (latches)", "#eda100"),
    ("cfg", "Config latches", "#e87ba4"),
    ("line0", "TDC delay line 0", "#c4302f"),
    ("line1", "TDC delay line 1", "#c4302f"),
    ("line2", "TDC delay line 2", "#c4302f"),
    ("ring", "Ring oscillator", "#c4302f"),
    ("tdc", "TDC channels and control", "#4a3aa7"),
    ("host", "Host SPI", "#008300"),
    ("glue", "Top glue", "#8c8a84"),
    ("clock", "Clock tree", "#2b2b2b"),
    ("none", "Unattributed", "#cfcdc6"),
    ("phys", "Fill, decap, antenna", "#f1f0ec"),
]
NAME = {k: n for k, n, _ in BLOCKS}
COLOUR = {k: c for k, _, c in BLOCKS}
#pins that carry clocks and resets, never evidence of a block
CTRL_PINS = {"CLK", "GATE", "RESET_B", "GCLK", "SET_B"}
FANOUT_MAX = 24


def unesc(s):
    return s.replace("\\", "")


def hier(name):
    #block a hierarchical net or instance name sits in, None if anonymous
    m = re.match(r"eng_g\[(\d)\]_u_eng", name)
    if m:
        return "eng" + m.group(1)
    if name.startswith("u_prog."):
        return "prog"
    if re.match(r"cfg_g\[\d\]_u_cfg", name):
        return "cfg"
    m = re.match(r"u_time\.u_line(\d)", name)
    if m:
        return "line" + m.group(1)
    if name.startswith("u_time.u_ring"):
        return "ring"
    if name.startswith("u_time."):
        return "tdc"
    if name.startswith("u_host."):
        return "host"
    if re.match(r"(clknet|delaynet|clk$|clk_regs$)", name):
        return "clock"
    if re.match(r"(net\d+|_\d+_|VPWR|VGND)$", name):
        return None
    return "glue"


def find_lef(def_path):
    run = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(def_path))))
    try:
        cfg = json.load(open(os.path.join(run, "resolved.json")))
        for p in cfg.get("CELL_LEFS", []):
            if p.endswith("stdcell.lef") and os.path.exists(p):
                return p
    except (OSError, ValueError):
        pass
    root = os.environ.get("PDK_ROOT", os.path.expanduser("~/.cache/tt-ihp/pdk"))
    hits = sorted(glob.glob(os.path.join(root, "ciel/ihp-sg13/versions/*/ihp-sg13cmos5l/libs.ref/sg13cmos5l_stdcell/lef/sg13cmos5l_stdcell.lef")))
    if not hits:
        sys.exit("no stdcell lef found, pass --lef")
    return hits[-1]


def read_lef(path):
    size, outs, macro, pin = {}, defaultdict(set), None, None
    for line in open(path):
        t = line.split()
        if not t:
            continue
        if t[0] == "MACRO":
            macro = t[1]
        elif t[0] == "SIZE" and macro:
            size[macro] = (float(t[1]), float(t[3]))
        elif t[0] == "PIN":
            pin = t[1]
        elif t[0] == "DIRECTION" and t[1] == "OUTPUT" and macro:
            outs[macro].add(pin)
    return size, outs


def read_def(path):
    comps, nets, rows = {}, [], []
    die, unit, sect, cur = None, 1000.0, None, None
    pat = re.compile(r"\(\s*(\S+)\s+(\S+)\s*\)")
    with open(path) as f:
        for line in f:
            s = line.lstrip()
            if sect is None:
                if s.startswith("UNITS DISTANCE"):
                    unit = float(s.split()[3])
                elif s.startswith("DIEAREA"):
                    v = [float(x) for x in re.findall(r"-?\d+", s)]
                    die = (v[0] / unit, v[1] / unit, v[2] / unit, v[3] / unit)
                elif s.startswith("ROW "):
                    t = s.split()
                    rows.append((float(t[3]) / unit, float(t[4]) / unit, int(t[7]), float(t[11]) / unit))
                elif s.startswith("COMPONENTS"):
                    sect = "c"
                elif s.startswith("NETS"):
                    sect = "n"
                continue
            if s.startswith("END "):
                if cur:
                    nets.append(cur)
                sect, cur = None, None
                continue
            if sect == "c" and s.startswith("- "):
                m = re.match(r"- (\S+) (\S+) .*?\+ (?:PLACED|FIXED) \( (-?\d+) (-?\d+) \) (\S+)", s)
                if m:
                    comps[unesc(m.group(1))] = (m.group(2), float(m.group(3)) / unit, float(m.group(4)) / unit, m.group(5))
            elif sect == "n":
                if s.startswith("- "):
                    if cur:
                        nets.append(cur)
                    head = s.split("+", 1)[0]
                    cur = [unesc(s.split()[1]), [(unesc(c), p) for c, p in pat.findall(head)], "+" not in s]
                elif cur and cur[2]:
                    #connections can wrap onto further lines until the first +
                    head = s.split("+", 1)[0]
                    cur[1].extend((unesc(c), p) for c, p in pat.findall(head))
                    cur[2] = "+" not in s
    return die, rows, comps, [(n, c) for n, c, _ in nets]


def classify_inst(name, cell):
    if re.search(r"_(fill|decap|antenna|tap|endcap)", cell):
        return "phys"
    if re.match(r"(clkbuf|clkload|delaybuf)", name):
        return "clock"
    if re.match(r"(input|output)\d+$", name):
        return "glue"
    if re.match(r"(_\d+_|_\d+__\d+|fanout\d+|hold\d+|rebuffer\d+|wire\d+|max_cap\d+|split\d+)$", name):
        return None
    return hier(name)


def attribute(comps, nets, outs):
    #yosys names a top level net after a port it reaches, so engine 0's or
    #config 0's port names turn up on buses shared by all three. a net
    #named in one copy with no twin in the others is top glue
    twins = defaultdict(set)
    for nname, _ in nets:
        m = re.match(r"(eng|cfg)_g\[(\d)\](.*)$", nname)
        if m:
            twins[(m.group(1), m.group(3))].add(m.group(2))
    alias = {}
    for nname, _ in nets:
        m = re.match(r"(eng|cfg)_g\[(\d)\](.*)$", nname)
        if m and len(twins[(m.group(1), m.group(3))]) == 1:
            alias[nname] = "glue"
    label, how, hops = spread(comps, nets, outs, alias)
    return label, how, hops, len(alias)


def spread(comps, nets, outs, shared):
    label, how = {}, {}
    for n, (cell, _, _, _) in comps.items():
        b = classify_inst(n, cell)
        if b:
            label[n], how[n] = b, "name"
    #the driver of a named net is in that net's block, and a flop sampling
    #a delay line tap is part of the line
    drive, tap = defaultdict(Counter), {}
    fan, adj = defaultdict(list), defaultdict(list)
    for nname, conns in nets:
        cells = [(c, p) for c, p in conns if c in comps and p not in CTRL_PINS]
        #a tie cell holds one flop's reset off, and goes with that flop
        ties = [c for c, p in conns if c in comps and "_tie" in comps[c][0] and p in outs[comps[c][0]]]
        for c in ties:
            fan[c].append([o for o, p in conns if o in comps and o != c])
        b = shared[nname] if nname in shared else hier(nname)
        drv = [c for c, p in cells if p in outs[comps[c][0]]]
        if b and b != "clock":
            for c in drv:
                drive[c][b] += 1
            if b.startswith("line"):
                for c, p in cells:
                    if p == "D" and comps[c][0].startswith("sg13cmos5l_df"):
                        tap[c] = b
        if b != "clock" and 2 <= len(cells) <= FANOUT_MAX:
            ids = [c for c, _ in cells]
            for c in ids:
                adj[c].append(ids)
            for c in drv:
                fan[c].append([o for o in ids if o != c])
    for c in comps:
        if c in label:
            continue
        if c in tap:
            label[c], how[c] = tap[c], "net"
        elif drive[c]:
            label[c], how[c] = drive[c].most_common(1)[0][0], "net"
    #then spread labels one hop a round: logic goes with the cells it
    #feeds, and only when none of those is known yet with any neighbour
    def votes(c, groups):
        v = Counter()
        for ids in groups:
            lab = [label[o] for o in ids if o in label and label[o] not in ("phys", "clock", "none")]
            for b in lab:
                v[b] += 1.0 / len(lab)
        return v
    hops = Counter()
    for r in range(1, 60):
        new = {}
        for c in comps:
            if c not in label:
                v = votes(c, fan[c])
                if v:
                    new[c] = v.most_common(1)[0][0]
        if not new:
            for c in comps:
                if c not in label:
                    v = votes(c, adj[c])
                    if v:
                        new[c] = v.most_common(1)[0][0]
        if not new:
            break
        for c, b in new.items():
            label[c], how[c] = b, "hop"
        hops[r] = len(new)
    for c in comps:
        if c not in label:
            label[c], how[c] = "none", "none"
    return label, how, hops


def svg_text(x, y, s, size=12, anchor="start", weight="normal", fill="#222", halo=False):
    h = ' stroke="#fff" stroke-width="3" paint-order="stroke" stroke-linejoin="round"' if halo else ""
    return '<text x="%.1f" y="%.1f" font-size="%g" text-anchor="%s" font-weight="%s" fill="%s"%s>%s</text>' % (x, y, size, anchor, weight, fill, h, s)


def pct(v, q):
    v = sorted(v)
    return v[min(len(v) - 1, int(q * len(v)))]


def main():
    args = sys.argv[1:]
    lef = png = None
    if "--lef" in args:
        i = args.index("--lef")
        lef = args[i + 1]
        del args[i:i + 2]
    if "--png" in args:
        i = args.index("--png")
        png = args[i + 1]
        del args[i:i + 2]
    if len(args) != 2:
        sys.exit("usage: plot_floorplan.py <final.def> <out.svg> [--lef cells.lef] [--png out.png]")
    def_path, out = args
    if png is None:
        png = os.path.splitext(out)[0] + ".png"
    lef = lef or find_lef(def_path)
    size, outs = read_lef(lef)
    die, rows, comps, nets = read_def(def_path)
    label, how, hops, nshared = attribute(comps, nets, outs)
    build = next((p for p in os.path.abspath(def_path).split(os.sep) if p.startswith("build")), os.path.basename(def_path))
    x0, y0, x1, y1 = die
    dw, dh = x1 - x0, y1 - y0
    rh = rows[1][1] - rows[0][1] if len(rows) > 1 else 3.78
    core = sum(n * step * rh for _, _, n, step in rows)
    area, count = Counter(), Counter()
    for c, (cell, _, _, _) in comps.items():
        w, h = size.get(cell, (0.0, 0.0))
        area[label[c]] += w * h
        count[label[c]] += 1
    logic = [c for c in comps if label[c] != "phys"]
    logic_area = sum(area[k] for k in area if k != "phys")
    util = logic_area / core if core else 0.0
    #report
    print("%s: %d components, %d cells, core %.0f um2, utilisation %.1f%%" % (build, len(comps), len(logic), core, util * 100))
    hw = Counter(how[c] for c in logic)
    print("attributed by name %d, by named net %d, by propagation %d in %d rounds, left %d (%.2f%%), %d port named nets reassigned" % (
        hw["name"], hw["net"], hw["hop"], len(hops), hw["none"], 100.0 * hw["none"] / len(logic), nshared))
    for k, n, _ in BLOCKS:
        print("  %-28s %6d cells %10.0f um2 %5.1f%% of die" % (n, count[k], area[k], 100 * area[k] / (dw * dh)))
    #layout, die in um scaled to px
    S = 0.78
    ML, MT, CW = 40, 110, 330
    W = int(dw * S) + 2 * ML + CW
    DX, DY = ML, MT
    def px(x, y):
        return DX + (x - x0) * S, DY + (y1 - y) * S
    leg_y = MT + dh * S + 110
    H = int(leg_y + 7 * 22 + 50)
    p = ['<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Helvetica, Arial, sans-serif" font-size="12" fill="#222">' % (W, H, W, H)]
    p.append('<rect width="%d" height="%d" fill="#fff"/>' % (W, H))
    p.append(svg_text(ML, 34, "tt_um_kfilipekk_pemu, placed and routed (%s)" % build, 20, weight="bold"))
    p.append(svg_text(ML, 58, "IHP sg13cmos5l, 8x4 Tiny Tapeout tiles, %.0f x %.0f um. %d standard cells, %.0f um2, %.1f%% of the core; the rest is fill and decap." % (
        dw, dh, len(logic), logic_area, util * 100), 13, fill="#52514e"))
    p.append(svg_text(ML, 78, "Cells coloured by block: %.0f%% by their own name or the named net they drive, %.0f%% by the cells they feed, %d left over." % (
        100.0 * (hw["name"] + hw["net"]) / len(logic), 100.0 * hw["hop"] / len(logic), hw["none"]), 13, fill="#52514e"))
    #die and core, the core tint stands for fill and decap
    p.append('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="#fafaf8" stroke="#52514e" stroke-width="1"/>' % (DX, DY, dw * S, dh * S))
    if rows:
        cx0 = min(r[0] for r in rows)
        cy0 = min(r[1] for r in rows)
        cx1 = max(r[0] + r[2] * r[3] for r in rows)
        cy1 = max(r[1] for r in rows) + rh
        a, b = px(cx0, cy1)
        p.append('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s"/>' % (a, b, (cx1 - cx0) * S, (cy1 - cy0) * S, COLOUR["phys"]))
    #cells merged into runs along each row, one path per block
    runs = defaultdict(list)
    byrow = defaultdict(list)
    for c, (cell, x, y, _) in comps.items():
        if label[c] == "phys" or cell not in size:
            continue
        byrow[round(y, 3)].append((x, size[cell][0], size[cell][1], label[c]))
    for y, cells in byrow.items():
        cells.sort()
        cur = None
        for x, w, h, b in cells:
            if cur and cur[3] == b and abs(cur[0] + cur[1] - x) < 1e-3:
                cur[1] += w
            else:
                if cur:
                    runs[cur[3]].append((cur[0], y, cur[1], cur[2]))
                cur = [x, w, h, b]
        if cur:
            runs[cur[3]].append((cur[0], y, cur[1], cur[2]))
    inset = 0.25
    for k, n, col in BLOCKS:
        if k == "phys" or not runs[k]:
            continue
        d = []
        for x, y, w, h in runs[k]:
            a, b = px(x, y + h - inset)
            d.append("M%.2f %.2fh%.2fv%.2fh%.2fz" % (a, b, w * S, (h - 2 * inset) * S, -w * S))
        p.append('<path fill="%s" d="%s"><title>%s: %d cells, %.0f um2</title></path>' % (col, "".join(d), n, count[k], area[k]))
    #delay line chains drawn as a thread through their cells, in tap order
    callouts = []
    dash = {"line0": ("", "solid"), "line1": ("4 2", "dashed"), "line2": ("1 2", "dotted")}
    for k in ("line0", "line1", "line2"):
        pts = []
        for c, (cell, x, y, _) in comps.items():
            m = re.match(r"u_time\.u_line%s\.g\[(\d+)\]\.u_dly(\d?)$" % k[-1], c)
            if m and cell in size:
                w, h = size[cell]
                pts.append((int(m.group(1)), m.group(2), x + w / 2, y + h / 2))
        if not pts:
            continue
        pts.sort()
        xy = [px(x, y) for _, _, x, y in pts]
        da = ' stroke-dasharray="%s"' % dash[k][0] if dash[k][0] else ""
        p.append('<polyline points="%s" fill="none" stroke="#3d0a0a" stroke-width="0.8"%s stroke-linejoin="round" opacity="0.8"/>' % (" ".join("%.1f,%.1f" % q for q in xy), da))
        p.append('<circle cx="%.1f" cy="%.1f" r="3" fill="#3d0a0a" stroke="#fff" stroke-width="1"/>' % xy[0])
        hop = sum(((pts[i + 1][2] - pts[i][2]) ** 2 + (pts[i + 1][3] - pts[i][3]) ** 2) ** 0.5 for i in range(len(pts) - 1))
        xs, ys = [q[2] for q in pts], [q[3] for q in pts]
        callouts.append((xy[0], NAME[k] + " (%s thread)" % dash[k][1],
                         "%d buffers from the input (dot), %.1f mm of hops" % (len(pts), hop / 1000),
                         "over %.0f x %.0f um" % (max(xs) - min(xs), max(ys) - min(ys))))
    #latch memory and ring outlined
    for k, sel in (("prog", r"u_prog\.u_mem\."), ("ring", r"u_time\.u_ring\.")):
        xs = [comps[c][1] for c in comps if re.match(sel, c)]
        ys = [comps[c][2] for c in comps if re.match(sel, c)]
        if not xs:
            continue
        bx0, bx1, by0, by1 = pct(xs, 0.02), pct(xs, 0.98) + 4, pct(ys, 0.02), pct(ys, 0.98) + 3.78
        if (bx1 - bx0) * S < 16:
            bx0, bx1 = (bx0 + bx1) / 2 - 8 / S, (bx0 + bx1) / 2 + 8 / S
        if (by1 - by0) * S < 16:
            by0, by1 = (by0 + by1) / 2 - 8 / S, (by0 + by1) / 2 + 8 / S
        a, b = px(bx0, by1)
        for st in ('stroke="#fff" stroke-width="3.5"', 'stroke="#222" stroke-width="1.4" stroke-dasharray="5 3"'):
            p.append('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="none" %s/>' % (a, b, (bx1 - bx0) * S, (by1 - by0) * S, st))
        if k == "prog":
            nl = sum(1 for c in comps if re.match(sel, c) and comps[c][0].startswith("sg13cmos5l_dl"))
            callouts.append(((a + (bx1 - bx0) * S, b + (by1 - by0) * S / 2), "Latch program memory (dashed box)",
                             "%d latches, %d clock gates, %.0f um2" % (nl, len(xs) - nl, area[k]), "with its read muxes and write decode"))
        else:
            callouts.append(((a + (bx1 - bx0) * S, b + (by1 - by0) * S / 2), "Ring oscillator (dashed box)",
                             "%d named cells, %.0f um2" % (len(xs), area[k]), "the TDC's on chip calibration source"))
    #block names on the map, in the densest patch of each block, and only
    #where that block is most of the cells around it
    G = 40.0
    bins, tot = defaultdict(Counter), Counter()
    for c in logic:
        key = (int(comps[c][1] // G), int(comps[c][2] // G))
        bins[label[c]][key] += 1
        tot[key] += 1
    for k in ("eng0", "eng1", "eng2", "prog", "cfg", "tdc", "host", "glue"):
        if not bins[k]:
            continue
        def score(key):
            return sum(bins[k][(key[0] + i, key[1] + j)] for i in (-1, 0, 1) for j in (-1, 0, 1))
        key = max(bins[k], key=score)
        near = sum(tot[(key[0] + i, key[1] + j)] for i in (-1, 0, 1) for j in (-1, 0, 1))
        if score(key) < 0.3 * near:
            continue
        a, b = px((key[0] + 0.5) * G, (key[1] + 0.5) * G)
        p.append(svg_text(a, b + 5, NAME[k], 15, "middle", "bold", halo=True))
    #callouts in a column right of the die, in the order of their targets
    callouts.sort(key=lambda c: c[0][1])
    cx = DX + dw * S + 40
    ys, last = [], MT + 10
    for (ax, ay), _, _, _ in callouts:
        y = max(ay - 10, last)
        ys.append(y)
        last = y + 62
    over = last - 62 - (MT + dh * S - 40)
    if over > 0:
        ys = [max(MT + 10 + 62 * i, y - over) for i, y in enumerate(ys)]
    for ((ax, ay), t, d1, d2), ty in zip(callouts, ys):
        pts = "%.1f,%.1f %.1f,%.1f %.1f,%.1f" % (cx - 6, ty - 4, cx - 22, ty - 4, ax, ay)
        p.append('<polyline points="%s" fill="none" stroke="#fff" stroke-width="3" opacity="0.9"/>' % pts)
        p.append('<polyline points="%s" fill="none" stroke="#222" stroke-width="1"/>' % pts)
        p.append('<circle cx="%.1f" cy="%.1f" r="2.2" fill="#222"/>' % (ax, ay))
        p.append(svg_text(cx, ty, t, 13, weight="bold"))
        p.append(svg_text(cx, ty + 17, d1, 12, fill="#52514e"))
        p.append(svg_text(cx, ty + 33, d2, 12, fill="#52514e"))
    #scale bar
    a, b = DX + dw * S - 220, DY + dh * S + 22
    p.append('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#222" stroke-width="2"/>' % (a, b, a + 200 * S, b))
    p.append(svg_text(a + 100 * S, b + 16, "200 um", 11, "middle"))
    #legend, three columns
    p.append(svg_text(ML, leg_y - 26, "Block", 12, weight="bold"))
    cols = [ML, ML + (W - 2 * ML) / 3, ML + 2 * (W - 2 * ML) / 3]
    for i, (k, n, col) in enumerate(BLOCKS):
        x = cols[i // 5]
        y = leg_y + (i % 5) * 24
        p.append('<rect x="%.1f" y="%.1f" width="14" height="14" fill="%s" stroke="#888" stroke-width="0.5"/>' % (x, y - 11, col))
        p.append(svg_text(x + 22, y, n, 12))
        p.append(svg_text(x + 240, y, "%d" % count[k], 12, "end", fill="#52514e"))
        p.append(svg_text(x + 330, y, "%.0f um2" % area[k], 12, "end", fill="#52514e"))
        share = 100 * area[k] / (dw * dh)
        p.append(svg_text(x + 390, y, "%.1f%%" % share if share >= 0.1 or not area[k] else "&lt;0.1%", 12, "end", fill="#52514e"))
    p.append(svg_text(ML, leg_y + 5 * 24 + 14, "Columns: cells, cell area from the LEF, share of the die. Clock tree includes %d buffers on the gated latch write clocks." % (
        sum(1 for c in comps if label[c] == "clock" and re.search(r"u_(prog|cfg)", c))), 11, fill="#52514e"))
    p.append("</svg>")
    with open(out, "w") as f:
        f.write("\n".join(p) + "\n")
    print("wrote %s, %d kB" % (out, os.path.getsize(out) // 1024))
    to_png(out, png, W, H)


def to_png(svg, png, w, h):
    svg, png = os.path.abspath(svg), os.path.abspath(png)
    if shutil.which("rsvg-convert"):
        cmd = ["rsvg-convert", "-z", "2", "-o", png, svg]
    elif shutil.which("inkscape"):
        cmd = ["inkscape", svg, "--export-dpi=192", "--export-filename=" + png]
    else:
        chrome = next((c for c in ("chromium", "chromium-browser", "google-chrome") if shutil.which(c)), None)
        if not chrome:
            print("no svg converter, skipped the png")
            return
        cmd = [chrome, "--headless", "--disable-gpu", "--hide-scrollbars", "--force-device-scale-factor=2",
               "--window-size=%d,%d" % (w, h), "--screenshot=" + png, "file://" + svg]
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode == 0 and os.path.exists(png):
        print("wrote %s, %d kB" % (png, os.path.getsize(png) // 1024))
    else:
        print("png failed: %s" % r.stderr.strip()[-300:])


if __name__ == "__main__":
    main()
