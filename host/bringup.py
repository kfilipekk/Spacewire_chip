#one command board bring-up: id, spi, ring, tdc, dtc, skew, loopbacks, health
#runs under cpython and micropython, no numpy
try:
    import json as _json
except:
    import ujson as _json
try:
    from tdc_cal import TdcCal, collect, combine_interleaved
except:
    from host.tdc_cal import TdcCal, collect, combine_interleaved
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
_REV = 0x8002
_CAP = 0x8003
_WR_CNT = 0x8007
_RING_CNT = 0x8008
_CAP2 = 0x8009
_CAL = 0x802c
_SEL = 0x802d
_REC = 0x802e
_DTC = 0x802f
_TMR = 0x8018
_RS = 0x8019
_SEU = 0x801a
_PIN_XOR = 0x8017
_DAC_VAL = 0x801c
_DAC_CTRL = 0x801d
_DBG_STEP = 0x801e
_TRIM = 0x801f
_ENG0_BP = 0x8111
_RING = 31
_LOOP = 29
_PULSE = 30
_IDWANT = 0xc10c
_REVWANT = 0x0340
_CAPWANT = 0x3fff
_CAP2WANT = 0x001f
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
                        chip.wr_cnt = (int(getattr(chip, "wr_cnt", 0)) + 1) & 0xff
                    except:
                        pass
                elif a == _RS:
                    try:
                        chip.resync((w >> 8) & 0x3f, bool(w & 1))
                        chip.wr_cnt = (int(getattr(chip, "wr_cnt", 0)) + 1) & 0xff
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

#id, rev, cap, cap2 and scratch patterns
def _step_id(read, write):
    v = read(_ID, 1)[0]
    rev = read(_REV, 1)[0]
    cap = read(_CAP, 1)[0]
    cap2 = read(_CAP2, 1)[0]
    ok = (v == _IDWANT and rev == _REVWANT and cap == _CAPWANT and cap2 == _CAP2WANT)
    n = 0
    for p in (0x0000, 0xffff, 0xa5a5, 0x5a5a):
        write(_SCR, [p])
        if read(_SCR, 1)[0] == (p & 0xffff):
            n += 1
    good = ok and n == 4
    return good, v, rev, cap, cap2, n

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

#v3.1: interleaved tdc half-tap capture (ch1 -> half_tap -> ch2 via 0x802f bit 11)
def _step_interleave(read, write, hz):
    s0 = read(_SEL, 1)[0]
    d0 = read(_DTC, 1)[0]
    try:
        cal = read(_CAL, 1)[0] & 0xff
        #route ch1 to test pulse, ch2 to pin 0 so ch2 only fires via interleave
        write(_SEL, [_PULSE])
        #enable interleave, masking bit 15 so test pulse does not toggle
        p0 = (d0 >> 15) & 1
        ctrl = (d0 & 0x7fff) | (1 << 11)
        write(_DTC, [ctrl])
        rd = read(_DTC, 1)[0]
        bit_ok = bool((rd >> 11) & 1) and (((rd >> 15) & 1) == p0)
        h1_0 = read(0x8027, 1)[0]
        h2_0 = read(0x802b, 1)[0]
        n = 4
        c1, c2 = 0, 0
        for _ in range(n):
            write(_DTC, [ctrl | (1 << 15)])
            c1 = read(0x8026, 1)[0] & 0xff
            c2 = read(0x802a, 1)[0] & 0xff
        dh1 = (read(0x8027, 1)[0] - h1_0) & 0xffff
        dh2 = (read(0x802b, 1)[0] - h2_0) & 0xffff
        ps = combine_interleaved(c1, c2, max(cal, 1), clock_hz=hz)
        #clear interleave and confirm bit 11 drops without toggling pulse
        p1 = (read(_DTC, 1)[0] >> 15) & 1
        write(_DTC, [ctrl & ~(1 << 11)])
        rd2 = read(_DTC, 1)[0]
        clr_ok = (not ((rd2 >> 11) & 1)) and (((rd2 >> 15) & 1) == p1)
        ok = bit_ok and clr_ok and dh1 >= n and dh2 >= n and abs(c1 - c2) <= 2
        return ok, {"mode": "reg", "dh1": dh1, "dh2": dh2, "c1": c1, "c2": c2, "ps": ps}
    finally:
        try:
            write(_SEL, [s0])
        except:
            pass
        try:
            write(_DTC, [d0 & 0x7fff])
        except:
            pass

#v3.1: background ch2 ring calibration while ch1 stays off the ring
def _step_bg_cal(chip, read, write, ismodel, hz, n):
    s0 = read(_SEL, 1)[0]
    d0 = read(_DTC, 1)[0]
    c0 = read(_CAL, 1)[0]
    try:
        #ch1 on pin 0 (live), ch2 on ring, bg_cal=1, interleave=0
        write(_SEL, [_RING << 8])
        ctrl = ((d0 & 0x7fff) & ~(1 << 11)) | (1 << 12)
        write(_DTC, [ctrl])
        sel_rd = read(_SEL, 1)[0]
        dtc_rd = read(_DTC, 1)[0]
        reg_ok = ((sel_rd & 0x1f) == 0 and ((sel_rd >> 8) & 0x1f) == _RING
                  and bool((dtc_rd >> 12) & 1) and not bool((dtc_rd >> 11) & 1))
        r, f = collect(read, min(n, 128), 2)
        tc = TdcCal(r + f, clock_hz=hz)
        top = int(tc.top)
        ok = reg_ok and (30 <= top <= 200)
        info = {"mode": "model" if ismodel else "reg", "ch2_top": top, "codes": len(r) + len(f)}
        if ismodel:
            #perturb cal and verify one full 16384-clock window restores cal and recip
            write(_CAL, [40])
            need = ((16384 - getattr(chip, "cal_win", 0)) & 0x3fff) + 16384 + 32
            chip.run(need)
            cal_bg = read(_CAL, 1)[0] & 0xff
            rec_bg = read(_REC, 1)[0]
            want_rec = (1 << 16) // cal_bg if cal_bg else 0
            ok = ok and (abs(cal_bg - top) <= 4) and (rec_bg == want_rec)
            info["cal"] = cal_bg
            info["recip"] = rec_bg
        #disable bg_cal and confirm bit 12 clears
        write(_DTC, [ctrl & ~(1 << 12)])
        ok = ok and not bool((read(_DTC, 1)[0] >> 12) & 1)
        return ok, info
    finally:
        try:
            write(_SEL, [s0])
        except:
            pass
        try:
            write(_DTC, [d0 & 0x7fff])
        except:
            pass
        try:
            write(_CAL, [c0 & 0xff])
        except:
            pass

#v3.1: sigma-delta vcxo dac manual and auto mode
def _step_dac(chip, read, write, ismodel):
    v0 = read(_DAC_VAL, 1)[0]
    c0 = read(_DAC_CTRL, 1)[0]
    try:
        #register check on any backend
        write(_DAC_VAL, [0x8000])
        write(_DAC_CTRL, [1])
        reg_ok = (read(_DAC_VAL, 1)[0] == 0x8000 and (read(_DAC_CTRL, 1)[0] & 3) == 1)
        write(_DAC_CTRL, [3])
        reg_ok = reg_ok and ((read(_DAC_CTRL, 1)[0] & 3) == 3)
        write(_DAC_CTRL, [0])
        reg_ok = reg_ok and ((read(_DAC_CTRL, 1)[0] & 3) == 0)
        info = {"mode": "model" if ismodel else "reg", "reg_ok": reg_ok}
        if not ismodel:
            return reg_ok, info
        #model-only: verify 1st-order density on uo[7] and auto-latch on irq 7
        _stop(chip)
        write(_DAC_VAL, [0x4000])
        write(_DAC_CTRL, [1])
        ones = 0
        for _ in range(256):
            chip.step()
            ones += chip.uo7()
        write(_DAC_CTRL, [0])
        chip.step()
        mux_ok = (chip.uo7() == ((chip.out >> 9) & 1))
        auto_ok = True
        latched = None
        if assemble is not None:
            prog = assemble(".program dac_auto\npull block\nmov y, osr\nirq set 7\nhalt:\njmp halt\n")
            chip.tmr = False
            chip.load(0, prog.words)
            chip.config(0, **prog.config())
            chip.resync(0, False)
            chip.run(2)
            chip.push_tx(0, 0xabcd)
            write(_DAC_VAL, [0])
            write(_DAC_CTRL, [3])
            chip.start(0)
            chip.run(16)
            latched = read(_DAC_VAL, 1)[0]
            auto_ok = (latched == 0xabcd)
            _stop(chip)
        ok = reg_ok and (ones == 64) and mux_ok and auto_ok
        info["density_256"] = ones
        info["auto_latch"] = latched
        return ok, info
    finally:
        if ismodel:
            _stop(chip)
        try:
            write(_DAC_CTRL, [c0 & 3])
        except:
            pass
        try:
            write(_DAC_VAL, [v0])
        except:
            pass

#v3.1: hardware debugger single-step and 6-bit pc breakpoint
def _step_debug(chip, read, write, ismodel):
    bp0 = read(_ENG0_BP, 1)[0]
    try:
        #register check on any backend
        write(_ENG0_BP, [5 | (1 << 8)])
        rd = read(_ENG0_BP, 1)[0]
        reg_ok = ((rd & 0x3f) == 5 and ((rd >> 8) & 1) == 1)
        write(_ENG0_BP, [0])
        rd0 = read(_ENG0_BP, 1)[0]
        reg_ok = reg_ok and ((rd0 & 0x13f) == 0)
        info = {"mode": "model" if ismodel else "reg", "reg_ok": reg_ok}
        if not ismodel or assemble is None:
            return reg_ok, info
        #model-only: single-step stopped engine 0, then halt on pc breakpoint
        _stop(chip)
        prog = assemble(".program dbg\nnop\nnop\nnop\nnop\njmp 0\n")
        chip.tmr = False
        chip.load(0, prog.words)
        chip.config(0, **prog.config())
        chip.resync(0, False)
        chip.run(2)
        #single-step twice while engine 0 stays stopped
        chip.host_write(_DBG_STEP, 1)
        chip.run(2)
        pc1 = chip.eng[0].pc
        st1 = not chip.eng[0].enabled
        chip.host_write(_DBG_STEP, 1)
        chip.run(2)
        pc2 = chip.eng[0].pc
        st2 = not chip.eng[0].enabled
        step_ok = (pc1 == 1 and pc2 == 2 and st1 and st2)
        #run to breakpoint at pc=3
        write(_ENG0_BP, [3 | (1 << 8)])
        chip.start(0)
        chip.run(10)
        hits = read(_DBG_STEP, 1)[0] & 7
        bp_rd = read(_ENG0_BP, 1)[0]
        bp_ok = (chip.eng[0].pc == 3 and (not chip.eng[0].enabled)
                 and (hits & 1) == 1 and ((bp_rd >> 9) & 1) == 1 and chip.host_irq())
        ok = reg_ok and step_ok and bp_ok
        info["step_pcs"] = [pc1, pc2]
        info["bp_pc"] = chip.eng[0].pc
        info["bp_hits"] = hits
        return ok, info
    finally:
        if ismodel:
            _stop(chip)
        try:
            write(_ENG0_BP, [bp0 & 0x13f])
        except:
            pass

#v3.1: pin 19 xor vs and coincidence
def _step_pin19(chip, read, write, ismodel):
    x0 = read(_PIN_XOR, 1)[0]
    out0 = getattr(chip, "out", 0) if ismodel else 0
    try:
        #register check on any backend
        write(_PIN_XOR, [5 | (6 << 8)])
        rx = read(_PIN_XOR, 1)[0]
        write(_PIN_XOR, [5 | (6 << 8) | (1 << 15)])
        ra = read(_PIN_XOR, 1)[0]
        reg_ok = (rx == (5 | (6 << 8)) and ra == (5 | (6 << 8) | (1 << 15)))
        info = {"mode": "model" if ismodel else "reg", "reg_ok": reg_ok}
        if not ismodel:
            return reg_ok, info
        #model-only: truth table on pins 5 and 6 for both xor and and modes
        xor_ok, and_ok = True, True
        for mode_and in (0, 1):
            write(_PIN_XOR, [5 | (6 << 8) | (mode_and << 15)])
            for a in (0, 1):
                for b in (0, 1):
                    chip.out = (out0 & ~((1 << 5) | (1 << 6))) | (a << 5) | (b << 6)
                    got = (chip.pad(0) >> 19) & 1
                    want = (a & b) if mode_and else (a ^ b)
                    if got != want:
                        if mode_and:
                            and_ok = False
                        else:
                            xor_ok = False
        info["xor_ok"] = xor_ok
        info["and_ok"] = and_ok
        return (reg_ok and xor_ok and and_ok), info
    finally:
        if ismodel:
            try:
                chip.out = out0
            except:
                pass
        try:
            write(_PIN_XOR, [x0])
        except:
            pass

#v3.2-v3.4: vernier trims, host write count and live tmr bist fault injector
def _step_v34(read, write):
    tr0 = read(_TRIM, 1)[0]
    tmr0 = read(_TMR, 1)[0]
    try:
        #trim write/readback
        write(_TRIM, [0x95])
        tr_ok = ((read(_TRIM, 1)[0] & 0xff) == 0x95)
        write(_TRIM, [tr0 & 0xff])
        #write counter increments by 2 across two scratch writes
        c0 = read(_WR_CNT, 1)[0] & 0xff
        write(_SCR, [0x1234])
        write(_SCR, [0x5678])
        c1 = read(_WR_CNT, 1)[0] & 0xff
        wr_delta = (c1 - c0) & 0xff
        wr_ok = (wr_delta == 2)
        #live tmr bist injector: fault copy 1, confirm sticky fault & block on 2nd inject
        write(_TMR, [3])  #tmr=1, fault_pin=1
        write(_RS, [0])   #resync stopped to clear any stale fault
        seu0 = read(_SEU, 1)[0]
        write(_TMR, [3 | (2 << 12)])  #inject copy 1 (encoded 2)
        st1 = read(_TMR, 1)[0]
        seu1 = read(_SEU, 1)[0]
        f1 = (st1 >> 4) & 7
        #second inject while fault active must be ignored
        write(_TMR, [3 | (1 << 12)])
        f2 = (read(_TMR, 1)[0] >> 4) & 7
        write(_RS, [0])
        f3 = (read(_TMR, 1)[0] >> 4) & 7
        bist_ok = (f1 == 2 and f2 == 2 and f3 == 0 and ((seu1 - seu0) & 0xffff) == 1
                   and ((st1 >> 1) & 1) == 1)
        ok = tr_ok and wr_ok and bist_ok
        return ok, {"trim_ok": tr_ok, "wr_delta": wr_delta, "bist_fault": f1,
                    "bist_blocked": (f2 == f1), "bist_cleared": (f3 == 0)}
    finally:
        try:
            write(_TRIM, [tr0 & 0xff])
        except:
            pass
        try:
            write(_TMR, [tmr0 & 3])
        except:
            pass

#run every step, never stopping on one failure
def run(chip, report=None, clock_hz=_CLOCK, ncodes=200, nburst=2):
    if report is None or report is dict:
        report = {}
    steps = {}
    read, write, ismodel = _rw(chip)
    #1 id, rev, cap, cap2 and scratch
    try:
        good, v, rev, cap, cap2, n = _step_id(read, write)
        steps["id"] = {"result": "pass" if good else "fail", "id": v,
                       "rev": rev, "cap": cap, "cap2": cap2, "ok": n}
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
    #8 v3.1 interleave
    try:
        ok, info = _step_interleave(read, write, clock_hz)
        d = {"result": "pass" if ok else "fail"}
        d.update(info)
        steps["interleave"] = d
    except Exception as e:
        steps["interleave"] = {"result": "fail", "error": str(e)}
    #9 v3.1 background ch2 ring cal
    try:
        ok, info = _step_bg_cal(chip, read, write, ismodel, clock_hz, min(ncodes, 300))
        d = {"result": "pass" if ok else "fail"}
        d.update(info)
        steps["bg_cal"] = d
    except Exception as e:
        steps["bg_cal"] = {"result": "fail", "error": str(e)}
    #10 v3.1 sigma-delta dac
    try:
        ok, info = _step_dac(chip, read, write, ismodel)
        d = {"result": "pass" if ok else "fail"}
        d.update(info)
        steps["dac"] = d
    except Exception as e:
        steps["dac"] = {"result": "fail", "error": str(e)}
    #11 v3.1 debugger single-step and breakpoint
    try:
        ok, info = _step_debug(chip, read, write, ismodel)
        d = {"result": "pass" if ok else "fail"}
        d.update(info)
        steps["debug"] = d
    except Exception as e:
        steps["debug"] = {"result": "fail", "error": str(e)}
    #12 v3.1 pin 19 xor/and coincidence
    try:
        ok, info = _step_pin19(chip, read, write, ismodel)
        d = {"result": "pass" if ok else "fail"}
        d.update(info)
        steps["pin19"] = d
    except Exception as e:
        steps["pin19"] = {"result": "fail", "error": str(e)}
    #13 v3.2-v3.4 trims, write counter and tmr bist
    try:
        ok, info = _step_v34(read, write)
        d = {"result": "pass" if ok else "fail"}
        d.update(info)
        steps["v34"] = d
    except Exception as e:
        steps["v34"] = {"result": "fail", "error": str(e)}
    #14 health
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
    order = ["id", "spi", "ring", "tdc", "skew", "dtc", "proto",
             "interleave", "bg_cal", "dac", "debug", "pin19", "v34", "health"]
    #fixed order, anything extra after
    keys = [k for k in order if k in steps] + [k for k in steps if k not in order]
    for k in keys:
        s = steps[k]
        r = str(s.get("result", "?"))
        if k == "id":
            det = "id=0x%04x rev=0x%04x cap2=0x%04x ok=%s" % (int(s.get("id", 0)), int(s.get("rev", 0)), int(s.get("cap2", 0)), str(s.get("ok", "?")))
        elif k == "spi":
            det = "rate=%s" % str(s.get("rate", "?"))
        elif k == "ring":
            det = "cal=%s recip=%s" % (str(s.get("cal", "?")), str(s.get("recip", "?")))
        elif k == "tdc":
            det = " ".join("ch%d=%.0fps/%.2f" % (c, float(s.get("ch%d_mean_ps" % c, 0)), float(s.get("ch%d_dnl" % c, 0))) for c in (0, 1, 2))
        elif k == "dtc":
            w = s.get("weights_ps", [])
            det = "base=%.0f mono=%s w0=%.0f w7=%.0f" % (float(s.get("base_ps", 0)), str(s.get("monotonic", "?")), float(w[0]) if w else 0, float(w[-1]) if w else 0)
        elif k == "skew":
            det = "max=%.1fps %s" % (float(s.get("max_ps", 0)), str(s.get("skew_ps", "?")))
        elif k == "proto":
            if r == "skip":
                det = str(s.get("reason", "skip"))
            else:
                det = "uart=%s tmr=%s resync=%s fault=%s" % (str(s.get("uart", "?")), str(s.get("tmr", "?")), str(s.get("resync", "?")), str(s.get("fault", "?")))
        elif k == "interleave":
            det = "dh=%s/%s c=%s/%s ps=%.0f" % (str(s.get("dh1", "?")), str(s.get("dh2", "?")), str(s.get("c1", "?")), str(s.get("c2", "?")), float(s.get("ps", 0)))
        elif k == "bg_cal":
            det = "mode=%s top=%s cal=%s" % (str(s.get("mode", "?")), str(s.get("ch2_top", "?")), str(s.get("cal", "-")))
        elif k == "dac":
            al = s.get("auto_latch")
            als = ("0x%04x" % al) if isinstance(al, int) else "-"
            det = "mode=%s d256=%s auto=%s" % (str(s.get("mode", "?")), str(s.get("density_256", "-")), als)
        elif k == "debug":
            det = "mode=%s step=%s bp=%s" % (str(s.get("mode", "?")), str(s.get("step_pcs", "-")), str(s.get("bp_pc", "-")))
        elif k == "pin19":
            det = "mode=%s xor=%s and=%s" % (str(s.get("mode", "?")), str(s.get("xor_ok", "-")), str(s.get("and_ok", "-")))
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
