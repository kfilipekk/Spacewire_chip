#which block a standard cell belongs to, in a flattened netlist.
#a cell's block comes from its own name, else the hierarchical net it
#drives, else the blocks of the cells it feeds, spread a hop a round.
#shared by plot_floorplan.py and the engine fences in librelane_plugin_pemu
import re
from collections import Counter, defaultdict

#pins that carry clocks and resets, never evidence of a block
CTRL_PINS = {"CLK", "GATE", "RESET_B", "GCLK", "SET_B"}
FANOUT_MAX = 24
#cells that only pass a net on, so a seed may look through them
PASS_GATES = ("sg13cmos5l_buf", "sg13cmos5l_dlygate", "sg13cmos5l_inv")
SEQ_GATES = ("sg13cmos5l_dfrbpq", "sg13cmos5l_dlhrq", "sg13cmos5l_lgcp")
MUX_GATE = "sg13cmos5l_mux2"
POWER_PINS = {"VPWR", "VGND"}


def unesc(s):
    return s.replace("\\", "")


def hier(name):
    #block a hierarchical net or instance name sits in, None if anonymous
    if name.startswith("u_core."):
        name = name[7:]
    m = re.match(r"eng_g\[(\d)\]_u_eng", name)
    if m:
        return "eng" + m.group(1)
    #vhdl u32_arr(0 to 2) packs engine 0 at bits 95:64, engine 2 at 31:0
    m = re.match(r"(?:dv|dm|ov|om)\[(\d+)\]$", name)
    if m:
        i = int(m.group(1))
        if 0 <= i < 96:
            return "eng%d" % (2 - i // 32)
    if name.startswith("u_prog."):
        return "prog"
    m = re.match(r"cfg_g\[(\d)\]_u_cfg", name)
    if m:
        return "cfg" + m.group(1)
    m = re.match(r"u_time\.u_line(\d)", name)
    if m:
        return "line" + m.group(1)
    if name.startswith("u_time.u_htap") or name.startswith("u_time.u_vtrim"):
        return "vtrim"
    if name.startswith("u_uo3_trim") or name == "uo3_q":
        return "dtc"
    if name.startswith("u_time.u_ring"):
        return "ring"
    if name.startswith("u_time.u_dtc") or name == "dtc_q":
        return "dtc"
    if name.startswith("u_time.") or name.startswith("t_dat["):
        return "tdc"
    if name.startswith("u_pins.") or name.startswith("cp_q["):
        return "pins"
    if re.match(r"dac_(acc|val|out|en|auto)(?:\[\d+\])?$", name):
        return "dac"
    if re.match(r"(?:bp_(?:pc|en|hit|eq|match)|dbg_step)(?:\[\d+\])?$", name):
        return "dbg"
    #the voted wdt safe state, with tmr, the lock and the fault pin
    if name.startswith("u_ctl."):
        return "wdt"
    if re.match(r"wdt_(?:load|cnt|en|mode|auto|presc|fired|safe|tick|kick|exp|rs)(?:\[\d+\])?$", name):
        return "wdt"
    if name.startswith("u_host.") or re.match(r"(?:addr|bus_wdat|spi_crc_\w+)(?:\[\d+\])?$|(?:bus_we|re|take|miso|crc_en|crc_bad)$", name):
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


def driving(comps, nets, outs):
    #net to the cell and pin that drive it
    drv = {}
    for nname, conns in nets:
        for c, p in conns:
            if c in comps and p in outs.get(comps[c][0], ()):
                drv[nname] = (c, p)
    return drv


def vote_cells(comps, nets, outs):
    #the tmr block: a mux per engine per pin bit picks between the pin
    #register and that engine's delayed value, and the 2 of 3 vote and the
    #pin merge are every gate that reads nothing but those seven nets.
    #ghdl inlined the vote process, so its nets have no names left; the pin
    #register keeps its name from the engine port, and the direction buses
    #keep theirs, and the muxes between them are the seed
    pins, fanin, fanout, share = defaultdict(dict), defaultdict(set), defaultdict(set), defaultdict(set)
    for nname, conns in nets:
        for c, p in conns:
            if c not in comps:
                continue
            pins[c][p] = nname
            if p in outs.get(comps[c][0], ()):
                fanout[c].add(nname)
            elif p not in POWER_PINS:
                fanin[c].add(nname)
                share[nname].add(c)

    def through(net, hops=2):
        #a seed net and the nets one or two buffers past it
        got, front = {net}, {net}
        for _ in range(hops):
            nxt = set()
            for n in front:
                for c in share[n]:
                    if classify_inst(c, comps[c][0]) is None and comps[c][0].startswith(PASS_GATES) and len(fanin[c]) == 1:
                        for o in fanout[c] - got:
                            got.add(o)
                            nxt.add(o)
            front = nxt
        return got

    def siblings(seeds):
        #the other pins of every mux those nets reach
        s = set(seeds)
        for n in list(s):
            for c in share[n]:
                if not comps[c][0].startswith(MUX_GATE):
                    continue
                for p in ("A0", "A1", "S"):
                    if p in pins[c]:
                        s.add(pins[c][p])
                        s |= through(pins[c][p], 1)
        return s

    def closure(seed):
        known, todo, added = set(seed), set(), set()
        for n in known:
            todo |= share[n]
        while True:
            take = [c for c in todo if c not in added
                    and classify_inst(c, comps[c][0]) is None
                    and not comps[c][0].startswith(SEQ_GATES)
                    and all(n in known for n in fanin[c])]
            if not take:
                break
            for c in take:
                added.add(c)
                todo.discard(c)
                for o in fanout[c]:
                    known.add(o)
                    todo |= share[o]
        return added

    seeds, names = [], set(n for n, _ in nets)
    pfx = "u_core." if any(n.startswith("u_core.") for n in names) else ""
    for nname in sorted(names):
        #the pin out registers, named after the engine port they reach
        if re.match(r"(?:u_core\.)?eng_g\[0\]_u_eng\.pins_now\[\d+\]$", nname):
            seeds.append(siblings(through(nname)))
    for j in range(18):
        #the delayed engine direction values, three engines a bit
        six = ["%sdvq[%d]" % (pfx, j + 32 * k) for k in range(3)] + ["%sdmq[%d]" % (pfx, j + 32 * k) for k in range(3)]
        if all(n in names for n in six):
            seeds.append(siblings(set(six)))

    block = set()
    for seed in seeds:
        if len(seed) < 7 or len(seed) > 20:
            continue
        block |= closure(seed)

    #v3.1 triplicated pin register pad voters (maj3 on cp_q triples) and
    #the open drain uio pad_out/pad_oe gates fed by them
    for j in range(30):
        tri = ["%scp_q[%d]" % (pfx, j + 30 * k) for k in range(3)]
        if all(n in names for n in tri):
            seed = set()
            for n in tri:
                seed |= through(n, 2)
            block |= closure(seed)
    for b in range(8):
        nine = ["%scp_q[%d]" % (pfx, j + 30 * k) for j in (6 + b, 14 + b, 22 + b) for k in range(3)]
        if all(n in names for n in nine):
            seed = set()
            for n in nine:
                seed |= through(n, 2)
            block |= closure(seed)
    return block


def attribute(comps, nets, outs):
    #yosys names a top level net after a port it reaches, so engine 0's or
    #config 0's port names turn up on buses shared by all three. a net
    #named in one copy with no twin in the others is top glue
    twins = defaultdict(set)
    for nname, _ in nets:
        m = re.match(r"(?:u_core\.)?(eng|cfg)_g\[(\d)\](.*)$", nname)
        if m:
            twins[(m.group(1), m.group(3))].add(m.group(2))
    alias = {}
    for nname, _ in nets:
        m = re.match(r"(?:u_core\.)?(eng|cfg)_g\[(\d)\](.*)$", nname)
        if m and len(twins[(m.group(1), m.group(3))]) == 1:
            alias[nname] = "glue"
    label, how, hops = spread(comps, nets, outs, alias)
    #the dtc's select flops, named by the nets they drive, and the vote,
    #seeded and fenced by vote_cells. both are labelled after the spread so
    #the hop rule cannot walk out of them into the glue around them
    for nname, (c, _) in driving(comps, nets, outs).items():
        if nname.startswith(("dsel[", "u_core.dsel[")):
            label[c], how[c] = "dtc", "seed"
    #only unnamed top cells join the vote: a named cell already belongs to
    #a block, and the fence keeps the input bushes from dragging the dtc
    #chain or an engine's pins in, as the shared bus rule does
    for c in vote_cells(comps, nets, outs):
        if classify_inst(c, comps[c][0]) is None:
            label[c], how[c] = "vote", "seed"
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
