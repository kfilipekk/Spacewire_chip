#the host side of programs/i2c_doctor: words for its ops, rise times and bus
#capacitance from its stamps, the um10204 3.1.16 bus clear, and a log of what
#the bus did on the chip's 48 bit timebase. runs under cpython and
#micropython.
#
#a rise holds a line low, lets go on a clock the program knows and stamps
#the pad crossing its input threshold, so in clocks
#    d = off + k * c
#with k = r * ln(1 / (1 - vth)) a pf. off is REL_LAT, the clocks from the
#program's tb read to the pad letting go, plus the pads' own delays. k comes
#from a known pull-up and a guessed threshold, or from one reference
#capacitor added to the bus, which needs neither. a line a target holds
#low shows as no rise before the timeout, f set.
#
#an sda rise is taken with scl high, a start then a stop on an idle bus; an
#scl rise with sda high, one clock and no start

import math

from timing import span

SDA, SCL = 1, 2                 #line bits in an op word, 1 pulls the line low
LINES, TOP, CLOCK, RISE = 0, 4, 6, 19   #addresses in the program
REL_LAT = 3                     #clocks from the tb read to the pad letting go
HOLD = 19                       #clocks a rise holds its lines low on the pad
START = (SDA, SDA | SCL)        #sda falls with scl high, then scl
STOP = (SCL, SDA | SCL, SDA, 0) #scl low, sda low, scl up, sda up
LN_30_70 = math.log(7 / 3)      #um10204's rise time, 30% to 70% of vdd, in rc
TR_MAX_NS = {"sm": 1000, "fm": 300, "fm+": 120}
WRAP = 1 << 32                  #a stamp's span, 2^24 clocks in 1/256


def rise_word(timeout, hold, after=0):
    #hold the lines in hold low, then go to after, and stamp the first rise
    #channel 1 sees within timeout clocks
    return RISE | (timeout & 0xFFFFF) << 5 | (hold & 3) << 25 | (after & 3) << 27


def clock_word(timeout, bits=0x1FF):
    #nine scl clocks, bits the sda levels in send order msb first, as in
    #programs/i2c: eight data bits then the ack slot, 1 let go. timeout
    #bounds a stretch, and has to be longer than a tick
    w = CLOCK | (timeout & 0xFFFF) << 5
    for i in range(9):
        if not (bits >> (8 - i)) & 1:
            w |= 1 << (21 + i)
    return w


def lines_word(steps):
    #up to eight line states, each held a tick
    w = LINES | (len(steps) - 1) << 5
    for i, s in enumerate(steps):
        w |= (s & 3) << (8 + 2 * i)
    return w


def samples(word):
    #(sda, scl) at each of a clock op's nine clocks, in order
    return [(word >> (16 - 2 * i) & 1, word >> (17 - 2 * i) & 1) for i in range(9)]


def stats(xs):
    #mean and sample standard deviation
    n = len(xs)
    m = sum(xs) / n
    v = sum((x - m) ** 2 for x in xs) / (n - 1) if n > 1 else 0.0
    return m, math.sqrt(v)


class Timebase:
    #the chip's 48 bit tb, in 1/256 clocks, from 24.8 stamps. the host cannot
    #read tb, so each stamp is unwrapped near the last one, or near a hint
    #from the host's own clock: right while they are within 2^23 clocks, 0.14
    #s at 60 mhz. start is tb at a moment the host knows, as with a pps
    def __init__(self, start=0):
        self.last = start

    def extend(self, stamp, hint=None):
        ref = self.last if hint is None else hint
        d = (stamp - ref) % WRAP
        if d >= WRAP // 2:
            d -= WRAP
        self.last = ref + d
        return self.last


class Log:
    #events as (tb in 1/256 clocks, kind, details)
    def __init__(self, clock_hz=60e6):
        self.hz = clock_hz
        self.events = []

    def add(self, tb, kind, **info):
        self.events.append((tb, kind, info))

    def kinds(self):
        return [k for _, k, _ in self.events]

    def text(self):
        out = []
        for tb, kind, info in self.events:
            detail = " ".join("%s=%s" % (k, info[k]) for k in sorted(info))
            out.append("%.9f s %s %s" % (tb / 256 / self.hz, kind, detail))
        return "\n".join(out)


class Cal:
    #d = off + k * c, in clocks and clocks a pf. r, when known, splits k
    #into the pull-up and the threshold
    def __init__(self, period_ns, off=REL_LAT, k=None, r=None, vth=0.5):
        self.period_ns, self.off, self.r, self.vth = period_ns, off, r, vth
        self.k = k
        if k is None and r is not None:
            self.from_r(r, vth)

    def from_r(self, r, vth=0.5):
        #no parts: the pull-up and a guess at the threshold
        self.r, self.vth = r, vth
        self.k = r * math.log(1 / (1 - vth)) * 1e-3 / self.period_ns

    def from_ref(self, bare, with_ref, c_ref):
        #delays with and without c_ref pf added to the bus
        self.k = (stats(with_ref)[0] - stats(bare)[0]) / c_ref

    def pf(self, d):
        return (d - self.off) / self.k

    def ln_th(self):
        #ln(1 / (1 - vth)): from k with a known pull-up, else the guess
        if self.r:
            return self.k * self.period_ns / (self.r * 1e-3)
        return math.log(1 / (1 - self.vth))

    def rise_ns(self, d):
        #um10204's 30% to 70% rise time
        return LN_30_70 * (d - self.off) * self.period_ns / self.ln_th()


class Trend:
    #capacitance over time: a window's mean and spread, and its change on a
    #baseline window. a step is a change past z of its standard error and
    #past min_pf
    def __init__(self, z=5.0, min_pf=2.0):
        self.z, self.min_pf = z, min_pf
        self.base = None

    def check(self, pf):
        m, sd = stats(pf)
        n = len(pf)
        if self.base is None:
            self.base = (m, sd, n)
            return dict(mean=m, spread=sd, change=0.0, step=False)
        bm, bsd, bn = self.base
        se = math.sqrt(sd * sd / n + bsd * bsd / bn)
        ch = m - bm
        return dict(mean=m, spread=sd, change=ch, step=abs(ch) > max(self.min_pf, self.z * se))


class ChipPort:
    #a doctor on engine e of a chip through host/pemu.py, on pins sda and
    #scl. tdc channel 1 moves between them, channel 2 stays on pin2
    def __init__(self, pemu, e, sda, scl, pin2=0, tries=100000):
        self.p, self.e = pemu, e
        self.pins = {SDA: sda, SCL: scl}
        self.pin2, self.tries = pin2, tries

    def tdc(self, line):
        self.p.tdc_pins(self.pins[line], self.pin2)

    def op(self, word, answers=True):
        for _ in range(self.tries):
            if self.p.status(self.e)["tx"] < 2:
                break
        self.p.push(self.e, word)
        if not answers:
            return None
        got = []
        for _ in range(self.tries):
            v = self.p.pop(self.e)
            if v is not None:
                got.append(v)
                if len(got) == 2:
                    return got[0], got[1], self.p.status(self.e)["f"]
        raise RuntimeError("no answer from the doctor")


class Doctor:
    def __init__(self, port, clock_hz=60e6, start=0):
        #port has op(word, answers) giving (result, tb, f) and tdc(line)
        self.port = port
        self.period_ns = 1e9 / clock_hz
        self.cal = {SDA: Cal(self.period_ns), SCL: Cal(self.period_ns)}
        self.trend = {SDA: Trend(), SCL: Trend()}
        self.tb = Timebase(start)
        self.log = Log(clock_hz)
        self.on = None
        self.mean = {}  #each line's last plain rise, clocks

    def _ask(self, word):
        res, x, f = self.port.op(word, True)
        return res, x, self.tb.extend(x), f

    def rise(self, line, timeout=4000):
        #(clocks from the program's tb read to line reading high or None,
        #tb). sda is let go with scl high, scl with sda high
        if self.on != line:
            self.port.tdc(line)
            self.on = line
        stamp, x, t, f = self._ask(rise_word(timeout, line))
        return (None if f else span(x, stamp)), t

    def delays(self, line, n=16, timeout=4000):
        out = []
        for _ in range(n):
            d, t = self.rise(line, timeout)
            if d is None:
                self.log.add(t, "held", line="sda" if line == SDA else "scl", timeout=timeout)
                return None
            out.append(d)
        self.mean[line] = stats(out)[0]
        return out

    def capacitance(self, line, n=16, timeout=4000):
        #(mean pf, spread pf) of n rises, or None if the line is held
        ds = self.delays(line, n, timeout)
        if ds is None:
            return None
        return stats([self.cal[line].pf(d) for d in ds])

    def watch(self, line, n=16, timeout=4000):
        #a window of rises against the line's baseline, logged on a step
        ds = self.delays(line, n, timeout)
        if ds is None:
            return None
        r = self.trend[line].check([self.cal[line].pf(d) for d in ds])
        if r["step"]:
            self.log.add(self.tb.last, "step", line="sda" if line == SDA else "scl",
                         change_pf=round(r["change"], 2))
        return r

    def clear(self, timeout=4000, recheck=4000):
        #um10204 3.1.16 with sda held low: nine clocks with sda let go, then
        #a stop. gives the clocks before sda read high, 9 if only the stop
        #showed it free, None if it is still held
        res, x, t, f = self._ask(clock_word(timeout))
        s = samples(res)
        self.port.op(lines_word(STOP), False)
        held = [i for i, (_, c) in enumerate(s) if not c]
        if held:
            self.log.add(t, "scl held", clocks=len(held))
        first = None
        for i, (d, _) in enumerate(s):
            if d:
                first = i
                break
        d, _ = self.rise(SDA, recheck)
        n = first if first is not None else (9 if d is not None else None)
        self.log.add(t, "clear", clocks=n, freed=d is not None)
        return n

    def probe(self, addr, timeout=4000):
        #a start, the address to write, a stop: whether it was acked
        self.port.op(lines_word(START), False)
        res, x, t, f = self._ask(clock_word(timeout, (addr << 2) | 1))
        self.port.op(lines_word(STOP), False)
        ack = samples(res)[8][0] == 0
        if not ack:
            self.log.add(t, "nack", addr=hex(addr))
        return ack

    def stretch(self, timeout=4000, base=None):
        #clocks a target held scl past the doctor letting go, over a plain
        #rise (base, else the last scl delays), or None past timeout
        d, t = self.rise(SCL, timeout)
        if d is None:
            self.log.add(t, "scl held", timeout=timeout)
            return None
        held = d - (self.mean[SCL] if base is None else base)
        if held > 1:
            #low from the doctor pulling scl to the target letting go
            self.log.add(t, "stretch", low_us=round((HOLD + held) * self.period_ns / 1000, 3))
        return held
