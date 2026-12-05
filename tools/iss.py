#cycle exact model of the chip's engines, the reference the rtl is checked
#against. one call to step() is one clock.
#
#pins live in a 32 wide index space, 18 of them real. outside signals come
#in as a Waveform of transitions at fractional clock times, so the same
#stimulus can drive the rtl. what the engines see goes through the SYNC
#clock synchroniser, as in the rtl. pin state is shared and the highest
#numbered engine wins a pin two engines write in the same clock, as in pio.
#
#time is one format everywhere: 24.8 fixed point clocks. tb, stamps and the
#deadline T all compare and subtract directly

import bisect
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "isa"))
import isa  # noqa: E402

M32 = 0xFFFFFFFF
TO_MASK = (1 << 20) - 1  #timeout register width
TDC_LAT = 4  #clocks from the sampling edge to a fine stamp being ready
TAP_PS = 180         #a delay line tap, two buffers of test/cells.v
PERIOD_PS = 16666    #the clock the sims run
NENG = isa.ENGINES
DEPTH = 32


class Waveform:
    #outside signals: transitions at fractional clock times per pin
    def __init__(self, init=0):
        self.init = init
        self.tr = {}

    def edge(self, pin, t, level):
        lst = self.tr.setdefault(pin, [])
        bisect.insort(lst, (t, level))

    def level(self, pin, t):
        lst = self.tr.get(pin, [])
        i = bisect.bisect_right(lst, (t, 2))
        return lst[i - 1][1] if i else (self.init >> pin) & 1

    def word(self, t):
        v = 0
        for p in range(isa.PINS):
            v |= self.level(p, t) << p
        return v

    def edges(self, pin, t0, t1):
        lst = self.tr.get(pin, [])
        i = bisect.bisect_right(lst, (t0, 2))
        j = bisect.bisect_right(lst, (t1, 2))
        return lst[i:j]


def sx32(v):
    v &= M32
    return v - (1 << 32) if v >> 31 else v


class Engine:
    def __init__(self, idx):
        self.idx = idx
        self.cfg = dict(in_base=0, out_base=0, out_count=1, set_base=0,
                        set_count=1, side_base=0, side_n=0, side_opt=False,
                        jmp_pin=0, wrap_top=31, wrap_bottom=0, in_right=True,
                        out_right=True, push_thresh=32, pull_thresh=32,
                        pair=False, nco_inc=0,
                        lc_poly=0, lc_msb=False, lc_out=False, lc_in=False,
                        lc_nrzi=False, lc_diff=False, lc_ones=False, lc_stuff=0,
                        pll_on=False, pll_p=0, pll_i=0)
        self.reset()

    def reset(self):
        self.enabled = False
        self.live = False  #enabled as the engine sees it, a clock late
        self.pc = 0
        self.x = self.y = 0
        self.isr = self.isr_cnt = 0
        self.osr = 0
        self.osr_cnt = 32
        self.t = 0
        self.to = 0
        self.to_cnt = 0
        self.f = 0
        self.delay = 0
        self.irq_wait = None
        self.tx = []
        self.rx = []
        self.nco = 0
        self.adj = 0      #what the loop has added to nco_inc
        self.tick = False
        #line code unit
        self.crc = 0
        self.run = 0      #equal bits in a row, for stuffing
        self.last = 1     #the last data bit
        self.line = 1     #the last level on the wire, for nrzi
        #stamp unit
        self.stsel = 0
        self.edge = isa.EDGE_RISE
        self.st_val = 0
        self.st_ready = False


class Chip:
    FIFO = 2

    def __init__(self, wave=None):
        self.wave = wave or Waveform()
        self.mem = [[0] * DEPTH for _ in range(NENG)]
        self.eng = [Engine(i) for i in range(NENG)]
        self.n = 0
        self.out = 0
        self.dirs = 0
        self.od = 0
        self.xor_pins = (0, 0)  #pin 19 is these two xored
        self.irq = 0
        self.pend = []  #the engines' pin writes, a clock on the way to the pins
        self.tb0 = 0  #timebase when the model starts, to match a running chip
        self.tdc_pin = [isa.PPS, 0, 0]  #channel inputs, 1 and 2 set by the host
        self.cal = 92                    #taps a clock
        self.tdc_hits = {}               #clock -> [(channel, rise, stamp)]
        self.tdc_snap0 = [None] * 3
        self.hist = []
        self.trace = []
        #devices answer the chip: each has drive(n, pad) giving (mask, value)
        #for the pins it holds, from what the chip put out a clock before
        self.devices = []

    #host side
    def load(self, e, words, base=0):
        for i, w in enumerate(words):
            a = base + i
            bank = (e + a // DEPTH) % NENG
            self.mem[bank][a % DEPTH] = w

    def config(self, e, **kw):
        for k in kw:
            assert k in self.eng[e].cfg, k
        self.eng[e].cfg.update(kw)

    def start(self, e, pc=0):
        self.eng[e].enabled = True
        self.eng[e].pc = pc

    def push_tx(self, e, v):
        q = self.eng[e].tx
        if len(q) >= self.FIFO:
            return False
        q.append(v & M32)
        return True

    def pop_rx(self, e):
        q = self.eng[e].rx
        return q.pop(0) if q else None

    #pins
    def pad(self, ext, out=None, dirs=None):
        #what is on each wire: an output wins over the outside unless the
        #pin is open drain, where a low beats everything
        out = self.out if out is None else out
        drive = self.dirs if dirs is None else dirs
        for p in isa.IN_ONLY:
            drive &= ~(1 << p)
        for p in isa.OUT_ONLY:
            drive |= 1 << p
        od = 0
        for p in isa.BIDIR:
            od |= self.od & (1 << p)
        pp = drive & ~od
        v = (out & pp) | (ext & ~pp)
        od_low = drive & od & ~out
        v &= ~od_low
        a, b = self.xor_pins
        v &= ~(1 << isa.XOR)
        v |= (((v >> a) ^ (v >> b)) & 1) << isa.XOR
        return v & ((1 << isa.PINS) - 1)

    def tb24(self):
        return (((self.n + self.tb0) & 0xFFFFFF) << isa.STAMP_FRAC) & M32

    def run(self, clocks):
        for _ in range(clocks):
            self.step()

    def step(self):
        n = self.n
        ext = self.wave.word(n)
        last = self.trace[-1] if self.trace else 0
        for dev in self.devices:
            m, v = dev.drive(n, last)
            ext = (ext & ~m) | (v & m)
        #a pin sampled on this edge shows what was driven over the clock
        #before it, the outputs from before the last update
        if self.n == 0:
            self.p_out, self.p_dirs = self.out, self.dirs
        pad = self.pad(ext, self.p_out, self.p_dirs)
        self.p_out, self.p_dirs = self.out, self.dirs
        self.hist.append(pad)
        self.trace.append(pad)
        #before the synchroniser has filled, it shows the first level seen
        vis = self.hist[max(0, n - isa.SYNC)]
        prev = self.hist[max(0, n - isa.SYNC - 1)]
        writes = []
        irq_set, irq_clr = 0, 0
        self.pc0 = [e.pc for e in self.eng]
        self._tdc()
        for e in self.eng:
            if e.live:
                self._stamp(e, vis, prev)
            e.tick = False
            if e.cfg["nco_inc"] and e.live:
                e.nco += (e.cfg["nco_inc"] + e.adj) & M32
                if e.nco >> 32:
                    e.tick = True
                    e.nco &= M32
                if e.cfg["pll_on"] and self._pin_edge(e, vis, prev):
                    #an edge should land half way between ticks. pull the
                    #phase towards that, and with pll_i the rate too
                    err = sx32(e.nco - (1 << 31))
                    e.nco = (e.nco - (err >> e.cfg["pll_p"])) & M32
                    if e.cfg["pll_i"]:
                        e.adj = (e.adj - (err >> e.cfg["pll_i"])) & M32
            if e.live:
                w, s, c = self._exec(e, vis)
                writes += w
                irq_set |= s
                irq_clr |= c
        #each engine's pins go through a register of its own before the
        #shared one, so they land a clock after the engine set them
        writes, self.pend = self.pend, writes
        for e in self.eng:
            e.live = e.enabled
        for mask, val, is_dir in writes:
            if is_dir:
                self.dirs = (self.dirs & ~mask) | (val & mask)
            else:
                self.out = (self.out & ~mask) | (val & mask)
        self.irq = (self.irq | irq_set) & ~irq_clr & 0xFF
        self.n += 1

    def _tdc(self):
        #the delay lines as the sims run them: an edge at whole picoseconds,
        #each tap TAP_PS on. an edge shows once it is through the first tap,
        #its code is the taps it got through by the sample, and the stamp
        #comes out TDC_LAT clocks later. a tap that changes on the clock edge
        #itself counts as through, which is the order icarus takes
        n = self.n
        now_ps = n * PERIOD_PS
        recip = min(2047, (1 << 16) // self.cal)
        for k, pin in enumerate(self.tdc_pin):
            #edges with int(t * PERIOD_PS) + TAP_PS <= now_ps
            lst = self.wave.tr.get(pin, [])
            i = bisect.bisect_left(lst, ((now_ps - TAP_PS + 1) / PERIOD_PS, -1))
            lvl = lst[i - 1][1] if i else (self.wave.init >> pin) & 1
            was, self.tdc_snap0[k] = self.tdc_snap0[k], lvl
            if was is None or was == lvl:
                continue
            edge_ps = int(lst[i - 1][0] * PERIOD_PS)
            code = min((now_ps - edge_ps) // TAP_PS, self.cal + 2)
            p = code * recip
            frac = 255 if p >> 16 else p >> 8
            val = ((((n + self.tb0) & 0xFFFFFF) << isa.STAMP_FRAC) - frac) & M32
            self.tdc_hits.setdefault(n + TDC_LAT, []).append((k, lvl, val))

    def _stamp(self, e, vis, prev):
        n = self.n
        if e.st_ready:
            return
        if e.stsel >= isa.STSEL_TDC:
            for k, rise, val in self.tdc_hits.get(n, []):
                if k == e.stsel - isa.STSEL_TDC and \
                   ((rise and e.edge & isa.EDGE_RISE) or (not rise and e.edge & isa.EDGE_FALL)):
                    e.st_val, e.st_ready = val, True
                    return
        elif self._pin_edge(e, vis, prev):
            e.st_val = (((n + self.tb0 - isa.SYNC) & 0xFFFFFF) << isa.STAMP_FRAC) & M32
            e.st_ready = True

    def _pin_edge(self, e, vis, prev):
        #an edge of the kind picked on the stamp unit's pin
        if e.stsel >= isa.STSEL_TDC:
            return False
        b = e.stsel & 31
        now, was = (vis >> b) & 1, (prev >> b) & 1
        return now != was and bool((now and e.edge & isa.EDGE_RISE) or (not now and e.edge & isa.EDGE_FALL))

    #line code unit. it works on one bit outs and ins to pins: data bits go
    #through the crc and the stuffing count, and nrzi sits between the data
    #and the wire
    def _lc_run(self, e, b):
        if e.cfg["lc_ones"]:
            e.run = min(7, e.run + 1) if b else 0
        else:
            e.run = min(7, e.run + 1) if b == e.last else 1
        e.last = b

    def _lc_data(self, e, b):
        c = e.cfg
        if c["lc_msb"]:
            fb = (e.crc >> 31) ^ b
            e.crc = ((e.crc << 1) & M32) ^ (c["lc_poly"] if fb else 0)
        else:
            fb = (e.crc ^ b) & 1
            e.crc = (e.crc >> 1) ^ (c["lc_poly"] if fb else 0)
        self._lc_run(e, b)
        if c["lc_stuff"] and e.run == c["lc_stuff"]:
            e.f = 1  #a stuff bit is due

    def _lc_send(self, e, b):
        c = e.cfg
        e.line = e.line ^ (1 - b) if c["lc_nrzi"] else b
        if c["lc_diff"]:
            return (*self._pins_field(c["out_base"], 2, e.line | ((1 - e.line) << 1)), False)
        return (*self._pins_field(c["out_base"], 1, e.line), False)

    def _lc_recv(self, e, p):
        b = int(p == e.line) if e.cfg["lc_nrzi"] else p
        e.line = p
        return b

    def _read_stamp(self, e):
        v = e.st_val
        e.st_ready = False
        return v

    def _fetch(self, e):
        #each bank has one read port. a paired engine in its upper half
        #takes the next bank's port, so the engine lending it reads the
        #paired engine's address, as in the rtl
        a = e.pc
        bank = e.idx
        if e.cfg["pair"] and a >= DEPTH:
            bank = (e.idx + 1) % NENG
        else:
            lower = self.eng[(e.idx - 1) % NENG]
            if lower.cfg["pair"] and self.pc0[lower.idx] >= DEPTH:
                a = self.pc0[lower.idx]
        return self.mem[bank][a % DEPTH]

    def _pins_field(self, base, count, val):
        mask = val_out = 0
        for i in range(count):
            p = (base + i) % 32
            mask |= 1 << p
            val_out |= ((val >> i) & 1) << p
        return mask, val_out

    def _exec(self, e, vis):
        c = e.cfg
        writes = []
        irq_set = irq_clr = 0
        #a delay idles after an instruction, before the next one is fetched
        if e.delay:
            e.delay -= 1
            return writes, 0, 0
        w = self._fetch(e)
        op, d, arg = isa.split(w)
        side_en, side, delay = isa.side_delay(d, c["side_n"], c["side_opt"])
        if side_en and c["side_n"]:
            m, v = self._pins_field(c["side_base"], c["side_n"], side)
            writes.append((m, v, False))

        rot = ((vis >> c["in_base"]) | (vis << (32 - c["in_base"]))) & M32
        nxt = None
        stall = False

        def src_val(sel):
            return [rot, e.x, e.y, 0, None, self.tb24(), e.isr, e.osr][sel]

        if op == isa.OP_JMP:
            cond, addr = arg >> 6, arg & 63
            if cond == 0:
                take = True
            elif cond == 1:
                take = e.x == 0
            elif cond == 2:
                take = e.x != 0
                e.x = (e.x - 1) & M32
            elif cond == 3:
                take = e.y == 0
            elif cond == 4:
                take = e.y != 0
                e.y = (e.y - 1) & M32
            elif cond == 5:
                take = e.x != e.y
            elif cond == 6:
                take = bool((vis >> c["jmp_pin"]) & 1)
            else:
                take = bool(e.f)
                e.f = 0
            if take:
                nxt = addr
        elif op == isa.OP_WAIT:
            pol, src, idx = arg >> 8, (arg >> 6) & 3, arg & 63
            if src == 0:
                ok = ((vis >> (idx & 31)) & 1) == pol
            elif src == 1:
                ok = ((rot >> (idx & 31)) & 1) == pol
            elif src == 2:
                ok = ((self.irq >> (idx & 7)) & 1) == pol
                if ok and pol:
                    irq_clr |= 1 << (idx & 7)
            else:
                ev = isa.WAIT_EVENT[idx] if idx < len(isa.WAIT_EVENT) else None
                ok = {"tick": e.tick,
                      "time": sx32(self.tb24() - e.t) >= 0,
                      "stamp": e.st_ready,
                      "txne": bool(e.tx),
                      "rxnf": len(e.rx) < self.FIFO}.get(ev, True)
            stall = not ok
        elif op == isa.OP_IN:
            src, cnt = arg >> 6, (arg & 31) or 32
            v = self._read_stamp(e) if src == 4 else src_val(src)
            lc = src == 0 and cnt == 1 and c["lc_in"]
            if lc:
                v = self._lc_recv(e, rot & 1)
                self._lc_data(e, v)
            v &= (1 << cnt) - 1
            if c["in_right"]:
                e.isr = ((e.isr >> cnt) | (v << (32 - cnt))) & M32 if cnt < 32 else v
            else:
                e.isr = ((e.isr << cnt) | v) & M32 if cnt < 32 else v
            e.isr_cnt = min(32, e.isr_cnt + cnt)
        elif op == isa.OP_OUT:
            dst, cnt = arg >> 6, (arg & 31) or 32
            mask = (1 << cnt) - 1
            if c["out_right"]:
                v = e.osr & mask
                e.osr = (e.osr >> cnt) if cnt < 32 else 0
            else:
                v = (e.osr >> (32 - cnt)) & mask
                e.osr = (e.osr << cnt) & M32 if cnt < 32 else 0
            e.osr_cnt = min(32, e.osr_cnt + cnt)
            if dst == 0 and cnt == 1 and c["lc_out"]:
                self._lc_data(e, v)
                writes.append(self._lc_send(e, v))
            elif dst == 0:
                writes.append((*self._pins_field(c["out_base"], cnt, v), False))
            elif dst == 1:
                e.x = v
            elif dst == 2:
                e.y = v
            elif dst == 4:
                writes.append((*self._pins_field(c["out_base"], cnt, v), True))
            elif dst == 5:
                nxt = v & 63
            elif dst == 6:
                e.t = v
            elif dst == 7:
                e.isr, e.isr_cnt = v, cnt
        elif op == isa.OP_FIFO:
            sub = arg >> 7
            if sub == 0:
                iff, block = (arg >> 6) & 1, (arg >> 5) & 1
                if not (iff and e.isr_cnt < c["push_thresh"]):
                    if len(e.rx) >= self.FIFO:
                        if block:
                            stall = True
                        else:
                            e.f = 1
                            e.isr, e.isr_cnt = 0, 0
                    else:
                        e.rx.append(e.isr)
                        e.isr, e.isr_cnt = 0, 0
            elif sub == 1:
                ife, block = (arg >> 6) & 1, (arg >> 5) & 1
                if not (ife and e.osr_cnt < c["pull_thresh"]):
                    if not e.tx:
                        if block:
                            stall = True
                        else:
                            e.osr, e.osr_cnt = e.x, 0
                    else:
                        e.osr, e.osr_cnt = e.tx.pop(0), 0
            elif sub == 2:
                clear, wait, idx = (arg >> 6) & 1, (arg >> 5) & 1, arg & 7
                if clear:
                    irq_clr |= 1 << idx
                elif e.irq_wait is None:
                    irq_set |= 1 << idx
                    if wait:
                        e.irq_wait = idx
                        stall = True
                else:
                    stall = bool((self.irq >> idx) & 1)
                    if not stall:
                        e.irq_wait = None
        elif op == isa.OP_MOV:
            dst, mop, src = arg >> 6, (arg >> 4) & 3, arg & 7
            v = self._read_stamp(e) if src == 4 else src_val(src)
            cur = [0, e.x, e.y, e.t, e.pc, e.isr, e.osr, e.to][dst]  #no sums on pins
            if mop == 0:
                r = v
            elif mop == 1:
                r = ~v & M32
            elif mop == 2:
                r = (cur + v) & M32
            else:
                r = (cur - v) & M32
                e.f = int((cur & M32) < (v & M32))
            if dst == 0:
                writes.append((*self._pins_field(c["out_base"], c["out_count"], r), False))
            elif dst == 1:
                e.x = r
            elif dst == 2:
                e.y = r
            elif dst == 3:
                e.t = r
            elif dst == 4:
                nxt = r & 63
            elif dst == 5:
                e.isr, e.isr_cnt = r, 0
            elif dst == 6:
                e.osr, e.osr_cnt = r, 0
            else:
                e.to, e.to_cnt = r & TO_MASK, 0
        elif op == isa.OP_SET:
            dst, imm = arg >> 6, arg & 63
            if dst == 0:
                writes.append((*self._pins_field(c["set_base"], c["set_count"], imm), False))
            elif dst == 1:
                e.x = imm
            elif dst == 2:
                e.y = imm
            elif dst == 3:
                writes.append((*self._pins_field(c["set_base"], c["set_count"], imm), True))
            elif dst == 4:
                e.to, e.to_cnt = imm, 0
            elif dst == 5:
                e.stsel, e.st_ready = imm, False
            elif dst == 6:
                e.edge, e.st_ready = imm & 3, False
            else:
                e.f = imm & 1
        elif op == isa.OP_EXT:
            sub = arg >> 6
            if sub == 0:
                #nco sync: arg bit 0 starts the phase at half way, so the
                #first tick lands half a period on, mid bit after an edge
                e.nco = (1 << 31) if arg & 1 else 0
                if arg & 2:
                    e.adj = 0
            elif sub == 1:
                #a stuff bit, the opposite of the last data bit. sent, or
                #taken from the pin with f set if it was not the opposite
                if arg & 1:
                    b = self._lc_recv(e, rot & 1)
                    e.f = int(b == e.last)
                else:
                    b = 1 - e.last
                    writes.append(self._lc_send(e, b))
                    e.f = 0
                e.run = 0
                self._lc_run(e, b)
            elif sub == 2:
                crc = e.crc
                if arg & 1:
                    e.crc = e.x
                if arg & 2:
                    e.x = crc
                if arg & 4:
                    e.run, e.last, e.line = 0, 1, 1

        if stall:
            if e.to:
                e.to_cnt += 1
                if e.to_cnt >= e.to:
                    #gave up: flag it and move on
                    e.to_cnt = 0
                    e.f = 1
                    e.irq_wait = None
                    e.pc = self._advance(e)
            return writes, irq_set, irq_clr

        e.to_cnt = 0
        e.pc = nxt if nxt is not None else self._advance(e)
        e.delay = delay
        return writes, irq_set, irq_clr

    def _advance(self, e):
        c = e.cfg
        if e.pc == c["wrap_top"]:
            return c["wrap_bottom"]
        return (e.pc + 1) % 64
