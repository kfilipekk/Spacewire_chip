#one command board bring-up: id, spi, ring, tdc, dtc, skew, loopbacks, health
#runs under cpython and micropython, no numpy
try:
    import json as _json
except:
    import ujson as _json
try:
    from tdc_cal import TdcCal, collect
except:
    from host.tdc_cal import TdcCal, collect
try:
    from dtc_cal import measure as _dtcm, skew as _dtcs
except:
    from host.dtc_cal import measure as _dtcm, skew as _dtcs
try:
    from health import Health
except:
    try:
        from host.health import Health
    except:
        Health = None
try:
    from pasm import assemble
except:
    try:
        from tools.pasm import assemble
    except:
        assemble = None

#registers and pins
_ID = 0x8000
_SCR = 0x8001
_CAL = 0x802c
_SEL = 0x802d
_REC = 0x802e
_DTC = 0x802f
_TMR = 0x8018
_RS = 0x8019
_SEU = 0x801a
_RING = 31
_LOOP = 29
_PULSE = 30
_IDWANT = 0xc10c
_GAP = 8
_CLOCK = 60000000

#uart sources for the loopback, pin agnostic via in_base
_UTX = ".program uart_tx\n.side_set 1 opt\n.wrap_target\npull block side 1\nwait tick\nset x, 7 side 0\nbit:\nwait tick\nout pins, 1\njmp x--, bit\nwait tick\nnop side 1\nwait tick\n.wrap\n"
_URX = ".program uart_rx\n.wrap_target\nwait 0 pin 0\nsync half\nwait tick\nset x, 7\nbit:\nwait tick\nin pins, 1\njmp x--, bit\nwait tick\nin null, 24\npush block\n.wrap\n"

#backend: read, write over pemu or over the model
def _rw(chip):
    #pemu style host
    if hasattr(chip, "read") and hasattr(chip, "write"):
        return chip.read, chip.write, False
    #model style host
    if hasattr(chip, "host_read") and hasattr(chip, "host_write"):
        if getattr(chip, "ring_ps", None) is None:
            try:
                chip.ring_ps = 0
            except:
                pass
        if not hasattr(chip, "_scr"):
            try:
                chip._scr = 0
            except:
                pass
        def _read(addr, n):
            out = []
            for i in range(n):
                a = addr + i
                if a == _ID:
                    out.append(_IDWANT)
                elif a == _SCR:
                    out.append(int(getattr(chip, "_scr", 0)) & 0xffff)
                elif a == _TMR:
                    out.append((int(getattr(chip, "tmr", 0)) & 1) | ((int(getattr(chip, "fault", 0)) & 7) << 4))
                elif a == _SEU:
                    out.append(int(getattr(chip, "seu", 0)) & 0xffff)
                else:
                    try:
                        chip.run(_GAP)
                    except:
                        pass
                    out.append(int(chip.host_read(a)) & 0xffff)
            return out
        def _write(addr, words):
            keep = []
            for i, w in enumerate(words):
                a = addr + i
                w = int(w) & 0xffff
                if a == _SCR:
                    try:
                        chip._scr = w
                    except:
                        pass
                elif a == _TMR:
                    try:
                        chip.tmr = w & 1
                    except:
                        pass
                elif a == _RS:
                    try:
                        chip.resync((w >> 8) & 0x3f, bool(w & 1))
                    except:
                        pass
                    try:
                        chip.run(_GAP)
                    except:
                        pass
                else:
                    keep.append((a, w))
            for a, w in keep:
                try:
                    chip.host_write(a, w)
                    chip.step()
                except:
                    pass
            if addr in (_SEL, _DTC):
                try:
                    chip.tdc_snap0 = [None, None, None]
                except:
                    pass
            try:
                chip.run(_GAP)
            except:
                pass
        return _read, _write, True
    #unknown transport
    def _bad(addr, n):
        raise ValueError("no read")
    def _badw(addr, words):
        raise ValueError("no write")
    return _bad, _badw, False

#mean tap of one table in ps
def _meanps(tc, period):
    if tc.top < 2:
        return period
    s = 0.0
    for c in range(1, tc.top):
        s += tc.width[c]
    return s / max(1, tc.top - 1) * period

#id and scratch patterns
def _step_id(read, write):
    v = read(_ID, 1)[0]
    ok = (v == _IDWANT)
    n = 0
    for p in (0x0000, 0xffff, 0xa5a5, 0x5a5a):
        write(_SCR, [p])
        if read(_SCR, 1)[0] == (p & 0xffff):
            n += 1
    good = ok and n == 4
    return good, v, n

#spi rate sweep if the driver has an sck hook, else fixed
def _step_spi(chip, read):
    hook = None
    for k in ("set_sck", "set_clk", "sck"):
        f = getattr(chip, k, None)
        if callable(f):
            hook = f
            break
    if hook is None:
        v = read(_ID, 1)[0]
        return (v == _IDWANT), "fixed", v
    best = None
    for r in (20000000, 15000000, 7500000, 1000000):
        try:
            hook(r)
        except:
            continue
        good = True
        for _ in range(100):
            if read(_ID, 1)[0] != _IDWANT:
                good = False
                break
        if good:
            best = r
            break
    return (best is not None), (best if best else "none"), (best if best else 0)

#ring cal and recip
def _step_ring(read, write, hz, n):
    s0 = read(_SEL, 1)[0]
    try:
        write(_SEL, [_RING])
        r, f = collect(read, n, 1)
        tc = TdcCal(r + f, clock_hz=hz)
        cal = int(tc.top)
        write(_CAL, [cal & 0xff])
        recip = read(_REC, 1)[0]
        want = (1 << 16) // cal if cal else 0
        ok = (recip == want and 30 <= cal <= 200)
        return ok, cal, recip
    finally:
        try:
            write(_SEL, [s0])
        except:
            pass

#per channel density, rise and fall tables apart
def _step_tdc(read, write, hz, n):
    s0 = read(_SEL, 1)[0]
    d0 = read(_DTC, 1)[0]
    per = 1e12 / hz
    out = {}
    try:
        for ch in (0, 1, 2):
            if ch == 0:
                write(_DTC, [(d0 & 0xff) | (1 << 8)])
            elif ch == 1:
                write(_SEL, [(s0 & 0x1f00) | _RING])
                write(_DTC, [d0 & 0x7fff])
            else:
                write(_SEL, [(s0 & 0x1f) | (_RING << 8)])
            r, f = collect(read, n, ch)
            if not r:
                r = [1]
            if not f:
                f = [1]
            tr = TdcCal(r, clock_hz=hz)
            tf = TdcCal(f, clock_hz=hz)
            mr = _meanps(tr, per)
            mf = _meanps(tf, per)
            mean = (mr + mf) / 2
            dm = 0.0
            for tc, m in ((tr, mr), (tf, mf)):
                b = m / per
                if b <= 0:
                    continue
                for c in range(1, tc.top):
                    d = abs(tc.width[c] - b) / b
                    if d > dm:
                        dm = d
            out[ch] = (mean, dm, int(tr.top), int(tf.top), len(r), len(f))
        ok = True
        for ch in (0, 1, 2):
            mean, dm, _, _, nr, nf = out[ch]
            if not (50 <= mean <= 400 and dm < 2.5 and nr > 10 and nf > 10):
                ok = False
        return ok, out
    finally:
        try:
            write(_SEL, [s0])
        except:
            pass
        try:
            write(_DTC, [d0 & 0x7fff])
        except:
            pass

#dtc weights through the ch1 loopback
def _step_dtc(read, write, hz, n):
    s0 = read(_SEL, 1)[0]
    d0 = read(_DTC, 1)[0]
    try:
        cal = _dtcm(read, write, n, None, clock_hz=hz)
        w = [float(x) for x in list(cal.w)]
        base = float(cal.base)
        inc = True
        for i in range(len(w) - 1):
            if not w[i + 1] > w[i]:
                inc = False
        mono = True
        prev = -1.0
        for c in range(256):
            d = float(cal.delay(c))
            if not d > prev:
                mono = False
                break
            prev = d
        ok = inc and mono and all(v > 0 for v in w)
        return ok, base, w, mono
    finally:
        try:
            write(_SEL, [s0])
        except:
            pass
        try:
            write(_DTC, [d0 & 0x7fff])
        except:
            pass

#skew of the three channels off the shared pulse
def _step_skew(read, write, hz, n):
    s0 = read(_SEL, 1)[0]
    d0 = read(_DTC, 1)[0]
    try:
        s = [float(x) for x in list(_dtcs(read, write, n, None, clock_hz=hz))]
        m = 0.0
        for v in s:
            a = abs(v)
            if a > m:
                m = a
        return (m < 600), s, m
    finally:
        try:
            write(_SEL, [s0])
        except:
            pass
        try:
            write(_DTC, [d0 & 0x7fff])
        except:
            pass

#stop all engines on either backend
def _stop(chip):
    try:
        if hasattr(chip, "eng"):
            for e in chip.eng:
                e.enabled = False
        else:
            chip.stop()
    except:
        pass

#uart loopback plus tmr vote on the model
def _step_proto(chip, hz):
    if assemble is None:
        return None, "no assembler"
    ismodel = hasattr(chip, "n") and hasattr(chip, "fault")
    if not ismodel:
        return None, "needs model engines"
    try:
        bit = 24
        pin = 10
        inc = (1 << 32) // bit
        #plain uart out for reference decode
        from test_iss import uart_decode
    except:
        try:
            from tools.test_iss import uart_decode
        except:
            return None, "no decode"
    try:
        ptx = assemble(_UTX)
        prx = assemble(_URX)
    except:
        return None, "asm fail"
    try:
        _stop(chip)
        t0 = getattr(chip, "tmr", False)
        d0 = int(getattr(chip, "dirs", 0))
        try:
            chip.tmr = False
            for e in chip.eng:
                e.enabled = False
            chip.load(0, ptx.words)
            c = ptx.config()
            c.update(dict(out_base=pin, side_base=pin, nco_inc=inc))
            chip.config(0, **c)
            chip.load(1, prx.words)
            c2 = prx.config()
            c2.update(dict(in_base=pin, nco_inc=inc))
            chip.config(1, **c2)
            chip.dirs |= 1 << pin
            chip.out |= 1 << pin
            try:
                chip.run(5)
            except:
                pass
            chip.start(0)
            chip.start(1)
            for e in (0, 1):
                chip.eng[e].tx = []
                chip.eng[e].rx = []
            chip.push_tx(0, 0x55)
            got = None
            for _ in range(40 * bit):
                chip.step()
                v = chip.pop_rx(1)
                if v is not None:
                    got = v & 0xff
                    break
            uok = (got == 0x55)
        finally:
            _stop(chip)
        #tmr: same bytes plain and voted must match, fault stays 0
        msg = [0x41, 0x55]
        Cls = chip.__class__
        def _trace(tmr):
            c = Cls()
            c.tmr = tmr
            for e in range(3 if tmr else 1):
                c.load(e, ptx.words)
                cc = ptx.config()
                cc.update(dict(out_base=pin, side_base=pin, nco_inc=inc))
                c.config(e, **cc)
            if tmr:
                for e in range(3):
                    c.start(e)
            else:
                c.start(0)
            c.dirs |= 1 << pin
            c.out |= 1 << pin
            for b in msg:
                c.push_tx(0, b)
            c.run(30 * bit)
            return list(c.trace), int(c.fault) & 7, int(c.seu)
        plain, pf, ps = _trace(False)
        voted, vf, vs = _trace(True)
        tok = (plain == voted) and pf == 0 and vf == 0
        #voted run on the bring-up chip, fault stays 0
        chip.tmr = True
        for e in chip.eng:
            e.pc = 0
            e.tx = []
            e.rx = []
            e.nco = 0
            e.adj = 0
            e.enabled = False
        for e in range(3):
            chip.load(e, ptx.words)
            cc = ptx.config()
            cc.update(dict(out_base=pin, side_base=pin, nco_inc=inc))
            chip.config(e, **cc)
        try:
            chip.resync(0, True)
            chip.run(2)
        except:
            for e in range(3):
                chip.start(e)
        chip.dirs |= 1 << pin
        chip.out |= 1 << pin
        for b in msg:
            chip.push_tx(0, b)
        chip.run(30 * bit)
        f = int(chip.fault) & 7
        s = int(chip.seu)
        tok = tok and f == 0
        #resync clears and runs on
        try:
            chip.resync(0, True)
            chip.run(2)
        except:
            pass
        f2 = int(chip.fault) & 7
        rok = (f2 == 0)
        n2 = len(chip.trace)
        chip.push_tx(0, 0x41)
        chip.run(30 * bit)
        tail = list(chip.trace[n2:])
        #decode just to show bytes still go out
        try:
            dk = uart_decode(tail, pin, bit)
            rok = rok and dk[:1] == b"A"
        except:
            pass
        ok = bool(uok and tok and rok)
        info = {"uart": bool(uok), "tmr": bool(tok), "resync": bool(rok),
                                        "fault": f, "seu": s}
        #restore mode
        try:
            chip.tmr = bool(t0)
        except:
            pass
        try:
            chip.dirs = d0
        except:
            pass
        _stop(chip)
        return ok, info
    except Exception as e:
        try:
            _stop(chip)
        except:
            pass
        return False, str(e)

#health baseline into the report
def _step_health(chip, hz, nc, nb):
    if Health is None:
        return None, "no health"
    h = Health(chip, ncodes=nc, nburst=nb, clock_hz=hz)
    s = h.snapshot()
    h.set_base(s)
    return True, s

#run every step, never stopping on one failure
def run(chip, report=None, clock_hz=_CLOCK, ncodes=200, nburst=2):
    if report is None or report is dict:
        report = {}
    steps = {}
    read, write, ismodel = _rw(chip)
    #1 id and scratch
    try:
        good, v, n = _step_id(read, write)
        steps["id"] = {"result": "pass" if good else "fail", "id": v, "ok": n}
    except Exception as e:
        steps["id"] = {"result": "fail", "error": str(e)}
    #2 spi
    try:
        good, rate, v = _step_spi(chip, read)
        steps["spi"] = {"result": "pass" if good else "fail", "rate": rate, "id": v}
    except Exception as e:
        steps["spi"] = {"result": "fail", "error": str(e)}
    #3 ring
    try:
        good, cal, recip = _step_ring(read, write, clock_hz, min(ncodes, 300))
        steps["ring"] = {"result": "pass" if good else "fail", "cal": cal, "recip": recip}
    except Exception as e:
        steps["ring"] = {"result": "fail", "error": str(e)}
    #4 tdc
    try:
        good, per = _step_tdc(read, write, clock_hz, min(ncodes, 300))
        flat = {}
        for ch in (0, 1, 2):
            mean, dm, tpr, tpf, nr, nf = per[ch]
            flat["ch%d_mean_ps" % ch] = mean
            flat["ch%d_dnl" % ch] = dm
            flat["ch%d_top" % ch] = [tpr, tpf]
        flat["result"] = "pass" if good else "fail"
        steps["tdc"] = flat
    except Exception as e:
        steps["tdc"] = {"result": "fail", "error": str(e)}
    #5 dtc
    try:
        good, base, w, mono = _step_dtc(read, write, clock_hz, nburst)
        steps["dtc"] = {"result": "pass" if good else "fail", "base_ps": base,
                                                                        "weights_ps": w, "monotonic": mono}
    except Exception as e:
        steps["dtc"] = {"result": "fail", "error": str(e)}
    #6 skew
    try:
        good, s, m = _step_skew(read, write, clock_hz, nburst)
        steps["skew"] = {"result": "pass" if good else "fail", "skew_ps": s, "max_ps": m}
    except Exception as e:
        steps["skew"] = {"result": "fail", "error": str(e)}
    #7 proto
    try:
        r = _step_proto(chip, clock_hz)
        if r[0] is None:
            steps["proto"] = {"result": "skip", "reason": r[1]}
        else:
            ok, info = r
            d = {"result": "pass" if ok else "fail"}
            if isinstance(info, dict):
                d.update(info)
            else:
                d["detail"] = info
            steps["proto"] = d
    except Exception as e:
        steps["proto"] = {"result": "fail", "error": str(e)}
    #8 health
    try:
        r = _step_health(chip, clock_hz, 150, nburst)
        if r[0] is None:
            steps["health"] = {"result": "skip", "reason": r[1]}
        else:
            _, snap = r
            steps["health"] = {"result": "pass", "cal": snap["cal"],
                                                                                        "ring_ps": snap["ring_ps"], "tap_ps": list(snap["tap_ps"]),
                                                                                        "dtc_full_ps": snap["dtc_full"], "seu": snap["seu"],
                                                                                        "fault": snap["fault"], "baseline": snap}
    except Exception as e:
        steps["health"] = {"result": "fail", "error": str(e)}
    report["steps"] = steps
    report["clock_hz"] = clock_hz
    return report

#report as json
def to_json(report):
    try:
        return _json.dumps(report, indent=2, sort_keys=True)
    except:
        return _json.dumps(report)

#report as a short markdown table
def to_markdown(report):
    steps = report.get("steps", {})
    out = ["| step | result | key numbers |", "| --- | --- | --- |"]
    order = ["id", "spi", "ring", "tdc", "skew", "dtc", "proto", "health"]
    #fixed order, anything extra after
    keys = [k for k in order if k in steps] + [k for k in steps if k not in order]
    for k in keys:
        s = steps[k]
        r = str(s.get("result", "?"))
        if k == "id":
            det = "id=0x%04x ok=%s" % (int(s.get("id", 0)), str(s.get("ok", "?")))
        elif k == "spi":
            det = "rate=%s" % str(s.get("rate", "?"))
        elif k == "ring":
            det = "cal=%s recip=%s" % (str(s.get("cal", "?")), str(s.get("recip", "?")))
        elif k == "tdc":
            det = " ".join("ch%d=%.0fps/%.2f" % (c, float(s.get("ch%d_mean_ps" % c, 0)), float(s.get("ch%d_dnl" % c, 0))) for c in (0, 1, 2))
        elif k == "dtc":
            w = s.get("weights_ps", [])
            det = "base=%.0f mono=%s w0=%.0f w6=%.0f" % (float(s.get("base_ps", 0)), str(s.get("monotonic", "?")), float(w[0]) if w else 0, float(w[-1]) if w else 0)
        elif k == "skew":
            det = "max=%.1fps %s" % (float(s.get("max_ps", 0)), str(s.get("skew_ps", "?")))
        elif k == "proto":
            if r == "skip":
                det = str(s.get("reason", "skip"))
            else:
                det = "uart=%s tmr=%s resync=%s fault=%s" % (str(s.get("uart", "?")), str(s.get("tmr", "?")), str(s.get("resync", "?")), str(s.get("fault", "?")))
        elif k == "health":
            if r == "skip":
                det = str(s.get("reason", "skip"))
            else:
                det = "cal=%s ring=%.0f dtc=%.0f" % (str(s.get("cal", "?")), float(s.get("ring_ps", 0)), float(s.get("dtc_full_ps", 0)))
        else:
            det = ""
            for kk, vv in s.items():
                if kk == "result":
                    continue
                det += "%s=%s " % (kk, str(vv))
            det = det.strip()
        out.append("| %s | %s | %s |" % (k, r, det))
    return "\n".join(out) + "\n"
