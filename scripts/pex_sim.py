#!/usr/bin/env python3
#post-layout transistor-level rc pex transient verification via ngspice + psp103
#extracts routed tdc, dtc, and half-tap subcircuits directly from a build's
#routed netlist and openrcx spef, then runs fast/typ/slow transient sweeps
import argparse
import glob
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

CORNERS = [
    ("fast", "mos_ff", 1.32, -40),
    ("typ", "mos_tt", 1.20, 25),
    ("slow", "mos_ss", 1.08, 125),
]

#subckt pin order in sg13cmos5l_stdcell.spice (power pins vdd vss appended)
PIN_ORDER = {
    "sg13cmos5l_buf_1": ["X", "A"],
    "sg13cmos5l_inv_1": ["Y", "A"],
    "sg13cmos5l_mux2_1": ["X", "A0", "A1", "S"],
    "sg13cmos5l_dfrbpq_1": ["Q", "CLK", "D", "RESET_B"],
    "sg13cmos5l_a21o_1": ["X", "A1", "A2", "B1"],
    "sg13cmos5l_nor2_1": ["Y", "A", "B"],
    "sg13cmos5l_nand2_1": ["Y", "A", "B"],
    "sg13cmos5l_or2_1": ["X", "A", "B"],
    "sg13cmos5l_and2_1": ["X", "A", "B"],
    "sg13cmos5l_a21oi_1": ["Y", "A1", "A2", "B1"],
    "sg13cmos5l_o21ai_1": ["Y", "A1", "A2", "B1"],
}


def norm_name(s):
    s = s.strip()
    if s.startswith("\\"):
        s = s[1:]
    return s.replace("\\.", ".").replace("\\[", "[").replace("\\]", "]")


def safe_node(s):
    return "n_" + re.sub(r"[^A-Za-z0-9_]", "_", s)


def parse_netlist(path):
    #return dict inst_name -> (cell_type, {pin: net_name})
    text = Path(path).read_text()
    insts = {}
    pat = re.compile(r"^\s*(sg13cmos5l_\w+)\s+(\S+)\s*\((.*?)\)\s*;", re.M | re.S)
    pin_pat = re.compile(r"\.(\w+)\s*\(\s*([^)]+?)\s*\)")
    for m in pat.finditer(text):
        ctype, raw_inst, body = m.group(1), m.group(2), m.group(3)
        iname = norm_name(raw_inst)
        pins = {}
        for pm in pin_pat.finditer(body):
            pins[pm.group(1)] = norm_name(pm.group(2))
        insts[iname] = (ctype, pins)
    return insts


def parse_spef(path, wanted_nets):
    #parse only *D_NET blocks for nets in wanted_nets
    #returns dict net_name -> {"caps": [(node, pf)], "res": [(n1, n2, ohm)], "pin_nodes": {inst:pin -> node}}
    text = Path(path).read_text()
    nmap = {}
    rmap = {}
    in_map = False
    for line in text.splitlines():
        if line.startswith("*NAME_MAP"):
            in_map = True
            continue
        if in_map:
            if not line.startswith("*"):
                if line.strip():
                    in_map = False
                continue
            parts = line.split(None, 1)
            if len(parts) == 2 and parts[0][1:].isdigit():
                nn = norm_name(parts[1])
                nmap[parts[0]] = nn
                rmap[nn] = parts[0]
            else:
                in_map = False

    def resolve_tok(tok):
        if ":" in tok:
            head, tail = tok.split(":", 1)
            h = nmap.get(head, norm_name(head))
            return f"{h}:{tail}"
        return nmap.get(tok, norm_name(tok))

    wanted_toks = {}
    for net in wanted_nets:
        if net in rmap:
            wanted_toks[rmap[net]] = net
        else:
            wanted_toks[net] = net

    out = {}
    cur = None
    sec = None
    for line in text.splitlines():
        if line.startswith("*D_NET "):
            tok = line.split()[1]
            if tok in wanted_toks:
                cur = wanted_toks[tok]
                out[cur] = {"caps": [], "res": [], "conns": set()}
                sec = None
            else:
                cur = None
            continue
        if cur is None:
            continue
        if line.startswith("*END"):
            cur = None
            sec = None
            continue
        if line.startswith("*CONN"):
            sec = "conn"
            continue
        if line.startswith("*CAP"):
            sec = "cap"
            continue
        if line.startswith("*RES"):
            sec = "res"
            continue
        parts = line.split()
        if not parts:
            continue
        if sec == "conn" and parts[0] == "*I":
            out[cur]["conns"].add(resolve_tok(parts[1]))
        elif sec == "cap":
            if len(parts) == 3:
                n1 = resolve_tok(parts[1])
                val = float(parts[2])
                if val > 0.0:
                    out[cur]["caps"].append((n1, val))
            elif len(parts) == 4:
                #coupling cap: ground on active net's node (matches nominal sta)
                n1 = resolve_tok(parts[1])
                n2 = resolve_tok(parts[2])
                val = float(parts[3])
                if val > 0.0:
                    c1 = n1.startswith(cur + ":") or n1 in out[cur]["conns"]
                    c2 = n2.startswith(cur + ":") or n2 in out[cur]["conns"]
                    if c1 and c2:
                        out[cur]["caps"].append(((n1, n2), val))
                    elif c1:
                        out[cur]["caps"].append((n1, val))
                    elif c2:
                        out[cur]["caps"].append((n2, val))
        elif sec == "res" and len(parts) == 4:
            n1 = resolve_tok(parts[1])
            n2 = resolve_tok(parts[2])
            val = float(parts[3])
            out[cur]["res"].append((n1, n2, max(val, 1e-3)))
    return out


def emit_rc(lines, spef_data, net_name, active_pin_nodes, idx_box):
    #emit exact spef rc network for net_name; connect pins via pin nodes
    info = spef_data.get(net_name)
    if not info or (not info["res"] and not info["caps"]):
        base = safe_node(net_name)
        for pn in active_pin_nodes:
            sn = safe_node(pn)
            if sn != base:
                idx_box[0] += 1
                lines.append(f"Rtie_{idx_box[0]} {sn} {base} 1e-3")
        return
    present = set()
    for n1, n2, val in info["res"]:
        idx_box[0] += 1
        s1, s2 = safe_node(n1), safe_node(n2)
        present.add(s1)
        present.add(s2)
        lines.append(f"R_{idx_box[0]} {s1} {s2} {val:.6g}")
    for cap_entry in info["caps"]:
        idx_box[0] += 1
        target, val = cap_entry
        if isinstance(target, tuple):
            s1, s2 = safe_node(target[0]), safe_node(target[1])
            present.add(s1)
            present.add(s2)
            lines.append(f"C_{idx_box[0]} {s1} {s2} {val:.6g}p")
        else:
            s1 = safe_node(target)
            present.add(s1)
            lines.append(f"C_{idx_box[0]} {s1} 0 {val:.6g}p")
    #tie any pin missing from spef *RES (0-ohm short) to first present node
    anchor = next(iter(present)) if present else safe_node(net_name)
    for pn in active_pin_nodes:
        sn = safe_node(pn)
        if sn not in present:
            idx_box[0] += 1
            lines.append(f"Rpin_{idx_box[0]} {sn} {anchor} 1e-3")


def find_pdk_paths():
    pdk_root = os.environ.get("PDK_ROOT", "")
    pdk = os.environ.get("PDK", "ihp-sg13cmos5l")
    cands = glob.glob(os.path.join(pdk_root, "ciel", "ihp-sg13", "versions", "*", pdk))
    if not cands:
        cands = [os.path.join(pdk_root, pdk)]
    base = cands[0]
    models = os.path.join(base, "libs.tech", "ngspice", "models", "cornerMOSlv.lib")
    stdcell = os.path.join(base, "libs.ref", "sg13cmos5l_stdcell", "spice", "sg13cmos5l_stdcell.spice")
    osdi = os.environ.get("PSP103_OSDI", "")
    if not osdi:
        h = os.environ.get("H", os.path.expanduser("~/Code/tt/ihp"))
        osdi = os.path.join(h, "osdi", "psp103.osdi")
    return models, stdcell, osdi


def run_ngspice(deck, osdi_path):
    with tempfile.NamedTemporaryFile("w", suffix=".cir", delete=False) as tf:
        tf.write(deck)
        cpath = tf.name
    try:
        res = subprocess.run(
            ["ngspice", "-b", cpath],
            capture_output=True,
            text=True,
            timeout=900,
        )
        out = res.stdout + "\n" + res.stderr
        if res.returncode != 0:
            raise RuntimeError(f"ngspice rc={res.returncode}\n{out[-1200:]}")
        meas = {}
        for m in re.finditer(r"^\s*([a-zA-Z0-9_]+)\s*=\s*([-+0-9.eE]+)", out, re.M):
            meas[m.group(1)] = float(m.group(2))
        return meas, out
    finally:
        os.unlink(cpath)


def deck_header(models, stdcell, corner_lib, vdd, temp):
    return [
        "*post-layout rc pex transient deck",
        f".option temp={temp} klu reltol=1e-3 abstol=1e-12 vntol=1e-6",
        f'.lib "{models}" {corner_lib}',
        f'.include "{stdcell}"',
        f"Vvdd vdd 0 {vdd}",
        "Vvss vss 0 0",
    ]


def deck_footer(osdi_path):
    return [
        ".control",
        f"pre_osdi {osdi_path}",
        "run",
        "quit",
        ".endc",
        ".end",
    ]


def sim_tdc(insts, spef_data, models, stdcell, osdi, line_idx=0):
    pfx = "u_core.u_time." if any(k.startswith("u_core.") for k in insts) else "u_time."
    l_pfx = f"{pfx}u_line{line_idx}."
    #collect 192 taps (u_dly + u_dly2) and snap flops driven by tap[1..192]
    taps = 192
    tap_nets = {}
    sub_insts = []
    for k in range(taps):
        n1 = f"{l_pfx}g[{k}].u_dly"
        n2 = f"{l_pfx}g[{k}].u_dly2"
        sub_insts.append((n1, insts[n1]))
        sub_insts.append((n2, insts[n2]))
        tap_nets[k + 1] = insts[n2][1]["X"]
    #find snap flops loading tap[1..192]
    net_to_ff = {}
    for iname, (ctype, pins) in insts.items():
        if "dfr" in ctype and "D" in pins:
            net_to_ff[pins["D"]] = (iname, ctype, pins)
    ff_insts = []
    for k in range(1, taps + 1):
        tn = tap_nets[k]
        if tn in net_to_ff:
            ff_insts.append(net_to_ff[tn])

    in_pin = f"{l_pfx}g[0].u_dly:A"
    out_pin = f"{l_pfx}g[{taps-1}].u_dly2:X"
    t1_pin = f"{l_pfx}g[0].u_dly2:X"

    #build net -> active pin nodes map
    net_pins = {}
    for iname, (ctype, pins) in sub_insts:
        for p, net in pins.items():
            net_pins.setdefault(net, []).append(f"{iname}:{p}")
    for iname, ctype, pins in ff_insts:
        net_pins.setdefault(pins["D"], []).append(f"{iname}:D")

    results = {}
    for cname, clib, vdd, temp in CORNERS:
        half = vdd / 2.0
        #narrow 2.5 ns pulse to test pulse survival through 384 routed buffers
        pw = 2.5e-9
        tstop = 60e-9 if cname == "slow" else (40e-9 if cname == "typ" else 28e-9)
        lines = deck_header(models, stdcell, clib, vdd, temp)
        lines.append(f"Vin {safe_node(in_pin)} 0 pulse(0 {vdd} 1n 50p 50p {pw} 200n)")
        for idx, (iname, (ctype, pins)) in enumerate(sub_insts):
            porder = PIN_ORDER[ctype]
            nodes = [safe_node(f"{iname}:{p}") for p in porder]
            lines.append(f"Xbuf{idx} {' '.join(nodes)} vdd vss {ctype}")
        for idx, (iname, ctype, pins) in enumerate(ff_insts):
            dnode = safe_node(f"{iname}:D")
            lines.append(f"Xff{idx} qff_{idx} vss {dnode} vdd vdd vss {ctype}")
        idx_box = [0]
        for net, pnodes in net_pins.items():
            if net == insts[f"{l_pfx}g[0].u_dly"][1]["A"]:
                continue
            emit_rc(lines, spef_data, net, pnodes, idx_box)
        lines.append(f".tran 10p {tstop}")
        sn_in = safe_node(in_pin)
        sn_t1 = safe_node(t1_pin)
        sn_out = safe_node(out_pin)
        lines.append(f".meas tran t1_r trig v({sn_in}) val={half} rise=1 targ v({sn_t1}) val={half} rise=1")
        lines.append(f".meas tran t1_f trig v({sn_in}) val={half} fall=1 targ v({sn_t1}) val={half} fall=1")
        lines.append(f".meas tran last_r trig v({sn_in}) val={half} rise=1 targ v({sn_out}) val={half} rise=1")
        lines.append(f".meas tran last_f trig v({sn_in}) val={half} fall=1 targ v({sn_out}) val={half} fall=1")
        lines.append(f".meas tran pw_in trig v({sn_in}) val={half} rise=1 targ v({sn_in}) val={half} fall=1")
        lines.append(f".meas tran pw_out trig v({sn_out}) val={half} rise=1 targ v({sn_out}) val={half} fall=1")
        lines.extend(deck_footer(osdi))
        meas, _ = run_ngspice("\n".join(lines), osdi)
        results[cname] = meas
    return results


def sim_dtc(insts, spef_data, models, stdcell, osdi):
    pfx = "u_core.u_time." if any(k.startswith("u_core.") for k in insts) else "u_time."
    d_pfx = f"{pfx}u_dtc."
    sub_insts = [(k, v) for k, v in insts.items() if k.startswith(d_pfx)]
    in_inst = f"{d_pfx}lead[0].u_dinv"
    out_inst = f"{d_pfx}g[7].u_dmux"
    in_net = insts[in_inst][1]["A"]
    out_net = insts[out_inst][1]["X"]
    in_pin = f"{in_inst}:A"
    out_pin = f"{out_inst}:X"
    net_pins = {}
    for iname, (ctype, pins) in sub_insts:
        for p, net in pins.items():
            if p == "S":
                continue
            net_pins.setdefault(net, []).append(f"{iname}:{p}")

    #code 0 measures bypass baseline; code 255 measures full 255-unit span,
    #pulse survival, and every individual stage's a0->a1 delay in one run
    codes = [0, 255]
    results = {}
    for cname, clib, vdd, temp in CORNERS:
        half = vdd / 2.0
        results[cname] = {}
        for code in codes:
            est_ns = 4.0 + (code * (0.22 if cname == "slow" else (0.14 if cname == "typ" else 0.10)))
            tstop = max(12.0, est_ns + 10.0) * 1e-9
            pw = 3.0e-9
            lines = deck_header(models, stdcell, clib, vdd, temp)
            lines.append(f"Vin {safe_node(in_pin)} 0 pulse(0 {vdd} 1n 50p 50p {pw} 200n)")
            for b in range(8):
                val = vdd if ((code >> b) & 1) else 0.0
                lines.append(f"Vs{b} s_{b} 0 {val}")
            for idx, (iname, (ctype, pins)) in enumerate(sub_insts):
                porder = PIN_ORDER[ctype]
                nodes = []
                for p in porder:
                    if p == "S":
                        m = re.search(r"g\[(\d+)\]\.u_dmux", iname)
                        nodes.append(f"s_{m.group(1)}")
                    else:
                        nodes.append(safe_node(f"{iname}:{p}"))
                lines.append(f"Xd{idx} {' '.join(nodes)} vdd vss {ctype}")
            #small output load representing uo[2] wire/pad driver
            lines.append(f"Cload {safe_node(out_pin)} 0 15f")
            idx_box = [0]
            for net, pnodes in net_pins.items():
                if net in (in_net, out_net):
                    continue
                emit_rc(lines, spef_data, net, pnodes, idx_box)
            lines.append(f".tran 10p {tstop}")
            sn_in = safe_node(in_pin)
            sn_out = safe_node(out_pin)
            lines.append(f".meas tran d_r trig v({sn_in}) val={half} rise=1 targ v({sn_out}) val={half} rise=1")
            lines.append(f".meas tran d_f trig v({sn_in}) val={half} fall=1 targ v({sn_out}) val={half} fall=1")
            lines.append(f".meas tran pw_out trig v({sn_out}) val={half} rise=1 targ v({sn_out}) val={half} fall=1")
            if code == 255:
                for b in range(8):
                    sa0 = safe_node(f"{d_pfx}g[{b}].u_dmux:A0")
                    sa1 = safe_node(f"{d_pfx}g[{b}].u_dmux:A1")
                    lines.append(f".meas tran s{b}_r trig v({sa0}) val={half} rise=1 targ v({sa1}) val={half} rise=1")
                    lines.append(f".meas tran s{b}_f trig v({sa0}) val={half} fall=1 targ v({sa1}) val={half} fall=1")
            lines.extend(deck_footer(osdi))
            meas, _ = run_ngspice("\n".join(lines), osdi)
            results[cname][code] = meas
    return results


def sim_vernier(insts, spef_data, models, stdcell, osdi, v_pfx):
    sub_insts = [(k, v) for k, v in insts.items() if k.startswith(v_pfx)]
    if not sub_insts:
        return {}
    in_inst = f"{v_pfx}g[0].u_vmux"
    in_inv = f"{v_pfx}g[0].d[0].u_vinv"
    out_inst = f"{v_pfx}g[3].u_vmux"
    in_net = insts[in_inst][1]["A0"]
    out_net = insts[out_inst][1]["X"]
    in_pin = f"{in_inst}:A0"
    out_pin = f"{out_inst}:X"
    net_pins = {}
    for iname, (ctype, pins) in sub_insts:
        for p, net in pins.items():
            if p == "S":
                continue
            net_pins.setdefault(net, []).append(f"{iname}:{p}")
    results = {}
    for cname, clib, vdd, temp in CORNERS:
        half = vdd / 2.0
        results[cname] = {}
        for code in (0, 15):
            lines = deck_header(models, stdcell, clib, vdd, temp)
            lines.append(f"Vin vin_src 0 pulse(0 {vdd} 1n 50p 50p 3n 40n)")
            lines.append(f"Rsrc1 vin_src {safe_node(in_pin)} 0.01")
            lines.append(f"Rsrc2 vin_src {safe_node(in_inv + ':A')} 0.01")
            for b in range(4):
                val = vdd if ((code >> b) & 1) else 0.0
                lines.append(f"Vs{b} s_{b} 0 {val}")
            for idx, (iname, (ctype, pins)) in enumerate(sub_insts):
                nodes = []
                for p in PIN_ORDER[ctype]:
                    if p == "S":
                        m = re.search(r"g\[(\d+)\]\.u_vmux", iname)
                        nodes.append(f"s_{m.group(1)}")
                    else:
                        nodes.append(safe_node(f"{iname}:{p}"))
                lines.append(f"Xv{idx} {' '.join(nodes)} vdd vss {ctype}")
            lines.append(f"Cload {safe_node(out_pin)} 0 15f")
            idx_box = [0]
            for net, pnodes in net_pins.items():
                if net in (in_net, out_net):
                    continue
                emit_rc(lines, spef_data, net, pnodes, idx_box)
            lines.append(".tran 5p 12n")
            sn_in = "vin_src"
            sn_out = safe_node(out_pin)
            lines.append(f".meas tran d_r trig v({sn_in}) val={half} rise=1 targ v({sn_out}) val={half} rise=1")
            lines.append(f".meas tran d_f trig v({sn_in}) val={half} fall=1 targ v({sn_out}) val={half} fall=1")
            if code == 15:
                for b in range(4):
                    sa0 = safe_node(f"{v_pfx}g[{b}].u_vmux:A0")
                    sa1 = safe_node(f"{v_pfx}g[{b}].u_vmux:A1")
                    lines.append(f".meas tran s{b}_r trig v({sa0}) val={half} rise=1 targ v({sa1}) val={half} rise=1")
                    lines.append(f".meas tran s{b}_f trig v({sa0}) val={half} fall=1 targ v({sa1}) val={half} fall=1")
            lines.extend(deck_footer(osdi))
            meas, _ = run_ngspice("\n".join(lines), osdi)
            results[cname][code] = meas
    return results


def sim_htap(insts, spef_data, models, stdcell, osdi):
    pfx = "u_core.u_time." if any(k.startswith("u_core.") for k in insts) else "u_time."
    htap_name = f"{pfx}u_htap.u_htap"
    if htap_name not in insts:
        return {}
    l1_0 = f"{pfx}u_line1.g[0].u_dly"
    l2_0 = f"{pfx}u_line2.g[0].u_dly"
    net_in = insts[htap_name][1]["A"]
    net_mid = insts[htap_name][1]["X"]
    net_l2 = insts[l2_0][1]["A"]
    #find driver of net_in and interleave mux driving net_l2
    drv_name = None
    mux_name = None
    for k, (ct, pins) in insts.items():
        if pins.get("Y") == net_in or pins.get("X") == net_in:
            drv_name = k
        if pins.get("X") == net_l2 or pins.get("Y") == net_l2:
            mux_name = k
    if not drv_name or not mux_name:
        return {}
    drv_ct, drv_pins = insts[drv_name]
    mux_ct, mux_pins = insts[mux_name]
    #determine output pin names
    drv_out = "Y" if "Y" in drv_pins else "X"
    mux_out = "X" if "X" in mux_pins else "Y"
    #find which mux pin connects to net_mid
    mux_in_p = [p for p, n in mux_pins.items() if n == net_mid][0]

    results = {}
    for cname, clib, vdd, temp in CORNERS:
        half = vdd / 2.0
        lines = deck_header(models, stdcell, clib, vdd, temp)
        #drive the ch1 mux driver cell with a clean 50 ps edge (nor2_1: B=0, pulse A -> inverted at Y)
        #or drive drv_name:A with pulse; measure from drv_out -> l1_0:A, htap:A -> htap:X, drv_out -> l2_0:A
        lines.append(f"Vin drv_a 0 pulse({vdd} 0 1n 50p 50p 4n 20n)")
        #instantiate drv_name
        d_nodes = []
        for p in PIN_ORDER[drv_ct]:
            if p == drv_out:
                d_nodes.append(safe_node(f"{drv_name}:{p}"))
            elif p == "A":
                d_nodes.append("drv_a")
            else:
                #nor2_1 B=0 makes Y = ~A; nand2_1 B=vdd makes Y = ~A
                d_nodes.append("vss" if "nor" in drv_ct or "or" in drv_ct else "vdd")
        lines.append(f"Xdrv {' '.join(d_nodes)} vdd vss {drv_ct}")
        #instantiate htap
        lines.append(f"Xhtap {safe_node(htap_name+':X')} {safe_node(htap_name+':A')} vdd vss sg13cmos5l_buf_1")
        #instantiate interleave mux (a21o_1: X = (A1 & A2) | B1 -> A1=vdd, B1=vss, A2=d1_half)
        m_nodes = []
        for p in PIN_ORDER[mux_ct]:
            if p == mux_out:
                m_nodes.append(safe_node(f"{mux_name}:{p}"))
            elif p == mux_in_p:
                m_nodes.append(safe_node(f"{mux_name}:{p}"))
            elif p.startswith("A"):
                m_nodes.append("vdd")
            else:
                m_nodes.append("vss")
        lines.append(f"Xmux {' '.join(m_nodes)} vdd vss {mux_ct}")
        #instantiate first tap buffers of line1 and line2 as real transistor loads
        lines.append(f"Xl1 l1_x {safe_node(l1_0+':A')} vdd vss sg13cmos5l_buf_1")
        lines.append(f"Xl2 l2_x {safe_node(l2_0+':A')} vdd vss sg13cmos5l_buf_1")
        lines.append("Cl1 l1_x 0 5f")
        lines.append("Cl2 l2_x 0 5f")
        idx_box = [0]
        emit_rc(lines, spef_data, net_in, [f"{drv_name}:{drv_out}", f"{htap_name}:A", f"{l1_0}:A"], idx_box)
        emit_rc(lines, spef_data, net_mid, [f"{htap_name}:X", f"{mux_name}:{mux_in_p}"], idx_box)
        emit_rc(lines, spef_data, net_l2, [f"{mux_name}:{mux_out}", f"{l2_0}:A"], idx_box)
        lines.append(".tran 5p 12n")
        sn_ha = safe_node(f"{htap_name}:A")
        sn_hx = safe_node(f"{htap_name}:X")
        sn_l1 = safe_node(f"{l1_0}:A")
        sn_l2 = safe_node(f"{l2_0}:A")
        lines.append(f".meas tran htap_r trig v({sn_ha}) val={half} rise=1 targ v({sn_hx}) val={half} rise=1")
        lines.append(f".meas tran htap_f trig v({sn_ha}) val={half} fall=1 targ v({sn_hx}) val={half} fall=1")
        lines.append(f".meas tran skew_r trig v({sn_l1}) val={half} rise=1 targ v({sn_l2}) val={half} rise=1")
        lines.append(f".meas tran skew_f trig v({sn_l1}) val={half} fall=1 targ v({sn_l2}) val={half} fall=1")
        lines.extend(deck_footer(osdi))
        meas, _ = run_ngspice("\n".join(lines), osdi)
        results[cname] = meas
    return results


def main():
    ap = argparse.ArgumentParser(description="post-layout rc pex transient sweep via ngspice + psp103")
    ap.add_argument("build_dir", help="hardened build directory (contains runs/wokwi/final)")
    ap.add_argument("--spef-corner", default="nom", choices=["min", "nom", "max"])
    args = ap.parse_args()

    final = Path(args.build_dir) / "runs" / "wokwi" / "final"
    nl_path = final / "nl" / "tt_um_kfilipekk_pemu.nl.v"
    spef_path = final / "spef" / args.spef_corner / f"tt_um_kfilipekk_pemu.{args.spef_corner}.spef"
    models, stdcell, osdi = find_pdk_paths()
    if not os.path.exists(osdi):
        sys.exit(f"missing psp103.osdi at {osdi}; compile with openvaf")

    print(f"parsing netlist: {nl_path}")
    insts = parse_netlist(nl_path)
    pfx = "u_core.u_time." if any(k.startswith("u_core.") for k in insts) else "u_time."

    #gather all nets needed for line0, dtc, vernier trims, and htap
    core_pfx = "u_core." if any(k.startswith("u_core.") for k in insts) else ""
    wanted = set()
    for k, (ct, pins) in insts.items():
        if (k.startswith(f"{pfx}u_line0.") or k.startswith(f"{pfx}u_dtc.")
                or k.startswith(f"{pfx}u_htap.") or k.startswith(f"{pfx}u_vtrim.")
                or k.startswith(f"{core_pfx}u_uo3_trim.")):
            wanted.update(pins.values())
    l2_0 = f"{pfx}u_line2.g[0].u_dly"
    if l2_0 in insts:
        wanted.add(insts[l2_0][1]["A"])

    print(f"parsing spef ({len(wanted)} target nets): {spef_path}")
    spef_data = parse_spef(spef_path, wanted)
    print(f"extracted {len(spef_data)} routed rc nets from spef")

    htap_res = sim_htap(insts, spef_data, models, stdcell, osdi)
    if htap_res:
        print("\n=== half_tap + interleaved ch2-ch1 launch skew (routed SPEF RC) ===", flush=True)
        for cname, m in htap_res.items():
            hr, hf = m["htap_r"] * 1e12, m["htap_f"] * 1e12
            sr, sf = m["skew_r"] * 1e12, m["skew_f"] * 1e12
            print(f"  {cname:4s}: u_htap rise {hr:.1f} ps fall {hf:.1f} ps | ch2-ch1 skew rise {sr:.1f} ps fall {sf:.1f} ps", flush=True)

    for label, vp in (("Ch2 Vernier trim (4-bit x 2-inv)", f"{pfx}u_vtrim."),
                      ("uo[3] skew trim (4-bit x 2-inv)", f"{core_pfx}u_uo3_trim.")):
        vres = sim_vernier(insts, spef_data, models, stdcell, osdi, vp)
        if vres:
            print(f"\n=== {label} (routed SPEF RC) ===", flush=True)
            for cname, cm in vres.items():
                r0, f0 = cm[0]["d_r"] * 1e12, cm[0]["d_f"] * 1e12
                r15, f15 = cm[15]["d_r"] * 1e12, cm[15]["d_f"] * 1e12
                sr, sf = r15 - r0, f15 - f0
                asym = abs(sr - sf) / ((sr + sf) / 2.0) * 100.0
                st = " ".join(f"s{b}={cm[15][f's{b}_r']*1e12:.0f}/{cm[15][f's{b}_f']*1e12:.0f}ps" for b in range(4))
                print(f"  {cname:4s}: code0 {r0:.0f}/{f0:.0f} ps, span {sr:.0f}/{sf:.0f} ps "
                      f"({sr/15:.1f}/{sf/15:.1f} ps/u), r/f asym {asym:.2f}% | {st}", flush=True)

    print("\n=== TDC line 0 (192 taps, 384 buf_1 + 192 dfrbpq_1 loads + routed SPEF RC) ===", flush=True)
    tdc_res = sim_tdc(insts, spef_data, models, stdcell, osdi, line_idx=0)
    for cname, m in tdc_res.items():
        lr = m["last_r"] * 1e9
        lf = m["last_f"] * 1e9
        mr = lr * 1000.0 / 192.0
        mf = lf * 1000.0 / 192.0
        pwi = m["pw_in"] * 1e9
        pwo = m["pw_out"] * 1e9
        print(
            f"  {cname:4s}: last rise {lr:.3f} ns ({mr:.1f} ps/tap), "
            f"fall {lf:.3f} ns ({mf:.1f} ps/tap), r-f drift {(lr-lf)*1000:+.1f} ps, "
            f"2.5ns pulse out {pwo:.3f} ns (in {pwi:.3f} ns)",
            flush=True,
        )

    print("\n=== DTC 8-bit x 4-inv (1024 inv_1 + 8 mux2_1 + routed SPEF RC) ===", flush=True)
    dtc_res = sim_dtc(insts, spef_data, models, stdcell, osdi)
    for cname, cm in dtc_res.items():
        r0, f0 = cm[0]["d_r"] * 1e9, cm[0]["d_f"] * 1e9
        r255, f255 = cm[255]["d_r"] * 1e9, cm[255]["d_f"] * 1e9
        span_r = r255 - r0
        span_f = f255 - f0
        asym = abs(span_r - span_f) / ((span_r + span_f) / 2.0) * 100.0
        pwo = cm[255]["pw_out"] * 1e9
        print(
            f"  {cname:4s}: code0 {r0:.3f}/{f0:.3f} ns, code255 {r255:.3f}/{f255:.3f} ns, "
            f"span {span_r:.3f}/{span_f:.3f} ns ({span_r*1000/255:.1f}/{span_f*1000/255:.1f} ps/unit), "
            f"r/f asym {asym:.2f}%, 3.0ns pulse out {pwo:.3f} ns",
            flush=True,
        )
        stages = []
        for b in range(8):
            sr = cm[255][f"s{b}_r"] * 1e12
            sf = cm[255][f"s{b}_f"] * 1e12
            stages.append(f"s{b}={sr:.0f}/{sf:.0f}ps")
        print("        " + " ".join(stages), flush=True)


if __name__ == "__main__":
    main()
