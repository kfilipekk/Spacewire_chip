#engine fences, an odbpy script for openroad -python.
#create: a fence region per engine, sized from the engine's cell area,
#with placement blockages in the gaps between them, before global placement
#release: drops the fences after global placement and keeps the gaps, so
#later legalisation cannot pull an engine's cells towards another
#check: removes the gap blockages before fill and measures how far apart
#the engines' cells ended up
#by hand: openroad -python fences.py check --step-config cfg.json in.odb
#with librelane's scripts/odbpy on PYTHONPATH
import os
import re
import sys
from collections import defaultdict

sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "tools"))
from blocks import attribute, unesc  # noqa: E402
from reader import click, click_odb, odb  # noqa: E402

PREFIX = "pemu_eng"
PROP = "pemu_fence_gaps"
PROPI = "pemu_engine"
FLOP = re.compile(r"sg13cmos5l_s?df")


def cfg_get(reader, key, default=None):
    v = (reader.config or {}).get(key)
    return default if v is None else v


def netlist(block):
    #the same view of the netlist plot_floorplan.py reads from a def
    comps, nets, outs, insts = {}, [], defaultdict(set), {}
    for inst in block.getInsts():
        m = inst.getMaster()
        name = unesc(inst.getName())
        comps[name] = (m.getName(), 0, 0, None)
        insts[name] = inst
        if m.getName() not in outs:
            for mt in m.getMTerms():
                if mt.getIoType() == "OUTPUT":
                    outs[m.getName()].add(mt.getName())
    for net in block.getNets():
        if net.getSigType() in ("POWER", "GROUND"):
            continue
        nets.append((unesc(net.getName()), [(unesc(it.getInst().getName()), it.getMTerm().getName()) for it in net.getITerms()]))
    return comps, nets, outs, insts


def owners(block, with_cfg):
    #engine index of every cell an engine owns, and every cell's block
    comps, nets, outs, insts = netlist(block)
    label, how, _, _ = attribute(comps, nets, outs)
    #propagation breaks a tie between engines towards the first, so a
    #broadcast cell that drives two engines' cells is shared, not engine 0's
    drives = defaultdict(set)
    for _, conns in nets:
        cells = [c for c, p in conns if c in comps]
        for d in (c for c, p in conns if c in comps and p in outs[comps[c][0]]):
            drives[d].update(c for c in cells if c != d)
    eng = re.compile(r"eng\d$")
    while True:
        shared = [c for c, b in label.items() if how[c] == "hop" and eng.match(b)
                  and any(eng.match(label[o]) and label[o] != b for o in drives[c])]
        if not shared:
            break
        for c in shared:
            label[c] = "glue"
    own = {}
    for name, b in label.items():
        if re.match(r"eng\d$", b) or (with_cfg and re.match(r"cfg\d$", b)):
            own[name] = int(b[-1])
    return own, label, insts


def area(inst):
    m = inst.getMaster()
    return m.getWidth() * m.getHeight()


def core(block):
    rows = list(block.getRows())
    site = rows[0].getSite()
    box = (min(r.getBBox().xMin() for r in rows), min(r.getBBox().yMin() for r in rows),
           max(r.getBBox().xMax() for r in rows), max(r.getBBox().yMax() for r in rows))
    return box, site.getWidth(), site.getHeight()


def snap(v, origin, step, up):
    k = (v - origin) / step
    k = int(-(-k // 1)) if up else int(k // 1)
    return origin + k * step


def fmt_box(b, dbu):
    return "(%.2f %.2f) (%.2f %.2f)" % tuple(x / dbu for x in b)


def geometry(reader, need, util, dbu):
    #three boxes along the stacking axis, each long enough to hold its
    #engine at util, packed with the gap between them or centred where asked
    (cx0, cy0, cx1, cy1), sw, rh = core(reader.block)
    cols = cfg_get(reader, "PEMU_FENCE_LAYOUT", "columns") == "columns"
    gap = int(float(cfg_get(reader, "PEMU_FENCE_GAP", 20)) * dbu)
    span = cfg_get(reader, "PEMU_FENCE_SPAN")
    lo_c, hi_c = (cx0, cx1) if cols else (cy0, cy1)
    o_lo, o_hi = (cy0, cy1) if cols else (cx0, cx1)
    o_step, step = (rh, sw) if cols else (sw, rh)
    if span:
        o_lo = max(o_lo, snap(int(float(span[0]) * dbu), o_lo, o_step, False))
        o_hi = min(o_hi, snap(int(float(span[1]) * dbu), o_lo, o_step, True))
    length = [snap(lo_c + int(a / (util * (o_hi - o_lo))), lo_c, step, True) - lo_c for a in need]
    centres = cfg_get(reader, "PEMU_FENCE_CENTRES")
    align = cfg_get(reader, "PEMU_FENCE_ALIGN", "spread")
    if centres:
        lo = [snap(int(float(c) * dbu) - n // 2, lo_c, step, False) for c, n in zip(centres, length)]
    elif align == "spread":
        #engines 0 and 2 at the ends, 1 half way between, shared logic in the two spaces left
        mid = (lo_c + length[0] + hi_c - length[2] - length[1]) // 2
        lo = [lo_c, snap(mid, lo_c, step, False), hi_c - length[2]]
    else:
        #packed against the low or high end of the core, or centred
        total = sum(length) + 2 * gap + 2 * step
        start = {"low": lo_c, "high": hi_c - total}.get(align, (lo_c + hi_c - total) // 2)
        lo = [snap(start, lo_c, step, False)]
        for k in (1, 2):
            lo.append(snap(lo[-1] + length[k - 1] + gap, lo_c, step, True))
    spans = [(a, a + n) for a, n in zip(lo, length)]
    for a, b in spans:
        if a < lo_c or b > hi_c:
            sys.exit("fence %.1f-%.1f um is off the core, shrink PEMU_FENCE_UTIL or move PEMU_FENCE_CENTRES" % (a / dbu, b / dbu))
    order = sorted(range(3), key=lambda k: spans[k][0])
    gaps = []
    for i, j in zip(order, order[1:]):
        g = spans[j][0] - spans[i][1]
        if g < gap:
            sys.exit("fences %d and %d are %.1f um apart, under PEMU_FENCE_GAP" % (i, j, g / dbu))
        #only a narrow gap is kept empty, a wide one holds shared logic
        if g < 2 * gap:
            gaps.append((spans[i][1], spans[j][0]))
    if cols:
        boxes = [(a, o_lo, b, o_hi) for a, b in spans]
        gap_boxes = [(a, o_lo, b, o_hi) for a, b in gaps]
    else:
        boxes = [(o_lo, a, o_hi, b) for a, b in spans]
        gap_boxes = [(o_lo, a, o_hi, b) for a, b in gaps]
    return boxes, gap_boxes


def drop_fences(block):
    for g in list(block.getGroups()):
        if g.getName().startswith(PREFIX):
            for inst in list(g.getInsts()):
                g.removeInst(inst)
            odb.dbGroup.destroy(g)
    for r in list(block.getRegions()):
        if r.getName().startswith(PREFIX):
            odb.dbRegion.destroy(r)


def set_prop(block, name, val):
    prop = odb.dbStringProperty.find(block, name)
    if prop is None:
        odb.dbStringProperty.create(block, name, val)
    else:
        prop.setValue(val)


def get_boxes(block, name):
    prop = odb.dbStringProperty.find(block, name)
    if prop is None:
        return prop, []
    return prop, [tuple(int(v) for v in s.split()) for s in prop.getValue().split(";") if s]


def fence(reader, boxes, mem):
    #an exclusive region and a group per engine, and a mark on each member
    block = reader.block
    for k in range(3):
        name = "%s%d" % (PREFIX, k)
        region = odb.dbRegion.create(block, name)
        odb.dbBox.create(region, *boxes[k])
        #setRegionType from python crashes this openroad, tcl does not
        reader.design.evalTclString("[[ord::get_db_block] findRegion %s] setRegionType EXCLUSIVE" % name)
        group = odb.dbGroup.create(region, name)
        for inst in mem[k]:
            group.addInst(inst)
            p = odb.dbIntProperty.find(inst, PROPI)
            if p is None:
                odb.dbIntProperty.create(inst, PROPI, k)
            else:
                p.setValue(k)


def gap_blockages(block):
    prop, want = get_boxes(block, PROP)
    found = []
    for bl in block.getBlockages():
        b = bl.getBBox()
        if (b.xMin(), b.yMin(), b.xMax(), b.yMax()) in want and bl.getInstance() is None:
            found.append(bl)
    return prop, found


@click.group()
def cli():
    pass


@click.command("create")
@click_odb
def create(reader):
    block = reader.block
    dbu = block.getDbUnitsPerMicron()
    drop_fences(block)
    own, label, insts = owners(block, bool(cfg_get(reader, "PEMU_FENCE_CFG", False)))
    (cx0, cy0, cx1, cy1), _, _ = core(block)
    core_a = (cx1 - cx0) * (cy1 - cy0)
    movable = [i for i in insts.values() if not i.isFixed() and label[unesc(i.getName())] != "phys"]
    fixed_a = sum(area(i) for i in insts.values() if i.isFixed())
    util = cfg_get(reader, "PEMU_FENCE_UTIL")
    design_u = sum(area(i) for i in movable) / (core_a - fixed_a)
    util = float(util) / 100 if util else design_u
    #capacity lost to fixed cells, spread evenly
    free = 1 - fixed_a / core_a
    mem = defaultdict(list)
    for name, k in own.items():
        if not insts[name].isFixed():
            mem[k].append(insts[name])
    need = [sum(area(i) for i in mem[k]) / free for k in range(3)]
    boxes, gaps = geometry(reader, need, util, dbu)
    fence(reader, boxes, mem)
    if gaps:
        for g in gaps:
            odb.dbBlockage.create(block, *g)
        set_prop(block, PROP, ";".join(" ".join(str(v) for v in g) for g in gaps))
    dbu2 = dbu * dbu
    print("design utilisation %.1f%%, fences sized for %.1f%%" % (100 * design_u, 100 * util))
    tot = 0
    for k in range(3):
        a = sum(area(i) for i in mem[k])
        tot += a
        flops = sum(1 for i in mem[k] if FLOP.match(i.getMaster().getName()))
        ba = (boxes[k][2] - boxes[k][0]) * (boxes[k][3] - boxes[k][1])
        print("engine %d: %d cells, %d flops, %.0f um2, fence %s, %.0f x %.0f um, %.0f um2, utilisation %.1f%%" % (
            k, len(mem[k]), flops, a / dbu2, fmt_box(boxes[k], dbu), (boxes[k][2] - boxes[k][0]) / dbu,
            (boxes[k][3] - boxes[k][1]) / dbu, ba / dbu2, 100 * a / (ba * free)))
    rest = sum(area(i) for i in movable) - tot
    used = sum((b[2] - b[0]) * (b[3] - b[1]) for b in boxes + gaps)
    print("outside the fences: %.0f um2 of cells in %.0f um2, utilisation %.1f%%" % (rest / dbu2, (core_a - used) / dbu2, 100 * rest / ((core_a - used) * free)))
    sep = sorted(boxes)
    for a, b in zip(sep, sep[1:]):
        print("fences %s and %s: %.1f um apart" % (fmt_box(a, dbu), fmt_box(b, dbu), max(b[0] - a[2], b[1] - a[3]) / dbu))
    for g in gaps:
        print("blocked gap %s, %.1f um wide" % (fmt_box(g, dbu), min(g[2] - g[0], g[3] - g[1]) / dbu))


@click.command("release")
@click_odb
def release(reader):
    block = reader.block
    dbu = block.getDbUnitsPerMicron()
    for g in block.getGroups():
        if not g.getName().startswith(PREFIX):
            continue
        box = next(iter(g.getRegion().getBoundaries()))
        r = (box.xMin(), box.yMin(), box.xMax(), box.yMax())
        out = 0
        for inst in g.getInsts():
            b = inst.getBBox()
            if b.xMin() < r[0] or b.yMin() < r[1] or b.xMax() > r[2] or b.yMax() > r[3]:
                out += 1
        print("%s: %d cells, %d outside %s" % (g.getName(), len(g.getInsts()), out, fmt_box(r, dbu)))
    drop_fences(block)
    _, found = gap_blockages(block)
    print("fences dropped, %d gap blockages kept" % len(found))


@click.command("check")
@click_odb
def check(reader):
    block = reader.block
    dbu = block.getDbUnitsPerMicron()
    prop, found = gap_blockages(block)
    for bl in found:
        odb.dbBlockage.destroy(bl)
    if prop is not None:
        odb.dbStringProperty.destroy(prop)
    print("%d gap blockages removed" % len(found))
    drop_fences(block)
    own, label, insts = owners(block, False)
    #fenced: placed by create, marked on the instance. added: cells the
    #resizer and cts made later, attributed by what they drive. with no
    #marks (a harden without fences) the attribution stands for both
    marked = {}
    for name, inst in insts.items():
        p = odb.dbIntProperty.find(inst, PROPI)
        if p is not None:
            marked[name] = p.getValue()
    mine = defaultdict(list)
    for name, inst in insts.items():
        if not inst.isPlaced():
            continue
        r = inst.getBBox()
        r = (r.xMin(), r.yMin(), r.xMax(), r.yMax())
        b = label[name]
        if name in marked:
            mine[("fenced", marked[name])].append(r)
        elif re.match(r"eng\d$", b):
            mine[("fenced" if not marked else "added", int(b[-1]))].append(r)
        if re.match(r"cfg\d$", b):
            mine[("cfg", int(b[-1]))].append(r)
        m = re.match(r"(?:u_core\.)?u_prog\.u_mem\.wd\[(\d+)\]\.bt", name)
        if m:
            #bank b is words 32b to 32b + 31, read by engine b
            mine[("bank", int(m.group(1)) // 32)].append(r)
    dbu2 = dbu * dbu
    for k in range(3):
        bb = mine[("fenced", k)]
        flops = sum(1 for n, e in own.items() if e == k and FLOP.match(insts[n].getMaster().getName()))
        print("engine %d: %d cells, %d flops, %.0f um2, spans (%.1f %.1f) (%.1f %.1f), %d cells added since" % (
            k, len(bb), flops, sum((b[2] - b[0]) * (b[3] - b[1]) for b in bb) / dbu2,
            min(b[0] for b in bb) / dbu, min(b[1] for b in bb) / dbu,
            max(b[2] for b in bb) / dbu, max(b[3] for b in bb) / dbu, len(mine[("added", k)])))
    names = {"fenced": "engines", "added": "cells added since", "cfg": "config latches", "bank": "program banks"}
    sets = [("fenced",), ("bank",)]
    if marked:
        sets[1:1] = [("fenced", "added"), ("fenced", "added", "cfg")]
    else:
        sets[1:1] = [("fenced", "cfg")]
    for kinds in sets:
        what = " and ".join(names[s] for s in kinds)
        for i, j in ((0, 1), (0, 2), (1, 2)):
            a = [b for s in kinds for b in mine[(s, i)]]
            c = [b for s in kinds for b in mine[(s, j)]]
            d, near = nearest(a, c, dbu)
            far = "over " if d >= 40 * dbu else ""
            print("%s %d and %d: closest cells %s%.1f um apart, %d pairs within 5 um" % (what, i, j, far, d / dbu, near))


def nearest(a, b, dbu, grid_um=20.0, near_um=5.0):
    #closest edge to edge distance between two sets of cell boxes, binned
    g = int(grid_um * dbu)
    bins = defaultdict(set)
    for n, r in enumerate(b):
        for x in range(r[0] // g, r[2] // g + 1):
            for y in range(r[1] // g, r[3] // g + 1):
                bins[(x, y)].add(n)
    best, near, lim = 2 * g, 0, near_um * dbu
    for r in a:
        seen = set()
        for x in range(r[0] // g - 2, r[2] // g + 3):
            for y in range(r[1] // g - 2, r[3] // g + 3):
                seen |= bins.get((x, y), set())
        for n in seen:
            s = b[n]
            dx = max(0, s[0] - r[2], r[0] - s[2])
            dy = max(0, s[1] - r[3], r[1] - s[3])
            d = (dx * dx + dy * dy) ** 0.5
            best = min(best, d)
            near += d <= lim
    #nothing within two bins counts as two bins apart
    return best, near


cli.add_command(create)
cli.add_command(release)
cli.add_command(check)

if __name__ == "__main__":
    cli()
