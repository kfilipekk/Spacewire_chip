#runs the rtl and tools/iss.py side by side and compares them every clock.
#both get the same programs, configuration and outside waveform. the rtl is
#set up over spi like the real host would, the model directly, then the
#engines start on one clock through the enable register. what the host does
#while it runs, pushes, pops, restarts and enables, the model takes from the
#rtl's strobes on the clock they land

import os
import re
import sys

import cocotb
from cocotb.triggers import ClockCycles, Edge, First, RisingEdge, Timer, Event

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "tools"))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
from iss import NENG, VOTE_D, VOTE_O, Chip, Waveform  # noqa: E402,F401
from pasm import assemble  # noqa: E402
from pemu import ENG_BASE, cfg_regs  # noqa: E402,F401
from host import FLIP  # noqa: E402

T_PS = 16666
NPIN = 20
MASK = (1 << NPIN) - 1


#the engine's state record as ghdl flattens it: unlike arrays, a record
#starts from the bottom bit
STATE = [("pc", 6), ("x", 32), ("y", 32), ("isr", 32), ("osr", 32),
         ("isr_cnt", 6), ("osr_cnt", 6), ("t", 32), ("to", 20), ("to_cnt", 20),
         ("f", 1), ("delay", 4), ("irq_wait", 1), ("nco", 32), ("stsel", 6),
         ("edge", 2), ("st_val", 32), ("st_ready", 1), ("adj", 32), ("crc", 32),
         ("run", 3), ("last", 1), ("line", 1)]
STATE_BITS = 500
STATE_REG = None


def unpack(v):
    out, low = {}, 0
    for name, w in STATE:
        out[name] = (v >> low) & ((1 << w) - 1)
        low += w
    return out


def model_state(e):
    return {"pc": e.pc, "x": e.x, "y": e.y, "isr": e.isr, "osr": e.osr,
            "isr_cnt": e.isr_cnt, "osr_cnt": e.osr_cnt, "t": e.t, "to": e.to,
            "to_cnt": e.to_cnt, "f": e.f, "delay": e.delay,
            "irq_wait": int(e.irq_wait is not None), "nco": e.nco,
            "stsel": e.stsel, "edge": e.edge, "st_val": e.st_val,
            "st_ready": int(e.st_ready), "adj": e.adj, "crc": e.crc, "run": e.run,
            "last": e.last, "line": e.line}


class Lockstep:
    def __init__(self, dut, host, wave=None):
        self.dut, self.h = dut, host
        self.chip = Chip(wave or Waveform())
        self.wave = self.chip.wave
        self.ext = 0          #what the outside drives on every pin
        self.ext_changed = Event()
        self.used = 0
        self.top = dut.user_project.u_core
        #the ring runs free from when it is picked, which the model is told
        self.ring_t = None
        cocotb.start_soon(self._ring())
        self.open = False     #the write lock, open until an engine runs

    async def unlock(self):
        if not self.open:
            await self.h.unlock()
            self.open = True

    def upset(self, e, name, bit):
        #one bit of an engine's state flipped in the rtl and the model alike,
        #a single event upset. ghdl names the state flop itself, r is a wire
        #off it, so the flop is found in the generated verilog
        global STATE_REG
        if STATE_REG is None:
            v = open(os.path.join(os.path.dirname(__file__), "..", "src", "generated", "pemu.v")).read()
            body = v[v.index("module engine_Brtl"):]
            STATE_REG = re.search(r"assign r = (\w+);", body).group(1)
        low = 0
        for f, w in STATE:
            if f == name:
                break
            low += w
        reg = self.top[f"eng_g[{e}]_u_eng"][STATE_REG]
        reg.value = int(reg.value) ^ (1 << (low + bit))
        m = self.chip.eng[e]
        setattr(m, name, getattr(m, name) ^ (1 << bit))

    def upset_pin(self, k, reg, bit):
        #one bit of copy k of the out, dir or od pin register flipped in the
        #rtl and the model alike. the voted bits are kept flops, 30 a copy
        lo, first = {"out": (0, 4), "dir": (14, 10), "od": (22, 10)}[reg]
        q = self.top.u_pins.b[30 * k + lo + bit - first].u_f.Q
        q.value = int(q.value) ^ 1
        self.chip.upset_pin(k, reg, bit)

    def copies(self, reg):
        #the rtl's three copies, element 0 in the top bits
        v = int(self.top[f"{reg}_c"].value)
        return [(v >> (32 * (NENG - 1 - k))) & 0xFFFFFFFF for k in range(NENG)]

    async def tmr(self, on=True):
        self.chip.tmr = on
        await self.h.write(0x8018, [int(on)])

    async def program(self, e, src, **cfg):
        prog = assemble(src) if isinstance(src, str) else src
        self.chip.load(e, prog.words)
        c = prog.config()
        c.update(cfg)
        self.chip.config(e, **c)
        await self.unlock()
        #one burst per bank, then the configuration in one burst too
        words = list(prog.words)
        for chunk in range(0, len(words), 32):
            bank = (e + chunk // 32) % NENG
            await self.h.write(64 * bank, words[chunk:chunk + 32])
        regs = cfg_regs(self.chip.eng[e].cfg)
        await self.h.write(ENG_BASE + 0x20 * e + 1, [regs[k] for k in range(1, 8)])
        await self.h.write(ENG_BASE + 0x20 * e + 13, [regs[k] for k in range(13, 17)])
        self.used |= 1 << e
        return prog

    async def bank(self, b, words):
        #fill a bank without starting its engine, a paired engine reads it
        self.chip.load(b, words)
        await self.unlock()
        await self.h.write(64 * b, list(words))

    async def pins(self, out=0, dirs=0, od=0):
        self.chip.out, self.chip.dirs, self.chip.od = out, dirs, od
        await self.h.write(0x8010, [out & 0xFFFF, out >> 16, dirs & 0xFFFF,
                                    dirs >> 16, od & 0xFFFF, od >> 16])

    async def tdc(self, pin1, pin2):
        #the pins tdc channels 1 and 2 time
        self.chip.tdc_pin[1:] = [pin1, pin2]
        await self.h.write(0x802D, [pin1 | (pin2 << 8)])

    async def xor(self, a, b, mode_and=False):
        #pin 19 is pin a xor or and pin b
        self.chip.xor_pins = (a, b)
        self.chip.x_and = bool(mode_and)
        await self.h.write(0x8017, [a | (b << 8) | (int(bool(mode_and)) << 15)])

    async def dac(self, val=0, en=False, auto=False):
        self.chip.dac_val = val & 0xFFFF
        self.chip.dac_en = bool(en)
        self.chip.dac_auto = bool(auto)
        await self.h.write(0x801C, [self.chip.dac_val, int(self.chip.dac_en) | (int(self.chip.dac_auto) << 1)])

    async def breakpoint(self, e, pc, en=True):
        self.chip.breakpoint(e, pc, en)
        await self.h.write(ENG_BASE + 0x20 * e + 17, [(pc & 63) | (int(bool(en)) << 8)])

    async def trim(self, ch2=1, uo3=0):
        self.chip.ch2_trim = ch2 & 0xF
        self.chip.uo3_trim = uo3 & 0xF
        await self.h.write(0x801F, [self.chip.ch2_trim | (self.chip.uo3_trim << 4)])

    async def dtc(self, code=0, ch0=0, auto=False, cal=None, interleave=False, bg_cal=False):
        #uo[2]'s dtc code, and what channel 0 takes: 0 the pps, 1 the ring,
        #2 the test pulse. with auto engine 0's fraction of t at cal units
        #a clock. interleave routes ch1 through half a tap into ch2; bg_cal
        #lets ch2's ring calibrate in the background
        if cal is not None:
            self.chip.dtc_cal = cal
            await self.h.write(0x802E, [cal])
        self.chip.dtc, self.chip.ch0, self.chip.dtc_auto = code, ch0, auto
        self.chip.tdc_interleave, self.chip.bg_cal = interleave, bg_cal
        await self.h.write(0x802F, [code | (ch0 << 8) | (auto << 10)
                                    | (interleave << 11) | (bg_cal << 12)])

    async def _ring(self):
        await RisingEdge(self.top.u_time.ring_on)
        self.ring_t = cocotb.utils.get_sim_time("ps")

    async def tdc_cal(self, taps):
        #taps a clock, what the ring would find. 16.666 ns of 180 ps is 92
        self.chip.cal = taps
        await self.h.write(0x802C, [taps])

    async def push(self, e, v):
        self.chip.push_tx(e, v)
        await self.h.write(ENG_BASE + 0x20 * e + 8, [v & 0xFFFF, v >> 16])

    async def restart(self, e, pc=0):
        #set start pc and pulse restart while disabled, so run() starts there
        self.chip.eng[e].pc = pc
        await self.h.write(ENG_BASE + 0x20 * e, [pc << 8])
        await self.h.write(ENG_BASE + 0x20 * e, [2 | (pc << 8)])

    def _drive_inputs(self):
        #ui[7:4] are pins 0-3, ui[3] the pps is pin 18, the host keeps
        #ui[2:0]. built from the shadow the spi driver writes, the signal
        #itself can lag a write by a step
        pins = self.h.sck.pins
        ui = (pins.shadow & 0x07) | (((self.ext >> 18) & 1) << 3) | ((self.ext & 0xF) << 4)
        pins.shadow = ui
        self.dut.ui_in.value = ui
        oe = int(self.top.uio_oe.value) if self.top.uio_oe.value.is_resolvable else 0
        out = int(self.top.uio_out.value) if self.top.uio_out.value.is_resolvable else 0
        ext = (self.ext >> 10) & 0xFF
        self.dut.uio_in.value = (out & oe) | (ext & ~oe & 0xFF)

    async def _pads(self):
        while True:
            self._drive_inputs()
            await First(Edge(self.top.uio_out), Edge(self.top.uio_oe), self.ext_changed.wait())
            self.ext_changed.clear()

    async def _wave(self, t0):
        events = sorted((t, p, l) for p, lst in self.wave.tr.items() for t, l in lst)
        for t, p, lvl in events:
            when = t0 + int(t * T_PS)
            now = cocotb.utils.get_sim_time("ps")
            if when > now:
                await Timer(when - now, unit="ps")
            self.ext = (self.ext & ~(1 << p)) | (lvl << p)
            self.ext_changed.set()

    def _rtl_pcs(self):
        #ghdl flattens an array with element 0 in the top bits
        v = int(self.top.pc_dbg.value)
        return [(v >> (6 * (NENG - 1 - e))) & 63 for e in range(NENG)]

    async def _drain(self, engines, after, got):
        #a host that reads the words waiting as uo[1] shows them. with more
        #than one engine it asks each for its level first
        await after
        while True:
            await RisingEdge(self.dut.clk)
            if not int(self.dut.uo_out.value) >> 1 & 1:
                await self.dut.uo_out.value_change
                continue
            for e in engines:
                n = 1
                if len(engines) > 1:
                    n = (await self.h.read(ENG_BASE + 0x20 * e + 12, 1))[0] >> 4 & 7
                for _ in range(n):
                    lo, hi = await self.h.read(ENG_BASE + 0x20 * e + 10, 2)
                    got[e].append(lo | (hi << 16))

    def _strobes(self):
        #the host's strobes for this clock as the engines get them
        t = self.top
        num = lambda h: int(str(h.value).lower().replace("x", "0").replace("z", "0"), 2)
        pc = num(t.start_pc)  #unknown until written, as tx_lo
        return (int(t.enable.value), int(t.tx_push.value), num(t.tx_word),
                int(t.rx_pop.value), int(t.rst_eng.value), int(t.flush.value),
                [(pc >> (6 * (NENG - 1 - e))) & 63 for e in range(NENG)])

    async def run(self, clocks, check_pins=True, drain=None, host=None, at=None, start=True, until=None):
        #with drain, an engine or a list of them, the rtl's words are read
        #over spi and the model pops on the clock the rtl does, so an engine
        #that waits on a full fifo waits on both. the model's words come
        #back, with what is still in its fifo at the end. host, a coroutine
        #function, runs once the engines start; its writes to control/dtc
        #registers reach the model on the clock the rtl takes them. at maps a
        #clock to a function called just after it, to start host writes or
        #upset a register in both
        at = at or {}
        self.open = False
        self.ext = self.wave.init
        chip = self.chip
        devs = list(chip.devices)
        cur = []
        if devs:
            #sync devices drive both rtl and model from the same trace word:
            #prime clock 0 before t0, then n+1 after chip.step() so s1 samples
            #it on the exact rising edge the model expects
            def prime(k, last):
                for i, d in enumerate(devs):
                    m, v = d.drive(k, last)
                    cur[i] = (m, v)
                    self.ext = (self.ext & ~m) | (v & m)

            class _SyncDev:
                def __init__(self, idx):
                    self.idx = idx

                def drive(self, n, pad):
                    return cur[self.idx]

            cur = [None] * len(devs)
            prime(0, 0)
            chip.devices = [_SyncDev(i) for i in range(len(devs))]
        tasks = [cocotb.start_soon(self._pads())]
        await ClockCycles(self.dut.clk, 3)
        #the write returns a few clocks after enable is set, so watch for it
        #from before. signals read right at an edge still hold the old
        #value, so every read waits a picosecond past it
        if start:
            en_w = cocotb.start_soon(self.h.write(0x8016, [self.used]))
            while True:
                await RisingEdge(self.dut.clk)
                await Timer(1, unit="ps")
                if int(self.top.enable.value):
                    break
        else:
            en_w = None
            await RisingEdge(self.dut.clk)
            await Timer(1, unit="ps")
        #enable is set for this clock: it is the model's clock 0
        chip.tb0 = int(self.top.tb.value)
        tu = self.top.u_time
        chip.cal_win = int(tu.win.value)
        chip.cal_mx = int(tu.mx.value)
        chip._cal = int(tu.cal.value)
        chip.recip = int(tu.recip.value)
        chip.div_step = int(tu.step.value)
        chip.div_rem = int(tu.rem_v.value)
        chip.div_quo = int(tu.quo.value)
        chip.dac_acc = int(self.top.dac_acc.value)
        chip.dac_out = int(self.top.dac_out.value)
        chip.wdt_load = int(self.top.wdt_load.value)
        chip.wdt_cnt = int(self.top.wdt_cnt.value)
        chip.wdt_en = bool(int(self.top.wdt_en.value))
        chip.wdt_mode = bool(int(self.top.wdt_mode.value))
        chip.wdt_auto = bool(int(self.top.wdt_auto.value))
        chip.wdt_presc = int(self.top.wdt_presc.value)
        chip.wdt_fired = bool(int(self.top.wdt_fired.value))
        chip.wdt_safe = bool(int(self.top.wdt_safe.value))
        chip.ch2_trim = int(self.top.ch2_trim.value)
        chip.uo3_trim = int(self.top.uo3_trim.value)
        if start:
            for e in range(NENG):
                if self.used >> e & 1:
                    chip.start(e, chip.eng[e].pc)
        t0 = cocotb.utils.get_sim_time("ps") - 1  #the clock edge itself
        self.t0 = t0
        if self.ring_t is not None:
            chip.ring_ps = int(self.ring_t - t0)
        tasks.append(cocotb.start_soon(self._wave(t0)))
        engines = [] if drain is None else [drain] if isinstance(drain, int) else list(drain)
        rtl_rx, model_rx = {e: [] for e in engines}, {e: [] for e in engines}
        if engines:
            if en_w is not None:
                tasks.append(cocotb.start_soon(self._drain(engines, en_w, rtl_rx)))
            else:
                ev = Event()
                ev.set()
                tasks.append(cocotb.start_soon(self._drain(engines, ev.wait(), rtl_rx)))
        if host is not None:
            async def after():
                if en_w is not None:
                    await en_w
                await host()
            tasks.append(cocotb.start_soon(after()))
        try:
            for n in range(clocks):
                #the host's strobes for this clock, set by the last
                en, push, word, pop, rs, flush, pcs = self._strobes()
                for e in range(NENG):
                    chip.eng[e].enabled = bool(en >> e & 1)
                restarts = [e for e in range(NENG) if rs >> e & 1]
                if restarts:
                    assert len(set(pcs[e] for e in restarts)) == 1, pcs
                    chip.restart(rs, pcs[restarts[0]], bool(flush))
                if int(self.top.we.value):
                    a = int(self.top.addr.value)
                    w = int(self.top.wdat.value)
                    if a in (0x8004, 0x8005, 0x8006, 0x8016, 0x8017, 0x8019, 0x801C, 0x801D, 0x801E, 0x801F,
                             0x802C, 0x802D, 0x802E, 0x802F) or \
                       ((a >> 8) == 0x81 and not (a >> 7 & 1) and ((a >> 5) & 3) < NENG and (a & 31) in (0, 17)):
                        chip.host_write(a, w)
                chip.step()
                for e in range(NENG):
                    q = chip.eng[e]
                    tx_cap, rx_cap = chip._fifo_caps(q)
                    if pop >> e & 1 and q.rx and rx_cap > 0:
                        v = q.rx.pop(0)
                        if e in engines:
                            model_rx[e].append(v)
                    if push >> e & 1 and len(q.tx) < tx_cap:
                        q.tx.append(word)
                if devs:
                    prime(n + 1, chip.trace[-1])
                    self._drive_inputs()
                await RisingEdge(self.dut.clk)
                await Timer(1, unit="ps")
                #what the engines saw this clock, the synchroniser's output
                seen = int(self.top.s3.value) & MASK
                want_seen = chip.hist[max(0, n - 1)] & MASK
                assert seen == want_seen, f"clock {n}: pins seen rtl {seen:05x} model {want_seen:05x}"
                for e in range(NENG):
                    if not self.used >> e & 1:
                        continue
                    rtl = unpack(int(self.top[f"eng_g[{e}]_u_eng"].r.value))
                    mod = model_state(chip.eng[e])
                    bad = {k: (hex(rtl[k]), hex(mod[k])) for k in mod if rtl[k] != mod[k]}
                    assert not bad, f"clock {n}: engine {e} state rtl/model {bad}"
                pcs = self._rtl_pcs()
                want = [chip.eng[e].pc for e in range(NENG)]
                used = [e for e in range(NENG) if self.used >> e & 1]
                assert [pcs[e] for e in used] == [want[e] for e in used], \
                    f"clock {n}: pc rtl {pcs} model {want}"
                if check_pins:
                    out = int(self.top.pin_out.value) & MASK
                    dirs = int(self.top.pin_dir.value) & MASK
                    assert out == chip.out & MASK, f"clock {n}: out rtl {out:05x} model {chip.out & MASK:05x}"
                    assert dirs == chip.dirs & MASK, f"clock {n}: dirs rtl {dirs:05x} model {chip.dirs & MASK:05x}"
                    uo7 = int(self.dut.uo_out.value) >> 7 & 1
                    assert uo7 == chip.uo7(), f"clock {n}: uo[7] rtl {uo7} model {chip.uo7()}"
                    dsel = int(self.top.dsel.value)
                    assert dsel == chip.dsel, f"clock {n}: dtc code rtl {dsel} model {chip.dsel}"
                    cal, recip = int(tu.cal.value), int(tu.recip.value)
                    assert (cal, recip) == (chip.cal, chip.recip), \
                        f"clock {n}: cal/recip rtl {(cal, recip)} model {(chip.cal, chip.recip)}"
                    for reg, m in (("out", VOTE_O), ("dir", VOTE_D), ("od", VOTE_D)):
                        rtl = [c & m for c in self.copies(reg)]
                        mod = [c & m for c in getattr(chip, reg + "_c")]
                        assert rtl == mod, f"clock {n}: {reg} copies rtl {rtl} model {mod}"
                assert int(self.top.dac_val.value) == chip.dac_val, \
                    f"clock {n}: dac_val rtl {int(self.top.dac_val.value):04x} model {chip.dac_val:04x}"
                assert int(self.top.bp_hit.value) == chip.bp_hits(), \
                    f"clock {n}: bp_hit rtl {int(self.top.bp_hit.value):03b} model {chip.bp_hits():03b}"
                assert int(self.top.wdt_cnt.value) == chip.wdt_cnt, \
                    f"clock {n}: wdt_cnt rtl {int(self.top.wdt_cnt.value)} model {chip.wdt_cnt}"
                assert (int(self.top.wdt_fired.value), int(self.top.wdt_safe.value)) == (int(chip.wdt_fired), int(chip.wdt_safe)), \
                    f"clock {n}: wdt state mismatch"
                irq = int(self.top.irq.value)
                assert irq == chip.irq, f"clock {n}: irq rtl {irq:02x} model {chip.irq:02x}"
                fault, seu = int(self.top.tmr_fault.value), int(self.top.seu_cnt.value)
                assert (fault, seu) == (chip.fault, chip.seu), \
                    f"clock {n}: fault, seu rtl {fault:03b} {seu} model {chip.fault:03b} {chip.seu}"
                if n in at:
                    at[n]()
                if until and until():
                    break
        finally:
            if devs:
                chip.devices = devs
            for t in tasks:
                t.cancel()
        for e in engines:
            assert rtl_rx[e] == model_rx[e][:len(rtl_rx[e])] and len(model_rx[e]) - len(rtl_rx[e]) <= 1, \
                (e, rtl_rx[e], model_rx[e])
            while chip.eng[e].rx:
                model_rx[e].append(chip.pop_rx(e))
        if engines:
            return model_rx[drain] if isinstance(drain, int) else model_rx
