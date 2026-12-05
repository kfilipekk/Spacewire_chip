#which block a standard cell belongs to, in a flattened netlist.
#a cell's block comes from its own name, else the hierarchical net it
#drives, else the blocks of the cells it feeds, spread a hop a round.
#shared by plot_floorplan.py and the engine fences in librelane_plugin_pemu
import re
from collections import Counter, defaultdict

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
    m = re.match(r"cfg_g\[(\d)\]_u_cfg", name)
    if m:
        return "cfg" + m.group(1)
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
