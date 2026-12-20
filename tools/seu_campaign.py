#single event effects on the gate level netlist: upsets in every state
#element and transients on every cell's output, injected at random times
#while a protocol runs, in tmr mode and on one engine, each run classed
#against an undisturbed one. test/test_seu_gl.py runs the experiments
#
#python3 tools/seu_campaign.py prep [netlist.v]   netlist, fault list, build
#python3 tools/seu_campaign.py run -n 2000 -j 8    more runs into the csv
#python3 tools/seu_campaign.py report              the table and the spofs
#run --region host --mode tmr --crc               faults in one region only, spi crc-8 on
import argparse
import csv
import json
import math
import os
import random
import re
import subprocess
import sys
import time
from collections import Counter, defaultdict
from concurrent.futures import ProcessPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
TEST = os.path.join(ROOT, "test")
BUILD = os.path.join(TEST, "sim_build", "seu")
CSV = os.path.join(ROOT, "docs", "seu_gl.csv")
TT = os.environ.get("TT_HOME", os.path.expanduser("~/Code/tt/ihp"))
#the post cts netlist of the eng22 harden, clock tree and resizer buffers in
NETLIST = os.path.join(TT, "build-eng22/runs/wokwi/40-openroad-resizertimingpostcts/tt_um_kfilipekk_pemu.nl.v")
SYNTH = os.path.join(TT, "build-eng22/runs/wokwi/06-yosys-synthesis/tt_um_kfilipekk_pemu.nl.v")
OUTS = {"Y", "X", "Q", "GCLK", "L_HI"}
T_PS, INJECT, SET_PS = 16666, 680, 300    #as test/test_seu_gl.py
#runs of each mode and kind in a campaign, by weight. tmr gets the most,
#its failures are the rare ones
MIX = {("tmr", "seu"): 9, ("tmr", "set"): 7, ("tmr", "set_edge"): 18,
       ("plain", "seu"): 10, ("plain", "set"): 8, ("plain", "set_edge"): 10}
MODES = ("tmr", "plain")
KINDS = ("seu", "set", "set_edge")
CONTROL = 0.01      #runs with nothing injected, which must come out masked
BATCH = 50          #experiments a simulation
FIELDS = ["id", "mode", "kind", "cell", "type", "clock", "ps", "did", "outcome", "pins_ok",
          "flag", "alive", "bytes", "first_bad", "wcnt_ok"]


def plain(name):
    #as scripts/sdf_cells.py: escaped names to plain ones cocotb can find
    return re.sub(r"\W", "_", name.replace("\\", ""))


def cells(path):
    #instance, type and connections of every cell in a flat netlist
    text = open(path).read()
    out = {}
    for m in re.finditer(r"^\s+(\w+) (\S+)\s+\((.*?)\);", text, re.S | re.M):
        typ, inst, body = m.group(1), m.group(2).strip(), m.group(3)
        if typ == "module":
            continue
        conn = {p: n.strip() for p, n in re.findall(r"\.(\w+)\(([^()]*)\)", body)}
        out[inst] = (typ, conn)
    return out


def rewrite(netlist):
    #the netlist with names cocotb can find, which the labels read too
    os.makedirs(BUILD, exist_ok=True)
    text = open(netlist).read()
    text = re.sub(r"\\(\S+) ", lambda m: plain(m.group(1)) + " ", text)
    #the ring would spin at zero delay, its cells get the rtl's delays
    text = re.sub(r"sg13cmos5l_inv_1 ((?:u_core_)?u_time_u_ring_g_\d+__u_inv) ", r"seu_ring_inv \1 ", text)
    text = re.sub(r"sg13cmos5l_nand2_1 ((?:u_core_)?u_time_u_ring_u_en) ", r"seu_ring_nand \1 ", text)
    nl = os.path.join(BUILD, "nl.v")
    open(nl, "w").write(text)
    return nl


def prep(netlist):
    cs = cells(rewrite(netlist))
    assert len(set(cs)) == len(cs)
    faults = []
    for inst, (typ, conn) in sorted(cs.items()):
        out = [n for p, n in conn.items() if p in OUTS]
        if not out:
            continue
        seq = typ.startswith(("sg13cmos5l_dfrbpq", "sg13cmos5l_dlhrq", "sg13cmos5l_lgcp"))
        faults.append({"cell": inst, "type": typ.replace("sg13cmos5l_", ""), "net": out[0], "seq": seq})
    json.dump(faults, open(os.path.join(BUILD, "faults.json"), "w"))
    print(f"{len(faults)} cells, {sum(f['seq'] for f in faults)} state elements")
    build()


def runner():
    #the runner hands the simulation this process's path
    if TEST not in sys.path:
        sys.path.insert(0, TEST)
    from cocotb_tools.runner import get_runner
    return get_runner("icarus")


def build(always=True):
    r = runner()
    r.build(sources=[os.path.join(TEST, "seu_cells.v"), os.path.join(BUILD, "nl.v"),
                     os.path.join(TEST, "seu_tb.v")],
            hdl_toplevel="tb", build_dir=BUILD, always=always, timescale=("1ns", "1ps"))
    return r


def sim(jobs, work):
    #one simulation through a list of experiments, rows into work/out.jsonl
    os.makedirs(work, exist_ok=True)
    json.dump(jobs, open(os.path.join(work, "jobs.json"), "w"))
    r = build(always=False)
    r.test(test_module="test_seu_gl", hdl_toplevel="tb", build_dir=BUILD, test_dir=work,
           extra_env={"SEU_JOBS": os.path.join(work, "jobs.json"),
                      "SEU_OUT": os.path.join(work, "out.jsonl"),
                      "SEU_CRC": os.environ.get("SEU_CRC", "0"),
                      "SEU_WINDOW": os.environ.get("SEU_WINDOW", "760")},
           results_xml=os.path.join(work, "results.xml"))


#what every cell is, for the report. a state element's register comes from
#the synthesis json (its src line in src/generated/pemu.v and the bit's
#place in the named net), a combinational cell is named by what it feeds
TOP_REGION = {"pin_out": "pins", "pin_dir": "pins", "pin_od": "pins", "xa": "pins", "xb": "pins",
              "out_x": "pins", "dir_x": "pins", "dir_c": "pins", "coinc": "pins",
              "tmr_fault": "tmr", "seu_cnt": "tmr", "odd": "tmr", "quiet": "tmr", "tmr": "tmr",
              "s1": "insync", "s2": "insync", "s3": "insync", "pad": "insync",
              "rst_q": "reset", "irq": "irq", "tb": "time", "dsel": "time", "dnext": "time",
              "dtc_q": "time", "t_dat": "time", "dfq": "time", "vis": "insync", "prev": "insync",
              "pins_now": "pins", "irq_in": "irq",
              "dac_val": "dac", "dac_acc": "dac", "dac_en": "dac", "dac_auto": "dac", "dac_out": "dac",
              "bp_pc": "dbg", "bp_en": "dbg", "bp_hit": "dbg", "step_q": "dbg"}
STATE = [("pc", 6), ("x", 32), ("y", 32), ("isr", 32), ("osr", 32),
         ("isr_cnt", 6), ("osr_cnt", 6), ("t", 32), ("to", 20), ("to_cnt", 20),
         ("f", 1), ("delay", 4), ("irq_wait", 1), ("nco", 32), ("stsel", 6),
         ("edge", 2), ("st_val", 32), ("st_ready", 1), ("adj", 32), ("crc", 32),
         ("run", 3), ("last", 1), ("line", 1)]     #as test/lockstep.py


def field(bit):
    for name, w in STATE:
        if bit < w:
            return f"{name}[{bit}]"
        bit -= w
    return f"r[{bit}]"


TOP = "tt_um_kfilipekk_pemu"


def is_top_mod(mod):
    return mod == TOP or mod.startswith("pemu_core_Brtl")


def state_labels(synth):
    pv = open(os.path.join(ROOT, "src", "generated", "pemu.v")).read().split("\n")
    mods, alias, extract = [], {}, {}
    for i, line in enumerate(pv, 1):
        m = re.match(r"module (\w+)", line)
        if m:
            mods.append((i, m.group(1)))
        m = re.match(r"\s*assign (\w+) = (n\d+); // \(signal\)", line)
        if m:
            alias[(mods[-1][1], m.group(2))] = m.group(1)
        m = re.match(r"\s*assign (n\d+) = (\w+)\[(\d+):(\d+)\]; // extract", line)
        if m and is_top_mod(mods[-1][1]):
            extract[m.group(1)] = (m.group(2), int(m.group(4)))
    d = json.load(open(synth + ".json"))["modules"]["tt_um_kfilipekk_pemu"]
    names = defaultdict(list)
    for k, v in d["netnames"].items():
        if not k.startswith("$") and len(v["bits"]) == 1:
            names[v["bits"][0]].append(k)
    src = {}
    for c in d["cells"].values():
        q = c["connections"].get("Q")
        if q and "src" in c["attributes"]:
            src[q[0]] = c["attributes"]["src"]

    def split(k, mod):
        m = re.match(r"(.*\.)?([^.\[]+)(?:\[(\d+)\])?$", k)
        pre, base, idx = m.group(1) or "", m.group(2), m.group(3)
        idx = int(idx) if idx is not None else None
        if is_top_mod(mod) and base in extract:
            base, lo = extract[base]
            idx = lo + (idx or 0)
        return pre, alias.get((mod, base), base), idx
    out = {}
    for inst, (typ, conn) in cells(synth).items():
        if "Q" not in conn:
            continue
        key = conn["Q"].lstrip("\\").strip()
        if key not in d["netnames"]:
            continue        #a few nets yosys renamed, named by what they feed
        b = d["netnames"][key]["bits"][0]
        fm = re.match(r".*/(\w+\.v):(\d+)", src.get(b, ""))
        if not fm or fm.group(1) != "pemu.v":
            continue        #the latches, named by their instances
        line = int(fm.group(2))
        mod = [n for i, n in mods if i <= line][-1]
        reg = next(re.search(r"(n\d+) <=", t).group(1) for t in pv[line - 1:line + 5]
                   if re.search(r"(n\d+) <=", t))
        reg = alias.get((mod, reg), reg)
        #a top register can carry the name of an engine port it drives, so
        #the prefix counts only for a register inside an engine or unit
        cands = [split(k, mod) for k in names[b]]
        if is_top_mod(mod):
            cands = [("", n, i) for p, n, i in cands]
        cands.sort(key=lambda c: (c[1] != reg, bool(re.match(r"n\d+$", c[1]))))
        pre, base, idx = cands[0]
        name = SEEN_AS.get(base, base) if is_top_mod(mod) else base
        what = pre + (field(idx) if base == "r" else name + (f"[{idx}]" if idx is not None else ""))
        out[plain(inst)] = {"what": what,
                            "prefix": pre, "name": base, "bit": idx or 0, "mod": mod}
    return out


#top registers named after the engine ports they drive
SEEN_AS = {"pins_now": "pin_out", "vis": "s2", "prev": "s3", "irq_in": "irq"}
ELEM = {"omq": 32, "ovq": 32, "dmq": 32, "dvq": 32, "en_q": 1, "start_pc": 6, "tx_lo": 16,
        "rx_hold": 16, "ew": 16}


def region_of_state(inst, info):
    m = re.match(r"(?:u_core_)?u_prog_u_mem_wd_(\d+)_", inst)
    if m:
        return f"eng{int(m.group(1)) // 32}"
    m = re.match(r"(?:u_core_)?cfg_g_(\d)_", inst)
    if m:
        return f"eng{m.group(1)}"
    pre, name, mod = info["prefix"], info["name"], info.get("mod") or ""
    if mod in ("time_unit_Brtl", "tdc_chan_Brtl"):
        return "time"
    if mod == "host_spi_Brtl" or mod.startswith("prog_mem_Brtl"):
        return "host"
    m = re.match(r"(?:u_core\.)?eng_g\[(\d)\]", pre)
    if m and mod.startswith("engine_Brtl"):
        return f"eng{m.group(1)}"
    if name in ELEM:
        #ghdl puts element 0 of an array in the top bits
        return f"eng{2 - info['bit'] // ELEM[name]}"
    #the rest of the top: host registers, enables, the write lock
    return TOP_REGION.get(name, "host")


def labels():
    path = os.path.join(BUILD, "labels.json")
    if os.path.exists(path):
        return json.load(open(path))
    cs = cells(os.path.join(BUILD, "nl.v"))
    st = state_labels(SYNTH)
    lab = {}
    for inst, (typ, conn) in cs.items():
        if inst in st:
            lab[inst] = {"region": region_of_state(inst, st[inst]), "what": st[inst]["what"]}
        elif inst.startswith(("u_pins", "u_core_u_pins")):
            lab[inst] = {"region": "pins", "what": inst}
        elif inst.startswith(("u_ctl", "u_core_u_ctl")):
            lab[inst] = {"region": "tmr", "what": inst}
        elif inst.startswith(("u_host_u_fs", "u_core_u_host_u_fs")):
            lab[inst] = {"region": "host", "what": inst}
        elif "lgcp" in typ or "dlhrq" in typ:
            lab[inst] = {"region": region_of_state(inst, {"prefix": "", "name": ""}), "what": inst}
        elif "dfrbpq" in typ:
            lab[inst] = {"region": None, "what": inst}
    #what each net reaches: state elements by pin, and the pads
    sinks = defaultdict(list)
    drv = {}
    for inst, (typ, conn) in cs.items():
        for p, n in conn.items():
            if p in OUTS:
                drv[n] = inst
            else:
                sinks[n].append((inst, p))
    memo = {}

    def reach(net, depth=0):
        if net in memo:
            return memo[net]
        memo[net] = set()
        got = set()
        for inst, p in sinks.get(net, []):
            typ = cs[inst][0]
            if inst in lab:
                if p == "RESET_B":
                    got.add("reset")
                elif p == "CLK" or (p == "GATE" and "dlhrq" in typ):
                    got.add("clock")
                elif lab[inst]["region"]:
                    got.add(lab[inst]["region"])
            else:
                o = [n for q, n in cs[inst][1].items() if q in OUTS]
                if o:
                    got |= reach(o[0], depth + 1)
        if net.startswith(("uo_out", "uio_out", "uio_oe")):
            got.add("pads")
        memo[net] = got
        return got
    sys.setrecursionlimit(100000)

    def outs(conn):
        return [n for q, n in conn.items() if q in OUTS]
    #state elements with no name first, from the named ones they feed
    todo = [i for i in lab if not lab[i]["region"]]
    while todo:
        memo.clear()
        for i in todo:
            r = reach(outs(cs[i][1])[0]) - {"clock", "reset"}
            lab[i]["region"] = (r.pop() if len(r) == 1 else "shared") if r else None
        left = [i for i in todo if not lab[i]["region"]]
        if len(left) == len(todo):
            for i in left:
                lab[i]["region"] = "unloaded"
            break
        todo = left
    memo.clear()
    for inst, (typ, conn) in cs.items():
        if inst in lab:
            continue
        o = outs(conn)
        if not o:
            continue
        r = reach(o[0])
        if "clock" in r:
            reg = "clock"
        elif "reset" in r:
            reg = "reset"
        elif "pins" in r or "pads" in r:
            reg = "voter"
        elif len(r) == 1:
            reg = next(iter(r))
        elif not r:
            reg = "unloaded"
        else:
            reg = "shared"
        lab[inst] = {"region": reg, "what": f"{o[0]} to {'+'.join(sorted(r))}"}
    json.dump(lab, open(path, "w"))
    return lab


def plan(n, seed, region=None, mode=None):
    faults = json.load(open(os.path.join(BUILD, "faults.json")))
    if region:
        lab = labels()     #built from --synth the first time
        faults = [f for f in faults if lab.get(f["cell"], {}).get("region") == region]
    seq = [f for f in faults if f["seq"]]
    rng = random.Random(seed)
    keys = [k for k in MIX if mode in (None, k[0])]
    jobs = []
    for i in range(n):
        mode, kind = rng.choices(keys, [MIX[k] for k in keys])[0]
        if rng.random() < CONTROL:
            kind = "none"
        f = {"cell": "", "type": ""} if kind == "none" else rng.choice(seq if kind == "seu" else faults)
        #times count from a falling edge. a set_edge pulse straddles the
        #rising edge half a clock later, where the flops take it
        lo, hi = (T_PS // 2 - SET_PS + 1, T_PS // 2) if kind == "set_edge" else (1, T_PS)
        jobs.append(dict(id=f"{seed}-{i}", mode=mode, kind=kind, cell=f["cell"], type=f["type"],
                         clock=rng.randrange(INJECT), ps=rng.randrange(lo, hi)))
    return jobs


def one_batch(work, jobs):
    #a simulation in its own process group, so a hung one can be killed
    os.makedirs(work, exist_ok=True)
    json.dump(jobs, open(os.path.join(work, "jobs.json"), "w"))
    out = os.path.join(work, "out.jsonl")
    if os.path.exists(out):
        os.remove(out)
    with open(os.path.join(work, "log"), "w") as log:
        p = subprocess.Popen([sys.executable, os.path.abspath(__file__), "batch", work],
                             stdout=log, stderr=subprocess.STDOUT, start_new_session=True)
        try:
            p.wait(timeout=180 + 30 * len(jobs))
            timeout = False
        except subprocess.TimeoutExpired:
            os.killpg(p.pid, 9)
            p.wait()
            timeout = True
    rows, started = [], None
    if os.path.exists(out):
        for line in open(out):
            d = json.loads(line)
            if "start" in d:
                started = d["start"]
            else:
                rows.append(d)
                started = None
    done = {r["id"] for r in rows}
    if started is not None:
        #the experiment the simulation died or stuck in
        job = next(j for j in jobs if j["id"] == started)
        rows.append(dict(job, did="", outcome="hang" if timeout else "error", pins_ok=0, flag=0,
                         alive=0, bytes="", first_bad=-1))
        done.add(started)
    elif not rows:
        #the goldens failed, nothing ran
        raise RuntimeError(f"batch {work} ran nothing, see its log")
    return rows, [j for j in jobs if j["id"] not in done]


def run(n, jobs_n, seed, region=None, mode=None):
    from concurrent.futures import ThreadPoolExecutor, as_completed
    jobs = plan(n, seed, region, mode)
    batches = []
    for mode in MODES:
        mine = [j for j in jobs if j["mode"] == mode]
        batches += [mine[i:i + BATCH] for i in range(0, len(mine), BATCH)]
    new = not os.path.exists(CSV)
    f = open(CSV, "a", newline="")
    w = csv.DictWriter(f, FIELDS, extrasaction="ignore")
    if new:
        w.writeheader()
    t0, total, k = time.time(), 0, 0
    with ThreadPoolExecutor(jobs_n) as ex:
        live = set()

        def submit(b):
            nonlocal k
            k += 1
            live.add(ex.submit(one_batch, os.path.join(BUILD, "work", f"{seed}-{k}"), b))
        for b in batches:
            submit(b)
        while live:
            fut = next(as_completed(live))
            live.discard(fut)
            rows, rest = fut.result()
            for r in rows:
                if r["bytes"] == "53455521":
                    r["bytes"] = ""
                w.writerow(r)
            f.flush()
            total += len(rows)
            if rest:
                submit(rest)
            rate = total / (time.time() - t0)
            print(f"{total}/{n} runs, {rate:.2f}/s, {(n - total) / max(rate, 1e-9) / 60:.0f} min left",
                  flush=True)
    f.close()


def wilson(k, n, z=1.96):
    #95% interval on a proportion, sound at k = 0
    if not n:
        return 0.0, 1.0
    p = k / n
    d = 1 + z * z / n
    c = (p + z * z / (2 * n)) / d
    h = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / d
    return max(0.0, c - h), min(1.0, c + h)


def pct(k, n):
    lo, hi = wilson(k, n)
    return f"{k} ({100 * k / n:.2f}%, {100 * lo:.2f}-{100 * hi:.2f})" if n else "-"


OUTCOMES = ["masked", "corrected", "sdc", "lost", "detected_wrong", "hang"]
WRONG = {"sdc", "lost", "detected_wrong", "hang", "error"}


def rows_of(path):
    #a run is a hang only if the host port stopped answering. older csvs
    #called fewer bytes decoded with the port still up a hang too: it is
    #lost, or detected if the flag rose
    rows = list(csv.DictReader(open(path)))
    for r in rows:
        if r["outcome"] == "hang" and r.get("alive") == "1":
            r["outcome"] = "detected_wrong" if r.get("flag") == "1" else "lost"
    return rows


def report():
    rows = rows_of(CSV)
    lab = labels()
    ctl = [r for r in rows if r["kind"] == "none"]
    bad_ctl = [r["id"] for r in ctl if r["outcome"] != "masked"]
    print(f"{len(rows)} runs, {len(ctl)} controls, {len(bad_ctl)} controls not masked {bad_ctl}\n")
    rows = [r for r in rows if r["kind"] != "none"]
    print("| mode | fault | runs | " + " | ".join(OUTCOMES) + " | pins wrong | of which uart bytes right |")
    print("|---" * (len(OUTCOMES) + 5) + "|")
    for kind in KINDS:
        for mode in MODES:
            rs = [r for r in rows if r["mode"] == mode and r["kind"] == kind]
            n = len(rs)
            c = Counter(r["outcome"] for r in rs)
            wrong = [r for r in rs if r["outcome"] in WRONG]
            shift = sum(1 for r in wrong if r["bytes"] == "" and r["alive"] == "1")
            print(f"| {mode} | {kind} | {n} | " + " | ".join(pct(c[o], n) for o in OUTCOMES)
                  + f" | {pct(len(wrong), n)} | {shift} |")
    print("\nby region, pins wrong / runs (all fault kinds)\n")
    regions = sorted({lab[r["cell"]]["region"] for r in rows})
    print("| region | cells | " + " | ".join(f"{m} {k}" for m in MODES for k in KINDS) + " |")
    print("|---" * (2 + len(MODES) * len(KINDS)) + "|")
    ncell = Counter(v["region"] for v in lab.values() if v.get("region"))
    for reg in regions:
        out = []
        for m in MODES:
            for k in KINDS:
                rs = [r for r in rows if r["mode"] == m and r["kind"] == k and lab[r["cell"]]["region"] == reg]
                w = sum(r["outcome"] in WRONG for r in rs)
                out.append(f"{w}/{len(rs)}" if rs else "-")
        print(f"| {reg} | {ncell[reg]} | " + " | ".join(out) + " |")
    print("\ntmr runs with the pins wrong, by cell\n")
    print("| cell | type | region | what it is or feeds | fault | outcome | first bad clock |")
    print("|---|---|---|---|---|---|---|")
    fails = sorted((r for r in rows if r["mode"] == "tmr" and r["outcome"] in WRONG),
                   key=lambda r: (lab[r["cell"]]["region"], r["cell"]))
    for r in fails:
        lb = lab[r["cell"]]
        print(f"| {r['cell']} | {r['type']} | {lb['region']} | {lb['what']} | {r['kind']} {r['did']}"
              f" | {r['outcome']} | {r['first_bad']} |")


def main():
    global CSV, SYNTH
    ap = argparse.ArgumentParser()
    ap.add_argument("cmd", choices=["prep", "run", "batch", "report"])
    ap.add_argument("arg", nargs="?")
    ap.add_argument("-n", type=int, default=1000)
    ap.add_argument("-j", type=int, default=8)
    ap.add_argument("--seed", type=int, default=1)
    ap.add_argument("--csv", default=None)
    ap.add_argument("--synth", default=None)
    ap.add_argument("--region", default=None)
    ap.add_argument("--mode", choices=MODES, default=None)
    ap.add_argument("--crc", action="store_true", help="the workload writes with spi crc-8 on")
    ap.add_argument("--window", type=int, default=None, help="clocks watched a run, 760 by default")
    a = ap.parse_args()
    if a.crc:
        os.environ["SEU_CRC"] = "1"
    if a.window:
        os.environ["SEU_WINDOW"] = str(a.window)
    if a.csv:
        CSV = a.csv
    if a.synth:
        SYNTH = a.synth
    if a.cmd == "prep":
        prep(a.arg or NETLIST)
    elif a.cmd == "batch":
        sim(json.load(open(os.path.join(a.arg, "jobs.json"))), a.arg)
    elif a.cmd == "run":
        run(a.n, a.j, a.seed, a.region, a.mode)
    else:
        report()


if __name__ == "__main__":
    main()
