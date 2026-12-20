#the chip from the host side: programs, engine configuration, the fifos and
#the time unit, over the spi target. runs under cpython and micropython, so
#programs are assembled beforehand (tools/pasm.py) and come in as words.
#
#the transport is a function taking the bytes of one frame and giving back
#what came in on miso while they went out, with cs held low for the call

ENG_BASE = 0x8100
TIME_BASE = 0x8020
PPS_PIN = 18
RING = 31  #channel 1 on pin 31 runs the ring oscillator
ENGINES = 3
REV, CAP, SPI_CFG, WDT_LOAD, WDT_CTRL = 0x8002, 0x8003, 0x8004, 0x8005, 0x8006
WR_CNT, RING_CNT, CAP2 = 0x8007, 0x8008, 0x8009
#0x8018 bit 1 puts the tmr fault on uo[6], 13:12 bist fault inject;
#0x802f bit 13 runs the ring alone
FAULT_PIN = 1 << 1
FAULT_INJ_SHIFT = 12
RING_RUN = 1 << 13
RING_WIN, RING_DIV = 16384, 16  #clocks a count window, ring periods an edge
TMR, RESYNC, SEU, LOCK = 0x8018, 0x8019, 0x801A, 0x801B
DAC_VAL, DAC_CTRL, DBG_STEP, TRIM = 0x801C, 0x801D, 0x801E, 0x801F
#command byte modes: HOLD keeps the address, FLIP alternates lo and hi of a
#32 bit register, so a fifo streams in one frame
HOLD, FLIP = 0x40, 0x20


def crc8(data, init=0):
    #ecss 0x07 crc-8 matching host_spi.vhdl
    c = init & 0xFF
    for byte in data:
        c ^= byte & 0xFF
        for _ in range(8):
            c = ((c << 1) ^ 0x07) & 0xFF if (c & 0x80) else ((c << 1) & 0xFF)
    return c


def cfg_regs(c):
    #an engine's configuration as its host registers, see pemu_top.vhdl
    b = lambda v: int(bool(v))
    return {
        1: c["in_base"] | (c["out_base"] << 5) | (c["out_count"] << 10),
        2: c["set_base"] | (c["set_count"] << 5) | (c["side_base"] << 8) | (c["side_n"] << 13),
        3: b(c["side_opt"]) | (b(c["in_right"]) << 1) | (b(c["out_right"]) << 2)
           | (b(c["pair"]) << 3) | (c["jmp_pin"] << 4)
           | (b(c["fjoin_tx"]) << 9) | (b(c["fjoin_rx"]) << 10),
        4: c["wrap_bottom"] | (c["wrap_top"] << 8),
        5: (c["push_thresh"] & 63) | ((c["pull_thresh"] & 63) << 8),
        6: c["nco_inc"] & 0xFFFF,
        7: c["nco_inc"] >> 16,
        13: c["lc_poly"] & 0xFFFF,
        14: c["lc_poly"] >> 16,
        15: b(c["lc_msb"]) | (b(c["lc_out"]) << 1) | (b(c["lc_in"]) << 2)
            | (b(c["lc_nrzi"]) << 3) | (b(c["lc_diff"]) << 4) | (b(c["lc_ones"]) << 5)
            | (c["lc_stuff"] << 6),
        16: c["pll_p"] | (c["pll_i"] << 4) | (b(c["pll_on"]) << 8),
    }


DEFAULTS = dict(in_base=0, out_base=0, out_count=1, set_base=0, set_count=1,
                side_base=0, side_n=0, side_opt=False, jmp_pin=0, wrap_top=31,
                wrap_bottom=0, in_right=True, out_right=True, push_thresh=32,
                pull_thresh=32, pair=False, fjoin_tx=False, fjoin_rx=False,
                nco_inc=0, lc_poly=0, lc_msb=False,
                lc_out=False, lc_in=False, lc_nrzi=False, lc_diff=False,
                lc_ones=False, lc_stuff=0, pll_on=False, pll_p=0, pll_i=0)


def nco_inc(clock_hz, rate_hz):
    #the increment for an nco tick at rate_hz
    return round(rate_hz / clock_hz * (1 << 32)) & 0xFFFFFFFF


class Pemu:
    def __init__(self, xfer, clock_hz=60_000_000):
        self.xfer = xfer
        self.clock_hz = clock_hz
        self.enabled = 0
        self.crc_en = False
        self.fpin = False

    #bus
    def write(self, addr, words, mode=0):
        hdr = [mode, addr >> 8, addr & 0xFF]
        body = []
        for i, w in enumerate(words):
            wb = [(w >> 8) & 0xFF, w & 0xFF]
            body += wb
            if self.crc_en:
                body.append(crc8((hdr + wb) if i == 0 else wb))
        self.xfer(bytes(hdr + body))

    def read(self, addr, n, mode=0):
        got = self.xfer(bytes([0x80 | mode, addr >> 8, addr & 0xFF, 0] + [0] * (2 * n)))[4:]
        return [(got[2 * i] << 8) | got[2 * i + 1] for i in range(n)]

    def unlock(self):
        #programs and configuration only take writes after 0xa5 then 0x5a,
        #and only until an engine runs
        self.write(LOCK, [0xA5, 0x5A], HOLD)

    def id(self):
        return self.read(0x8000, 1)[0]

    def rev(self):
        return self.read(REV, 1)[0]

    def cap(self):
        return self.read(CAP, 1)[0]

    def cap2(self):
        #v3.4 feature bits: 0 spi frame tmr, 1 control tmr, 2 fault pin,
        #3 ring count, 4 tmr bist fault inject
        return self.read(CAP2, 1)[0]

    #spi write crc-8 (ecss 0x07)
    def spi_crc(self, on=True, clear=False):
        self.write(SPI_CFG, [int(bool(on)) | (int(bool(clear)) << 1)])
        self.crc_en = bool(on)

    #every write word the host port took, 8 bits: a frame cut short or turned
    #away by the crc never counts, so a write that went missing shows here
    def write_count(self):
        return self.read(WR_CNT, 1)[0] & 0xFF

    def write_checked(self, addr, words, mode=0):
        c0 = self.write_count()
        self.write(addr, words, mode)
        took = (self.write_count() - c0) & 0xFF
        if took != len(words) & 0xFF:
            raise IOError(f"{len(words)} words written at {addr:#06x}, the chip took {took}")

    def spi_crc_status(self):
        v = self.read(SPI_CFG, 1)[0]
        return dict(en=v & 1, err=(v >> 1) & 1, cnt=v >> 8)

    #host-kicked 8-bit watchdog timer (presc 0..3 -> /16, /1024, /65536, /4194304)
    def wdt_config(self, load, en=True, mode_resync=False, auto_kick=False, presc=0):
        self.write(WDT_LOAD, [load & 0xFF])
        v = (int(bool(en)) | (int(bool(mode_resync)) << 1)
             | (int(bool(auto_kick)) << 2) | ((presc & 3) << 4))
        self.write(WDT_CTRL, [v])

    def wdt_kick(self):
        v = self.read(WDT_CTRL, 1)[0] & 0x3F
        self.write(WDT_CTRL, [v | 0x8000])

    def wdt_status(self):
        cnt, st = self.read(WDT_LOAD, 2)
        return dict(cnt=cnt, en=st & 1, mode=(st >> 1) & 1, auto=(st >> 2) & 1,
                    presc=(st >> 4) & 3, fired=(st >> 8) & 1, safe=(st >> 9) & 1)

    #vernier trims: ch2 phase (bits 3:0), uo[3] skew (bits 7:4)
    def set_trim(self, ch2=1, uo3=0):
        self.write(TRIM, [(ch2 & 0xF) | ((uo3 & 0xF) << 4)])

    def get_trim(self):
        v = self.read(TRIM, 1)[0]
        return v & 0xF, (v >> 4) & 0xF

    #engines
    def program(self, e, words, **cfg):
        #words from the assembler, the bank after e's too for a paired one
        c = dict(DEFAULTS)
        c.update(cfg)
        for k in cfg:
            if k not in DEFAULTS:
                raise ValueError("no such setting: " + k)
        if self.enabled:
            raise RuntimeError("the write lock stays shut while an engine runs")
        self.unlock()
        for chunk in range(0, len(words), 32):
            self.write(64 * ((e + chunk // 32) % ENGINES), list(words[chunk:chunk + 32]))
        regs = cfg_regs(c)
        base = ENG_BASE + 0x20 * e
        self.write(base + 1, [regs[k] for k in range(1, 8)])
        self.write(base + 13, [regs[k] for k in range(13, 17)])

    def start(self, mask):
        #engines in the mask start on the same clock
        self.enabled = mask
        self.write(0x8016, [mask])

    def stop(self, mask=(1 << ENGINES) - 1):
        self.start(self.enabled & ~mask)

    def restart(self, e, pc=0):
        #the restart strobe is taken on the clock the start pc is written, so
        #it would use the last one: the pc goes in first, then the restart
        ctrl = (pc << 8) | ((self.enabled >> e) & 1)
        self.write(ENG_BASE + 0x20 * e, [ctrl])
        self.write(ENG_BASE + 0x20 * e, [2 | ctrl])

    def status(self, e):
        st = self.read(ENG_BASE + 0x20 * e + 12, 1)[0]
        return dict(tx=st & 7, rx=(st >> 4) & 7, f=(st >> 8) & 1, pc=st >> 10)

    def push(self, e, *vs):
        #any number of words in one frame, lo and hi in turn
        self.write(ENG_BASE + 0x20 * e + 8,
                   [x for v in vs for x in (v & 0xFFFF, (v >> 16) & 0xFFFF)], FLIP)

    def pop(self, e):
        if self.status(e)["rx"] == 0:
            return None
        lo, hi = self.read(ENG_BASE + 0x20 * e + 10, 2)
        return lo | (hi << 16)

    def pop_all(self, e):
        #every word waiting, in one frame
        n = self.status(e)["rx"]
        w = self.read(ENG_BASE + 0x20 * e + 10, 2 * n, FLIP) if n else []
        return [w[2 * i] | (w[2 * i + 1] << 16) for i in range(n)]

    #triple modular redundancy: one program on all three engines, the pins
    #that reach a pad voted 2 of 3
    def program_tmr(self, words, pc=0, **cfg):
        #tmr on, the program into all three banks, the configuration once
        #(in tmr mode it reaches all three), then all three started
        self.stop()
        self.write(TMR, [1 | (FAULT_PIN if self.fpin else 0)])
        self.program(0, words, **cfg)
        for e in range(1, ENGINES):
            self.write(64 * e, list(words[:32]))
        self.resync(pc)

    def resync(self, pc=0, run=True):
        #all three restart on one clock at pc with empty fifos, fault cleared
        self.enabled = (1 << ENGINES) - 1 if run else 0
        self.write(RESYNC, [(pc << 8) | int(run)])

    def tmr_status(self):
        #the engines named off the vote since the last resync, the upsets
        #counted, and whether the write lock is open
        st, _, seu = self.read(TMR, 3)
        return dict(fault=(st >> 4) & 7, seu=seu, open=(st >> 8) & 1,
                    fault_pin=(st >> 1) & 1)

    def fault_pin(self, on=True):
        #uo[6] high while an engine is named off the vote, in tmr mode, in
        #place of pin 8. tmr mode as it was
        self.fpin = bool(on)
        tmr = self.read(TMR, 1)[0] & 1
        self.write(TMR, [tmr | (FAULT_PIN if on else 0)])

    def inject_fault(self, copy):
        #bist: flip pin 4 of copy 0..2 while keeping tmr and fault_pin as set;
        #hardware ignores it if tmr is off or a fault is already active
        if not 0 <= copy < ENGINES:
            raise ValueError(copy)
        st = self.read(TMR, 1)[0] & (1 | FAULT_PIN)
        self.write(TMR, [st | ((copy + 1) << FAULT_INJ_SHIFT)])

    #pins the host drives itself, and open drain
    def pins(self, out=0, dirs=0, od=0):
        self.write(0x8010, [out & 0xFFFF, out >> 16, dirs & 0xFFFF, dirs >> 16,
                            od & 0xFFFF, od >> 16])

    def pin19(self, a, b, mode_and=False):
        #pin 19 is pin a xor (mode_and=False) or and (mode_and=True) pin b
        self.write(0x8017, [(a & 31) | ((b & 31) << 8) | (int(bool(mode_and)) << 15)])

    #sigma-delta vcxo dac on uo[7]
    def dac_set(self, val):
        self.write(DAC_VAL, [val & 0xFFFF])

    def dac_ctrl(self, en=True, auto=False):
        self.write(DAC_CTRL, [int(bool(en)) | (int(bool(auto)) << 1)])

    #hardware debugger: single-step and per-engine 6-bit pc breakpoint
    def step(self, mask):
        self.write(DBG_STEP, [mask & ((1 << ENGINES) - 1)])

    def breakpoint(self, e, pc, en=True):
        self.write(ENG_BASE + 0x20 * e + 17, [(pc & 63) | (int(bool(en)) << 8)])

    def bp_hits(self):
        return self.read(DBG_STEP, 1)[0] & ((1 << ENGINES) - 1)

    #time unit
    def tdc_pins(self, pin1, pin2):
        self.write(TIME_BASE + 13, [pin1 | (pin2 << 8)])

    def calibrate(self, wait, pin1=0, pin2=0):
        #runs the ring on channel 1 for a few windows, wait() sleeping about
        #a millisecond, then gives the channels back their pins
        self.tdc_pins(RING, pin2)
        wait()
        taps = self.read(TIME_BASE + 12, 1)[0]
        self.tdc_pins(pin1, pin2)
        return taps

    def ring_codes(self, n, pin1=0, pin2=0):
        #n raw codes off the ring as (rising, falling), for tdc_cal.TdcCal
        from tdc_cal import collect
        self.tdc_pins(RING, pin2)
        codes = collect(self.read, n)
        self.tdc_pins(pin1, pin2)
        return codes

    #the ring's rate on its own, no channel taken: its edges either way over
    #each 16384 clock window
    def ring_run(self, on=True):
        #the test pulse reads back on 15 and a 1 there flips it, so not that
        v = self.read(TIME_BASE + 15, 1)[0] & ~(0x8000 | RING_RUN)
        self.write(TIME_BASE + 15, [v | (RING_RUN if on else 0)])

    def ring_count(self):
        return self.read(RING_CNT, 1)[0] & 0x3FFF

    def ring_period_ps(self, count=None):
        #an edge is half the divider's period, 16 ring periods. none while
        #the ring is off or has not had a whole window yet
        n = self.ring_count() if count is None else count
        return RING_WIN * 1e12 / self.clock_hz / (RING_DIV * n) if n else None

    def last_stamp(self, ch):
        #the channel's last stamp in clocks, its edge and how many so far
        lo, hi, cr, hits = self.read(TIME_BASE + 4 * ch, 4)
        return ((hi << 16) | lo) / 256, (cr >> 8) & 1, hits


#mil-std-1553b remote terminal words for programs/m1553_rt.pasm
def m1553_parity(word):
    #odd parity over the 16 bits
    return 1 - bin(word & 0xFFFF).count("1") % 2


def m1553_status(rt, bits=0, gap=7):
    #the staged status: gap in half bits, the status sync, the rt address on
    #top of the status bits, its parity. 1.86 + gap / 2 us response, so 5 to
    #19 for the standard's 4 to 12 with a controller 0.5% off
    word = ((rt & 31) << 11) | (bits & 0x7FF)
    return (gap << 18) | (1 << 17) | (word << 1) | m1553_parity(word)


def m1553_data(word):
    #a transmit data word, data sync
    return ((word & 0xFFFF) << 1) | m1553_parity(word)


def m1553_rt_define(rt):
    #the RT define of m1553_rt, the command sync over the address
    return {"RT": 32 + (rt & 31)}
