#an open drain i2c bus as rc lines, for the model and the lockstep runs. a
#line pulled low falls at once; let go, it charges through its pull-up and
#reads high once it crosses the pad's input threshold, at
#    t_release + offset + r * c * ln(1 / (1 - vth))
#with vth a fraction of vdd. that crossing goes into the chip's waveform as
#an edge at a fraction of a clock, so the tdc stamps it as a real one. a
#line pulled again before it crosses never does, and its edge is taken back.
#targets hold lines low from the levels the pads had a clock before

import math
import random

from iss import PERIOD_PS

FALL = 0.05   #clocks from a pull to the line reading low, under a ns


class Line:
    def __init__(self, pin, r=4700.0, c=100e-12, vth=0.5, offset_ps=0.0,
                 vnoise=0.0, jitter_ps=0.0):
        #vnoise is threshold noise, rms as a fraction of vdd, so its time
        #noise grows with rc as on a real slow edge; jitter_ps is on top
        self.pin, self.r, self.c, self.vth = pin, r, c, vth
        self.offset_ps, self.vnoise, self.jitter_ps = offset_ps, vnoise, jitter_ps

    def delay_ps(self, rng=None):
        vth, jit = self.vth, 0.0
        if rng is not None:
            vth = min(0.99, max(0.01, vth + rng.gauss(0, self.vnoise)))
            jit = rng.gauss(0, self.jitter_ps)
        return self.offset_ps + self.r * self.c * math.log(1 / (1 - vth)) * 1e12 + jit


class RcBus:
    #a chip device that drives nothing itself: every level is an edge in the
    #waveform, which the pads and the tdc both read
    def __init__(self, chip, lines, targets=(), seed=1):
        self.chip = chip
        self.lines = {ln.pin: ln for ln in lines}
        self.targets = list(targets)
        self.rng = random.Random(seed)
        self.held = {p: False for p in self.lines}
        self.rise = {p: None for p in self.lines}
        self.crossings = []    #(pin, released at, crossed at), clocks

    def drive(self, n, pad):
        c = self.chip
        low = c.dirs & c.od & ~c.out
        for t in self.targets:
            low |= t.hold(n, pad)
        for p, ln in self.lines.items():
            h = bool(low >> p & 1)
            if h == self.held[p]:
                continue
            self.held[p] = h
            r = self.rise[p]
            self.rise[p] = None
            if h:
                if r is not None and r > n:
                    c.wave.drop(p, r, 1)
                    self.crossings = [x for x in self.crossings if x != (p, x[1], r)]
                else:
                    c.wave.edge(p, n + FALL, 0)
            else:
                t = n + ln.delay_ps(self.rng) / PERIOD_PS
                c.wave.edge(p, t, 1)
                self.rise[p] = t
                self.crossings.append((p, n, t))
        return 0, 0


class Jammed:
    #a target stuck mid read with a 0 on sda, as after a controller reset:
    #it holds sda through `clocks` more scl clocks and lets go as scl falls
    #after the last, then stays idle
    def __init__(self, sda, scl, clocks):
        self.sda, self.scl = sda, scl
        self.left = clocks
        self.holding = True
        self.prev = 1
        self.seen = 0

    def hold(self, n, pad):
        if n and self.holding:
            s = pad >> self.scl & 1
            if s and not self.prev:
                self.left -= 1
                self.seen += 1
            elif self.prev and not s and self.left <= 0:
                self.holding = False
            self.prev = s
        return (1 << self.sda) if self.holding else 0


class Stretcher:
    #a slow target: holds scl low for `clocks` after each fall it sees
    def __init__(self, scl, clocks):
        self.scl, self.clocks = scl, clocks
        self.prev = 1
        self.until = 0
        self.stretches = []    #clock each began

    def hold(self, n, pad):
        if n:
            s = pad >> self.scl & 1
            if self.prev and not s and n >= self.until:
                self.until = n + self.clocks
                self.stretches.append(n)
            self.prev = s
        return (1 << self.scl) if n < self.until else 0


class Held:
    #a device that drives its lines as mask and value, as I2cTarget, made
    #a target: it holds whatever it drives low
    def __init__(self, dev):
        self.dev = dev

    def hold(self, n, pad):
        m, v = self.dev.drive(n, pad)
        return m & ~v
