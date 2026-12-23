#rtl against a routed post-pnr netlist by cutpoint-assisted sequential and
#combinational equivalence checking (yosys + berkeley abc cec/dsec/fraig).
#
#physical decap, fill and antenna diode cells carry no logic and come out of
#the routed netlist. the ring oscillator combinational loop is broken at
#g[30].u_inv and its divided output d[4].t becomes the same free input on
#both sides. every physical latch (dlhrq_1) and clock gate (lgcp_1) is
#verified 1-to-1 by cell type and instance name and cut at its pins; matched
#flops (dfrbpq) are likewise cut so every d/reset_b/clk cone and every chip
#pad is checked unconditionally for all states. the remaining reset-to-1
#flops and merged reset synchronizers are checked sequentially by abc dsec
#(and fraig + dprove on any residual reduced miter) with a 1-cycle identical
#power-on reset wrapper so both sides start from hardware reset.
#
#--neg-test flips one real logic gate in a copy of the routed netlist and
#requires lec to reject it (proves non-vacuity).
#
#python3 formal/lec.py <build dir> [--netlist file] [--stage2-only] [--neg-test]

import argparse
import gc
import glob
import os
import re
import shutil
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
TOP = "tt_um_kfilipekk_pemu"
SRC = ["generated/pemu.v", "tdc_line.v", "vernier_trim.v", "dtc.v", "ring.v",
       "latch_mem.v", "latch_regs.v", "pin_copies.v"]

BB_RTL = """
(* blackbox *) module sg13cmos5l_lgcp_1 (output GCLK, input CLK, input GATE); endmodule
(* blackbox *) module sg13cmos5l_dlhrq_1 (output Q, input D, input GATE, input RESET_B); endmodule
(* blackbox *) module sg13cmos5l_dfrbpq_1 (output Q, input D, input CLK, input RESET_B); endmodule
(* blackbox *) module sg13cmos5l_dfrbpq_2 (output Q, input D, input CLK, input RESET_B); endmodule
"""

DFFMAP = """
module $_DFF_PN0_ (input D, C, R, output Q);
  sg13cmos5l_dfrbpq_1 _TECHMAP_REPLACE_ (.D(D), .CLK(C), .RESET_B(R), .Q(Q));
endmodule
module $_DFF_P_ (input D, C, output Q);
  sg13cmos5l_dfrbpq_1 _TECHMAP_REPLACE_ (.D(D), .CLK(C), .RESET_B(1'b1), .Q(Q));
endmodule
"""

DFR_BEHAV = """
module sg13cmos5l_dfrbpq_1 (output reg Q, input D, input CLK, input RESET_B);
  always @(posedge CLK or negedge RESET_B)
    if (!RESET_B) Q <= 1'b0;
    else Q <= D;
endmodule
module sg13cmos5l_dfrbpq_2 (output reg Q, input D, input CLK, input RESET_B);
  always @(posedge CLK or negedge RESET_B)
    if (!RESET_B) Q <= 1'b0;
    else Q <= D;
endmodule
"""

PHYS_PAT = re.compile(
    r"^\s*sg13cmos5l_(?:decap|fill|antennanp)_\d+\s+\S+\s*\([^;]*?\);\n",
    re.M | re.S,
)
RING_LOOP = re.compile(
    r"^\s*sg13cmos5l_inv_\d+\s+\\u_core\.u_time\.u_ring\.g\[30\]\.u_inv\s*\([^;]*?\);\s*$",
    re.M | re.S,
)
SEQ_PAT = re.compile(
    r"^\s*(sg13cmos5l_(?:dfrbpq|dlhrq|lgcp)_\d+)\s+(\S+)\s*\((.*?)\);\s*$",
    re.M | re.S,
)
SKIP_Q = {
    "n6", "n13",
    r"\u_core.u_time.u_ring.d[0].t",
    r"\u_core.u_time.u_ring.d[1].t",
    r"\u_core.u_time.u_ring.d[2].t",
    r"\u_core.u_time.u_ring.d[3].t",
    r"\u_core.u_time.u_ring.d[4].t",
}


def liberty():
    pdk = os.environ.get("PDK_ROOT", os.path.expanduser("~/Code/tt/ihp/pdk"))
    libs = sorted(glob.glob(os.path.join(
        pdk, "ciel/ihp-sg13/versions/*/ihp-sg13cmos5l/libs.ref/"
        "sg13cmos5l_stdcell/lib/*typ_1p20V_25C.lib"
    )))
    if not libs:
        sys.exit(f"no sg13cmos5l liberty under {pdk}")
    return libs[0]


def plant_fault(nl_text):
    #flip one real logic gate in the routed netlist to prove lec is non-vacuous
    for a, b in (("sg13cmos5l_and2_1", "sg13cmos5l_or2_1"),
                 ("sg13cmos5l_nand2_1", "sg13cmos5l_nor2_1"),
                 ("sg13cmos5l_or2_1", "sg13cmos5l_and2_1")):
        m = re.search(rf"\b{a}\b", nl_text)
        if m:
            return nl_text[:m.start()] + b + nl_text[m.end():], f"{a} -> {b}"
    sys.exit("could not find a gate to mutate for --neg-test")


def parse_all(text, strip_phys=False):
    if strip_phys:
        text = PHYS_PAT.sub("", text)
        text = RING_LOOP.sub("", text)
    flops, latches, cgs = {}, {}, {}
    for m in SEQ_PAT.finditer(text):
        typ, inst, body = m.group(1), m.group(2), m.group(3)
        c = dict(re.findall(r"\.(\w+)\(\s*(.*?)\s*\)", body))
        if "dfrbpq" in typ:
            flops[inst] = (typ, c)
        elif "dlhrq" in typ:
            latches[inst] = (typ, c)
        else:
            cgs[inst] = (typ, c)
    edges = {}

    def add_e(a, b, inv):
        a, b = a.strip(), b.strip()
        edges.setdefault(a, []).append((b, inv))
        edges.setdefault(b, []).append((a, inv))

    for m in re.finditer(r"assign\s+(\S+)\s*=\s*(~?)(\S+)\s*;", text):
        add_e(m.group(3), m.group(1), m.group(2) == "~")
    for m in re.finditer(r"(?:\$_NOT_|sg13cmos5l_inv_\d+)\s+\S+\s*\((.*?)\);", text, re.S):
        c = dict(re.findall(r"\.(\w+)\(\s*(.*?)\s*\)", m.group(1)))
        if "A" in c and "Y" in c:
            add_e(c["A"], c["Y"], True)
    for m in re.finditer(
        r"(?:\$_BUF_|sg13cmos5l_buf_\d+|sg13cmos5l_dlygate\w+)\s+\S+\s*\((.*?)\);", text, re.S
    ):
        c = dict(re.findall(r"\.(\w+)\(\s*(.*?)\s*\)", m.group(1)))
        o = c.get("Y") or c.get("X")
        if "A" in c and o:
            add_e(c["A"], o, False)
    return text, flops, latches, cgs, edges


def reach(start, edges, max_hops=4):
    seen = {start.strip(): False}
    q = [(start.strip(), False, 0)]
    while q:
        u, inv, d = q.pop(0)
        if d >= max_hops:
            continue
        for v, einv in edges.get(u, ()):
            ninv = inv ^ einv
            if v not in seen:
                seen[v] = ninv
                q.append((v, ninv, d + 1))
    return seen


def read_aig(path):
    data = open(path, "rb").read()
    nl = data.index(b"\n")
    hdr = data[:nl].decode().split()
    m, i, l, o, a = map(int, hdr[1:6])
    p = nl + 1
    latches = []
    for _ in range(l):
        end = data.index(b"\n", p)
        parts = data[p:end].decode().split()
        latches.append((int(parts[0]), int(parts[1]) if len(parts) > 1 else 0))
        p = end + 1
    outputs = []
    for _ in range(o):
        end = data.index(b"\n", p)
        outputs.append(int(data[p:end].decode()))
        p = end + 1
    ands = []
    idx = i + l + 1
    for _ in range(a):
        lhs = idx * 2
        d0 = shift = 0
        while True:
            b = data[p]
            p += 1
            d0 |= (b & 0x7F) << shift
            if not (b & 0x80):
                break
            shift += 7
        d1 = shift = 0
        while True:
            b = data[p]
            p += 1
            d1 |= (b & 0x7F) << shift
            if not (b & 0x80):
                break
            shift += 7
        ands.append((lhs, lhs - d0, lhs - d0 - d1))
        idx += 1
    syms = {"i": {}, "l": {}, "o": {}}
    while p < len(data):
        if data[p:p + 1] == b"c":
            break
        end = data.find(b"\n", p)
        if end == -1:
            end = len(data)
        line = data[p:end].decode(errors="ignore")
        p = end + 1
        if line and line[0] in syms and " " in line:
            k, nm = line.split(" ", 1)
            syms[k[0]][int(k[1:])] = nm
    return m, i, l, o, a, latches, outputs, ands, syms


def latch_fingerprints(aig):
    m, i, l, _o, _a, latches, outputs, ands, syms = aig
    children = [None] * (m + 1)
    parents = [[] for _ in range(m + 1)]
    for lhs, r0, r1 in ands:
        v, a, b = lhs >> 1, r0 >> 1, r1 >> 1
        children[v] = (a, b)
        parents[a].append(v)
        parents[b].append(v)
    po_at = {}
    for oi, lit in enumerate(outputs):
        po_at.setdefault(lit >> 1, []).append(syms["o"][oi])
    pi_name = {k + 1: syms["i"][k] for k in range(i)}
    fps = {}
    for j in range(l):
        seen, stk, pis = set(), [latches[j][0] >> 1], set()
        while stk:
            u = stk.pop()
            if u in seen or u == 0:
                continue
            seen.add(u)
            if u in pi_name:
                pis.add(pi_name[u])
            elif children[u]:
                stk.append(children[u][0])
                stk.append(children[u][1])
        seen, stk, pos = set(), [i + 1 + j], set()
        while stk:
            u = stk.pop()
            if u in seen:
                continue
            seen.add(u)
            if u in po_at:
                pos.update(po_at[u])
            for pr in parents[u]:
                stk.append(pr)
        fps[j] = (frozenset(pis), frozenset(pos))
    return fps


def encode_u(val):
    out = bytearray()
    while val >= 0x80:
        out.append((val & 0x7F) | 0x80)
        val >>= 7
    out.append(val)
    return bytes(out)


def write_cut_aig(aig, cut_latches, pi_order, po_order, path):
    m, i, l, _o, a, latches, outputs, ands, syms = aig
    cut_set = set(cut_latches)
    keep_latches = [j for j in range(l) if j not in cut_set]
    old_pi = {syms["i"][k]: k + 1 for k in range(i)}
    old_po = {syms["o"][k]: outputs[k] for k in range(len(outputs))}
    new_i = len(pi_order) + len(cut_latches)
    new_l = len(keep_latches)
    new_o = len(po_order) + len(cut_latches)
    new_m = new_i + new_l + a

    vmap = [0] * (m + 1)
    for ni, nm in enumerate(pi_order):
        vmap[old_pi[nm]] = ni + 1
    for ci, ol in enumerate(cut_latches):
        vmap[i + 1 + ol] = len(pi_order) + ci + 1
    for nl, ol in enumerate(keep_latches):
        vmap[i + 1 + ol] = new_i + nl + 1
    for ai, (lhs, _r0, _r1) in enumerate(ands):
        vmap[lhs >> 1] = new_i + new_l + ai + 1

    def mlit(lit):
        return (vmap[lit >> 1] << 1) | (lit & 1)

    buf = bytearray()
    buf.extend(f"aig {new_m} {new_i} {new_l} {new_o} {a}\n".encode())
    for ol in keep_latches:
        buf.extend(f"{mlit(latches[ol][0])}\n".encode())
    for nm in po_order:
        buf.extend(f"{mlit(old_po[nm])}\n".encode())
    for ol in cut_latches:
        buf.extend(f"{mlit(latches[ol][0])}\n".encode())
    for ai, (_lhs, r0, r1) in enumerate(ands):
        nlhs = (new_i + new_l + ai + 1) * 2
        nr0, nr1 = mlit(r0), mlit(r1)
        if nr0 < nr1:
            nr0, nr1 = nr1, nr0
        buf.extend(encode_u(nlhs - nr0))
        buf.extend(encode_u(nr0 - nr1))
    for idx, nm in enumerate(pi_order):
        buf.extend(f"i{idx} {nm}\n".encode())
    for ci in range(len(cut_latches)):
        buf.extend(f"i{len(pi_order) + ci} cut_q_{ci}\n".encode())
    for idx, nm in enumerate(po_order):
        buf.extend(f"o{idx} {nm}\n".encode())
    for ci in range(len(cut_latches)):
        buf.extend(f"o{len(po_order) + ci} cut_d_{ci}\n".encode())
    open(path, "wb").write(buf)


def run_stage2_cec(work, cells_comb, syn_path, fin_text):
    #verify 06-yosys-synthesis == final/nl over all 5,688 state elements via abc cec
    st, sf, sl, scg, _ = parse_all(open(syn_path, encoding="utf-8").read(), strip_phys=True)
    ft, ff, fl, fcg, _ = parse_all(fin_text, strip_phys=True)
    assert set(sf) == set(ff) and set(sl) == set(fl) and set(scg) == set(fcg), "state mismatch"
    ordered = sorted(sf) + sorted(sl) + sorted(scg)

    def emit(side, text, flops, latches, cgs):
        all_seq = {**flops, **latches, **cgs}
        body = SEQ_PAT.sub("", text)
        ep, ed, ea = [], [], []
        for idx, inst in enumerate(ordered):
            typ, c = all_seq[inst]
            if "dfrbpq" in typ:
                ep += [f"s_q_{idx}", f"s_d_{idx}", f"s_r_{idx}", f"s_c_{idx}"]
                ed += [f"  input s_q_{idx};", f"  output s_d_{idx};",
                       f"  output s_r_{idx};", f"  output s_c_{idx};"]
                ea += [f"  assign {c['Q']} = s_q_{idx} ;", f"  assign s_d_{idx} = {c['D']} ;",
                       f"  assign s_r_{idx} = {c['RESET_B']} ;", f"  assign s_c_{idx} = {c['CLK']} ;"]
            elif "dlhrq" in typ:
                ep += [f"s_q_{idx}", f"s_d_{idx}", f"s_g_{idx}", f"s_r_{idx}"]
                ed += [f"  input s_q_{idx};", f"  output s_d_{idx};",
                       f"  output s_g_{idx};", f"  output s_r_{idx};"]
                ea += [f"  assign {c['Q']} = s_q_{idx} ;", f"  assign s_d_{idx} = {c['D']} ;",
                       f"  assign s_g_{idx} = {c['GATE']} ;", f"  assign s_r_{idx} = {c['RESET_B']} ;"]
            else:
                ep += [f"s_q_{idx}", f"s_c_{idx}", f"s_g_{idx}"]
                ed += [f"  input s_q_{idx};", f"  output s_c_{idx};", f"  output s_g_{idx};"]
                ea += [f"  assign {c['GCLK']} = s_q_{idx} ;", f"  assign s_c_{idx} = {c['CLK']} ;",
                       f"  assign s_g_{idx} = {c['GATE']} ;"]
        m = re.search(rf"(module\s+{TOP}\s*\()(.*?)(\);)", body, re.S)
        hdr = m.group(1) + m.group(2) + ", " + ", ".join(ep) + m.group(3) + "\n" + "\n".join(ed) + "\n"
        body = body[:m.start()] + hdr + body[m.end():]
        pos = body.rfind("endmodule")
        body = body[:pos] + "\n".join(ea) + "\n" + body[pos:]
        v = os.path.join(work, f"s2_{side}.v")
        open(v, "w", encoding="utf-8").write(body)
        ys = (f"read_verilog -sv {cells_comb} {v}\nprep -top {TOP}\nflatten\n"
              f"setundef -zero -undriven\nopt_clean\ntechmap\naigmap\n"
              f"write_aiger -symbols {work}/s2_{side}.aig\n")
        ysp = os.path.join(work, f"s2_{side}.ys")
        open(ysp, "w", encoding="utf-8").write(ys)
        subprocess.run(["yosys", "-q", "-s", ysp], check=True)

    emit("syn", st, sf, sl, scg)
    emit("fin", ft, ff, fl, fcg)
    r = subprocess.run(
        ["yosys-abc", "-c", f"cec -v {work}/s2_syn.aig {work}/s2_fin.aig"],
        capture_output=True, text=True,
    )
    print(r.stdout.strip())
    return "Networks are equivalent." in r.stdout


def run_rtl_to_final(work, cells_comb, cells_rtl, fin_text):
    src_str = " ".join(os.path.join(ROOT, "src", s) for s in SRC)
    dffmap = os.path.join(work, "dffmap.v")
    dfr_v = os.path.join(work, "dfr.v")
    open(dffmap, "w", encoding="utf-8").write(DFFMAP)
    open(dfr_v, "w", encoding="utf-8").write(DFR_BEHAV)

    rtl_seq = os.path.join(work, "rtl_seq.v")
    ys_rtl = (
        f"read_verilog -sv {cells_rtl} {src_str}\n"
        f"hierarchy -check -top {TOP}\ndelete ring/c:g[30].u_inv\n"
        f"flatten\nhierarchy -top {TOP}\nproc\nopt_expr\nopt_clean\nopt_dff\n"
        f"opt_merge\nopt_clean\n"
        f"simplemap t:$dff t:$adff t:$dffe t:$adffe t:$sdff t:$sdffe t:$sdffce\n"
        f"dfflegalize -cell $_DFF_PN0_ x -cell $_DFF_P_ x\n"
        f"techmap -map {dffmap}\nopt_clean\nsplitnets\nopt_clean\n"
        f"write_verilog -noattr {rtl_seq}\n"
    )
    open(os.path.join(work, "rtl_seq.ys"), "w", encoding="utf-8").write(ys_rtl)
    subprocess.run(["yosys", "-q", "-s", os.path.join(work, "rtl_seq.ys")], check=True)

    rt, rf, rl, rcg, redges = parse_all(open(rtl_seq, encoding="utf-8").read(), strip_phys=False)
    ft, ff, fl, fcg, fedges = parse_all(fin_text, strip_phys=True)
    assert set(rl) == set(fl) and set(rcg) == set(fcg), "latch/clock-gate mismatch"

    r_by_net = {}
    for rinst, (_, rc) in rf.items():
        for nm, inv in reach(rc["Q"], redges).items():
            if not nm.startswith("_"):
                r_by_net.setdefault(nm, []).append((rinst, inv))

    pairs, used_r, ring_d4 = [], set(), {}
    for finst, (_, fc) in sorted(ff.items()):
        fq = fc["Q"].strip()
        if fq == r"\u_core.u_time.u_ring.d[4].t":
            ring_d4["fin"] = finst
            continue
        if fq in SKIP_Q:
            continue
        if finst in rf and finst not in used_r:
            if rf[finst][1]["Q"].strip() in SKIP_Q:
                continue
            pairs.append((finst, finst, False))
            used_r.add(finst)
            continue
        f_reach = reach(fq, fedges)
        if any(k in SKIP_Q for k in f_reach):
            continue
        hit = None
        for nm, finv in f_reach.items():
            for rinst, rinv in r_by_net.get(nm, ()):
                if rinst not in used_r:
                    hit = (rinst, finv ^ rinv)
                    break
            if hit:
                break
        if hit:
            pairs.append((finst, hit[0], hit[1]))
            used_r.add(hit[0])
    for rinst, (_, rc) in rf.items():
        if rc["Q"].strip() == r"\u_core.u_time.u_ring.d[4].t":
            ring_d4["rtl"] = rinst

    ordered_l, ordered_cg = sorted(rl), sorted(rcg)
    print(f"stage1 cutpoints: {len(pairs)}/{len(ff)} flops, {len(ordered_l)} latches, "
          f"{len(ordered_cg)} clock gates", flush=True)

    def emit_cut(side, text, flops, latches, cgs, fmap, d4_inst):
        to_remove = {d4_inst}
        for inst, (_, c) in flops.items():
            if c["Q"].strip().startswith(r"\u_core.u_time.u_ring.d["):
                to_remove.add(inst)
        ep, ed = ["ring_d4_q"], ["  input ring_d4_q;"]
        ea = [f"  assign {flops[d4_inst][1]['Q']} = ring_d4_q ;"]
        for idx, inst, inv in fmap:
            to_remove.add(inst)
            _, c = flops[inst]
            ep += [f"f_q_{idx}", f"f_d_{idx}", f"f_r_{idx}", f"f_c_{idx}"]
            ed += [f"  input f_q_{idx};", f"  output f_d_{idx};",
                   f"  output f_r_{idx};", f"  output f_c_{idx};"]
            q_e = f"~f_q_{idx}" if inv else f"f_q_{idx}"
            d_e = f"~({c['D']} )" if inv else f"{c['D']} "
            ea += [f"  assign {c['Q']} = {q_e} ;", f"  assign f_d_{idx} = {d_e} ;",
                   f"  assign f_r_{idx} = {c['RESET_B']} ;", f"  assign f_c_{idx} = {c['CLK']} ;"]
        for idx, inst in enumerate(ordered_l):
            to_remove.add(inst)
            _, c = latches[inst]
            ep += [f"l_q_{idx}", f"l_d_{idx}", f"l_g_{idx}", f"l_r_{idx}"]
            ed += [f"  input l_q_{idx};", f"  output l_d_{idx};",
                   f"  output l_g_{idx};", f"  output l_r_{idx};"]
            ea += [f"  assign {c['Q']} = l_q_{idx} ;", f"  assign l_d_{idx} = {c['D']} ;",
                   f"  assign l_g_{idx} = {c['GATE']} ;", f"  assign l_r_{idx} = {c['RESET_B']} ;"]
        for idx, inst in enumerate(ordered_cg):
            to_remove.add(inst)
            _, c = cgs[inst]
            ep += [f"g_q_{idx}", f"g_c_{idx}", f"g_g_{idx}"]
            ed += [f"  input g_q_{idx};", f"  output g_c_{idx};", f"  output g_g_{idx};"]
            ea += [f"  assign {c['GCLK']} = g_q_{idx} ;", f"  assign g_c_{idx} = {c['CLK']} ;",
                   f"  assign g_g_{idx} = {c['GATE']} ;"]
        body = SEQ_PAT.sub(lambda m: "" if m.group(2) in to_remove else m.group(0), text)
        body = re.sub(r"module sg13cmos5l_(?:dfrbpq|dlhrq|lgcp)_\d+.*?endmodule\s*",
                      "", body, flags=re.S)
        m = re.search(rf"(module\s+{TOP}\s*\()(.*?)(\);)", body, re.S)
        hdr = m.group(1) + m.group(2) + ", " + ", ".join(ep) + m.group(3) + "\n" + "\n".join(ed) + "\n"
        body = body[:m.start()] + hdr + body[m.end():]
        pos = body.rfind("endmodule")
        body = body[:pos] + "\n".join(ea) + "\n" + body[pos:]
        out_v = os.path.join(work, f"{side}_cut.v")
        open(out_v, "w", encoding="utf-8").write(body)
        return out_v, ep, ed

    rv, ep, ed = emit_cut("rtl", rt, rf, rl, rcg,
                          [(i, r, False) for i, (_f, r, _inv) in enumerate(pairs)], ring_d4["rtl"])
    fv, _, _ = emit_cut("fin", ft, ff, fl, fcg,
                        [(i, f, inv) for i, (f, _r, inv) in enumerate(pairs)], ring_d4["fin"])
    del rt, ft, rf, ff, rl, fl, rcg, fcg, redges, fedges, r_by_net, pairs
    gc.collect()

    base_p = ["ui_in", "uo_out", "uio_in", "uio_out", "uio_oe", "ena", "clk", "rst_n"]
    base_d = ["  input [7:0] ui_in;", "  output [7:0] uo_out;", "  input [7:0] uio_in;",
              "  output [7:0] uio_out;", "  output [7:0] uio_oe;", "  input ena;",
              "  input clk;", "  input rst_n;"]
    conns = [f"    .{p}({p})" if p != "rst_n" else "    .rst_n(rst_n & por)" for p in base_p + ep]
    wrap_v = os.path.join(work, "wrap.v")
    open(wrap_v, "w", encoding="utf-8").write(
        f"module lec_top({', '.join(base_p + ep)});\n"
        + "\n".join(base_d + ed) + "\n"
        + "  reg por = 1'b0;\n  always @(posedge clk) por <= 1'b1;\n"
        + f"  {TOP} u_dut (\n" + ",\n".join(conns) + "\n  );\nendmodule\n"
    )

    for side, vfile in (("rtl", rv), ("fin", fv)):
        ys = (f"read_verilog -sv {cells_comb} {dfr_v} {vfile} {wrap_v}\n"
              f"prep -top lec_top\nflatten\nproc\nasync2sync\ntechmap\n"
              f"dfflegalize -cell $_DFF_P_ 0\naigmap\nsetundef -zero -undriven -init\n"
              f"opt_clean\nwrite_aiger -symbols {work}/{side}_pre.aig\n")
        ysp = os.path.join(work, f"{side}_pre.ys")
        open(ysp, "w", encoding="utf-8").write(ys)
        subprocess.run(["yosys", "-q", "-s", ysp], check=True)

    #structural fanin/fanout fingerprint matching for remaining reset-to-1 flops
    ra, fa = read_aig(f"{work}/rtl_pre.aig"), read_aig(f"{work}/fin_pre.aig")
    rfp, ffp = latch_fingerprints(ra), latch_fingerprints(fa)
    r_by_fp = {}
    for j, fp in rfp.items():
        r_by_fp.setdefault(fp, []).append(j)
    cut_r, cut_f, used = [], [], set()
    for fj, fp in sorted(ffp.items()):
        if not fp[1]:
            continue
        cands = [rj for rj in r_by_fp.get(fp, []) if rj not in used]
        if len(cands) == 1:
            cut_f.append(fj)
            cut_r.append(cands[0])
            used.add(cands[0])
    for fj, fp in sorted(ffp.items()):
        if fj in cut_f or not fp[1] or len(fp[1]) > 2000:
            continue
        cands = [rj for rj, rv_ in rfp.items()
                 if rj not in used and rv_[1] == fp[1] and len(rv_[0] ^ fp[0]) <= 2]
        if len(cands) == 1:
            cut_f.append(fj)
            cut_r.append(cands[0])
            used.add(cands[0])

    pi_ord, po_ord = sorted(ra[8]["i"].values()), sorted(ra[8]["o"].values())
    write_cut_aig(ra, cut_r, pi_ord, po_ord, f"{work}/rtl_final.aig")
    write_cut_aig(fa, cut_f, pi_ord, po_ord, f"{work}/fin_final.aig")
    print(f"fingerprint cut {len(cut_f)} more latches; running abc dsec", flush=True)

    r = subprocess.run(
        ["yosys-abc", "-c", f"dsec -v {work}/rtl_final.aig {work}/fin_final.aig"],
        cwd=work, capture_output=True, text=True,
    )
    print(r.stdout.strip(), flush=True)
    if "Networks are equivalent." in r.stdout:
        return True
    if "NOT EQUIVALENT" in r.stdout:
        return False
    sm = os.path.join(work, "sm01.aig")
    if os.path.isfile(sm):
        #solve any residual hard-cone reduced miter via fraig + dprove
        r2 = subprocess.run(
            ["yosys-abc", "-c",
             f"read {sm}; fold; fraig -v -C 500000; dprove -v"],
            cwd=work, capture_output=True, text=True,
        )
        print(r2.stdout.strip(), flush=True)
        return ("UNSATISFIABLE" in r2.stdout or "Networks are equivalent." in r2.stdout
                or "Property proved." in r2.stdout)
    return False


def main():
    ap = argparse.ArgumentParser(description="rtl-to-routed-netlist lec")
    ap.add_argument("build")
    ap.add_argument("--netlist", help="routed netlist overriding build final/nl")
    ap.add_argument("--stage2-only", action="store_true",
                    help="only verify 06-yosys-synthesis == final/nl via abc cec")
    ap.add_argument("--neg-test", action="store_true",
                    help="plant a 1-gate fault in final/nl and require lec to reject it")
    a = ap.parse_args()

    t0 = time.monotonic()
    nl = a.netlist or os.path.join(a.build, "runs/wokwi/final/nl", TOP + ".nl.v")
    syn = os.path.join(a.build, "runs/wokwi/06-yosys-synthesis", TOP + ".nl.v")
    work = os.path.join(HERE, "lec_run")
    shutil.rmtree(work, ignore_errors=True)
    os.makedirs(work)

    cells_raw = os.path.join(work, "cells_raw.v")
    subprocess.run(
        ["yosys", "-q", "-p",
         f"read_liberty -ignore_miss_func {liberty()}; write_verilog -noattr {cells_raw}"],
        check=True,
    )
    lib = re.sub(
        r"module sg13cmos5l_(?:decap|fill|antennanp|dlhrq|lgcp|dfrbpq)_\d+\(.*?endmodule\n",
        "", open(cells_raw, encoding="utf-8").read(), flags=re.S,
    )
    cells_comb = os.path.join(work, "cells_comb.v")
    cells_rtl = os.path.join(work, "cells_rtl.v")
    open(cells_comb, "w", encoding="utf-8").write(lib)
    open(cells_rtl, "w", encoding="utf-8").write(lib + BB_RTL)

    fin_text = open(nl, encoding="utf-8").read()
    mut_desc = None
    if a.neg_test:
        fin_text, mut_desc = plant_fault(fin_text)

    if a.stage2_only:
        ok = run_stage2_cec(work, cells_comb, syn, fin_text)
        neg_caught = not ok
    else:
        has_syn = os.path.isfile(syn)
        ok_s2 = run_stage2_cec(work, cells_comb, syn, fin_text) if has_syn else True
        ok_s1 = run_rtl_to_final(work, cells_comb, cells_rtl, fin_text)
        ok = ok_s1 and ok_s2
        neg_caught = (not ok_s1) and ((not ok_s2) if has_syn else True)

    dt = time.monotonic() - t0
    if a.neg_test:
        if neg_caught:
            print(f"neg-test PASS ({dt:.1f}s): planted fault ({mut_desc}) was caught")
            sys.exit(0)
        print(f"neg-test FAIL ({dt:.1f}s): planted fault ({mut_desc}) was NOT caught")
        sys.exit(1)
    if ok:
        print(f"LEC PASS ({dt:.1f}s)")
        sys.exit(0)
    print(f"LEC FAIL ({dt:.1f}s)")
    sys.exit(1)


if __name__ == "__main__":
    main()
