#the chip's clock against gps, from pps stamps on tdc channel 0
#(programs/pps_stamp). runs under cpython and micropython.
#
#a stamp is 24.8 clocks and wraps every 2^24 clocks, 0.28 s at 60 mhz, and
#the host cannot read the 48 bit timebase. so each stamp is unwrapped
#against where the host expects it, the last pulse's count plus the
#seconds since at the nominal rate, which is right while the guess is
#within 2^23 clocks, 0.14 s: a crystal under 14% off, and with a pulse
#missed now and then too as long as the host knows the seconds between,
#from the receiver's time messages or channel 0's hit count, two a pulse.
#
#each pulse marks a utc second, which the receiver's time message names,
#and comes qerr seconds late, its sawtooth (from its timepulse message;
#mind the receiver's sign). the counts are fitted against utc by least
#squares, offset, rate and drift, over a window centred on the time asked
#about, which averages the pulses' jitter and follows a crystal warming
#up. the fit gives the rate in clocks a utc second, which scales a
#frequency, and the map between counts and utc, which dates a stamp

WRAP = 1 << 24


def wrap24(d):
    #a difference of counts to within half a wrap, in clocks
    d %= WRAP
    return d - WRAP if d >= WRAP / 2 else d


class Discipline:
    def __init__(self, clock_hz=60e6, half=30.0):
        self.f0 = clock_hz
        self.half = half   #window either side, s
        self.utc = []
        self.cnt = []      #clocks since the first pulse less f0 times utc since
        self.raw0 = None   #the first pulse's stamp in clocks, mod 2^24
        self.n = None      #its count, for the next unwrap

    def add(self, stamp, utc, qerr=0.0):
        #a pulse's 24.8 stamp, the utc second it marks and the receiver's
        #qerr for it, s late
        u = utc + qerr
        raw = stamp / 256
        if self.raw0 is None:
            self.raw0, self.u0, self.n = raw, u, 0.0
        else:
            guess = self.n + (u - self.utc[-1]) * self.f0
            self.n = guess + wrap24(raw - self.raw0 - guess)
        self.utc.append(u)
        self.cnt.append(self.n - (u - self.u0) * self.f0)

    def _fit(self, u):
        #a, b, c of cnt = a + b x + c x^2 with x = utc - u, over the window
        idx = [i for i, t in enumerate(self.utc) if abs(t - u) <= self.half]
        if len(idx) < 3:
            idx = sorted(range(len(self.utc)), key=lambda i: abs(self.utc[i] - u))[:3]
        s = [0.0] * 5
        r = [0.0] * 3
        for i in idx:
            x, p = self.utc[i] - u, 1.0
            for k in range(5):
                s[k] += p
                if k < 3:
                    r[k] += p * self.cnt[i]
                p *= x
        m = [[s[0], s[1], s[2], r[0]], [s[1], s[2], s[3], r[1]], [s[2], s[3], s[4], r[2]]]
        for i in range(3):
            for j in range(i + 1, 3):
                f = m[j][i] / m[i][i]
                for k in range(i, 4):
                    m[j][k] -= f * m[i][k]
        out = [0.0] * 3
        for i in (2, 1, 0):
            out[i] = (m[i][3] - sum(m[i][k] * out[k] for k in range(i + 1, 3))) / m[i][i]
        return out

    def rate(self, u):
        #clocks a utc second at utc u
        return self.f0 + self._fit(u)[1]

    def offset(self, u):
        #the clock's fractional frequency error at u, +25e-6 for 25 ppm fast
        return self.rate(u) / self.f0 - 1

    def count(self, u):
        #clocks since the first pulse at utc u
        return (u - self.u0) * self.f0 + self._fit(u)[0]

    def to_utc(self, n):
        #utc of a count, clocks since the first pulse
        u = self.u0 + n / self.f0
        for _ in range(3):
            a, b, _c = self._fit(u)
            u -= ((u - self.u0) * self.f0 + a - n) / (self.f0 + b)
        return u

    def unwrap(self, stamp, utc):
        #any 24.8 stamp as clocks since the first pulse, the host knowing
        #roughly when it was, within 0.14 s of utc
        guess = self.count(utc)
        return guess + wrap24(stamp / 256 - self.raw0 - guess)

    def stamp_utc(self, stamp, utc):
        #a stamp dated in utc
        return self.to_utc(self.unwrap(stamp, utc))

    def freq(self, cycles, t0, t1, utc):
        #a gate of freq_count in hz: cycles over its two stamps, at the
        #rate the chip ran around utc
        return cycles * self.rate(utc) / (((t1 - t0) & 0xFFFFFFFF) / 256)
