#tritoncts clock-gate fix, an odbpy script for openroad -python.
#checks every sg13cmos5l_lgcp_1 cell's CLK pin after OpenROAD.CTS and
#reconnects any orphan CLK pin to the spatially nearest clknet_leaf_*_clk net.
import math
import re
import sys

from reader import click, click_odb  # noqa: E402

CELL = "sg13cmos5l_lgcp_1"
LEAF_RX = re.compile(r"^clknet_leaf_.*_clk$")


def center(inst):
    b = inst.getBBox()
    return (b.xMin() + b.xMax()) * 0.5, (b.yMin() + b.yMax()) * 0.5


def net_anchors(net):
    #placed coordinates of driving buffers and sinks on a leaf clock net
    pts = []
    for it in net.getITerms():
        inst = it.getInst()
        if inst.isPlaced():
            pts.append(center(inst))
    return pts


@click.command()
@click_odb
def fix_cts_clock_gates(reader):
    block = reader.block
    dbu = block.getDbUnitsPerMicron()
    lgcps = [i for i in block.getInsts() if i.getMaster().getName() == CELL]
    connected = []
    orphans = []
    for inst in lgcps:
        it = inst.findITerm("CLK")
        if it is None:
            sys.exit(f"missing CLK pin on {inst.getName()}")
        net = it.getNet()
        if net is None:
            orphans.append((inst, it))
        else:
            connected.append((inst, net))

    total = len(lgcps)
    if not orphans:
        print(f"{total}/{total} clock gates connected")
        return

    #prefer clknet_leaf_*_clk nets already feeding other connected lgcp_1 cells,
    #falling back to all clknet_leaf_*_clk nets in the block if none match
    cand_map = {}
    for _, net in connected:
        name = net.getName()
        if LEAF_RX.match(name) and name not in cand_map:
            cand_map[name] = net
    if not cand_map:
        for net in block.getNets():
            name = net.getName()
            if LEAF_RX.match(name):
                cand_map[name] = net

    candidates = []
    for name, net in sorted(cand_map.items()):
        pts = net_anchors(net)
        if pts:
            candidates.append((net, pts))
    if not candidates:
        sys.exit("no placed clknet_leaf_*_clk candidate nets found")

    for inst, it in orphans:
        ox, oy = center(inst)
        best_net = None
        best_d = float("inf")
        for net, pts in candidates:
            d = min(math.hypot(px - ox, py - oy) for px, py in pts)
            if d < best_d:
                best_d = d
                best_net = net
        it.connect(best_net)
        sinks = sum(1 for t in best_net.getITerms() if t.getMTerm().getIoType() != "OUTPUT")
        print(
            f"reconnected {inst.getName()}/CLK -> {best_net.getName()} "
            f"(dist {best_d / dbu:.2f} um, sinks {sinks})"
        )

    #verify zero disconnected lgcp_1 CLK pins remain
    still_open = [
        i.getName() for i in lgcps
        if i.findITerm("CLK").getNet() is None
    ]
    if still_open:
        sys.exit(f"disconnected clock gates remain: {still_open}")
    print(f"fixed {len(orphans)} orphan clock gate(s); {total}/{total} clock gates connected")


if __name__ == "__main__":
    fix_cts_clock_gates()
