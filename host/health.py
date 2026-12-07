"""silicon health and dose from delays the chip already has.

the ring oscillator, the three tdc delay lines and the dtc all slow down
when the die is hot, old or dosed, by about the same fraction. the 16 bit
seu count sits beside them.

a snapshot reads all of them. drift gives the fractional change of each
against a baseline, one delay drift figure, whether they moved together,
and upsets an hour. dose is drift over k.

k, the fractional drift per krad(si), has to be measured for each chip in
a beam or a co-60 run. it is not a constant of the design and there is no
default here. without it only drift is reported, and no krad number is
made up. tempco, drift per kelvin, may be given to take temperature out.
runs under cpython and micropython, no numpy.
"""

try:
    import time as _time
except Exception:
    _time = None
from tdc_cal import TdcCal, collect
from dtc_cal import burst, circ_mean, measure as dtc_measure

TIME_BASE = 0x8020
CAL = TIME_BASE + 12
SEL = TIME_BASE + 13
DTC = TIME_BASE + 15
TMR = 0x8018
RING = 31
GAP = 32


def _mean(xs):
    #mean of a list, 0.0 when empty
    return sum(xs) / len(xs) if xs else 0.0


class Health:
    def __init__(self, chip, clock_hz=60000000, k=None, tempco=None,
                 ncodes=1000, nburst=8):
        #chip is a Pemu with read/write, or an iss Chip with host_read and
        #host_write. k is fractional drift per krad(si) from a beam or co-60
        #run, none means drift only. tempco is fractional drift per kelvin,
        #none means no correction. ncodes ring edges a table, nburst edges a
        #dtc burst
        self.chip = chip
        self.clock_hz = clock_hz
        self.period_ps = 1e12 / clock_hz
        self.k = k
        self.tempco = tempco
        self.ncodes = ncodes
        self.nburst = nburst
        self.base = None
        self.last = None
        self.thresh = 0.02   #spread past this and the measures disagree
        if hasattr(chip, "read") and hasattr(chip, "write"):
            self.read = chip.read
            self.write = chip.write
            self.model = None
        elif hasattr(chip, "host_read") and hasattr(chip, "host_write"):
            self.model = chip
            self.read = self._mread
            self.write = self._mwrite
        else:
            raise ValueError("chip needs read/write or host_read/host_write")
        self._is_model = hasattr(chip, "n") and hasattr(chip, "fault")
        if self._is_model and chip.ring_ps is None:
            #the rtl's ring starts when a channel picks it; the model needs
            #a time for it, any phase will do
            chip.ring_ps = 0

    def _mread(self, addr, n):
        #host reads on the model, clocks passing as over spi
        self.model.run(GAP)
        return [self.model.host_read(addr + i) for i in range(n)]

    def _mwrite(self, addr, words):
        #host writes on the model, landing with the clock's end
        for i, w in enumerate(words):
            self.model.host_write(addr + i, w)
            self.model.step()
        if addr in (SEL, DTC):
            #a new mux has no old level: without this the model sees an
            #edge with no time behind it
            self.model.tdc_snap0 = [None, None, None]
        self.model.run(GAP)

    def _now(self):
        #seconds: model clocks, or the host's clock
        if hasattr(self.chip, "n"):
            return self.chip.n / self.clock_hz
        if _time is not None:
            try:
                return _time.time()
            except Exception:
                return 0.0
        return 0.0

    def _pair(self, ch):
        #one channel's hit count and its last stamp, in clocks
        w = self.read(TIME_BASE + 4 * ch, 4)
        return w[3], (w[0] | (w[1] << 16)) / 256.0

    def _ring_gap(self, ch=0, tries=400):
        #clocks between two divider edges on a ring channel. the divider's
        #last flop toggles every 16 ring periods, 32 half periods (iss _src,
        #test_lockstep ring_into_ch0_and_ch2), so 32 * half = gap * clock.
        #the hit count says how many edges went by, for slow polling
        h0, _ = self._pair(ch)
        for _ in range(tries):
            h1, s1 = self._pair(ch)
            if h1 != h0:
                break
        for _ in range(tries):
            h2, s2 = self._pair(ch)
            if h2 != h1:
                break
        else:
            h2, s2 = h1, s1
        d = (round(s2 * 256) - round(s1 * 256)) & 0xFFFFFFFF
        if d >> 31:
            d -= 1 << 32
        d = d / 256.0
        n = (h2 - h1) & 0xFFFF
        if n < 1:
            n = 1
        if d <= 0:
            d += 1 << 24
        return d / n

    def _ring_codes(self, ch, n):
        #n ring codes off one channel, rising and falling together
        r, f = collect(self.read, n, ch)
        return [int(c) for c in r] + [int(c) for c in f]

    def _tap_mean(self, codes, tc=None):
        #mean tap in ps from a channel's ring codes, the code widths being
        #the taps' share of the edges
        tc = tc or TdcCal(codes, clock_hz=self.clock_hz)
        w = tc.width
        m = sum(w[1:tc.top]) / max(1, tc.top - 1)
        return m * self.period_ps, tc

    def snapshot(self, temp_c=None):
        #everything once: cal, ring period, three tap means, seven dtc
        #weights and code 127's delay, seu and fault. the pin picks go back
        t = self._now()
        sel13 = self.read(SEL, 1)[0]
        cfg15 = self.read(DTC, 1)[0]
        dtc_code = cfg15 & 0x7F
        #channel 1 on the ring, its top is the taps a clock
        self.write(SEL, [(sel13 & 0x1F00) | RING])
        codes1 = self._ring_codes(1, self.ncodes)
        tc1 = TdcCal(codes1, clock_hz=self.clock_hz)
        cal = tc1.top
        #the channels scale by 2^16 / cal, so keep cal with the codes just
        #read, as the ring would have left it
        self.write(CAL, [cal & 0xFF])
        #ring period from the divider, channel 0 on the ring (0x802f 9:8)
        self.write(DTC, [dtc_code | (1 << 8)])
        gap = self._ring_gap(0)
        ring_ps = gap * self.period_ps / 16.0
        #the three lines, each on the ring
        taps = []
        for ch in range(3):
            if ch == 0:
                codes = self._ring_codes(0, self.ncodes)
                m, _ = self._tap_mean(codes)
            elif ch == 1:
                m, _ = self._tap_mean(codes1, tc1)
            else:
                self.write(SEL, [(sel13 & 0x1F) | (RING << 8)])
                codes = self._ring_codes(2, self.ncodes)
                m, _ = self._tap_mean(codes)
            taps.append(m)
        #the dtc through the loop back on channel 1
        ps1 = lambda code, rise: tc1.ps(code)
        cal7 = dtc_measure(self.read, self.write, self.nburst, ps1,
                           clock_hz=self.clock_hz)
        #code 127 in one burst: the stages' sum, one tap of error not one
        #a stage, so the dtc drift is as clean as a line's
        d = circ_mean(burst(self.read, self.write, 127, self.nburst, ps1,
                            self.clock_hz), self.period_ps)
        dtc_full = (d - cal7.base) % self.period_ps
        n = round((sum(cal7.w) - dtc_full) / self.period_ps)
        dtc_full += n * self.period_ps
        if self._is_model:
            seu, fault = self.chip.seu, self.chip.fault
        else:
            st = self.read(TMR, 3)
            fault, seu = (st[0] >> 4) & 7, st[2]
        #picks back, cal kept, the pulse bit never written
        self.write(SEL, [sel13])
        self.write(DTC, [cfg15 & 0x7FFF])
        snap = {"time": t, "cal": cal, "ring_ps": ring_ps, "tap_ps": taps,
                "dtc_w": list(cal7.w), "dtc_base": cal7.base,
                "dtc_full": dtc_full, "seu": seu, "fault": fault,
                "temp_c": temp_c}
        self.last = snap
        if self.base is None:
            self.set_base(snap)
        return snap

    def set_base(self, snap):
        #keep a snapshot as the baseline, lists copied
        self.base = dict(snap)
        self.base["tap_ps"] = list(snap["tap_ps"])
        self.base["dtc_w"] = list(snap["dtc_w"])
        return self.base

    def drift(self, snap=None, temp_c=None):
        #fractional change of each delay against the baseline, their mean
        #as one drift, their spread as the consistency check, upsets a
        #hour, and dose if k is set
        s = snap if snap is not None else self.last
        b = self.base
        if s is None or b is None:
            raise ValueError("need a baseline and a snapshot")
        out = {}
        br = b["ring_ps"]
        out["d_ring"] = (s["ring_ps"] - br) / br if br else 0.0
        out["d_tap"] = [(c - a) / a if a else 0.0
                        for a, c in zip(b["tap_ps"], s["tap_ps"])]
        out["d_dtc"] = [(c - a) / a if a else 0.0
                        for a, c in zip(b["dtc_w"], s["dtc_w"])]
        fb, fc = b["dtc_full"], s["dtc_full"]
        out["d_dtc_full"] = (fc - fb) / fb if fb else 0.0
        #one figure from the ring, the three lines and the dtc. dose and
        #heat move them all the same way, so one alone is a fault
        parts = [out["d_ring"]] + out["d_tap"] + [out["d_dtc_full"]]
        out["drift"] = _mean(parts)
        out["spread"] = max(parts) - min(parts)
        out["consistent"] = out["spread"] <= self.thresh
        ds = s["seu"] - b["seu"]
        if ds < 0:
            ds = s["seu"]     #a reset cleared it
        out["seu_delta"] = ds
        dt = s["time"] - b["time"]
        out["seu_rate"] = ds * 3600.0 / dt if dt > 0 else 0.0
        raw = out["drift"]
        tc = temp_c if temp_c is not None else s.get("temp_c")
        t0 = b.get("temp_c")
        if self.tempco is not None and tc is not None and t0 is not None:
            raw = raw - self.tempco * (tc - t0)
        out["drift_corr"] = raw
        out["dose_krad"] = raw / self.k if self.k else None
        return out

    def dose(self, d=None):
        #krad over the baseline, none without k
        d = d if d is not None else self.drift()
        return d["dose_krad"]

    def telemetry(self, snap=None, d=None):
        #one line for a beacon
        s = snap if snap is not None else self.last
        if s is None:
            return "HLTH none"
        if d is None and self.base is not None:
            d = self.drift(s)
        taps = s["tap_ps"]
        head = "HLTH cal=%d ring=%.0f tap=%.0f/%.0f/%.0f dtc=%.0f" % (
            s["cal"], s["ring_ps"], taps[0], taps[1], taps[2],
            s["dtc_full"])
        if d is None:
            return head + " seu=%d f=%d" % (s["seu"], s["fault"])
        dose = d["dose_krad"]
        return head + " drift=%+.2f%% ok=%d dose=%s seu=%d f=%d" % (
            d["drift"] * 100.0, 1 if d["consistent"] else 0,
            "%.1f" % dose if dose is not None else "-", s["seu"], s["fault"])
