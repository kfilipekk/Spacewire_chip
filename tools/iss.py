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
#
#in tmr mode the three engines run one program, and the pins that reach a
#pad are their 2 of 3 vote. an engine off the vote is named in fault and
#counted once in seu, until a resync restarts all three together.
#
#the pin registers are kept three times, voted at the pads. in tmr mode
#copy k takes engine k's pins alone, so an upset in a copy is outvoted and
#names engine k like one in the engine

import bisect
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "isa"))
import isa  # noqa: E402

M32 = 0xFFFFFFFF
TO_MASK = (1 << 20) - 1  #timeout register width
TDC_LAT = 4  #clocks from the sampling edge to a fine stamp being ready
TAPS = 192
TAP_PS = 180         #a delay line tap, two buffers of test/cells.v
PERIOD_PS = 16666    #the clock the sims run
#uo[2]'s dtc as test/cells.v has it: inverters of INV_PS, a lead of DTC_LEAD
#and DTC_UNIT a unit, muxes of no delay
INV_PS = 45
DTC_LEAD = 4
DTC_UNIT = 4
DTC_BITS = 8
DTC_PIN = 4
UO3_PIN = 5
VERNIER_UNIT = 2
#the ring's half period, its nand and 30 inverters
RING_HALF_PS = 14150 + 30 * INV_PS
#what tdc channels 1 and 2 take as pins 29-31, channel 0 by the host's 9:8
SRC_DTC, SRC_PULSE, SRC_RING = 29, 30, 31
CH0_SRC = (isa.PPS, SRC_RING, SRC_PULSE, isa.PPS)
NENG = isa.ENGINES
DEPTH = 32
#the pins voted in tmr mode, the ones that reach a pad
VOTE_O = sum(1 << p for p in list(isa.OUT_ONLY) + list(isa.BIDIR))
VOTE_D = sum(1 << p for p in isa.BIDIR)


def maj(a, b, c):
    return (a & b) | (a & c) | (b & c)


def dtc_ps(code, inv=INV_PS):
    #uo[2] behind pin 4 for a code, in the sims
    return (DTC_LEAD + DTC_UNIT * code) * inv


def vernier_ps(code, inv=INV_PS):
    #4-bit symmetric vernier trimmer delay (2 inv per unit)
    return VERNIER_UNIT * (code & 0xF) * inv


def dtc_frac(f, cal):
    #the code engine 0's fraction of t makes with auto on, as the rtl: the
    #fraction of a clock in units, rounded, and a whole t a whole clock
    if f == 0:
        return cal
    return (f * cal + 128) >> 8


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

    def drop(self, pin, t, level):
        #an edge taken back before it came
        self.tr[pin].remove((t, level))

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
                        pair=False, fjoin_tx=False, fjoin_rx=False, nco_inc=0,
                        lc_poly=0, lc_msb=False, lc_out=False, lc_in=False,
                        lc_nrzi=False, lc_diff=False, lc_ones=False, lc_stuff=0,
                        pll_on=False, pll_p=0, pll_i=0)
        self.bp_pc = 0
        self.bp_en = False
        self.bp_hit = False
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
        self.out_c = [0] * NENG
        self.dir_c = [0] * NENG
        self.od_c = [0] * NENG
        self.xor_pins = (0, 0)  #pin 19 is these two xored or anded
        self.x_and = False
        self.dac_val = 0
        self.dac_en = False
        self.dac_auto = False
        self.dac_acc = 0
        self.dac_out = 0
        self.spi_crc_en = False
        self.spi_crc_err = False
        self.spi_crc_cnt = 0
        self.wr_cnt = 0       #host words written, as 0x8007 reads, of the writes made here
        self.wdt_load = 0xFF
        self.wdt_cnt = 0xFF
        self.wdt_en = False
        self.wdt_mode = False
        self.wdt_auto = False
        self.wdt_presc = 0
        self.wdt_fired = False
        self.wdt_safe = False
        self.ch2_trim = 1
        self.uo3_trim = 0
        self.uo3_edges = []
        self.irq = 0
        self.pend = [[] for _ in range(NENG)]  #each engine's pin writes, a clock on the way
        self.tmr = False
        self.fault_pin = False  #uo[6] shows the fault instead of pin 8
        self.fault = 0     #engines off the vote, sticky
        self.seu = 0       #engines newly named, saturating at 16 bits
        self.quiet = False
        self.req = None    #a restart for the end of this clock: mask, pc, flush
        self.tb0 = 0  #timebase when the model starts, to match a running chip
        self.tdc_pin = [isa.PPS, 0, 0]  #channel inputs, 1 and 2 set by the host
        self._cal = 92                   #taps a clock
        self.recip = 712                 #2^16 / cal, updated by the divider
        self.cal_win = 0                 #14 bit calibration window counter
        self.cal_mx = 0                  #longest ring count in the window
        self.div_step = 0                #restoring divider state (0..17)
        self.div_rem = 0
        self.div_quo = 0
        #a tap and a dtc inverter, scaled for a corner
        self.tap_ps, self.inv_ps = TAP_PS, INV_PS
        self.tdc_hits = {}               #clock -> [(channel, rise, stamp, code)]
        self.tdc_stage3 = {}             #clock -> [(channel, rise, code, sample_n)]
        self.tdc_snap0 = [None] * 3
        self.tdc_last = [(0, 0, 0)] * 3  #(stamp, rise, code) as the host reads them
        self.tdc_count = [0] * 3
        #uo[2]'s dtc: the host's code, auto and the units a clock, engine
        #0's code a clock late, channel 0's input, interleave, bg_cal, the
        #code the last edge took and the edges as they leave
        self.dtc = 0
        self.dtc_auto = False
        self.tdc_interleave = False
        self.bg_cal = False
        self.dtc_cal = 93
        self.dfq = 0
        self.ch0 = 0
        self.dsel = 0
        self.dtc_init = None
        self.dtc_edges = []              #(ps, level, code)
        self.pulse = 0
        self.pulse_edges = []            #(ps, level)
        self.ring_ps = None              #when the ring started, ps from clock 0
        self.ring_run = False            #the ring on for its count alone
        self.ro_s = [1, 1, 1]            #the ring's output, synchronised, newest first
        self.ro_cnt = 0                  #its edges so far in this window
        self.ro_val = 0                  #and in the last one, as 0x8008 reads
        self.hw = []                     #host writes landing at the end of this clock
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
        self.eng[e].bp_hit = False

    def breakpoint(self, e, pc, en=True):
        for k in range(NENG) if self.tmr else [e]:
            self.eng[k].bp_pc = pc & 63
            self.eng[k].bp_en = bool(en)
            self.eng[k].bp_hit = False

    def step_eng(self, mask):
        #single step stopped engines for one clock
        for e in self.eng:
            if mask >> e.idx & 1 and not e.enabled:
                e.live = True
                e.bp_hit = False

    def bp_hits(self):
        return sum((1 << e.idx) for e in self.eng if e.bp_hit)

    def host_irq(self):
        return int(any(e.rx for e in self.eng) or (self.tmr and bool(self.fault))
                   or bool(self.bp_hits()) or self.spi_crc_err or self.wdt_fired)

    def uo6(self):
        if self.wdt_safe:
            return 0
        if self.fault_pin:
            return int(self.tmr and bool(self.fault))
        return (self.out >> 8) & 1

    def uo7(self):
        if self.wdt_safe:
            return 0
        return self.dac_out if self.dac_en else (self.out >> 9) & 1

    def _fifo_caps(self, e):
        c = e.cfg
        jtx = bool(c["fjoin_tx"]) and not bool(c["fjoin_rx"])
        jrx = bool(c["fjoin_rx"]) and not bool(c["fjoin_tx"])
        jmax = min(2 * self.FIFO, 7)
        if jtx:
            return jmax, 0
        if jrx:
            return 0, jmax
        return self.FIFO, self.FIFO

    def push_tx(self, e, v):
        #in tmr mode a push reaches all three
        tx_cap, _ = self._fifo_caps(self.eng[e])
        q = self.eng[e].tx
        if len(q) >= tx_cap:
            return False
        for k in range(NENG) if self.tmr else [e]:
            cap_k, _ = self._fifo_caps(self.eng[k])
            if len(self.eng[k].tx) < cap_k:
                self.eng[k].tx.append(v & M32)
        return True

    def pop_rx(self, e):
        _, rx_cap = self._fifo_caps(self.eng[e])
        q = self.eng[e].rx
        v = q.pop(0) if (q and rx_cap > 0) else None
        for k in range(NENG) if self.tmr else []:
            _, cap_k = self._fifo_caps(self.eng[k])
            if k != e and self.eng[k].rx and cap_k > 0:
                self.eng[k].rx.pop(0)
        return v

    def restart(self, mask, pc=0, flush=False):
        #engines in mask back to pc at the end of this clock, the fifos kept
        #or emptied, as a restart a clock after its write
        self.req = (mask, pc, flush)

    def resync(self, pc=0, run=True):
        #all three restart together from pc with empty fifos, fault cleared
        for e in self.eng:
            e.enabled = run
            e.bp_hit = False
        self.restart((1 << NENG) - 1, pc, True)

    #pins: out, dirs and od are what the pads see, the vote of the copies.
    #setting one sets all three copies
    @staticmethod
    def _vote(c, m):
        return (maj(*c) & m) | (c[0] & ~m)

    @property
    def out(self):
        return self._vote(self.out_c, VOTE_O)

    @out.setter
    def out(self, v):
        self.out_c = [v] * NENG

    @property
    def dirs(self):
        return self._vote(self.dir_c, VOTE_D)

    @dirs.setter
    def dirs(self, v):
        self.dir_c = [v] * NENG

    @property
    def od(self):
        return self._vote(self.od_c, VOTE_D)

    @od.setter
    def od(self, v):
        self.od_c = [v] * NENG

    def upset_pin(self, k, reg, bit):
        #one bit of copy k of the out, dir or od register flipped
        c = getattr(self, reg + "_c")
        c[k] ^= 1 << bit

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
        pa, pb = (v >> a) & 1, (v >> b) & 1
        v |= ((pa & pb) if self.x_and else (pa ^ pb)) << isa.XOR
        return v & ((1 << isa.PINS) - 1)

    def host_write(self, addr, w):
        #a host write to a pin or time unit register whose strobe is in this
        #clock: it lands with the clock's end, the test pulse too
        if addr == 0x802F and w >> 15 & 1:
            self.pulse ^= 1
            self.pulse_edges.append(((self.n + 1) * PERIOD_PS, self.pulse))
        self.hw.append((addr, w))
        self.wr_cnt = (self.wr_cnt + 1) & 0xFF

    @property
    def cal(self):
        return self._cal

    @cal.setter
    def cal(self, v):
        self._cal = v & 0xFF
        self.recip = 2047 if self._cal == 0 else min(2047, (1 << 16) // self._cal)

    def _ring_on(self):
        return (self.tdc_pin[1] == SRC_RING
                or (not self.tdc_interleave and self.tdc_pin[2] == SRC_RING)
                or self.ch0 == 1 or self.ring_run)

    def _host_land(self, addr, w, en_was=None, tmr_was=False, odd_was=0, fault_was=0):
        if addr == 0x8004:
            self.spi_crc_en = bool(w & 1)
            if w >> 1 & 1:
                self.spi_crc_err = False
                self.spi_crc_cnt = 0
        elif addr == 0x8005:
            self.wdt_load = w & 0xFF
            self.wdt_cnt = w & 0xFF
        elif addr == 0x8006:
            self.wdt_en = bool(w & 1)
            self.wdt_mode = bool(w >> 1 & 1)
            self.wdt_auto = bool(w >> 2 & 1)
            self.wdt_presc = (w >> 4) & 3
            if not self.wdt_en:
                self.wdt_safe = False
            if w >> 8 & 1:
                self.wdt_fired = False
            if w >> 15 & 1:
                self.wdt_cnt = self.wdt_load
                self.wdt_safe = False
                self.wdt_fired = False
        elif addr == 0x8010:
            self.out_c = [(o & ~0xFFFF) | w for o in self.out_c]
        elif addr == 0x8018:
            inj = (w >> 12) & 3
            if inj and tmr_was and (w & 1) and not odd_was and not fault_was and inj <= NENG:
                self.out_c[inj - 1] ^= 1 << 4
            self.tmr = bool(w & 1)
            self.fault_pin = bool(w >> 1 & 1)
        elif addr == 0x8016:
            for e in self.eng:
                e.enabled = bool(w >> e.idx & 1)
                e.bp_hit = False
        elif addr == 0x8017:
            self.xor_pins = (w & 31, (w >> 8) & 31)
            self.x_and = bool(w >> 15 & 1)
        elif addr == 0x8019:
            self.resync((w >> 8) & 63, bool(w & 1))
        elif addr == 0x801C:
            self.dac_val = w & 0xFFFF
        elif addr == 0x801D:
            self.dac_en = bool(w & 1)
            self.dac_auto = bool(w >> 1 & 1)
        elif addr == 0x801E:
            for e in self.eng:
                was = e.enabled if en_was is None else en_was[e.idx]
                if w >> e.idx & 1 and not was:
                    e.live = True
                    e.bp_hit = False
        elif addr == 0x801F:
            self.ch2_trim = w & 0xF
            self.uo3_trim = (w >> 4) & 0xF
        elif (addr >> 8) == 0x81 and not (addr >> 7 & 1) and ((addr >> 5) & 3) < NENG:
            e = (addr >> 5) & 3
            reg = addr & 31
            targets = range(NENG) if self.tmr else [e]
            if reg == 0:
                for k in targets:
                    self.eng[k].enabled = bool(w & 1)
                    self.eng[k].bp_hit = False
            elif reg == 17:
                for k in targets:
                    self.eng[k].bp_pc = w & 63
                    self.eng[k].bp_en = bool(w >> 8 & 1)
                    self.eng[k].bp_hit = False
        elif addr == 0x802C:
            self._cal = w & 0xFF
        elif addr == 0x802D:
            self.tdc_pin[1:] = [w & 31, (w >> 8) & 31]
            if self.ring_ps is None and self._ring_on():
                self.ring_ps = (self.n + 1) * PERIOD_PS
        elif addr == 0x802E:
            self.dtc_cal = w & 0xFF
        elif addr == 0x802F:
            self.dtc = w & 0xFF
            self.ch0 = (w >> 8) & 3
            self.dtc_auto = bool(w >> 10 & 1)
            self.tdc_interleave = bool(w >> 11 & 1)
            self.bg_cal = bool(w >> 12 & 1)
            self.ring_run = bool(w >> 13 & 1)
            if self.ring_ps is None and self._ring_on():
                self.ring_ps = (self.n + 1) * PERIOD_PS

    def host_read(self, addr):
        #pin out, v3.1/v3.2 control and the time unit's registers as the host reads them
        if addr == 0x8000:
            return 0xC10C
        if addr == 0x8002:
            return 0x0340
        if addr == 0x8003:
            return (NENG << 12) | 0x0FFF
        if addr == 0x8007:
            return self.wr_cnt
        if addr == 0x8008:
            return self.ro_val
        if addr == 0x8009:
            return 0x001F
        if addr == 0x8018:
            return int(self.tmr) | (int(self.fault_pin) << 1) | (self.fault << 4)
        if addr == 0x8004:
            return (self.spi_crc_cnt << 8) | (int(self.spi_crc_err) << 1) | int(self.spi_crc_en)
        if addr == 0x8005:
            return self.wdt_cnt
        if addr == 0x8006:
            return (int(self.wdt_en) | (int(self.wdt_mode) << 1) | (int(self.wdt_auto) << 2)
                    | (self.wdt_presc << 4) | (int(self.wdt_fired) << 8) | (int(self.wdt_safe) << 9))
        if addr == 0x8010:
            return self.out & 0xFFFF
        if addr == 0x8017:
            return self.xor_pins[0] | (self.xor_pins[1] << 8) | (int(self.x_and) << 15)
        if addr == 0x801C:
            return self.dac_val
        if addr == 0x801D:
            return int(self.dac_en) | (int(self.dac_auto) << 1)
        if addr == 0x801E:
            return self.bp_hits()
        if addr == 0x801F:
            return (self.uo3_trim << 4) | self.ch2_trim
        if (addr >> 8) == 0x81 and not (addr >> 7 & 1) and ((addr >> 5) & 3) < NENG and (addr & 31) == 17:
            e = self.eng[(addr >> 5) & 3]
            return e.bp_pc | (int(e.bp_en) << 8) | (int(e.bp_hit) << 9)
        a = addr - 0x8020
        if a < 12:
            k, r = a // 4, a % 4
            val, rise, code = self.tdc_last[k]
            return [val & 0xFFFF, val >> 16, (rise << 8) | code, self.tdc_count[k] & 0xFFFF][r]
        return {12: self._cal, 13: self.tdc_pin[1] | (self.tdc_pin[2] << 8),
                14: self.recip,
                15: self.dtc | (self.ch0 << 8) | (self.dtc_auto << 10)
                    | (self.tdc_interleave << 11) | (self.bg_cal << 12)
                    | (self.ring_run << 13) | (self.pulse << 15)}[a]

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
        writes = [[] for _ in range(NENG)]
        irq_set, irq_clr = 0, 0
        self.pc0 = [e.pc for e in self.eng]
        req, self.req = self.req, None
        snap = [(list(e.tx), list(e.rx)) for e in self.eng] if req else None
        dfq = dtc_frac(self.eng[0].t & 0xFF, self.dtc_cal)  #t as the dtc sees it
        if self.dtc_init is None:
            self.dtc_init = (self.out >> DTC_PIN) & 1
            if self.ring_ps is None and self._ring_on():
                self.ring_ps = 0
            #the lines ran before the model did: what they caught in the
            #last few clocks still comes out
            for m in range(n - TDC_LAT - 1, n):
                self._tdc(m, advance=False)
        self._tdc(n)
        y0_lo = self.eng[0].y & 0xFFFF
        iset0 = 0
        bp_hit_now = [False] * NENG
        en_was = [e.enabled for e in self.eng]
        for e in self.eng:
            rst_k = bool(req and (req[0] >> e.idx & 1))
            bp_match = e.enabled and e.live and e.bp_en and (e.pc == e.bp_pc) and not rst_k
            eng_en = e.live and not bp_match
            bp_hit_now[e.idx] = bp_match
            if eng_en:
                self._stamp(e, vis, prev)
            e.tick = False
            if e.cfg["nco_inc"] and eng_en:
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
            if eng_en:
                w, s, c = self._exec(e, vis)
                writes[e.idx] += w
                irq_set |= s
                irq_clr |= c
                if e.idx == 0:
                    iset0 = s
        #each engine's pins go through a register of its own before the
        #shared one, so they land a clock after the engine set them
        writes, self.pend = self.pend, writes
        for e in self.eng:
            e.live = e.enabled
            if bp_hit_now[e.idx]:
                e.enabled = False
                e.live = False
                e.bp_hit = True
        if self.dac_en:
            dsum = self.dac_acc + self.dac_val
            self.dac_acc = dsum & 0xFFFF
            self.dac_out = (dsum >> 16) & 1
        else:
            self.dac_acc = 0
            self.dac_out = 0
        if self.dac_auto and (iset0 >> 7 & 1):
            self.dac_val = y0_lo
        #host-kicked 8-bit watchdog: prescaled from tb low bits (/16, /1024, /65536, /4194304)
        wdt_rs = False
        if self.wdt_en:
            tb_now = (n + self.tb0) & 0x3FFFFF
            pmask = (1 << (4 + 6 * self.wdt_presc)) - 1
            wdt_tick = (tb_now & pmask) == pmask
            wdt_kick = any((a == 0x8006 and (w >> 15 & 1)) or a == 0x8005
                           or self.wdt_auto for a, w in self.hw)
            if wdt_kick:
                self.wdt_cnt = self.wdt_load
            elif wdt_tick:
                if self.wdt_cnt:
                    self.wdt_cnt -= 1
                else:
                    self.wdt_fired = True
                    self.wdt_cnt = self.wdt_load
                    if not self.wdt_mode:
                        self.wdt_safe = True
                        for e in self.eng:
                            e.enabled = False
                            e.live = False
                    else:
                        wdt_rs = True
                        for e in self.eng:
                            e.enabled = True
                            e.bp_hit = False
        was = self.out
        was_safe = self.wdt_safe
        tmr_was = self.tmr
        fault_was = self.fault
        #engine 0 moving pin 4 through its output register
        fw = any(not d and m >> DTC_PIN & 1 for m, v, d in writes[0])
        odd_was = self._pins(writes, req)
        code = self.dfq if self.dtc_auto and fw else self.dtc
        self.dfq = dfq
        for addr, w in self.hw:
            if addr == 0x8010:
                self._host_land(addr, w, en_was, tmr_was, odd_was, fault_was)
        #the dtc takes its code on the clock pin 4 changes, the edge leaves
        #with the clock's end
        if (self.out ^ was) >> DTC_PIN & 1:
            self.dsel = code
            self.dtc_edges.append(((self.n + 1) * PERIOD_PS + dtc_ps(code, self.inv_ps),
                                   (self.out >> DTC_PIN) & 1, code))
        #uo[3] skew trimmer tracks pin 5 edges
        now_u3 = 0 if self.wdt_safe else ((self.out >> UO3_PIN) & 1)
        was_u3 = 0 if was_safe else ((was >> UO3_PIN) & 1)
        if now_u3 != was_u3:
            self.uo3_edges.append(((self.n + 1) * PERIOD_PS + vernier_ps(self.uo3_trim, self.inv_ps),
                                   now_u3, self.uo3_trim))
        for addr, w in self.hw:
            if addr != 0x8010:
                self._host_land(addr, w, en_was, tmr_was, odd_was, fault_was)
        self.hw = []
        self.irq = (self.irq | irq_set) & ~irq_clr & 0xFF
        if req:
            mask, pc, flush = req
            for e in self.eng:
                if mask >> e.idx & 1:
                    self._restart(e, pc, None if flush else snap[e.idx])
        if wdt_rs:
            self.req = ((1 << NENG) - 1, 0, True)
        self.n += 1

    def _pins(self, writes, req):
        #each engine's writes as one mask and value, then merged into each
        #copy in order, the highest engine winning. in tmr mode copy k takes
        #on the pins that reach a pad what engine k alone makes of it
        agg = []
        for ws in writes:
            om = ov = dm = dv = 0
            for mask, val, is_dir in ws:
                if is_dir:
                    dm |= mask
                    dv = (dv & ~mask) | (val & mask)
                else:
                    om |= mask
                    ov = (ov & ~mask) | (val & mask)
            agg.append((om, ov, dm, dv))
        no = [(o & ~a[0]) | (a[1] & a[0]) for o, a in zip(self.out_c, agg)]
        nd = [(d & ~a[2]) | (a[3] & a[2]) for d, a in zip(self.dir_c, agg)]
        oc, dc = [], []
        for k in range(NENG):
            o, d = self.out_c[k], self.dir_c[k]
            for om, ov, dm, dv in agg:
                o = (o & ~om) | (ov & om)
                d = (d & ~dm) | (dv & dm)
            if self.tmr:
                o = (o & ~VOTE_O) | (no[k] & VOTE_O)
                d = (d & ~VOTE_D) | (nd[k] & VOTE_D)
            oc.append(o)
            dc.append(d)
        odc = list(self.od_c)
        #a restart puts the copies back together on the vote
        if req:
            mo, md, mod = maj(*oc), maj(*dc), maj(*odc)
            oc = [(o & ~VOTE_O) | (mo & VOTE_O) for o in oc]
            dc = [(d & ~VOTE_D) | (md & VOTE_D) for d in dc]
            odc = [(x & ~VOTE_D) | (mod & VOTE_D) for x in odc]
        #an engine off the vote on a voted pin, or its copy. a restart
        #clears the fault, and the clock after it the pins compared are the
        #ones set before it, so neither counts
        vo, vd = maj(*no), maj(*nd)
        po, pd, pod = self.out, self.dirs, self.od
        odd = 0
        for k in range(NENG):
            if (no[k] ^ vo) & VOTE_O or (nd[k] ^ vd) & VOTE_D or (self.out_c[k] ^ po) & VOTE_O \
               or (self.dir_c[k] ^ pd) & VOTE_D or (self.od_c[k] ^ pod) & VOTE_D:
                odd |= 1 << k
        self.out_c, self.dir_c, self.od_c = oc, dc, odc
        if req:
            self.fault = 0
        elif self.tmr and not self.quiet:
            if odd & ~self.fault and self.seu < 0xFFFF:
                self.seu += 1
            self.fault |= odd
        self.quiet = bool(req)
        return odd

    def _restart(self, e, pc, fifos):
        #state as at reset, the fifos as they were before this clock unless
        #emptied
        en, live = e.enabled, e.live
        e.reset()
        e.enabled, e.live = en, live
        if fifos:
            e.tx, e.rx = fifos
        e.pc = pc

    def _src(self, pin, now_ps):
        #a channel's input once an edge is through the first tap: its level
        #and when it last changed, edges with ps + tap_ps <= now_ps
        if pin in (SRC_DTC, SRC_PULSE):
            lst, init = (self.dtc_edges, self.dtc_init) if pin == SRC_DTC else (self.pulse_edges, 0)
            i = bisect.bisect_right(lst, (now_ps - self.tap_ps, 2, 0))
            return (lst[i - 1][1], lst[i - 1][0]) if i else (init, None)
        if pin == SRC_RING:
            #the divider's last flop toggles every 16 ring periods, the
            #output high from reset, falling first. the ring starts once
            if self.ring_ps is None:
                return 1, None
            m = (now_ps - self.tap_ps - self.ring_ps) // (32 * RING_HALF_PS)
            if m < 1:
                return 1, None
            return 1 - m % 2, self.ring_ps + 32 * RING_HALF_PS * m
        #edges with int(t * PERIOD_PS) + tap_ps <= now_ps
        lst = self.wave.tr.get(pin, [])
        i = bisect.bisect_left(lst, ((now_ps - self.tap_ps + 1) / PERIOD_PS, -1))
        if not i:
            return (self.wave.init >> pin) & 1, None
        return lst[i - 1][1], int(lst[i - 1][0] * PERIOD_PS)

    def _ring_q(self, t_ps):
        #the divider's output just before t_ps, as a flop on the clock takes
        #it: high from reset, falling first, the ring running on from when
        #it first started
        if self.ring_ps is None:
            return 1
        m = (t_ps - 1 - self.ring_ps) // (32 * RING_HALF_PS)
        return 1 if m < 1 else 1 - m % 2

    def _tdc(self, n, advance=True):
        #the delay lines as the sims run them: an edge at whole picoseconds,
        #each tap tap_ps on. an edge shows once it is through the first tap,
        #its code is the taps it got through by the sample, and the stamp
        #comes out TDC_LAT clocks later. a tap that changes on the clock edge
        #itself counts as through, which is the order icarus takes
        now_ps = n * PERIOD_PS
        hits_now = self.tdc_hits.get(n, [])
        for k, lvl, val, code in hits_now:
            self.tdc_last[k] = (val, lvl, code)
            self.tdc_count[k] += 1
        #stage 3 multiplies code by recip two clocks after sampling
        for k, lvl, code, sample_n in self.tdc_stage3.pop(n, []):
            p = code * self.recip
            frac = 255 if p >> 16 else p >> 8
            val = ((((sample_n + self.tb0) & 0xFFFFFF) << isa.STAMP_FRAC) - frac) & M32
            self.tdc_hits.setdefault(sample_n + TDC_LAT, []).append((k, lvl, val, code))
        ring1 = self.tdc_pin[1] == SRC_RING
        ring2 = (self.bg_cal and not self.tdc_interleave
                 and self.tdc_pin[2] == SRC_RING and not ring1)
        old_cal = self._cal
        if advance:
            #calibration: the longest ring count in each 16384 clock window
            cal_en = ring1 or ring2
            cal_ch = 1 if ring1 else 2
            if cal_en:
                for k, _, _, code in hits_now:
                    if k == cal_ch and code > self.cal_mx:
                        self.cal_mx = code
            if self.cal_win == 0:
                if cal_en and self.cal_mx >= 32:
                    self._cal = self.cal_mx
                self.cal_mx = 0
            #the ring's edges either way over the same window, off its
            #output synchronised at each clock edge
            self.ro_s = [self._ring_q(now_ps)] + self.ro_s[:2]
            rc = self.ro_cnt + (self.ro_s[1] ^ self.ro_s[2])
            if self.cal_win == 0:
                self.ro_val, self.ro_cnt = rc & 0x3FFF, 0
            else:
                self.ro_cnt = rc
            self.cal_win = (self.cal_win + 1) & 0x3FFF
            #2^16 / cal, one quotient bit a clock, over and over
            if self.div_step == 0:
                self.div_rem = 0
                self.div_quo = 0
                self.div_step = 1
            else:
                r = ((self.div_rem & 0xFF) << 1) | (1 if self.div_step == 1 else 0)
                if r >= old_cal:
                    r -= old_cal
                    qb = 1
                else:
                    qb = 0
                q = ((self.div_quo & 0xFFFF) << 1) | qb
                self.div_quo = q
                self.div_rem = r
                if self.div_step == 17:
                    self.recip = 2047 if (q >> 11) else (q & 0x7FF)
                    self.div_step = 0
                else:
                    self.div_step += 1
        pins = [CH0_SRC[self.ch0], self.tdc_pin[1],
                self.tdc_pin[1] if self.tdc_interleave else self.tdc_pin[2]]
        vtrim_ps = vernier_ps(self.ch2_trim, self.inv_ps)
        for k, pin in enumerate(pins):
            delay_ps = vtrim_ps if (k == 2 and self.tdc_interleave) else 0
            sample_ps = now_ps - delay_ps
            lvl, edge_ps = self._src(pin, sample_ps)
            was, self.tdc_snap0[k] = self.tdc_snap0[k], lvl
            if was is None or was == lvl or edge_ps is None:
                continue
            #the calibrating ring has the whole line, the rest stop a tap
            #or two past a clock
            top = TAPS if (k == 1 and ring1) or (k == 2 and ring2) else old_cal + 2
            code = min((sample_ps - edge_ps) // self.tap_ps, top)
            self.tdc_stage3.setdefault(n + TDC_LAT - 2, []).append((k, lvl, code, n))

    def _stamp(self, e, vis, prev):
        n = self.n
        if e.st_ready:
            return
        if e.stsel >= isa.STSEL_TDC:
            for k, rise, val, _ in self.tdc_hits.get(n, []):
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
                tx_cap, rx_cap = self._fifo_caps(e)
                ev = isa.WAIT_EVENT[idx] if idx < len(isa.WAIT_EVENT) else None
                ok = {"tick": e.tick,
                      "time": sx32(self.tb24() - e.t) >= 0,
                      "stamp": e.st_ready,
                      "txne": bool(e.tx) and tx_cap > 0,
                      "rxnf": len(e.rx) < rx_cap}.get(ev, True)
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
            tx_cap, rx_cap = self._fifo_caps(e)
            if sub == 0:
                iff, block = (arg >> 6) & 1, (arg >> 5) & 1
                if not (iff and e.isr_cnt < c["push_thresh"]):
                    if len(e.rx) >= rx_cap:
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
                    if not e.tx or tx_cap == 0:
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
