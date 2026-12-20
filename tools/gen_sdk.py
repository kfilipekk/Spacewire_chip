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
IPXACT_OUT = os.path.join(ROOT, "regs", "pemu_ipxact.xml")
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
             ("REV", r"(0x[0-9a-f]+) rev\b"), ("CAP", r"(0x[0-9a-f]+) cap\b"),
             ("SPI_CFG", r"(0x[0-9a-f]+) spi_cfg:"), ("WDT_LOAD", r"(0x[0-9a-f]+) wdt_load"),
             ("WDT_CTRL", r"(0x[0-9a-f]+) wdt_ctrl:"), ("WR_CNT", r"(0x[0-9a-f]+) wr_cnt:"),
             ("RING_CNT", r"(0x[0-9a-f]+) ring_cnt:"), ("CAP2", r"(0x[0-9a-f]+) cap2:"),
             ("PIN_OUT", r"(0x[0-9a-f]+)/\w+ pin out"), ("PIN_DIR", r"(0x[0-9a-f]+)/\w+ pin dirs"),
             ("OPEN_DRAIN", r"(0x[0-9a-f]+)/\w+ open drain"), ("ENABLE", r"(0x[0-9a-f]+) engine enables"),
             ("XOR", r"(0x[0-9a-f]+) pin 19 is"), ("TMR", r"(0x[0-9a-f]+) tmr:"),
             ("RESYNC", r"(0x[0-9a-f]+) resync:"), ("SEU", r"(0x[0-9a-f]+) seu count"),
             ("LOCK", r"(0x[0-9a-f]+) write lock:"), ("DAC_VAL", r"(0x[0-9a-f]+) dac_val:"),
             ("DAC_CTRL", r"(0x[0-9a-f]+) dac_ctrl:"), ("DBG_STEP", r"(0x[0-9a-f]+) dbg_step:"),
             ("TRIM", r"(0x[0-9a-f]+) trim:"),
             ("TIME", r"(0x[0-9a-f]+)-0x[0-9a-f]+ time unit")]
    addr = {}
    for name, rx in named:
        addr[name] = int(re.search(rx, topt).group(1), 16)
    for name in ("REV", "CAP", "SPI_CFG", "WDT_LOAD", "WDT_CTRL", "WR_CNT", "RING_CNT", "CAP2",
                 "TMR", "RESYNC", "SEU", "LOCK", "DAC_VAL", "DAC_CTRL", "DBG_STEP", "TRIM"):
        agree(name, addr[name], P[name])
    agree("tdc_cal trim", addr["TRIM"], T["TRIM_REG"])
    agree("time base", addr["TIME"], agree("dtc_cal time base", P["TIME_BASE"], D["TIME_BASE"]))
    agree("tdc_cal time base", addr["TIME"], T["TIME_BASE"])
    id_val = int(re.search(r"when 16#%x# => reg_dat <= x\"([0-9a-f]+)\"" % addr["ID"], core_src).group(1), 16)
    pkg_src = src("src/vhdl/pemu_pkg.vhdl")
    rev_val = int(re.search(r'constant HW_REV\s*:[^=]+:=\s*x"([0-9a-fA-F]+)"', pkg_src).group(1), 16)
    cap_mask = int(re.search(r'constant CAP_MASK\s*:[^=]+:=\s*x"([0-9a-fA-F]+)"', pkg_src).group(1), 16)
    cap_val = (sizes["ENGINES"] << 12) | cap_mask
    cap2_val = int(re.search(r'constant CAP2_MASK\s*:[^=]+:=\s*x"([0-9a-fA-F]+)"', pkg_src).group(1), 16)
    agree("cap2", cap2_val, pemu.Pemu(Bus(cap2_val).xfer).cap2())
    m = re.search(r"ring_cnt: .*?16384 clocks,\s+(\d+):(\d+)", topt, re.S)
    ring_bits = (int(m.group(2)), int(m.group(1)))
    agree("ring count window", 16384, P["RING_WIN"])
    agree("ring count", pemu.Pemu(Bus(0xFFFF).xfer).ring_count(), (1 << (ring_bits[1] + 1)) - 1)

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
    fault_pin = agree("fault pin", int(re.search(r"tmr: \d+ tmr mode, (\d+) fault_pin", topt).group(1)),
                      lowbit(P["FAULT_PIN"]))
    agree("fault pin read", probe_status("tmr_status", "fault_pin"), (fault_pin, fault_pin))
    fault_inj = bits(re.search(r"(\d+:\d+) fault_inj", topt).group(1))
    agree("fault inj shift", fault_inj[0], P["FAULT_INJ_SHIFT"])
    bus = Bus(1)
    pemu.Pemu(bus.xfer).inject_fault(0)
    agree("fault inj write", bus.writes[0], (addr["TMR"], [1 | (1 << fault_inj[0])]))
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

    #v3.2 spi_cfg, wdt_ctrl and trim cross-checks
    bus = Bus()
    p = pemu.Pemu(bus.xfer)
    p.spi_crc(True, True)
    p.crc_en = False
    p.wdt_config(0x34, en=True, mode_resync=True, auto_kick=True, presc=2)
    p.set_trim(5, 9)
    agree("spi_cfg write", bus.writes[0], (addr["SPI_CFG"], [3]))
    agree("wdt_load write", bus.writes[1], (addr["WDT_LOAD"], [0x34]))
    agree("wdt_ctrl write", bus.writes[2], (addr["WDT_CTRL"], [1 | 2 | 4 | (2 << 4)]))
    agree("trim write", bus.writes[3], (addr["TRIM"], [5 | (9 << 4)]))
    spi_cfg_bits = {"en": 0, "err": 1, "cnt": (8, 15)}
    wdt_bits = {"en": 0, "mode": 1, "auto": 2, "presc": (4, 5), "fired": 8, "safe": 9, "kick": 15}
    trim_bits = {"ch2": (0, 3), "uo3": (4, 7)}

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
    tu["RING_RUN_BIT"] = agree("ring_run", int(re.search(r"ring_run (\d+)", tu_text).group(1)),
                               lowbit(P["RING_RUN"]))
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
        "rev_val": rev_val,
        "cap_val": cap_val,
        "cap2_val": cap2_val,
        "ring_bits": ring_bits,
        "spi_cfg": spi_cfg_bits,
        "wdt": wdt_bits,
        "trim": trim_bits,
        "pin19": pin19,
        "tmr": {"on": tmr_on, "fault": fault, "open": lock_open[0], "pin": fault_pin, "inj": fault_inj},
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
    d("REV_VALUE", s["rev_val"])
    d("CAP_VALUE", s["cap_val"])
    d("CAP2_VALUE", s["cap2_val"])
    d("RING_CNT_MASK", (1 << (s["ring_bits"][1] + 1)) - 1)
    put("")

    #0x8004 spi_cfg, 0x8005/06 wdt, 0x801f trim
    sc, wb, tb = s["spi_cfg"], s["wdt"], s["trim"]
    put("//0x%04x spi_cfg, 0x%04x wdt_load, 0x%04x wdt_ctrl, 0x%04x trim" % (
        addr["SPI_CFG"], addr["WDT_LOAD"], addr["WDT_CTRL"], addr["TRIM"]))
    n("SPI_CRC_EN_BIT", sc["en"])
    n("SPI_CRC_ERR_BIT", sc["err"])
    n("SPI_CRC_CNT_SHIFT", sc["cnt"][0])
    d("SPI_CRC_CNT_MASK", 0xFF)
    n("WDT_EN_BIT", wb["en"])
    n("WDT_MODE_BIT", wb["mode"])
    n("WDT_AUTO_BIT", wb["auto"])
    n("WDT_PRESC_SHIFT", wb["presc"][0])
    d("WDT_PRESC_MASK", 0x3)
    n("WDT_FIRED_BIT", wb["fired"])
    n("WDT_SAFE_BIT", wb["safe"])
    n("WDT_KICK_BIT", wb["kick"])
    n("TRIM_CH2_SHIFT", tb["ch2"][0])
    d("TRIM_CH2_MASK", 0xF)
    n("TRIM_UO3_SHIFT", tb["uo3"][0])
    d("TRIM_UO3_MASK", 0xF)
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
    n("TMR_FAULT_PIN_BIT", tmr["pin"])
    n("TMR_FAULT_SHIFT", tmr["fault"][0])
    d("TMR_FAULT_MASK", (1 << (tmr["fault"][1] - tmr["fault"][0] + 1)) - 1)
    n("TMR_OPEN_BIT", tmr["open"])
    n("TMR_FAULT_INJ_SHIFT", tmr["inj"][0])
    d("TMR_FAULT_INJ_MASK", (1 << (tmr["inj"][1] - tmr["inj"][0] + 1)) - 1)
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
    n("TU_RING_RUN_BIT", tu["RING_RUN_BIT"])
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
    _rdl_reg(out, 4, "rev", 2 * addr["REV"],
             [("val", 0, 15, "r", s["rev_val"])],
             "spi 0x%04x silicon revision" % addr["REV"])
    _rdl_reg(out, 4, "cap", 2 * addr["CAP"],
             [("val", 0, 15, "r", s["cap_val"])],
             "spi 0x%04x engine count and capability bitmask" % addr["CAP"])
    _rdl_reg(out, 4, "cap2", 2 * addr["CAP2"],
             [("val", 0, 15, "r", s["cap2_val"])],
             "spi 0x%04x v3.4 capability bitmask" % addr["CAP2"])
    _rdl_reg(out, 4, "ring_cnt", 2 * addr["RING_CNT"],
             [("count", s["ring_bits"][0], s["ring_bits"][1], "r", 0)],
             "spi 0x%04x ring edges over the last 16384 clocks" % addr["RING_CNT"])
    _rdl_reg(out, 4, "spi_cfg", 2 * addr["SPI_CFG"], [
        ("crc_en", 0, 0, "rw", 0),
        ("crc_err", 1, 1, "rw", 0),
        ("crc_cnt", 8, 15, "r", 0),
    ], "spi 0x%04x spi write crc-8 control and status" % addr["SPI_CFG"])
    _rdl_reg(out, 4, "wdt_load", 2 * addr["WDT_LOAD"],
             [("val", 0, 7, "rw", 0xFF)],
             "spi 0x%04x watchdog 8-bit reload (writes load+cnt, reads cnt)" % addr["WDT_LOAD"])
    _rdl_reg(out, 4, "wdt_ctrl", 2 * addr["WDT_CTRL"], [
        ("en", 0, 0, "rw", 0),
        ("mode", 1, 1, "rw", 0),
        ("auto_kick", 2, 2, "rw", 0),
        ("presc", 4, 5, "rw", 0),
        ("fired", 8, 8, "rw", 0),
        ("safe", 9, 9, "r", 0),
        ("kick", 15, 15, "w", 0),
    ], "spi 0x%04x host-kicked watchdog control" % addr["WDT_CTRL"])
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
        ("fault_pin", tmr["pin"], tmr["pin"], "rw", 0),
        ("fault", tmr["fault"][0], tmr["fault"][1], "r", 0),
        ("lock_open", tmr["open"], tmr["open"], "r", 0),
        ("fault_inj", tmr["inj"][0], tmr["inj"][1], "w", 0),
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
    _rdl_reg(out, 4, "trim", 2 * addr["TRIM"], [
        ("ch2_trim", 0, 3, "rw", 1),
        ("uo3_trim", 4, 7, "rw", 0),
    ], "spi 0x%04x ch2 vernier phase trim and uo[3] skew trim" % addr["TRIM"])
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
        ("ring_run", tu["RING_RUN_BIT"], tu["RING_RUN_BIT"], "rw", 0),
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


def _xml_esc(txt):
    return txt.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def _ipx_reg(lines, name, byte_off, fields_spec, desc="", rst_val=0):
    acc = "read-only" if all(sw == "r" for *_, sw, _ in fields_spec) else (
          "write-only" if all(sw == "w" for *_, sw, _ in fields_spec) else "read-write")
    lines.append("        <ipxact:register>")
    lines.append("          <ipxact:name>%s</ipxact:name>" % name)
    if desc:
        lines.append("          <ipxact:description>%s</ipxact:description>" % _xml_esc(desc))
    lines.append("          <ipxact:addressOffset>0x%x</ipxact:addressOffset>" % byte_off)
    lines.append("          <ipxact:size>16</ipxact:size>")
    lines.append("          <ipxact:access>%s</ipxact:access>" % acc)
    lines.append("          <ipxact:reset><ipxact:value>0x%04x</ipxact:value></ipxact:reset>" % rst_val)
    for fname, lo, hi, sw, _ in fields_spec:
        facc = {"r": "read-only", "w": "write-only", "rw": "read-write"}[sw]
        lines.append("          <ipxact:field>")
        lines.append("            <ipxact:name>%s</ipxact:name>" % fname)
        lines.append("            <ipxact:bitOffset>%d</ipxact:bitOffset>" % lo)
        lines.append("            <ipxact:bitWidth>%d</ipxact:bitWidth>" % (hi - lo + 1))
        lines.append("            <ipxact:access>%s</ipxact:access>" % facc)
        lines.append("          </ipxact:field>")
    lines.append("        </ipxact:register>")


def build_ipxact(spec=None):
    #ieee 1685-2014 ip-xact component register map (byte offsets = 2 * word addr)
    import xml.etree.ElementTree as ET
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
        '<?xml version="1.0" encoding="UTF-8"?>',
        '<!-- generated by tools/gen_sdk.py; do not edit -->',
        '<ipxact:component xmlns:ipxact="http://www.accellera.org/XMLSchema/IPXACT/1685-2014">',
        '  <ipxact:vendor>kfilipekk</ipxact:vendor>',
        '  <ipxact:library>pemu</ipxact:library>',
        '  <ipxact:name>tt_pemu</ipxact:name>',
        '  <ipxact:version>3.2.0</ipxact:version>',
        '  <ipxact:memoryMaps>',
        '    <ipxact:memoryMap>',
        '      <ipxact:name>host_bus</ipxact:name>',
        '      <ipxact:addressUnitBits>8</ipxact:addressUnitBits>',
        '      <ipxact:addressBlock>',
        '        <ipxact:name>prog_mem</ipxact:name>',
        '        <ipxact:baseAddress>0x%x</ipxact:baseAddress>' % (2 * s["prog"]["base"]),
        '        <ipxact:range>0x%x</ipxact:range>' % (2 * (s["prog"]["end"] - s["prog"]["base"] + 1)),
        '        <ipxact:width>16</ipxact:width>',
        '        <ipxact:usage>memory</ipxact:usage>',
        '      </ipxact:addressBlock>',
        '      <ipxact:addressBlock>',
        '        <ipxact:name>global_regs</ipxact:name>',
        '        <ipxact:baseAddress>0x%x</ipxact:baseAddress>' % (2 * addr["ID"]),
        '        <ipxact:range>0x40</ipxact:range>',
        '        <ipxact:width>16</ipxact:width>',
        '        <ipxact:usage>register</ipxact:usage>',
    ]
    gbase = 2 * addr["ID"]
    gregs = [
        ("id", addr["ID"], [("val", 0, 15, "r", s["id_val"])], "chip id", s["id_val"]),
        ("scratch", addr["SCRATCH"], [("val", 0, 15, "rw", 0)], "scratch", 0),
        ("rev", addr["REV"], [("val", 0, 15, "r", s["rev_val"])], "silicon rev", s["rev_val"]),
        ("cap", addr["CAP"], [("val", 0, 15, "r", s["cap_val"])], "engines and cap mask", s["cap_val"]),
        ("cap2", addr["CAP2"], [("val", 0, 15, "r", s["cap2_val"])], "v3.4 cap mask", s["cap2_val"]),
        ("ring_cnt", addr["RING_CNT"], [("count", s["ring_bits"][0], s["ring_bits"][1], "r", 0)], "ring edges a window", 0),
        ("spi_cfg", addr["SPI_CFG"], [("crc_en", 0, 0, "rw", 0), ("crc_err", 1, 1, "rw", 0), ("crc_cnt", 8, 15, "r", 0)], "spi crc-8", 0),
        ("wdt_load", addr["WDT_LOAD"], [("val", 0, 7, "rw", 0xFF)], "wdt 8-bit reload/cnt", 0xFF),
        ("wdt_ctrl", addr["WDT_CTRL"], [("en", 0, 0, "rw", 0), ("mode", 1, 1, "rw", 0), ("auto_kick", 2, 2, "rw", 0),
                                        ("presc", 4, 5, "rw", 0), ("fired", 8, 8, "rw", 0), ("safe", 9, 9, "r", 0), ("kick", 15, 15, "w", 0)], "wdt ctrl", 0),
        ("pin_out_lo", addr["PIN_OUT"], [("pins", 0, 15, "rw", 0)], "pin out 15:0", 0),
        ("pin_out_hi", addr["PIN_OUT"] + 1, [("pins", 0, 1, "rw", 0)], "pin out 17:16", 0),
        ("pin_dir_lo", addr["PIN_DIR"], [("pins", 0, 15, "rw", 0)], "pin dir 15:0", 0),
        ("pin_dir_hi", addr["PIN_DIR"] + 1, [("pins", 0, 1, "rw", 0)], "pin dir 17:16", 0),
        ("open_drain_lo", addr["OPEN_DRAIN"], [("pins", 0, 15, "w", 0)], "open drain 15:0", 0),
        ("open_drain_hi", addr["OPEN_DRAIN"] + 1, [("pins", 0, 1, "w", 0)], "open drain 17:16", 0),
        ("enable", addr["ENABLE"], [("en", 0, neng - 1, "rw", 0)], "engine enables", 0),
        ("pin_xor", addr["XOR"], [("pin_a", p19["a"][0], p19["a"][1], "rw", 0), ("pin_b", p19["b"][0], p19["b"][1], "rw", 0),
                                  ("mode_and", p19["and_bit"], p19["and_bit"], "rw", 0)], "pin 19 xor/and", 0),
        ("tmr", addr["TMR"], [("mode", tmr["on"], tmr["on"], "rw", 0), ("fault_pin", tmr["pin"], tmr["pin"], "rw", 0),
                              ("fault", tmr["fault"][0], tmr["fault"][1], "r", 0),
                              ("lock_open", tmr["open"], tmr["open"], "r", 0),
                              ("fault_inj", tmr["inj"][0], tmr["inj"][1], "w", 0)], "tmr control", 0),
        ("resync", addr["RESYNC"], [("run", rs["run"], rs["run"], "w", 0), ("pc", rs["pc"][0], rs["pc"][1], "w", 0)], "tmr resync", 0),
        ("seu", addr["SEU"], [("count", 0, 15, "r", 0)], "saturating seu count", 0),
        ("lock", addr["LOCK"], [("key", 0, 15, "w", 0)], "latch write lock", 0),
        ("dac_val", addr["DAC_VAL"], [("val", 0, 15, "rw", 0)], "sigma-delta dac value", 0),
        ("dac_ctrl", addr["DAC_CTRL"], [("en", s["dac"]["en"], s["dac"]["en"], "rw", 0), ("auto", s["dac"]["auto"], s["dac"]["auto"], "rw", 0)], "dac ctrl", 0),
        ("dbg_step", addr["DBG_STEP"], [("step_or_hit", 0, neng - 1, "rw", 0)], "step write / bp_hit read", 0),
        ("trim", addr["TRIM"], [("ch2_trim", 0, 3, "rw", 1), ("uo3_trim", 4, 7, "rw", 0)], "ch2 and uo3 vernier trims", 1),
    ]
    for name, a, fs, desc, rv in gregs:
        _ipx_reg(out, name, 2 * a - gbase, fs, desc, rv)
    out.append('      </ipxact:addressBlock>')

    out += [
        '      <ipxact:addressBlock>',
        '        <ipxact:name>time_unit</ipxact:name>',
        '        <ipxact:baseAddress>0x%x</ipxact:baseAddress>' % (2 * addr["TIME"]),
        '        <ipxact:range>0x20</ipxact:range>',
        '        <ipxact:width>16</ipxact:width>',
        '        <ipxact:usage>register</ipxact:usage>',
    ]
    for k in range(nch):
        cb = 2 * k * tu["CH_STRIDE"]
        _ipx_reg(out, "ch%d_stamp_lo" % k, cb + 2 * tu["STAMP_LO"], [("lo", 0, 15, "r", 0)], "ch%d stamp lo" % k, 0)
        _ipx_reg(out, "ch%d_stamp_hi" % k, cb + 2 * tu["STAMP_HI"], [("hi", 0, 15, "r", 0)], "ch%d stamp hi" % k, 0)
        _ipx_reg(out, "ch%d_code" % k, cb + 2 * tu["CODE"],
                 [("code", tu["CODE_BITS"][0], tu["CODE_BITS"][1], "r", 0), ("rise", tu["RISE_BIT"], tu["RISE_BIT"], "r", 0)],
                 "ch%d raw code" % k, 0)
        _ipx_reg(out, "ch%d_hits" % k, cb + 2 * tu["HITS"], [("count", 0, 15, "r", 0)], "ch%d hit count" % k, 0)
    _ipx_reg(out, "cal", 2 * tu["CAL"], [("taps", 0, 7, "rw", tu["CAL_RST"])], "taps per clock", tu["CAL_RST"])
    _ipx_reg(out, "pins", 2 * tu["PINS"],
             [("ch1", tu["PIN1_BITS"][0], tu["PIN1_BITS"][1], "rw", 0), ("ch2", tu["PIN2_BITS"][0], tu["PIN2_BITS"][1], "rw", 0)],
             "ch1/ch2 pin mux", 0)
    _ipx_reg(out, "recip", 2 * tu["RECIP"], [("val", 0, 10, "rw", tu["RECIP_RST"])], "recip read / dtc_cal write", tu["RECIP_RST"])
    _ipx_reg(out, "dtc", 2 * tu["DTC"], [
        ("code", tu["DTC_CODE_BITS"][0], tu["DTC_CODE_BITS"][1], "rw", 0),
        ("ch0", tu["CH0_BITS"][0], tu["CH0_BITS"][1], "rw", 0),
        ("auto", tu["DTC_AUTO_BIT"], tu["DTC_AUTO_BIT"], "rw", 0),
        ("tdc_interleave", tu["TDC_INTERLEAVE_BIT"], tu["TDC_INTERLEAVE_BIT"], "rw", 0),
        ("bg_cal", tu["BG_CAL_BIT"], tu["BG_CAL_BIT"], "rw", 0),
        ("ring_run", tu["RING_RUN_BIT"], tu["RING_RUN_BIT"], "rw", 0),
        ("pulse", tu["PULSE_BIT"], tu["PULSE_BIT"], "rw", 0),
    ], "dtc and tdc control", 0)
    out.append('      </ipxact:addressBlock>')

    flds_by_reg = {}
    for name, lo, hi, cfg_reg, reg_name, key in s["flds"]:
        flds_by_reg.setdefault(reg_name, []).append((name, lo, hi, cfg_reg, key))
    def_regs = s["def_regs"]
    for e in range(neng):
        out += [
            '      <ipxact:addressBlock>',
            '        <ipxact:name>eng%d</ipxact:name>' % e,
            '        <ipxact:baseAddress>0x%x</ipxact:baseAddress>' % (2 * (s["eng_base"] + e * s["eng_stride"])),
            '        <ipxact:range>0x%x</ipxact:range>' % (2 * s["eng_stride"]),
            '        <ipxact:width>16</ipxact:width>',
            '        <ipxact:usage>register</ipxact:usage>',
        ]
        for off, off2, stem, _ in s["eng_defs"]:
            if off2 is not None:
                sw = "r" if stem == "RX" else "w"
                _ipx_reg(out, stem.lower() + "_lo", 2 * off, [("val", 0, 15, sw, 0)], "%s lo" % stem.lower(), 0)
                _ipx_reg(out, stem.lower() + "_hi", 2 * off2, [("val", 0, 15, sw, 0)], "%s hi" % stem.lower(), 0)
            elif stem == "BP":
                _ipx_reg(out, "bp", 2 * off, [
                    ("bp_pc", bp["pc"][0], bp["pc"][1], "rw", 0),
                    ("bp_en", bp["en"], bp["en"], "rw", 0),
                    ("bp_hit", bp["hit"], bp["hit"], "r", 0),
                ], "pc breakpoint", 0)
            elif stem == "CTRL":
                _ipx_reg(out, "ctrl", 2 * off, [
                    ("enable", 0, 0, "rw", 0), ("restart", 1, 1, "w", 0),
                    ("start_pc", 8, 13, "w", 0), ("pc", 10, 15, "r", 0),
                ], "engine ctrl", 0)
            else:
                sw = "r" if stem == "STATUS" else "w"
                r_flds = []
                for name, lo, hi, _, key in flds_by_reg[stem]:
                    fn = key if key else name[len(stem) + 1:].lower()
                    rst = ((def_regs[off] >> lo) & ((1 << (hi - lo + 1)) - 1)) if off in def_regs else 0
                    r_flds.append((fn, lo, hi, sw, rst))
                _ipx_reg(out, stem.lower(), 2 * off, r_flds, stem.lower(), def_regs.get(off, 0))
        out.append('      </ipxact:addressBlock>')

    out += [
        '    </ipxact:memoryMap>',
        '  </ipxact:memoryMaps>',
        '</ipxact:component>',
    ]
    xml_text = "\n".join(out) + "\n"
    ET.fromstring(xml_text)  #fail loudly if malformed xml
    return xml_text


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true", help="fail if generated register files are stale")
    a = ap.parse_args()
    spec = collect()
    targets = [(OUT, build(spec)), (RDL_OUT, build_rdl(spec)), (IPXACT_OUT, build_ipxact(spec))]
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
        print("sdk/pemu_regs.h, regs/pemu.rdl and regs/pemu_ipxact.xml up to date")
        return
    for path, text in targets:
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w") as f:
            f.write(text)
        print("wrote", os.path.relpath(path, ROOT))


if __name__ == "__main__":
    main()
