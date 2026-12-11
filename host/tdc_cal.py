#per tap calibration of a tdc channel by code density, in place of the
#chip's one taps a clock. edges at random phase to the clock, the ring on
#channel 1, land in a code as often as its tap is wide, so a code's share
#of them is its width in clocks and the running share is the time. runs
#under cpython and micropython.
#
#code c is an edge that had run past c taps at the sample, so it came
#between the starts of taps c and c+1 before it. codes count from 1: the
#first tap only delays where the bins start, and edges in it show the clock
#after. ring edges so cover one whole clock from the end of the first tap
#and the widths add up to a clock. the first tap's own width cannot be seen
#and is taken as the mean; it and the input wire are a fixed offset of the
#channel, as a cable is. rising and falling edges run through different
#delays, so each gets its own table. the ring is on channel 1 only, the
#others need edges from outside, any oscillator not locked to the clock.
#
#the chip's stamp is tb - 3 clocks - frac in 24.8 clocks, with tb whole,
#frac = min(255, code * recip >> 8) and recip = 2^16 // cal, host register
#0x802e. the stamp's low byte is so -frac. recip is over 256 as cal is
#under 256, so each code makes its own frac and the code comes back
#exactly, but for frac 255: every code past a clock saturates there, and
#it is taken as the lowest code that makes 255.

TIME_BASE = 0x8020
SEL_REG = TIME_BASE + 13
CTRL_REG = TIME_BASE + 15
TRIM_REG = 0x801F
INTERLEAVE_BIT = 1 << 11
BG_CAL_BIT = 1 << 12
PULSE_PIN = 30
RING = 31


def _rw(pemu):
    if hasattr(pemu, "read") and hasattr(pemu, "write"):
        return pemu.read, pemu.write

    def read(addr, n):
        return [pemu.host_read(addr + i) for i in range(n)]

    def write(addr, words):
        for i, v in enumerate(words):
            pemu.host_write(addr + i, v)

    return read, write


def interleave(pemu, on=True):
    #route ch1's input through the half-tap buffer into ch2 (0x802f bit 11).
    #mask bit 15 so a read-modify-write never toggles the test pulse
    read, write = _rw(pemu)
    ctrl = read(CTRL_REG, 1)[0] & 0x7FFF
    ctrl = (ctrl | INTERLEAVE_BIT) if on else (ctrl & ~INTERLEAVE_BIT)
    write(CTRL_REG, [ctrl])
    return ctrl


def background_cal(pemu, on=True, ch2_pin=0):
    #run the ring oscillator on ch2 with bg_cal set (0x802f bit 12) so cal
    #and recip track continuously while ch0 and ch1 stay live
    read, write = _rw(pemu)
    sel = read(SEL_REG, 1)[0] & 0x1F
    pin2 = RING if on else (ch2_pin & 0x1F)
    write(SEL_REG, [sel | (pin2 << 8)])
    ctrl = read(CTRL_REG, 1)[0] & 0x7FFF
    if on:
        ctrl = (ctrl & ~INTERLEAVE_BIT) | BG_CAL_BIT
    else:
        ctrl &= ~BG_CAL_BIT
    write(CTRL_REG, [ctrl])
    return ctrl


def set_trim(pemu, ch2_trim=None, uo3_trim=None):
    #set the 4-bit ch2 vernier phase trim (bits 3:0) and uo[3] skew trim (bits 7:4)
    read, write = _rw(pemu)
    cur = read(TRIM_REG, 1)[0]
    c2 = (cur & 0xF) if ch2_trim is None else (ch2_trim & 0xF)
    u3 = ((cur >> 4) & 0xF) if uo3_trim is None else (uo3_trim & 0xF)
    val = c2 | (u3 << 4)
    write(TRIM_REG, [val])
    return val


def interleave_cal(pemu, codes=range(16), n=4, clock_hz=60_000_000):
    #sweep ch2's 4-bit vernier trimmer using the shared test pulse (pin 30)
    #and pick the trim code whose ch2-ch1 delay lands closest to an odd half
    #tap (fractional part 0.50) on both rising and falling edges
    read, write = _rw(pemu)
    cal = read(TIME_BASE + 12, 1)[0] or 92
    tap_ps = 1e12 / clock_hz / cal
    saved_sel = read(SEL_REG, 1)[0]
    saved_ctrl = read(CTRL_REG, 1)[0] & 0x7FFF
    saved_trim = read(TRIM_REG, 1)[0]
    u3 = (saved_trim >> 4) & 0xF
    write(SEL_REG, [PULSE_PIN | (PULSE_PIN << 8)])
    base_ctrl = (saved_ctrl | INTERLEAVE_BIT) & ~BG_CAL_BIT
    write(CTRL_REG, [base_ctrl])
    best = None
    for code in codes:
        write(TRIM_REG, [(code & 0xF) | (u3 << 4)])
        rs, fs = [], []
        for _ in range(max(2, n)):
            write(CTRL_REG, [base_ctrl | 0x8000])
            c1 = read(TIME_BASE + 4 + 2, 1)[0]
            c2 = read(TIME_BASE + 8 + 2, 1)[0]
            rise1 = (c1 >> 8) & 1
            d = (c1 & 0xFF) - (c2 & 0xFF)
            if d < -cal / 2.0:
                d += cal
            elif d > cal / 2.0:
                d -= cal
            (rs if rise1 else fs).append(d)
        mr = sum(rs) / len(rs) if rs else 0.5
        mf = sum(fs) / len(fs) if fs else mr
        er = abs((mr % 1.0) - 0.5)
        ef = abs((mf % 1.0) - 0.5)
        score = (er * er + ef * ef) ** 0.5
        cand = (score, code & 0xF, mr, mf, mr * tap_ps, mf * tap_ps)
        if best is None or cand[0] < best[0]:
            best = cand
    _, best_code, mr, mf, pr, pf = best
    write(TRIM_REG, [best_code | (u3 << 4)])
    write(SEL_REG, [saved_sel])
    write(CTRL_REG, [saved_ctrl])
    return dict(trim=best_code, skew_rise_taps=mr, skew_fall_taps=mf,
                skew_rise_ps=pr, skew_fall_ps=pf, cal=cal)


def combine_interleaved(code1, code2, cal, clock_hz=60_000_000, half_offset=0.5):
    #combine ch1 and vernier-delayed ch2 raw codes into ps before ch1's
    #sampling edge. unwraps ch2 for any multi-tap half_offset when ch2 wraps
    #onto the clock after ch1
    c2 = code2 - cal if (code2 - code1 + half_offset) > cal / 2.0 else code2
    tap_ps = 1e12 / clock_hz / cal
    return ((code1 + c2) / 2.0 + 0.5 + half_offset / 2.0) * tap_ps


def stamp_interleaved(s1, s2, half_offset_ps=None, clock_hz=60_000_000, cal=None):
    #combine ch1 and ch2 24.8 stamps for the same edge into a 24.16 stamp.
    #ch2 sees the edge half_offset_ps later than ch1, so s2 is shifted back
    period_ps = 1e12 / clock_hz
    if half_offset_ps is None:
        half_offset_ps = (0.5 * period_ps / cal) if cal else 70.0
    d = (s2 - s1) & 0xFFFFFFFF
    if d >= 0x80000000:
        d -= 1 << 32
    half_q16 = round(half_offset_ps / period_ps * 65536)
    return ((s1 << 8) + ((d << 8) - half_q16) // 2) & 0xFFFFFFFFFF


def collect(read, n, ch=1):
    #n codes of channel ch over read(addr, n), split into rising and falling
    #edges. a code is taken when the hit count moved; one now and then twice,
    #if a hit lands between the two words, does no harm as codes are random
    rise, fall = [], []
    last = read(TIME_BASE + 4 * ch + 3, 1)[0]
    while len(rise) + len(fall) < n:
        cr, hits = read(TIME_BASE + 4 * ch + 2, 2)
        if hits != last:
            (rise if cr & 0x100 else fall).append(cr & 0xFF)
            last = hits
    return rise, fall


def code_of(frac, recip):
    #the code behind an rtl frac: the least c with (c * recip) >> 8 >= frac
    return ((frac << 8) + recip - 1) // recip


class TdcCal:
    def __init__(self, codes, clock_hz=60_000_000, taps=192):
        self.period_ps = 1e12 / clock_hz
        n = len(codes)
        self.hist = [0] * (taps + 1)
        for c in codes:
            self.hist[c] += 1
        self.top = max(codes)
        #widths in clocks, a full bin's mean for the first tap and past the top
        self.width = [h / n for h in self.hist]
        mean = sum(self.width[1:self.top]) / max(1, self.top - 1)
        self.width[0] = mean
        #each code's time before the sample, in clocks, its bin's middle
        self.frac = [0.0] * (taps + 1)
        t = mean
        for c in range(1, taps + 1):
            w = self.width[c] if c <= self.top else mean
            self.frac[c] = t + w / 2
            t += w

    def ps(self, code):
        #a raw code as ps before the sample
        return self.frac[code] * self.period_ps

    def fix(self, stamp, recip):
        #clocks to add to an rtl stamp: its frac back, the table's taken off
        f = -stamp & 0xFF
        return f / 256 - self.frac[min(code_of(f, recip), len(self.frac) - 1)]

    def correct(self, stamp, recip):
        #a stamp corrected, 24.16 clocks, wrapping as the stamp does
        return ((stamp << 8) + round(self.fix(stamp, recip) * 65536)) & 0xFFFFFFFFFF
