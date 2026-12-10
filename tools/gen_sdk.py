#sdk/pemu_regs.h and regs/pemu.rdl from the sources of truth: the host maps in
#the headers of pemu_core.vhdl and tdc.vhdl, sizes from pemu_pkg.vhdl, latch
#resets from latch_regs.v, constants and field shifts from host/pemu.py,
#host/tdc_cal.py and host/dtc_cal.py, the isa from isa/isa.py. every number
#that lands in the outputs is read from one of them, and where two say the same
#thing they are checked against each other.
#
#   python3 tools/gen_sdk.py           #write sdk/pemu_regs.h and regs/pemu.rdl
#   python3 tools/gen_sdk.py --check   #fail if either is out of date

import argparse
import ast
import os
import re
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
OUT = os.path.join(ROOT, "sdk", "pemu_regs.h")
RDL_OUT = os.path.join(ROOT, "regs", "pemu.rdl")
sys.path.insert(0, os.path.join(ROOT, "host"))
sys.path.insert(0, os.path.join(ROOT, "isa"))
import isa  # noqa: E402
import pemu  # noqa: E402


def src(*p):
    with open(os.path.join(ROOT, *p)) as f:
        return f.read()


def consts(path):
    #module level NAME = int, and NAME, NAME = int, int, without running it
    out = {}
    for node in ast.parse(src(path)).body:
        if not isinstance(node, ast.Assign):
            continue
        for t in node.targets:
            names = [t] if isinstance(t, ast.Name) else getattr(t, "elts", [])
            try:
                vals = ast.literal_eval(node.value) if len(names) > 1 else [eval(compile(
                    ast.Expression(node.value), path, "eval"), {}, dict(out))]
            except Exception:
                continue
            for n, v in zip(names, vals):
                if isinstance(n, ast.Name) and isinstance(v, int):
                    out[n.id] = v
    return out


def header(path, key="host"):
    #the first block of -- comment lines in a vhdl file that has key in it
    blocks, cur = [], []
    for ln in src(path).splitlines() + [""]:
        if ln.startswith("--"):
            cur.append(ln[2:])
        elif cur:
            blocks.append(cur)
            cur = []
    return next(b for b in blocks if any(key in t for t in b))


def agree(what, a, b):
    if a != b:
        sys.exit("gen_sdk: %s disagrees: %r against %r" % (what, a, b))
    return a


def bits(s):
    hi, _, lo = s.partition(":")
    return int(lo or hi), int(hi)


def cname(words):
    return re.sub(r"\W+", "_", words.strip()).strip("_").upper()


def fields(text):
    #"name 4:0, name 9:5" or "0 name, 13:8 name": (name, lo, hi), with
    #"(reads 15:10 pc)" a read back field and other asides dropped
    out = []
    for m in re.finditer(r"\(reads (\d+(?::\d+)?) ([a-z ]+)\)", text):
        lo, hi = bits(m.group(1))
        out.append(("rd " + m.group(2), lo, hi))
    text = re.sub(r"\([^)]*\)", "", text)
    for item in text.split(","):
        item = item.strip()
        m = re.match(r"^([a-z_][a-z_ ]*?) (\d+(?::\d+)?)$", item) or \
            re.match(r"^(\d+(?::\d+)?) ([a-z_][a-z_ ]*)$", item)
        if not m:
            continue
        a, b = m.groups()
        name, spec = (a, b) if a[0].isalpha() else (b, a)
        out.append((name,) + bits(spec))
    return out


class Bus:
    #a stand in for the spi, recording the words host/pemu.py writes and
    #giving back one word for every read
    def __init__(self, word=0):
        self.word, self.writes = word, []

    def xfer(self, frame):
        if frame[0] & 0x80:
            return bytes(4) + bytes([self.word >> 8, self.word & 0xFF]) * ((len(frame) - 4) // 2)
        body = frame[3:]
        addr = (frame[1] << 8) | frame[2]
        self.writes.append((addr, [(body[i] << 8) | body[i + 1] for i in range(0, len(body), 2)]))
        return bytes(len(frame))


def probe_status(method, key, *args):
    #which bit of the read word moves key in a decoder of host/pemu.py
    found = []
    for b in range(16):
        bus = Bus(1 << b)
        p = pemu.Pemu(bus.xfer)
        if getattr(p, method)(*args)[key]:
            found.append(b)
    return found[0], found[-1]


def lowbit(v):
    return (v & -v).bit_length() - 1


def collect():
    #parse and cross-check every register, field and reset from the sources
    P = consts("host/pemu.py")
    D = consts("host/dtc_cal.py")
    T = consts("host/tdc_cal.py")
    pkg = {m.group(1): int(m.group(2)) for m in re.finditer(
        r"constant (\w+)\s*: natural := (\d+);", src("src/vhdl/pemu_pkg.vhdl"))}
    core_src = src("src/vhdl/pemu_core.vhdl")
    tdc_src = src("src/vhdl/tdc.vhdl")
    top = header("src/vhdl/pemu_core.vhdl", "host map")
    topt = "\n".join(top)

    sizes = {
        "ENGINES": agree("engines", pkg["ENGINES"], agree("isa engines", P["ENGINES"], isa.ENGINES)),
        "BANK_WORDS": pkg["PDEPTH"],
        "FIFO_DEPTH": pkg["FIFO_N"],
        "TDC_CHANNELS": pkg["NCH"],
        "TDC_TAPS": pkg["TAPS"],
        "STAMP_FRAC": agree("stamp frac", pkg["STAMP_FRAC"], isa.STAMP_FRAC),
    }

    cmds = {
        "READ": int(re.search(r"bytes\(\[(0x[0-9A-Fa-f]+) \| mode", src("host/pemu.py")).group(1), 16),
        "HOLD": P["HOLD"],
        "FLIP": P["FLIP"],
    }

    m = re.search(r"(0x[0-9a-f]+)-(0x[0-9a-f]+)\s+program, bank b at (\d+) \* b", topt)
    prog = {"base": int(m.group(1), 16), "end": int(m.group(2), 16), "stride": int(m.group(3))}

    named = [("ID", r"(0x[0-9a-f]+) id\b"), ("SCRATCH", r"(0x[0-9a-f]+) scratch"),
             ("PIN_OUT", r"(0x[0-9a-f]+)/\w+ pin out"), ("PIN_DIR", r"(0x[0-9a-f]+)/\w+ pin dirs"),
             ("OPEN_DRAIN", r"(0x[0-9a-f]+)/\w+ open drain"), ("ENABLE", r"(0x[0-9a-f]+) engine enables"),
             ("XOR", r"(0x[0-9a-f]+) pin 19 is"), ("TMR", r"(0x[0-9a-f]+) tmr:"),
             ("RESYNC", r"(0x[0-9a-f]+) resync:"), ("SEU", r"(0x[0-9a-f]+) seu count"),
             ("LOCK", r"(0x[0-9a-f]+) write lock:"), ("DAC_VAL", r"(0x[0-9a-f]+) dac_val:"),
             ("DAC_CTRL", r"(0x[0-9a-f]+) dac_ctrl:"), ("DBG_STEP", r"(0x[0-9a-f]+) dbg_step:"),
             ("TIME", r"(0x[0-9a-f]+)-0x[0-9a-f]+ time unit")]
    addr = {}
    for name, rx in named:
        addr[name] = int(re.search(rx, topt).group(1), 16)
    for name in ("TMR", "RESYNC", "SEU", "LOCK", "DAC_VAL", "DAC_CTRL", "DBG_STEP"):
        agree(name, addr[name], P[name])
    agree("time base", addr["TIME"], agree("dtc_cal time base", P["TIME_BASE"], D["TIME_BASE"]))
    agree("tdc_cal time base", addr["TIME"], T["TIME_BASE"])
    id_val = int(re.search(r"when 16#%x# => reg_dat <= x\"([0-9a-f]+)\"" % addr["ID"], core_src).group(1), 16)

    #0x8017 pin 19 xor/and
    m = re.search(r"pin 19 is pin (\d+:\d+) xor \(bit (\d+)=0\) or and \(bit (\d+)=1\) pin (\d+:\d+)", topt)
    p19_a = bits(m.group(1))
    p19_and = agree("pin19 and bit", int(m.group(2)), int(m.group(3)))
    p19_b = bits(m.group(4))
    agree("pin19 width", p19_a[1] - p19_a[0], p19_b[1] - p19_b[0])
    bus = Bus()
    pemu.Pemu(bus.xfer).pin19(1, 2, True)
    agree("pin19 addr", bus.writes[0][0], addr["XOR"])
    agree("pin19 word", bus.writes[0][1][0], (1 << p19_a[0]) | (2 << p19_b[0]) | (1 << p19_and))
    pin19 = {
        "a": p19_a,
        "b": p19_b,
        "mask": (1 << (p19_a[1] - p19_a[0] + 1)) - 1,
        "and_bit": p19_and,
    }

    #tmr, resync and lock fields, the vhdl's prose checked against the driver
    fault = probe_status("tmr_status", "fault")
    lock_open = probe_status("tmr_status", "open")
    m = re.search(r"reads (\d+:\d+) the engines named off the vote,\s+(\d+) the write lock open", topt)
    agree("tmr fault bits", bits(m.group(1)), fault)
    agree("tmr lock bit", int(m.group(2)), lock_open[0])
    tmr_on = int(re.search(r"tmr: (\d+) tmr mode", topt).group(1))
    bus = Bus()
    pemu.Pemu(bus.xfer).resync(1, True)
    rs = bus.writes[0][1][0]
    pc_spec = re.search(r"resync: .*? at pc (\d+:\d+)", topt, re.S).group(1)
    pc_lo, pc_hi = bits(pc_spec)
    agree("resync pc", pc_lo, lowbit(rs & ~1))
    bus = Bus()
    pemu.Pemu(bus.xfer).unlock()
    keys = bus.writes[0][1]
    m = re.search(r"write lock: (0x[0-9a-f]+) then (0x[0-9a-f]+)", topt)
    agree("lock keys", keys, [int(m.group(1), 16), int(m.group(2), 16)])

    #dac and debugger registers
    m = re.search(r"dac_ctrl: (\d+) dac_en [^,]*,\s*(\d+) dac_auto", topt)
    dac_en = int(m.group(1))
    dac_auto = int(m.group(2))
    bus = Bus()
    p = pemu.Pemu(bus.xfer)
    p.dac_set(0x1234)
    p.dac_ctrl(True, False)
    p.dac_ctrl(False, True)
    p.step(5)
    agree("dac_set", bus.writes[0], (addr["DAC_VAL"], [0x1234]))
    agree("dac_en bit", bus.writes[1], (addr["DAC_CTRL"], [1 << dac_en]))
    agree("dac_auto bit", bus.writes[2], (addr["DAC_CTRL"], [1 << dac_auto]))
    agree("dbg_step", bus.writes[3], (addr["DBG_STEP"], [5]))
    agree("bp_hits", pemu.Pemu(Bus(0xfff5).xfer).bp_hits(), 5)

    #engine registers
    m = re.search(r"(0x[0-9a-f]+) \+ (0x[0-9a-f]+) \* e, engine e", topt)
    eng_base = agree("engine base", int(m.group(1), 16), P["ENG_BASE"])
    eng_stride = int(m.group(2), 16)
    regs = []
    cur = None
    for ln in top[top.index(next(t for t in top if "engine e" in t)) + 1:]:
        m = re.match(r"^\s+\+(\d+)(?:/(\d+))? (.*)$", ln)
        if m:
            cur = [int(m.group(1)), m.group(2) and int(m.group(2)), m.group(3)]
            regs.append(cur)
        elif cur:
            cur[2] += " " + ln.strip()

    #pemu.cfg_regs: which register and bit a setting of 1 lands on
    zero = {k: (False if isinstance(v, bool) else 0) for k, v in pemu.DEFAULTS.items()}
    where = {}
    for k in pemu.DEFAULTS:
        c = dict(zero)
        c[k] = 1
        for r, v in pemu.cfg_regs(c).items():
            if v:
                where[(r, lowbit(v))] = k
    #cross-check latch_regs.v INV reset values against host/pemu.py DEFAULTS
    inv_m = re.search(r"parameter \[16\*WORDS-1:0\] INV\s*=\s*\{([^}]+)\}", src("src/latch_regs.v"))
    inv_words = [int(x, 16) for x in re.findall(r"16'h([0-9a-fA-F]+)", inv_m.group(1))]
    inv_words.reverse()  #slot 0..10 = regs 1..7, 13..16
    def_regs = pemu.cfg_regs(pemu.DEFAULTS)
    agree("latch_regs INV", inv_words, [def_regs[r] for r in list(range(1, 8)) + list(range(13, 17))])

    stat = {k: probe_status("status", k, 0) for k in ("tx", "rx", "f", "pc")}
    eng_defs = []
    flds = []
    bp = None
    seen = set()
    cfg_offs = set(def_regs)
    for off, off2, text in regs:
        if off2 is not None:
            stem = cname(re.sub(r"lo/hi.*", "", text))
            eng_defs.append((off, off2, stem, text))
            if off in cfg_offs:
                seen.add(where[(off, 0)])
            continue
        m = re.match(r"^([a-z][a-z ]*): (.*)$", text)
        title, rest = m.groups() if m else ("cfg%d" % off, text)
        if title == "breakpoint":
            bm = re.search(r"(\d+:\d+) bp_pc,\s*(\d+) bp_en,\s*reads (\d+) bp_hit", rest)
            bp_pc = bits(bm.group(1))
            bp_en = int(bm.group(2))
            bp_hit = int(bm.group(3))
            bus = Bus()
            pemu.Pemu(bus.xfer).breakpoint(0, (1 << (bp_pc[1] - bp_pc[0] + 1)) - 1, True)
            agree("bp addr", bus.writes[0][0], eng_base + off)
            agree("bp word", bus.writes[0][1][0],
                  (((1 << (bp_pc[1] - bp_pc[0] + 1)) - 1) << bp_pc[0]) | (1 << bp_en))
            bp = {"off": off, "pc": bp_pc, "en": bp_en, "hit": bp_hit}
            eng_defs.append((off, None, "BP", rest))
            continue
        reg = cname(title)
        eng_defs.append((off, None, reg, rest))
        for name, lo, hi in fields(rest):
            key = None
            if off in cfg_offs:
                #a setting: named as host/pemu.py names it, and where it puts it
                key = where.get((off, lo))
                if key is None:
                    sys.exit("gen_sdk: %s at +%d bit %d is not in host/pemu.py" % (name, off, lo))
                if not m:
                    agree("field " + name, cname(name), cname(key))
                seen.add(key)
            if reg == "STATUS":
                k = {"tx level": "tx", "rx level": "rx"}.get(name, name)
                agree("status " + name, (lo, hi), stat[k])
            flds.append((cname(key or (reg + " " + name)), lo, hi, off if key else None, reg, key))
    agree("settings", sorted(seen), sorted(pemu.DEFAULTS))
    bus = Bus()
    p = pemu.Pemu(bus.xfer)
    p.enabled = 1
    p.restart(0, 1)
    c0, c1 = bus.writes[0][1][0], bus.writes[1][1][0]
    for name, lo, hi, reg, _, _ in flds:
        if name == "CTRL_RESTART":
            agree("restart bit", lo, lowbit(c1 ^ c0))
        if name == "CTRL_START_PC":
            agree("start pc", lo, lowbit(c0 & ~1))

    #time unit, tdc.vhdl
    tu_text = "\n".join(header("src/vhdl/tdc.vhdl", "host registers"))
    m = re.search(r"\+(\d+)k ch k: \+(\d+) stamp lo .*?\+(\d+) stamp hi, \+(\d+) code (\d+:\d+) rise (\d+), \+(\d+) hits", tu_text)
    code_lo, code_hi = bits(m.group(5))
    tu = {
        "CH_STRIDE": int(m.group(1)),
        "STAMP_LO": int(m.group(2)),
        "STAMP_HI": int(m.group(3)),
        "CODE": int(m.group(4)),
        "CODE_BITS": (code_lo, code_hi),
        "CODE_MASK": (1 << (code_hi - code_lo + 1)) - 1,
        "RISE_BIT": int(m.group(6)),
        "HITS": int(m.group(7)),
        "CAL": int(re.search(r"\+(\d+) taps a clock", tu_text).group(1)),
    }
    m = re.search(r"\+(\d+) ch1 pin (\d+:\d+), ch2 pin (\d+:\d+)\. (\d+) the dtc's output, (\d+) the test pulse,\s+(\d+) the ring", tu_text)
    bus = Bus()
    pemu.Pemu(bus.xfer).tdc_pins(1, 2)
    tu["PINS"] = agree("tdc pins", int(m.group(1)), bus.writes[0][0] - P["TIME_BASE"])
    p1_bits, p2_bits = bits(m.group(2)), bits(m.group(3))
    agree("tdc pin shifts", bus.writes[0][1][0], (1 << p1_bits[0]) | (2 << p2_bits[0]))
    tu["PIN1_BITS"] = p1_bits
    tu["PIN2_BITS"] = p2_bits
    tu["SRC_LOOP"] = agree("loop", int(m.group(4)), D["LOOP"])
    tu["SRC_PULSE"] = agree("pulse", int(m.group(5)), D["PULSE"])
    tu["SRC_RING"] = agree("ring", int(m.group(6)), agree("ring pin", P["RING"], D["RING"]))
    agree("tdc_cal ring", tu["SRC_RING"], T["RING"])
    tu["RECIP"] = int(re.search(r"\+(\d+) 2\^16 over the taps", tu_text).group(1))
    m = re.search(r"\+(\d+) 2\^16 over the taps a clock\. writing it sets the dtc's units a\s+clock (\d+:\d+)", tu_text)
    tu["DTC_CAL"] = agree("dtc cal", int(m.group(1)), D["DTC_CAL"] - D["TIME_BASE"])
    dc_lo, dc_hi = bits(m.group(2))
    tu["DTC_CAL_BITS"] = (dc_lo, dc_hi)
    tu["DTC_CAL_MASK"] = (1 << (dc_hi - dc_lo + 1)) - 1
    m = re.search(r"\+(\d+) dtc code (\d+:\d+)\. ch0 input (\d+:\d+): (\d+) pps, (\d+) ring, (\d+) test pulse\. writing\s+(\d+) set flips", tu_text)
    tu["DTC"] = agree("dtc", int(m.group(1)), D["DTC"] - D["TIME_BASE"])
    agree("tdc_cal ctrl", tu["DTC"], T["CTRL_REG"] - T["TIME_BASE"])
    agree("tdc_cal sel", tu["PINS"], T["SEL_REG"] - T["TIME_BASE"])
    dt_lo, dt_hi = bits(m.group(2))
    tu["DTC_CODE_BITS"] = (dt_lo, dt_hi)
    tu["DTC_CODE_MASK"] = (1 << (dt_hi - dt_lo + 1)) - 1
    tu["DTC_BITS"] = agree("dtc bits", dt_hi - dt_lo + 1, D["BITS"])
    tu["CH0_BITS"] = bits(m.group(3))
    tu["CH0_PPS"] = int(m.group(4))
    tu["CH0_RING"] = int(m.group(5))
    tu["CH0_PULSE"] = int(m.group(6))
    tu["PULSE_BIT"] = int(m.group(7))
    tu["DTC_AUTO_BIT"] = agree("auto", int(re.search(r"read back on 15\. auto (\d+)", tu_text).group(1)),
                               lowbit(D["AUTO"]))
    tu["TDC_INTERLEAVE_BIT"] = agree("tdc_interleave",
                                     int(re.search(r"tdc_interleave (\d+)", tu_text).group(1)),
                                     lowbit(T["INTERLEAVE_BIT"]))
    tu["BG_CAL_BIT"] = agree("bg_cal",
                             int(re.search(r"bg_cal (\d+)", tu_text).group(1)),
                             lowbit(T["BG_CAL_BIT"]))
    tu["DTC_PIN"] = D["PIN"]
    tu["PPS_PIN"] = agree("pps", P["PPS_PIN"], isa.PPS)

    #time unit reset values from tdc.vhdl
    tu["CAL_RST"] = int(re.search(r"cal\s*<=\s*to_unsigned\((\d+),", tdc_src).group(1))
    tu["RECIP_RST"] = int(re.search(r"recip\s*<=\s*to_unsigned\((\d+),", tdc_src).group(1))
    tu["RECIP_BITS"] = int(re.search(r"recip\s*<=\s*to_unsigned\(\d+,\s*(\d+)\)", tdc_src).group(1))
    tu["DCAL_RST"] = int(re.search(r"dcal\s*<=\s*to_unsigned\((\d+),", tdc_src).group(1))

    return {
        "sizes": sizes,
        "cmds": cmds,
        "prog": prog,
        "named": named,
        "addr": addr,
        "id_val": id_val,
        "pin19": pin19,
        "tmr": {"on": tmr_on, "fault": fault, "open": lock_open[0]},
        "resync": {"run": lowbit(rs & 1), "pc": (pc_lo, pc_hi)},
        "lock": keys,
        "dac": {"en": dac_en, "auto": dac_auto},
        "eng_base": eng_base,
        "eng_stride": eng_stride,
        "eng_defs": eng_defs,
        "flds": flds,
        "bp": bp,
        "def_regs": def_regs,
        "tu": tu,
    }


def build(spec=None):
    s = spec or collect()
    out = []
    put = out.append
    d = lambda name, v, note="": put("#define PEMU_%-28s 0x%04x%s" % (name, v, "  //" + note if note else ""))
    n = lambda name, v, note="": put("#define PEMU_%-28s %d%s" % (name, v, "  //" + note if note else ""))

    put("//generated by tools/gen_sdk.py from src/vhdl/pemu_core.vhdl, tdc.vhdl,")
    put("//pemu_pkg.vhdl, host/pemu.py, host/tdc_cal.py, host/dtc_cal.py and isa/isa.py. do not edit")
    put("#ifndef PEMU_REGS_H")
    put("#define PEMU_REGS_H")
    put("")
    put("#include <stdint.h>")
    put("")
    put("//sizes")
    for k in ("ENGINES", "BANK_WORDS", "FIFO_DEPTH", "TDC_CHANNELS", "TDC_TAPS", "STAMP_FRAC"):
        n(k, s["sizes"][k])
    put("")

    put("//spi frame: command byte, address hi and lo, 16 bit words; a read has")
    put("//one dummy byte after the address")
    d("CMD_READ", s["cmds"]["READ"])
    d("CMD_HOLD", s["cmds"]["HOLD"], "every word at one address")
    d("CMD_FLIP", s["cmds"]["FLIP"], "lo and hi of a 32 bit register in turn")
    put("")

    put("//host map, pemu_core.vhdl")
    d("PROG", s["prog"]["base"])
    d("PROG_END", s["prog"]["end"])
    n("BANK_STRIDE", s["prog"]["stride"])
    addr = s["addr"]
    for name, _ in s["named"]:
        d(name, addr[name])
        if name == "XOR":
            d("PIN_XOR", addr[name])
    d("ID_VALUE", s["id_val"])
    put("")

    #0x8017 pin 19 xor/and
    p19 = s["pin19"]
    put("//0x%04x pin 19 xor or and" % addr["XOR"])
    n("PIN19_A_SHIFT", p19["a"][0])
    n("PIN19_B_SHIFT", p19["b"][0])
    d("PIN19_MASK", p19["mask"])
    n("PIN19_AND_BIT", p19["and_bit"])
    put("")

    #0x8018 tmr, 0x8019 resync, 0x801b lock
    tmr, rs = s["tmr"], s["resync"]
    put("//0x%04x tmr, 0x%04x resync, 0x%04x write lock" % (addr["TMR"], addr["RESYNC"], addr["LOCK"]))
    n("TMR_MODE_BIT", tmr["on"])
    n("TMR_FAULT_SHIFT", tmr["fault"][0])
    d("TMR_FAULT_MASK", (1 << (tmr["fault"][1] - tmr["fault"][0] + 1)) - 1)
    n("TMR_OPEN_BIT", tmr["open"])
    n("RESYNC_RUN_BIT", rs["run"])
    n("RESYNC_PC_SHIFT", rs["pc"][0])
    d("LOCK_KEY1", s["lock"][0])
    d("LOCK_KEY2", s["lock"][1])
    put("")

    #0x801c dac_val, 0x801d dac_ctrl, 0x801e dbg_step
    put("//0x%04x dac_val, 0x%04x dac_ctrl, 0x%04x dbg_step" % (
        addr["DAC_VAL"], addr["DAC_CTRL"], addr["DBG_STEP"]))
    n("DAC_EN_BIT", s["dac"]["en"])
    n("DAC_AUTO_BIT", s["dac"]["auto"])
    put("")

    #engine registers
    put("//engine e at ENG_BASE + ENG_STRIDE * e")
    d("ENG_BASE", s["eng_base"])
    d("ENG_STRIDE", s["eng_stride"])
    for off, off2, stem, _ in s["eng_defs"]:
        if off2 is not None:
            d("ENG_%s_LO" % stem, off)
            d("ENG_%s_HI" % stem, off2)
        else:
            d("ENG_" + stem, off)
    put("")
    put("//fields, a shift and an unshifted mask each")
    for name, lo, hi, reg, _, _ in s["flds"]:
        if reg is not None:
            n(name + "_REG", reg)
        n(name + "_SHIFT", lo)
        d(name + "_MASK", (1 << (hi - lo + 1)) - 1)
    bp = s["bp"]
    n("BP_PC_SHIFT", bp["pc"][0])
    d("BP_PC_MASK", (1 << (bp["pc"][1] - bp["pc"][0] + 1)) - 1)
    n("BP_EN_BIT", bp["en"])
    n("BP_HIT_BIT", bp["hit"])
    put("")

    #time unit, tdc.vhdl
    tu = s["tu"]
    put("//time unit, tdc.vhdl, words from TIME")
    n("TU_CH_STRIDE", tu["CH_STRIDE"])
    n("TU_STAMP_LO", tu["STAMP_LO"])
    n("TU_STAMP_HI", tu["STAMP_HI"])
    n("TU_CODE", tu["CODE"])
    d("TU_CODE_MASK", tu["CODE_MASK"])
    n("TU_RISE_BIT", tu["RISE_BIT"])
    n("TU_HITS", tu["HITS"])
    n("TU_CAL", tu["CAL"])
    n("TU_PINS", tu["PINS"])
    n("TU_PIN1_SHIFT", tu["PIN1_BITS"][0])
    n("TU_PIN2_SHIFT", tu["PIN2_BITS"][0])
    n("TU_SRC_LOOP", tu["SRC_LOOP"])
    n("TU_SRC_PULSE", tu["SRC_PULSE"])
    n("TU_SRC_RING", tu["SRC_RING"])
    n("TU_RECIP", tu["RECIP"])
    n("TU_DTC_CAL", tu["DTC_CAL"], "write only")
    d("TU_DTC_CAL_MASK", tu["DTC_CAL_MASK"])
    n("TU_DTC", tu["DTC"])
    d("TU_DTC_CODE_MASK", tu["DTC_CODE_MASK"])
    n("TU_CH0_SHIFT", tu["CH0_BITS"][0])
    n("TU_CH0_PPS", tu["CH0_PPS"])
    n("TU_CH0_RING", tu["CH0_RING"])
    n("TU_CH0_PULSE", tu["CH0_PULSE"])
    n("TU_PULSE_BIT", tu["PULSE_BIT"])
    n("TU_DTC_AUTO_BIT", tu["DTC_AUTO_BIT"])
    n("TU_TDC_INTERLEAVE_BIT", tu["TDC_INTERLEAVE_BIT"])
    n("TU_BG_CAL_BIT", tu["BG_CAL_BIT"])
    n("DTC_BITS", tu["DTC_BITS"])
    n("DTC_PIN", tu["DTC_PIN"])
    n("PPS_PIN", tu["PPS_PIN"])
    put("")

    put("//instruction word, isa/isa.py")
    w = isa.word(7, 15, 511)
    op, dd, arg = isa.split(w)
    n("INSN_OP_SHIFT", lowbit(isa.word(1, 0, 0)))
    n("INSN_D_SHIFT", lowbit(isa.word(0, 1, 0)))
    d("INSN_D_MASK", dd)
    d("INSN_ARG_MASK", arg)
    for k in sorted((k for k in dir(isa) if k.startswith("OP_")), key=lambda k: getattr(isa, k)):
        n(k, getattr(isa, k))
    for tab in ("JMP_COND", "WAIT_SRC", "WAIT_EVENT", "IN_SRC", "OUT_DST", "FIFO_SUB",
                "MOV_DST", "MOV_OP", "MOV_SRC", "SET_DST", "EXT_SUB"):
        for i, name in enumerate(getattr(isa, tab)):
            name = name.replace("!=", " ne ").replace("--", " dec").replace("!", "not ")
            n(cname(tab + " " + name), i)
    for sub, fl in isa.EXT_FLAGS.items():
        for name, v in fl.items():
            n(cname("ext %s %s" % (sub, name)), v)
    n("EDGE_RISE", isa.EDGE_RISE)
    n("EDGE_FALL", isa.EDGE_FALL)
    n("STSEL_TDC", isa.STSEL_TDC)
    n("PINS", isa.PINS)
    n("XOR_PIN", isa.XOR)
    put("#define PEMU_INSN(op, d, arg) ((uint16_t)(((op) << PEMU_INSN_OP_SHIFT) | ((d) << PEMU_INSN_D_SHIFT) | (arg)))")
    put("")
    put("#endif")
    return "\n".join(out) + "\n"


def _rdl_reg(lines, indent, name, byte_off, fields_spec, desc=None):
    sp = " " * indent
    lines.append("%sreg {" % sp)
    if desc:
        lines.append('%s    desc = "%s";' % (sp, desc))
    for fname, lo, hi, sw, rst in fields_spec:
        rst_s = "0x%x" % rst if rst > 9 else "%d" % rst
        lines.append("%s    field { sw = %s; } %s[%d:%d] = %s;" % (sp, sw, fname, hi, lo, rst_s))
    lines.append("%s} %s @ 0x%x;" % (sp, name, byte_off))


def build_rdl(spec=None):
    #systemrdl 2.0 register map; byte offsets are 2 * spi word address
    s = spec or collect()
    addr = s["addr"]
    tu = s["tu"]
    p19 = s["pin19"]
    tmr = s["tmr"]
    rs = s["resync"]
    bp = s["bp"]
    neng = s["sizes"]["ENGINES"]
    nch = s["sizes"]["TDC_CHANNELS"]
    out = [
        "//generated by tools/gen_sdk.py from src/vhdl/pemu_core.vhdl, tdc.vhdl,",
        "//pemu_pkg.vhdl, src/latch_regs.v, host/pemu.py, host/tdc_cal.py and",
        "//host/dtc_cal.py. do not edit",
        "//",
        "//16 bit word addressed spi bus: systemrdl 2.0 byte offsets are 2 * spi_addr",
        "",
        "addrmap pemu {",
        "    default regwidth = 16;",
        "    default accesswidth = 16;",
        "    default sw = rw;",
        "    default hw = r;",
        "",
        "    //program memory banks, spi 0x%04x + %d * b" % (s["prog"]["base"], s["prog"]["stride"]),
        "    external mem {",
        "        mementries = %d;" % s["sizes"]["BANK_WORDS"],
        "        memwidth = 16;",
        "        sw = rw;",
        "    } prog[%d] @ 0x%04x += 0x%04x;" % (neng, 2 * s["prog"]["base"], 2 * s["prog"]["stride"]),
        "",
        "    //global registers",
    ]
    _rdl_reg(out, 4, "id", 2 * addr["ID"],
             [("val", 0, 15, "r", s["id_val"])],
             "spi 0x%04x chip id" % addr["ID"])
    _rdl_reg(out, 4, "scratch", 2 * addr["SCRATCH"],
             [("val", 0, 15, "rw", 0)],
             "spi 0x%04x scratch register" % addr["SCRATCH"])
    _rdl_reg(out, 4, "pin_out_lo", 2 * addr["PIN_OUT"],
             [("pins", 0, 15, "rw", 0)],
             "spi 0x%04x host pin out 15:0" % addr["PIN_OUT"])
    _rdl_reg(out, 4, "pin_out_hi", 2 * (addr["PIN_OUT"] + 1),
             [("pins", 0, 1, "rw", 0)],
             "spi 0x%04x host pin out 17:16" % (addr["PIN_OUT"] + 1))
    _rdl_reg(out, 4, "pin_dir_lo", 2 * addr["PIN_DIR"],
             [("pins", 0, 15, "rw", 0)],
             "spi 0x%04x host pin dir 15:0" % addr["PIN_DIR"])
    _rdl_reg(out, 4, "pin_dir_hi", 2 * (addr["PIN_DIR"] + 1),
             [("pins", 0, 1, "rw", 0)],
             "spi 0x%04x host pin dir 17:16" % (addr["PIN_DIR"] + 1))
    _rdl_reg(out, 4, "open_drain_lo", 2 * addr["OPEN_DRAIN"],
             [("pins", 0, 15, "w", 0)],
             "spi 0x%04x open drain 15:0" % addr["OPEN_DRAIN"])
    _rdl_reg(out, 4, "open_drain_hi", 2 * (addr["OPEN_DRAIN"] + 1),
             [("pins", 0, 1, "w", 0)],
             "spi 0x%04x open drain 17:16" % (addr["OPEN_DRAIN"] + 1))
    _rdl_reg(out, 4, "enable", 2 * addr["ENABLE"],
             [("en", 0, neng - 1, "rw", 0)],
             "spi 0x%04x engine enables" % addr["ENABLE"])
    _rdl_reg(out, 4, "pin_xor", 2 * addr["XOR"], [
        ("pin_a", p19["a"][0], p19["a"][1], "rw", 0),
        ("pin_b", p19["b"][0], p19["b"][1], "rw", 0),
        ("mode_and", p19["and_bit"], p19["and_bit"], "rw", 0),
    ], "spi 0x%04x pin 19 xor or and coincidence" % addr["XOR"])
    _rdl_reg(out, 4, "tmr", 2 * addr["TMR"], [
        ("mode", tmr["on"], tmr["on"], "rw", 0),
        ("fault", tmr["fault"][0], tmr["fault"][1], "r", 0),
        ("lock_open", tmr["open"], tmr["open"], "r", 0),
    ], "spi 0x%04x tmr control and status" % addr["TMR"])
    _rdl_reg(out, 4, "resync", 2 * addr["RESYNC"], [
        ("run", rs["run"], rs["run"], "w", 0),
        ("pc", rs["pc"][0], rs["pc"][1], "w", 0),
    ], "spi 0x%04x tmr resync" % addr["RESYNC"])
    _rdl_reg(out, 4, "seu", 2 * addr["SEU"],
             [("count", 0, 15, "r", 0)],
             "spi 0x%04x saturating seu count" % addr["SEU"])
    _rdl_reg(out, 4, "lock", 2 * addr["LOCK"],
             [("key", 0, 15, "w", 0)],
             "spi 0x%04x write lock keys 0x%02x then 0x%02x" % (addr["LOCK"], s["lock"][0], s["lock"][1]))
    _rdl_reg(out, 4, "dac_val", 2 * addr["DAC_VAL"],
             [("val", 0, 15, "rw", 0)],
             "spi 0x%04x sigma-delta vcxo dac target" % addr["DAC_VAL"])
    _rdl_reg(out, 4, "dac_ctrl", 2 * addr["DAC_CTRL"], [
        ("en", s["dac"]["en"], s["dac"]["en"], "rw", 0),
        ("auto", s["dac"]["auto"], s["dac"]["auto"], "rw", 0),
    ], "spi 0x%04x sigma-delta dac control" % addr["DAC_CTRL"])
    _rdl_reg(out, 4, "dbg_step", 2 * addr["DBG_STEP"],
             [("step", 0, neng - 1, "w", 0)],
             "spi 0x%04x single step stopped engines" % addr["DBG_STEP"])
    _rdl_reg(out, 4, "dbg_bp_hit", 2 * addr["DBG_STEP"],
             [("bp_hit", 0, neng - 1, "r", 0)],
             "spi 0x%04x engine breakpoint hit flags" % addr["DBG_STEP"])
    out.append("")

    #time unit regfile
    out.append("    //time unit, spi 0x%04x-0x%04x" % (addr["TIME"], addr["TIME"] + tu["DTC"]))
    out.append("    regfile {")
    out.append("        regfile {")
    _rdl_reg(out, 12, "stamp_lo", 2 * tu["STAMP_LO"],
             [("lo", 0, 15, "r", 0)], "stamp 15:0, holds hi")
    _rdl_reg(out, 12, "stamp_hi", 2 * tu["STAMP_HI"],
             [("hi", 0, 15, "r", 0)], "stamp 31:16")
    _rdl_reg(out, 12, "code", 2 * tu["CODE"], [
        ("code", tu["CODE_BITS"][0], tu["CODE_BITS"][1], "r", 0),
        ("rise", tu["RISE_BIT"], tu["RISE_BIT"], "r", 0),
    ], "raw delay line code and edge polarity")
    _rdl_reg(out, 12, "hits", 2 * tu["HITS"],
             [("count", 0, 15, "r", 0)], "edge hit counter")
    out.append("        } ch[%d] @ 0x0 += 0x%x;" % (nch, 2 * tu["CH_STRIDE"]))
    _rdl_reg(out, 8, "cal", 2 * tu["CAL"],
             [("taps", 0, 7, "rw", tu["CAL_RST"])],
             "spi 0x%04x taps per clock" % (addr["TIME"] + tu["CAL"]))
    _rdl_reg(out, 8, "pins", 2 * tu["PINS"], [
        ("ch1", tu["PIN1_BITS"][0], tu["PIN1_BITS"][1], "rw", 0),
        ("ch2", tu["PIN2_BITS"][0], tu["PIN2_BITS"][1], "rw", 0),
    ], "spi 0x%04x ch1 and ch2 input muxes" % (addr["TIME"] + tu["PINS"]))
    _rdl_reg(out, 8, "recip", 2 * tu["RECIP"],
             [("val", 0, tu["RECIP_BITS"] - 1, "r", tu["RECIP_RST"])],
             "spi 0x%04x 2^16 over taps per clock" % (addr["TIME"] + tu["RECIP"]))
    _rdl_reg(out, 8, "dtc_cal", 2 * tu["DTC_CAL"],
             [("units", tu["DTC_CAL_BITS"][0], tu["DTC_CAL_BITS"][1], "w", tu["DCAL_RST"])],
             "spi 0x%04x dtc units per clock for auto mode" % (addr["TIME"] + tu["DTC_CAL"]))
    _rdl_reg(out, 8, "dtc", 2 * tu["DTC"], [
        ("code", tu["DTC_CODE_BITS"][0], tu["DTC_CODE_BITS"][1], "rw", 0),
        ("ch0", tu["CH0_BITS"][0], tu["CH0_BITS"][1], "rw", 0),
        ("auto", tu["DTC_AUTO_BIT"], tu["DTC_AUTO_BIT"], "rw", 0),
        ("tdc_interleave", tu["TDC_INTERLEAVE_BIT"], tu["TDC_INTERLEAVE_BIT"], "rw", 0),
        ("bg_cal", tu["BG_CAL_BIT"], tu["BG_CAL_BIT"], "rw", 0),
        ("pulse", tu["PULSE_BIT"], tu["PULSE_BIT"], "rw", 0),
    ], "spi 0x%04x dtc and tdc mode control" % (addr["TIME"] + tu["DTC"]))
    out.append("    } time_unit @ 0x%x;" % (2 * addr["TIME"]))
    out.append("")

    #engine bank regfile array
    out.append("    //engine banks, spi 0x%04x + 0x%02x * e" % (s["eng_base"], s["eng_stride"]))
    out.append("    regfile {")
    flds_by_reg = {}
    for name, lo, hi, cfg_reg, reg_name, key in s["flds"]:
        flds_by_reg.setdefault(reg_name, []).append((name, lo, hi, cfg_reg, key))
    def_regs = s["def_regs"]
    for off, off2, stem, _ in s["eng_defs"]:
        if off2 is not None:
            sw = "r" if stem == "RX" else "w"
            _rdl_reg(out, 8, stem.lower() + "_lo", 2 * off,
                     [("val", 0, 15, sw, 0)], "spi +%d %s lo" % (off, stem.lower()))
            _rdl_reg(out, 8, stem.lower() + "_hi", 2 * off2,
                     [("val", 0, 15, sw, 0)], "spi +%d %s hi" % (off2, stem.lower()))
            continue
        if stem == "CTRL":
            w_flds, r_flds = [], []
            for name, lo, hi, _, _ in flds_by_reg["CTRL"]:
                if name == "CTRL_RD_PC":
                    r_flds.append(("pc", lo, hi, "r", 0))
                else:
                    fn = name[len("CTRL_"):].lower()
                    w_flds.append((fn, lo, hi, "w", 0))
                    if fn == "enable":
                        r_flds.append((fn, lo, hi, "r", 0))
            _rdl_reg(out, 8, "ctrl_w", 2 * off, w_flds, "spi +%d engine control write" % off)
            _rdl_reg(out, 8, "ctrl_r", 2 * off, r_flds, "spi +%d engine control read" % off)
            continue
        if stem == "BP":
            _rdl_reg(out, 8, "bp", 2 * off, [
                ("bp_pc", bp["pc"][0], bp["pc"][1], "rw", 0),
                ("bp_en", bp["en"], bp["en"], "rw", 0),
                ("bp_hit", bp["hit"], bp["hit"], "r", 0),
            ], "spi +%d engine pc breakpoint" % off)
            continue
        sw = "r" if stem == "STATUS" else "w"
        r_flds = []
        for name, lo, hi, cfg_reg, key in flds_by_reg[stem]:
            fn = key if key else name[len(stem) + 1:].lower()
            rst = ((def_regs[off] >> lo) & ((1 << (hi - lo + 1)) - 1)) if off in def_regs else 0
            r_flds.append((fn, lo, hi, sw, rst))
        _rdl_reg(out, 8, stem.lower(), 2 * off, r_flds, "spi +%d %s" % (off, stem.lower()))
    out.append("    } eng[%d] @ 0x%x += 0x%x;" % (neng, 2 * s["eng_base"], 2 * s["eng_stride"]))
    out.append("};")
    return "\n".join(out) + "\n"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true", help="fail if sdk/pemu_regs.h or regs/pemu.rdl is stale")
    a = ap.parse_args()
    spec = collect()
    targets = [(OUT, build(spec)), (RDL_OUT, build_rdl(spec))]
    if a.check:
        stale = []
        for path, text in targets:
            try:
                with open(path) as f:
                    old = f.read()
            except OSError:
                old = None
            if old != text:
                stale.append(os.path.relpath(path, ROOT))
        if stale:
            sys.exit("%s stale, run tools/gen_sdk.py" % ", ".join(stale))
        print("sdk/pemu_regs.h and regs/pemu.rdl up to date")
        return
    for path, text in targets:
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w") as f:
            f.write(text)
        print("wrote", os.path.relpath(path, ROOT))


if __name__ == "__main__":
    main()
