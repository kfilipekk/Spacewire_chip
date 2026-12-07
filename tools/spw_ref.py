#a spacewire link end of its own, ecss-e-st-50-12c clause 8 as written, to
#check the chip's link layer against. it shares no code with the programs or
#the host side: its own ds codec, null hunt, parity, escape and credit
#rules, the six states and their timers, nulls and fcts. it runs a clock at
#a time as an iss device, reading the chip's d and s off the pads and
#driving its own onto the chip's inputs. a receiver's front end in ps with
#a setup and hold window, for the margin schmoo, is Window

import bisect
import random

RESET_CLK = 384      #6.4 us at 60 mhz
WAIT_CLK = 768       #12.8 us
DISC_CLK = 51        #850 ns
CODES = {"fct": (0, 0), "eop": (0, 1), "eep": (1, 0), "esc": (1, 1)}
NAMES = {v: k for k, v in CODES.items()}


class Rx:
    #ds decoder: a bit on each change of d xor s. hunts for the first null
    #bit by bit, then frames characters from it
    def __init__(self):
        self.reset()

    def reset(self):
        self.on = False
        self.prev = None
        self.first = False
        self.last_edge = 0
        self.got_null = False
        self.bits = []
        self.hunt = []
        self.prev_body = [0, 0]
        self.esc = False

    def clock(self, n, d, s):
        #gives a list of events: ("null",), ("fct",), ("n", c), ("time", c),
        #("error", why)
        if not self.on:
            return []
        x = d ^ s
        if self.prev is None:
            self.prev = x
            return []
        ev = []
        if x != self.prev:
            self.prev = x
            self.first = True
            self.last_edge = n
            ev += self._bit(d)
        elif self.first and n - self.last_edge > DISC_CLK:
            ev.append(("error", "disconnect"))
        return ev

    def _bit(self, b):
        if not self.got_null:
            self.hunt = (self.hunt + [b])[-7:]
            if self.hunt == [1, 1, 1, 0, 1, 0, 0]:
                self.got_null = True
                self.prev_body = [0, 0]
                self.bits = []
                return [("null",)]
            return []
        self.bits.append(b)
        if len(self.bits) < 2:
            return []
        p, f = self.bits[0], self.bits[1]
        if len(self.bits) < (4 if f else 10):
            return []
        body = self.bits[2:]
        self.bits = []
        ok = (sum(self.prev_body) + p + f) % 2 == 1
        self.prev_body = body
        if not ok:
            return [("error", "parity")]
        if f:
            c = NAMES[tuple(body)]
            if self.esc:
                self.esc = False
                return [("null",)] if c == "fct" else [("error", "escape")]
            if c == "esc":
                self.esc = True
                return []
            return [("fct",)] if c == "fct" else [("n", c)]
        v = sum(bb << i for i, bb in enumerate(body))
        if self.esc:
            self.esc = False
            return [("time", v)]
        return [("n", v)]


class Tx:
    #ds encoder, a character at a time, odd parity running from the reset
    def __init__(self, bit):
        self.bit = bit
        self.reset(0)

    def reset(self, n):
        self.d = self.s = 0
        self.prev_body = [0, 0]
        self.pending = []
        self.t = float(n)
        self.on = False

    def busy(self):
        return bool(self.pending)

    def send(self, c, bad=False):
        f = int(isinstance(c, str))
        body = list(CODES[c]) if f else [(c >> i) & 1 for i in range(8)]
        p = (1 + sum(self.prev_body) + f + int(bad)) % 2
        self.prev_body = body
        self.pending += [p, f] + body

    def clock(self, n):
        if self.on and self.pending and n >= self.t:
            b = self.pending.pop(0)
            if b != self.d:
                self.d = b
            else:
                self.s ^= 1
            self.t += self.bit
        return self.d, self.s


class SpwRef:
    #tx and rx are (data, strobe) pin pairs: tx onto the chip's inputs, rx
    #off the chip's outputs. start is the clock it comes out of reset
    def __init__(self, tx=(0, 1), rx=(4, 5), bit=6.0, start=0, rx_space=56):
        self.txp, self.rxp = tx, rx
        self.rx = Rx()
        self.tx = Tx(bit)
        self.start = start
        self.state = "Off"
        self.since = 0
        self.log = []          #(clock, state)
        self.errors = []       #(clock, why)
        self.got = []          #what came in, in run
        self.queue = []        #n-chars to send
        self.rx_space = rx_space
        self.link_start = True
        self.cut = None        #freeze d and s from this clock: a broken cable
        self.bad_next = False  #send the next n-char with its parity wrong
        self.extra_fcts = 0    #fcts to send that no buffer stands behind
        self.hold_fcts = False #grant nothing more in run
        self.no_fcts = False   #never send an fct: the other end's connecting times out
        self.inject = []       #characters to send as they are, in run

    def go(self, n, state):
        self.state, self.since = state, n
        self.log.append((n, state))
        if state == "ErrorReset":
            self.rx.reset()
            self.tx.reset(n)
            self.tx_credit = 0
            self.rx_out = 0
            self.fct_due = 0
            self.nulls = 0
        elif state == "ErrorWait":
            self.rx.on = True
        elif state == "Started":
            self.tx.on = True
            self.tx.t = float(n)
            self.nulls = 0   #connecting waits for one null out
        elif state == "Connecting":
            self.fct_due = min(7, self.rx_space // 8)

    def error(self, n, why):
        self.errors.append((n, why, self.state))
        self.go(n, "ErrorReset")

    def drive(self, n, pad):
        if n < self.start:
            return self._out(0, 0)
        if self.state == "Off":
            self.go(n, "ErrorReset")
        d, s = (pad >> self.rxp[0]) & 1, (pad >> self.rxp[1]) & 1
        for ev in self.rx.clock(n, d, s):
            self._event(n, ev)
            if self.state == "ErrorReset" and self.since == n:
                break
        self._step(n)
        if self.cut is not None and n >= self.cut:
            return self._out(self.tx.d, self.tx.s)
        return self._out(*self.tx.clock(n))

    def _out(self, d, s):
        m = (1 << self.txp[0]) | (1 << self.txp[1])
        return m, (d << self.txp[0]) | (s << self.txp[1])

    def _event(self, n, ev):
        st = self.state
        kind = ev[0]
        if kind == "error":
            if st != "ErrorReset":
                self.error(n, ev[1])
        elif kind == "fct":
            if st == "Connecting":
                self.tx_credit = 8
                self.go(n, "Run")
            elif st == "Run":
                self.tx_credit += 8
                if self.tx_credit > 56:
                    self.error(n, "credit")
            elif st != "ErrorReset":
                self.error(n, "fct in " + st)
        elif kind in ("n", "time"):
            if st != "Run":
                if st != "ErrorReset":
                    self.error(n, kind + " in " + st)
            elif kind == "n":
                if self.rx_out == 0:
                    self.error(n, "rx credit")
                    return
                self.rx_out -= 1
                self.got.append(ev[1])
            else:
                self.got.append(("time", ev[1]))

    def _step(self, n):
        st, age = self.state, n - self.since
        if st == "ErrorReset" and age >= RESET_CLK:
            self.go(n, "ErrorWait")
        elif st == "ErrorWait" and age >= WAIT_CLK:
            self.go(n, "Ready")
        elif st == "Ready" and self.link_start:
            self.go(n, "Started")
        elif st == "Started":
            if self.rx.got_null and self.nulls:
                self.go(n, "Connecting")
            elif age >= WAIT_CLK:
                self.error(n, "started timeout")
        elif st == "Connecting" and age >= WAIT_CLK:
            self.error(n, "connecting timeout")
        if self.state in ("Started", "Connecting", "Run") and not self.tx.busy():
            self._next()

    def _next(self):
        #what goes next: an fct when a buffer stands behind it, an n-char
        #with credit, else a null
        st = self.state
        if st == "Run" and self.inject:
            self.tx.send(self.inject.pop(0))
            return
        if self.no_fcts:
            self.fct_due = 0
            self.hold_fcts = True
        if st in ("Connecting", "Run") and self.extra_fcts:
            self.extra_fcts -= 1
            self.tx.send("fct")
            return
        if st == "Run" and not self.hold_fcts and self.rx_out + 8 <= self.rx_space:
            self.fct_due = max(self.fct_due, 1)
        if st in ("Connecting", "Run") and self.fct_due and self.rx_out + 8 <= self.rx_space:
            self.fct_due -= 1
            self.rx_out += 8
            self.tx.send("fct")
            return
        if st == "Run" and self.queue and isinstance(self.queue[0], tuple):
            self.tx.send("esc")       #a time code needs no credit
            self.tx.send(self.queue.pop(0)[1])
            return
        if st == "Run" and self.queue and self.tx_credit:
            self.tx_credit -= 1
            self.tx.send(self.queue.pop(0), self.bad_next)
            self.bad_next = False
            return
        self.tx.send("esc")
        self.tx.send("fct")
        self.nulls += 1


class Window:
    #a ds receiver's front end in ps, for margin tests. its clock is d xor s,
    #clk_ps late inside, and a flop takes d on each clock edge, d having to
    #be steady from setup_ps before it to hold_ps after. d moving inside that
    #is taken as an error, as the flop could go either way. every edge
    #arrives with jitter_ps rms on it
    def __init__(self, setup_ps, hold_ps, clk_ps, jitter_ps=0.0, seed=1):
        self.setup, self.hold, self.clk = setup_ps, hold_ps, clk_ps
        self.jitter = jitter_ps
        self.rng = random.Random(seed)

    def bits(self, d, s):
        #d and s as [(ps, level)], both low before: a bit for each clock
        #edge, None where d moved inside the window
        g = lambda e: [(t + self.rng.gauss(0, self.jitter), lvl) for t, lvl in e]
        d, s = g(d), g(s)
        dt = [t for t, _ in d]
        out, x, lv = [], 0, [0, 0]
        for t, k, lvl in sorted([(t, 0, lvl) for t, lvl in d] + [(t, 1, lvl) for t, lvl in s]):
            lv[k] = lvl
            if lv[0] ^ lv[1] == x:
                continue
            x ^= 1
            clk = t + self.clk
            i = bisect.bisect_right(dt, clk + self.hold)
            if i > bisect.bisect_left(dt, clk - self.setup):
                out.append(None)
            else:
                out.append(d[i - 1][1] if i else 0)
        return out
