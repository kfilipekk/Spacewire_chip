#uo[2]'s dtc from the host: its seven stage weights through the loop back
#into tdc channel 1, the code nearest a wanted delay, and the skew between
#the three tdc channels from the shared test pulse. runs under cpython and
#micropython.
#
#a burst sets a code and flips pin 4 from the host, n times. each edge
#leaves on a clock edge, goes through the dtc and is timed by channel 1 on
#pin 29, the dtc's output. its code is the taps it ran by the next clock,
#so its delay after the clock it left on is a clock less the code's time,
#modulo a clock. a stage's weight is its single bit burst less code 0's,
#which takes off the lead, the pads and the first tap, unwrapped to the
#clock nearest twice the weight below it. rising and falling edges go
#through the same inverters, so both kinds count alike.
#
#the edges leave at a fixed phase to the clock, so a burst only averages
#noise: each weight is good to about a tap. ps(code, rise) maps a raw code
#to ps before the sample, tdc_cal.TdcCal.ps per edge for per tap accuracy,
#taps of a clock over cal otherwise. a burst writes pins 0-15 and the dtc
#register, so channel 0 is back on the pps after; skew leaves channels 1
#and 2 on the pulse.

TIME_BASE = 0x8020
DTC = TIME_BASE + 15
LOOP, PULSE, RING = 29, 30, 31  #what channels 1 and 2 can pick past the pins
PIN = 4                         #uo[2]


def linear(read, clock_hz=60_000_000):
    #ps before the sample for a code, every tap the same
    tap = 1e12 / clock_hz / read(TIME_BASE + 12, 1)[0]
    return lambda code, rise: (code + 0.5) * tap


def circ_mean(xs, period):
    #a mean of times modulo a clock, unwrapped around the first
    m = xs[0]
    s = 0.0
    for x in xs:
        s += (x - m + period / 2) % period - period / 2
    return (m + s / len(xs)) % period


def burst(read, write, code, n=8, ps=None, clock_hz=60_000_000):
    #n edges with a code, as ps after the clock they left on, modulo a clock
    period = 1e12 / clock_hz
    ps = ps or linear(read, clock_hz)
    write(DTC, [code & 127])
    lvl = (read(0x8010, 1)[0] >> PIN) & 1
    got = []
    for _ in range(n):
        last = read(TIME_BASE + 4 + 3, 1)[0]
        lvl ^= 1
        write(0x8010, [lvl << PIN])
        while True:
            cr, hits = read(TIME_BASE + 4 + 2, 2)
            if hits != last:
                break
        got.append((period - ps(cr & 0xFF, cr >> 8 & 1)) % period)
    return got


class DtcCal:
    def __init__(self, base, weights, clock_hz=60_000_000):
        self.period_ps = 1e12 / clock_hz
        self.base = base      #code 0's delay after the clock, modulo a clock
        self.w = weights      #each stage's ps

    def delay(self, code):
        #ps over code 0
        return sum(w for k, w in enumerate(self.w) if code >> k & 1)

    def best(self, want):
        #the code nearest want ps over code 0
        return min(range(128), key=lambda c: abs(self.delay(c) - want))


def measure(read, write, n=8, ps=None, pin2=0, clock_hz=60_000_000):
    #the eight bursts, code 0 and each bit, with channel 1 on the loop back
    period = 1e12 / clock_hz
    write(TIME_BASE + 13, [LOOP | (pin2 << 8)])
    base = circ_mean(burst(read, write, 0, n, ps, clock_hz), period)
    w = []
    for k in range(7):
        d = (circ_mean(burst(read, write, 1 << k, n, ps, clock_hz), period) - base) % period
        if w:
            #whole clocks the delay wrapped, nearest twice the bit below
            d += round((2 * w[-1] - d) / period) * period
        w.append(d)
    write(DTC, [0])
    return DtcCal(base, w, clock_hz)


def skew(read, write, n=4, ps=None, clock_hz=60_000_000):
    #the test pulse into all three channels at once, n edges: the mean ps
    #each channel sees it after channel 0. the pulse leaves a flop on a
    #clock edge, so it is caught a clock later near the end of each line;
    #raw codes reach past the stamps' saturation there. ps(k, code, rise)
    #is channel k's time before the sample, linear by default
    if ps is None:
        lin = linear(read, clock_hz)
        ps = lambda k, code, rise: lin(code, rise)
    write(TIME_BASE + 13, [PULSE | (PULSE << 8)])
    write(DTC, [2 << 8])
    sums = [0.0, 0.0, 0.0]
    for _ in range(n):
        last = [read(TIME_BASE + 4 * k + 3, 1)[0] for k in range(3)]
        write(DTC, [(2 << 8) | 0x8000])
        t = []
        for k in range(3):
            while True:
                cr, hits = read(TIME_BASE + 4 * k + 2, 2)
                if hits != last[k]:
                    break
            t.append(ps(k, cr & 0xFF, cr >> 8 & 1))
        for k in range(3):
            sums[k] += t[0] - t[k]
    write(DTC, [0])
    return [s / n for s in sums]
