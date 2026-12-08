#one autonomous fdir loop over a tmr program and the time unit
#runs under cpython and micropython, no numpy
#tick(now) does fault scrub, latch scrub and calibration on schedule
try:
    import time as _time
except Exception:
    _time = None
try:
    from health import Health
except Exception:
    Health = None
try:
    from pemu import ENG_BASE, ENGINES, TMR, RESYNC, LOCK, TIME_BASE, cfg_regs, DEFAULTS
except Exception:
    ENG_BASE = 0x8100
    ENGINES = 3
    TMR = 0x8018
    RESYNC = 0x8019
    LOCK = 0x801b
    TIME_BASE = 0x8020
    cfg_regs = None
    DEFAULTS = {}

CAL = TIME_BASE + 12


class Supervisor:
    def __init__(self, chip, words, config=None, scrub_every=20, cal_every=50,
                 tick_clocks=200, ncodes=200, nburst=2, max_step=0.05,
                 persist_window=10, persist_count=3, clock_hz=60000000):
        #chip is a Pemu or an iss Chip, words the program image, config its dict
        self.chip = chip
        self.words = list(words)
        self.config = dict(config or {})
        self.scrub_every = scrub_every
        self.cal_every = cal_every
        self.tick_clocks = tick_clocks
        self.ncodes = ncodes
        self.nburst = nburst
        self.max_step = max_step
        self.persist_window = persist_window
        self.persist_count = persist_count
        self.clock_hz = clock_hz
        self.ticks = 0
        self.scrubs = 0
        self.mismatches = 0
        self.cal_rejects = 0
        self.mode = "tmr"
        self.plain_engine = None
        self.hard = 0
        self.history = []
        self.channels = [0, 1, 2]
        self.chan_bad = [0, 0, 0]
        self.chan_flag = None
        self.drift = 0.0
        self.consistent = True
        self.seu_rate = 0.0
        self.now = 0.0
        #model when it has n and fault like iss Chip
        self._is_model = hasattr(chip, "n") and hasattr(chip, "fault")
        self.health = None
        if Health is not None:
            try:
                self.health = Health(chip, ncodes=ncodes, nburst=nburst,
                                     clock_hz=clock_hz)
            except Exception:
                self.health = None
        self.base = None
        self.last_good = None

    def _now(self):
        #seconds from model clocks or host clock
        if hasattr(self.chip, "n"):
            try:
                return self.chip.n / self.clock_hz
            except Exception:
                return float(self.ticks)
        if _time is not None:
            try:
                return _time.time()
            except Exception:
                pass
        return float(self.ticks)

    def _fault_seu(self):
        #fault bits and upset count from either backend
        if self._is_model:
            return int(self.chip.fault) & 7, int(self.chip.seu)
        try:
            st = self.chip.tmr_status()
            return int(st.get("fault", 0)) & 7, int(st.get("seu", 0))
        except Exception:
            return 0, 0

    def _stop(self):
        #stop all engines before latch writes
        if self._is_model:
            for e in self.chip.eng:
                e.enabled = False
        else:
            try:
                self.chip.stop()
            except Exception:
                pass

    def _unlock(self):
        #two key sequence at 0x801b, no-op on the model
        if self._is_model:
            return
        try:
            self.chip.unlock()
        except Exception:
            try:
                self.chip.write(LOCK, [0xA5, 0x5A], 0x40)
            except Exception:
                pass

    def _resync(self, pc=0):
        #restart all three together, clear fault
        if self._is_model:
            if self.mode == "plain" and self.plain_engine is not None:
                e = self.plain_engine
                for k, eng in enumerate(self.chip.eng):
                    eng.enabled = (k == e)
                try:
                    self.chip.fault = 0
                except Exception:
                    pass
                return
            try:
                for e in self.chip.eng:
                    e.enabled = True
                self.chip.resync(pc, run=True)
                self.chip.run(2)
            except Exception:
                pass
            return
        try:
            if self.mode == "plain" and self.plain_engine is not None:
                e = self.plain_engine
                try:
                    self.chip.stop()
                except Exception:
                    pass
                try:
                    self.chip.write(TMR, [0])
                except Exception:
                    pass
                try:
                    self.chip.start(1 << e)
                except Exception:
                    pass
                return
            self.chip.resync(pc)
        except Exception:
            pass

    def _banks(self, e):
        #program words with bank rotation for pairs
        out = []
        for i in range(len(self.words)):
            b = (e + i // 32) % ENGINES
            if self._is_model:
                try:
                    out.append(self.chip.mem[b][i % 32])
                except Exception:
                    out.append(0)
            else:
                out.append(None)
        return out

    def _read_program(self, e):
        #one bank back as words, padded to 32 with cleared latches
        if self._is_model:
            out = []
            for i in range(32):
                b = (e + i // 32) % ENGINES
                out.append(self.chip.mem[b][i % 32])
            return out
        got = []
        for off in range(0, 32, 32):
            m = min(32, 32 - off)
            b = (e + off // 32) % ENGINES
            try:
                got += list(self.chip.read(64 * b + off % 32, m))
            except Exception:
                got += [None] * m
        return got

    def _write_program(self, e):
        #rewrite one bank from the stored image, rest cleared
        if self._is_model:
            for i in range(32):
                b = (e + i // 32) % ENGINES
                w = self.words[i] if i < len(self.words) else 0
                self.chip.mem[b][i % 32] = w
            return
        full = list(self.words) + [0] * (32 - len(self.words)) if len(self.words) < 32 else list(self.words)
        for off in range(0, 32, 32):
            m = min(32, 32 - off)
            b = (e + off // 32) % ENGINES
            try:
                self.chip.write(64 * b + off % 32, list(full[off:off + m]))
            except Exception:
                pass

    def _expected_regs(self):
        #expected host register values for the stored config
        if cfg_regs is None:
            return {}
        try:
            c = dict(DEFAULTS)
            c.update(self.config)
            return cfg_regs(c)
        except Exception:
            return {}

    def _read_cfg(self, e):
        #one engine config back as register values
        if self._is_model:
            return dict(self.chip.eng[e].cfg)
        regs = self._expected_regs()
        out = {}
        base = ENG_BASE + 0x20 * e
        for k in regs:
            try:
                out[k] = self.chip.read(base + k, 1)[0]
            except Exception:
                out[k] = None
        return out

    def _write_cfg(self, e):
        #rewrite one engine config from the stored image
        if self._is_model:
            for k, v in self.config.items():
                try:
                    self.chip.eng[e].cfg[k] = v
                except Exception:
                    pass
            return
        regs = self._expected_regs()
        if not regs:
            return
        base = ENG_BASE + 0x20 * e
        try:
            self.chip.write(base + 1, [regs[k] for k in range(1, 8)])
        except Exception:
            pass
        try:
            self.chip.write(base + 13, [regs[k] for k in range(13, 17)])
        except Exception:
            pass

    def _verify_bank(self, e):
        #mismatched words and config fields against the image
        bad = 0
        try:
            got = self._read_program(e)
            for i in range(32):
                want = self.words[i] if i < len(self.words) else 0
                if got[i] != want:
                    bad += 1
        except Exception:
            bad += 1
        try:
            if self._is_model:
                cur = self.chip.eng[e].cfg
                for k, v in self.config.items():
                    if cur.get(k) != v:
                        bad += 1
            else:
                exp = self._expected_regs()
                cur = self._read_cfg(e)
                for k, v in exp.items():
                    if cur.get(k) != v:
                        bad += 1
        except Exception:
            bad += 1
        return bad

    def _note_fault(self, fault):
        #track repeats of the same engine for the hard fault call
        self.history.append((self.ticks, fault))
        while self.history and self.ticks - self.history[0][0] > self.persist_window:
            self.history.pop(0)
        for e in range(ENGINES):
            bit = 1 << e
            if not fault & bit:
                continue
            n = sum(1 for _, f in self.history if f & bit)
            if n >= self.persist_count and not self.hard & bit:
                self.hard |= bit
                self._to_plain(fault)
                break

    def _to_plain(self, fault):
        #fall back to one healthy engine, flag it
        healthy = None
        for e in range(ENGINES):
            if not fault & (1 << e) or not self.hard & (1 << e):
                if not self.hard & (1 << e):
                    healthy = e
                    break
        if healthy is None:
            for e in range(ENGINES):
                if not fault & (1 << e):
                    healthy = e
                    break
        if healthy is None:
            healthy = 0
        self.mode = "plain"
        self.plain_engine = healthy
        self._resync()

    def _scrub_fault(self, fault):
        #stop, unlock, rewrite named banks, verify, resync
        if fault & ~self.hard == 0 and self.hard:
            return 0
        self._note_fault(fault)
        #if it just went hard, plain restart already ran
        if self.mode == "plain":
            return 0
        todo = [e for e in range(ENGINES) if fault & (1 << e)]
        if not todo:
            return 0
        self._stop()
        self._unlock()
        bad = 0
        for e in todo:
            #rewrite that bank and its config from the image
            try:
                self._write_program(e)
            except Exception:
                pass
            try:
                self._write_cfg(e)
            except Exception:
                pass
            try:
                bad += self._verify_bank(e)
            except Exception:
                bad += 1
        self.mismatches += bad
        self.scrubs += 1
        try:
            self._resync(0)
        except Exception:
            pass
        return bad

    def _latch_scrub(self):
        #read back all latches, rewrite any difference under the lock
        if self.mode == "plain" and self.plain_engine is not None:
            engines = [self.plain_engine]
        else:
            engines = list(range(ENGINES))
        need = []
        for e in engines:
            try:
                if self._verify_bank(e):
                    need.append(e)
            except Exception:
                need.append(e)
        if not need:
            return 0
        self._stop()
        self._unlock()
        bad = 0
        for e in need:
            try:
                self._write_program(e)
            except Exception:
                pass
            try:
                self._write_cfg(e)
            except Exception:
                pass
            try:
                bad += self._verify_bank(e)
            except Exception:
                bad += 1
        self.mismatches += bad
        self.scrubs += 1
        try:
            self._resync(0)
        except Exception:
            pass
        return bad

    def _cal_step(self):
        #periodic tdc ring and dtc weights, reject jumps, split drift
        if self.health is None:
            return
        try:
            snap = self.health.snapshot()
        except Exception:
            return
        if self.base is None:
            try:
                self.base = dict(snap)
                self.base["tap_ps"] = list(snap["tap_ps"])
                self.base["dtc_w"] = list(snap["dtc_w"])
            except Exception:
                pass
            self.last_good = snap
            try:
                d = self.health.drift(snap)
                self.drift = d.get("drift", 0.0)
                self.consistent = d.get("consistent", True)
                self.seu_rate = d.get("seu_rate", 0.0)
            except Exception:
                pass
            return
        #jump check on robust figures, one line alone is a fault not a reject
        try:
            lg = self.last_good
            moves = []
            if lg and lg.get("cal"):
                moves.append(abs(snap["cal"] - lg["cal"]) / max(1, lg["cal"]))
            taps = []
            for a, b in zip(snap.get("tap_ps", []), lg.get("tap_ps", [])):
                if b:
                    taps.append(abs(a - b) / abs(b))
            if taps:
                mean = sum(taps) / len(taps)
                moves.append(mean)
            for a, b in [(snap.get("dtc_full", 0), lg.get("dtc_full", 0))]:
                if b:
                    moves.append(abs(a - b) / abs(b))
            single = taps and max(taps) - min(taps) > 0.02
            if moves and max(moves) > self.max_step and not single:
                self.cal_rejects += 1
                #keep the last good cal on the chip
                try:
                    if self._is_model:
                        self.chip.cal = int(lg["cal"]) & 0xFF
                    else:
                        self.chip.write(CAL, [int(lg["cal"]) & 0xFF])
                except Exception:
                    pass
                return
        except Exception:
            pass
        self.last_good = snap
        try:
            d = self.health.drift(snap)
        except Exception:
            return
        try:
            self.drift = d.get("drift", self.drift)
            self.consistent = d.get("consistent", True)
            self.seu_rate = d.get("seu_rate", 0.0)
        except Exception:
            pass
        #one channel alone moving is a fault, all together is drift
        try:
            if not self.consistent:
                ts = d.get("d_tap", [0, 0, 0])
                #outlier is the tap farthest from the median
                order = sorted(ts)
                med = order[len(order) // 2]
                k = max(range(len(ts)), key=lambda i: abs(ts[i] - med))
                self.chan_flag = k
                for i in range(len(self.chan_bad)):
                    self.chan_bad[i] = self.chan_bad[i] + 1 if i == k else 0
                if self.chan_bad[k] >= 2 and k in self.channels:
                    self.channels.remove(k)
            else:
                self.chan_flag = None
                self.chan_bad = [0 for _ in self.chan_bad]
        except Exception:
            pass

    def telemetry(self):
        #one compact record a tick
        try:
            fault, seu = self._fault_seu()
        except Exception:
            fault, seu = 0, 0
        return dict(tick=self.ticks, mode=self.mode, fault=fault, seu=seu,
                    scrubs=self.scrubs, mismatches=self.mismatches,
                    upsets_hour=self.seu_rate, drift=self.drift,
                    consistent=self.consistent, channels=list(self.channels),
                    chan_flag=self.chan_flag, hard=self.hard,
                    plain=self.plain_engine, cal_rejects=self.cal_rejects,
                    time=self.now)

    def telemetry_line(self):
        #one line for a log
        t = self.telemetry()
        ch = "".join(str(c) for c in t["channels"])
        return "SUP tick=%d mode=%s f=%d seu=%d scrubs=%d mis=%d uph=%.1f drift=%+.2f%% ok=%d ch=%s hard=%d" % (
            t["tick"], t["mode"], t["fault"], t["seu"], t["scrubs"],
            t["mismatches"], t["upsets_hour"], t["drift"] * 100.0,
            1 if t["consistent"] else 0, ch if ch else "-", t["hard"])

    def tick(self, now=None):
        #one autonomous step: run, scrub faults, scrub latches, calibrate
        self.ticks += 1
        self.now = self._now() if now is None else now
        if self.tick_clocks and self._is_model:
            try:
                self.chip.run(int(self.tick_clocks))
            except Exception:
                pass
        try:
            fault, _ = self._fault_seu()
        except Exception:
            fault = 0
        #fault first, uo[1] is this bit on silicon
        if fault and self.mode == "tmr":
            #persistent check keeps us from looping forever
            if not (self.hard and fault & self.hard == fault):
                try:
                    self._scrub_fault(fault)
                except Exception:
                    pass
            elif self.hard:
                #already hard, fall back once more if still tmr
                try:
                    if self.mode == "tmr":
                        self._to_plain(fault)
                except Exception:
                    pass
        #periodic latch scrub sees what the vote cannot
        if self.scrub_every and self.ticks % self.scrub_every == 0:
            try:
                self._latch_scrub()
            except Exception:
                pass
        #periodic calibration tracks drift and flags one channel
        if self.cal_every and self.ticks % self.cal_every == 0:
            try:
                self._cal_step()
            except Exception:
                pass
        #seu rate from health when no cal ran this tick
        return self.telemetry()
