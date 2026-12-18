#fault escape map: every cell faint grey, injected cells dotted by outcome.
#usage: plot_seu_map.py <final.def> <out.svg> [--csv docs/seu_gl.csv] [--mode tmr|plain]
#red means the fault reached the pins, pale means masked or corrected.
import os
import sys
from collections import Counter

from plot_floorplan import find_lef, read_lef, read_def, svg_text
import seu_campaign as sc
from seu_campaign import rows_of, plain, WRONG

#colourblind safe: okabe ito sky blue for contained faults, vermillion red
C_PALE = "#56b4e9"
C_RED = "#d55e00"
C_FAINT = "#e4e2dc"
C_DIE = "#fafaf8"
C_EDGE = "#52514e"


def main():
    args = sys.argv[1:]
    csv_path, mode = os.path.join("docs", "seu_gl.csv"), "tmr"
    if "--csv" in args:
        i = args.index("--csv")
        csv_path = args[i + 1]
        del args[i:i + 2]
    if "--mode" in args:
        i = args.index("--mode")
        mode = args[i + 1]
        del args[i:i + 2]
    if len(args) != 2 or mode not in ("tmr", "plain"):
        sys.exit("usage: plot_seu_map.py <final.def> <out.svg> [--csv docs/seu_gl.csv] [--mode tmr|plain]")
    def_path, out = args

    lef = find_lef(def_path)
    size, _ = read_lef(lef)
    die, rows, comps, _ = read_def(def_path)
    x0, y0, x1, y1 = die
    dw, dh = x1 - x0, y1 - y0

    #csv cell names are the plain form of the def component names
    by_plain = {plain(c): c for c in comps}
    all_rows = rows_of(csv_path)
    #the controls inject nothing, so they are not faults
    sel = [r for r in all_rows if r["mode"] == mode and r["kind"] != "none"]
    lab = {}
    if os.path.exists(os.path.join(sc.BUILD, "labels.json")):
        lab = sc.labels()
    oc = Counter(r["outcome"] for r in sel)
    n_runs = len(sel)
    n_masked = oc["masked"]
    n_corr = oc["corrected"]
    n_wrong = sum(1 for r in sel if r["outcome"] in WRONG)

    #a cell is red if any fault there reached the pins, else pale
    wrong_cells, pale_cells = set(), set()
    missing = set()
    for r in sel:
        if not r["cell"]:
            continue
        c = by_plain.get(r["cell"])
        if c is None:
            missing.add(r["cell"])
            continue
        if r["outcome"] in WRONG:
            wrong_cells.add(c)
        elif r["outcome"] in ("masked", "corrected"):
            pale_cells.add(c)
    pale_cells -= wrong_cells
    where = Counter(lab.get(r["cell"], {}).get("region", "?") for r in sel if r["outcome"] in WRONG)

    #layout
    S = 0.78
    ML = 40
    MT = 140
    MB = 40
    W = int(dw * S) + 2 * ML
    H = MT + int(dh * S) + MB
    DX, DY = ML, MT

    def px(x, y):
        return DX + (x - x0) * S, DY + (y1 - y) * S

    p = ['<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" font-family="Helvetica, Arial, sans-serif" font-size="12" fill="#222">' % (W, H, W, H)]
    p.append('<rect width="%d" height="%d" fill="#fff"/>' % (W, H))
    title = "%s mode, %s runs: %s of %s faults reached the pins" % (
        mode.upper(), format(n_runs, ","), format(n_wrong, ","), format(n_runs, ","))
    p.append(svg_text(ML, 52, title, 20, weight="bold"))

    #die
    p.append('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s" stroke="%s" stroke-width="1"/>' % (
        DX, DY, dw * S, dh * S, C_DIE, C_EDGE))

    #every cell, merged along each row into faint grey runs
    byrow = {}
    for c, (cell, x, y, _) in comps.items():
        if cell not in size:
            continue
        byrow.setdefault(round(y, 3), []).append((x, size[cell][0], size[cell][1]))
    d = []
    for y, cells in byrow.items():
        cells.sort()
        cx0 = cw = ch = None
        for x, w, h in cells:
            if cx0 is not None and abs(cx0 + cw - x) < 1e-3:
                cw += w
            else:
                if cx0 is not None:
                    a, b = px(cx0, y + ch)
                    d.append("M%.2f %.2fh%.2fv%.2fh%.2fz" % (a, b, cw * S, ch * S, -cw * S))
                cx0, cw, ch = x, w, h
        if cx0 is not None:
            a, b = px(cx0, y + ch)
            d.append("M%.2f %.2fh%.2fv%.2fh%.2fz" % (a, b, cw * S, ch * S, -cw * S))
    p.append('<path fill="%s" d="%s"/>' % (C_FAINT, "".join(d)))

    #injected cells: small pale dots, then red for wrong output
    def centre(c):
        cell, x, y, _ = comps[c]
        w, h = size.get(cell, (0.0, 0.0))
        return px(x + w / 2, y + h / 2)

    p.append('<g fill="%s" fill-opacity="0.55">' % C_PALE)
    for c in sorted(pale_cells):
        q = centre(c)
        p.append('<circle cx="%.1f" cy="%.1f" r="1.8"/>' % q)
    p.append('</g>')
    p.append('<g fill="%s" fill-opacity="0.95">' % C_RED)
    for c in sorted(wrong_cells):
        q = centre(c)
        p.append('<circle cx="%.1f" cy="%.1f" r="4.5"/>' % q)
    p.append('</g>')
    #each red dot named by its region, when the campaign's labels are here
    if lab:
        for c in sorted(wrong_cells):
            reg = lab.get(plain(c), {}).get("region")
            if reg:
                x, y = centre(c)
                p.append(svg_text(x + 7, y + 4, reg, 11))

    #legend in the top right corner, all counts from the csv
    lw, lh = 300, 130 if where and lab else 112
    lx, ly = W - ML - lw, 16
    p.append('<rect x="%.1f" y="%.1f" width="%d" height="%d" fill="#fff" stroke="#888" stroke-width="1" rx="4"/>' % (lx, ly, lw, lh))
    p.append(svg_text(lx + 14, ly + 24, "Mode: %s" % mode, 13, weight="bold"))
    p.append(svg_text(lx + 14, ly + 44, "Runs: %s" % format(n_runs, ","), 12))
    p.append('<circle cx="%.1f" cy="%.1f" r="3" fill="%s" fill-opacity="0.55"/>' % (lx + 20, ly + 60, C_PALE))
    p.append(svg_text(lx + 34, ly + 64, "Masked: %s" % format(n_masked, ","), 12))
    p.append('<circle cx="%.1f" cy="%.1f" r="3" fill="%s" fill-opacity="0.55"/>' % (lx + 20, ly + 78, C_PALE))
    p.append(svg_text(lx + 34, ly + 82, "Corrected: %s" % format(n_corr, ","), 12))
    p.append('<circle cx="%.1f" cy="%.1f" r="4.5" fill="%s"/>' % (lx + 20, ly + 96, C_RED))
    p.append(svg_text(lx + 34, ly + 100, "Wrong output: %s" % format(n_wrong, ","), 12))
    if where and lab:
        p.append(svg_text(lx + 14, ly + 120, "where: " + ", ".join("%s %d" % kv for kv in where.most_common()), 12))
    p.append("</svg>")

    with open(out, "w") as f:
        f.write("\n".join(p) + "\n")
    print("%s: runs %d, masked %d, corrected %d, wrong %d (%d pale cells, %d red cells)" % (
        mode, n_runs, n_masked, n_corr, n_wrong, len(pale_cells), len(wrong_cells)))
    if missing:
        print("  %d csv cells not in the def" % len(missing))
    print("wrote %s, %d kB" % (out, os.path.getsize(out) // 1024))


if __name__ == "__main__":
    main()
