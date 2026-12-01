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
