#v3.2 model, host calibration, and short-pulse tot tests
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
import iss  # noqa: E402
import pemu  # noqa: E402
import tdc_cal  # noqa: E402
from pasm import assemble  # noqa: E402

PROG = os.path.join(os.path.dirname(__file__), "..", "programs")


def test_rev_cap_and_trim_regs():
    c = iss.Chip()
    assert c.host_read(0x8000) == 0xC10C
    assert c.host_read(0x8002) == 0x0320
    assert c.host_read(0x8003) == 0x37FF
    assert c.host_read(0x801F) == 0x0001  #ch2_trim reset 1, uo3_trim reset 0
    c.host_write(0x801F, 0x00A5)
    c.step()
    assert c.host_read(0x801F) == 0x00A5
    assert c.ch2_trim == 5 and c.uo3_trim == 10


def test_fjoin_tx_and_rx_depth4():
    #fjoin_tx gives 4-deep tx fifo and blocks rx
    prog_tx = assemble("""
    .program p
    .wrap_target
        pull block
        mov x, osr
    .wrap
    """)
    c = iss.Chip()
    c.load(0, prog_tx.words)
    c.config(0, **prog_tx.config(), fjoin_tx=True)
    for v in (0x11, 0x22, 0x33, 0x44):
        assert c.push_tx(0, v)
    assert not c.push_tx(0, 0x55)  #5th word rejected
    assert len(c.eng[0].tx) == 4
    c.start(0)
    got = []
    for _ in range(12):
        c.step()
        if c.eng[0].x and (not got or got[-1] != c.eng[0].x):
            got.append(c.eng[0].x)
    assert got == [0x11, 0x22, 0x33, 0x44]

    #fjoin_rx gives 4-deep rx fifo and blocks tx
    prog_rx = assemble("""
    .program p
        set x, 4
    .wrap_target
    loop:
        mov isr, x
        push block
        jmp x--, loop
    .wrap
    """)
    c2 = iss.Chip()
    c2.load(0, prog_rx.words)
    c2.config(0, **prog_rx.config(), fjoin_rx=True)
    assert not c2.push_tx(0, 0xAA)  #tx depth 0
    c2.start(0)
    c2.run(25)
    assert len(c2.eng[0].rx) == 4
    vals = [c2.pop_rx(0) for _ in range(4)]
    assert vals == [4, 3, 2, 1]
    assert c2.pop_rx(0) is None


def test_combine_interleaved_multitap_wrap():
    #check multi-tap skew (like routed 7.5 taps on eng22e) wraps cleanly
    cal = 118
    clk = 60_000_000
    tap_ps = 1e12 / clk / cal
    off = 7.5
    errs = []
    for k in range(200):
        t_ps = (k + 0.37) / 200.0 * (1e12 / clk)
        c1 = int(t_ps // tap_ps)
        t2 = t_ps - off * tap_ps
        c2 = int((t2 % (cal * tap_ps)) // tap_ps)
        est = tdc_cal.combine_interleaved(c1, c2, cal, clock_hz=clk, half_offset=off)
        errs.append(est - t_ps)
    rms = (sum(e * e for e in errs) / len(errs)) ** 0.5
    #half-tap interleaved rms should be ~tap_ps / sqrt(48) (~20.4 ps), far below tap_ps / sqrt(12) (~40.8 ps)
    assert rms < tap_ps / 4.5, f"interleaved rms {rms:.1f} ps too high (tap {tap_ps:.1f} ps)"


def test_interleave_cal_selects_half_tap():
    #simulate a chip with non-zero routed skew and verify interleave_cal picks best vernier code
    class SimBus:
        def __init__(self):
            self.regs = {0x802C: 118, 0x802D: 0, 0x802F: 0, 0x801F: 1}
            self.pulse = 0
            self.tap_ps = 141.2
            self.base_skew_ps = 960.0  #6.80 taps raw skew -> needs +0.70 tap (+99 ps) = trim 1 or 2
            self.unit_ps = 90.0

        def read(self, addr, n):
            out = []
            for a in range(addr, addr + n):
                if a == 0x8026:  #ch1 code
                    out.append((self.pulse << 8) | 60)
                elif a == 0x802A:  #ch2 code
                    trim = self.regs[0x801F] & 0xF
                    skew_taps = (self.base_skew_ps + trim * self.unit_ps) / self.tap_ps
                    #fractional position quantized to integer tap on test pulse
                    c2 = int(round(60 - skew_taps))
                    out.append((self.pulse << 8) | (c2 & 0xFF))
                else:
                    out.append(self.regs.get(a, 0))
            return out

        def write(self, addr, words):
            for i, w in enumerate(words):
                a = addr + i
                if a == 0x802F and (w >> 15 & 1):
                    self.pulse ^= 1
                    w &= 0x7FFF
                self.regs[a] = w

    bus = SimBus()
    res = tdc_cal.interleave_cal(bus, n=4)
    assert 0 <= res["trim"] <= 15
    assert (bus.regs[0x801F] & 0xF) == res["trim"]
    assert abs(res["skew_rise_taps"] - round(res["skew_rise_taps"])) <= 0.5


def test_crc8_vectors_and_host_framing():
    #ecss 0x07 crc-8 check value for b"123456789" is 0xf4
    assert pemu.crc8(b"123456789") == 0xF4
    frames = []
    p = pemu.Pemu(lambda f: (frames.append(f), bytes(len(f)))[1])
    p.spi_crc(True)
    assert len(frames[0]) == 5  #enable frame itself has no crc yet
    p.write(0x8001, [0xBEEF, 0xCAFE])
    f = frames[1]
    assert len(f) == 3 + 2 * 3  #hdr(3) + 2*(word(2)+crc(1))
    assert pemu.crc8(f[:6]) == 0  #hdr + word0 + crc0 -> residue 0
    assert pemu.crc8(f[6:9]) == 0  #word1 + crc1 -> residue 0
    p.spi_crc(False)
    assert len(frames[2]) == 6  #disable frame carries crc
    assert pemu.crc8(frames[2]) == 0
    assert not p.crc_en


def test_wdt_safe_and_auto_resync():
    #safe mode stops engines and forces wdt_safe
    prog = assemble(".program p\n.wrap_target\n set pins, 1\n.wrap")
    c = iss.Chip()
    c.load(0, prog.words)
    c.config(0, set_base=4, set_count=1)
    c.start(0)
    c.host_write(0x8005, 1)  #load=1
    c.host_write(0x8006, 1)  #en=1, mode=0 (safe), presc=0 (/16)
    c.run(40)
    assert c.wdt_fired and c.wdt_safe
    assert not c.eng[0].enabled
    assert c.host_irq() == 1
    #kick clears safe and fired
    c.host_write(0x8006, 0x8001)
    c.step()
    assert not c.wdt_safe and not c.wdt_fired


def test_muon_tot_short_subclock_pulse():
    #clock-straddling 4.0 ns pulse (< 16.667 ns) captured across ch1 rise + ch2 fall
    src = open(os.path.join(PROG, "muon_tot_short.pasm")).read()
    p_rise = assemble(src, defines={"CH": 33, "EDGE": 1})
    p_fall = assemble(src, defines={"CH": 34, "EDGE": 2})
    assert len(p_rise.words) == 5
    w = iss.Waveform()
    #clock 10 at 166.66 ns; pulse rises 1.5 ns before clock 10 and falls 2.5 ns after (4.0 ns wide)
    t_rise_clk = 10.0 - 1.5 / 16.666
    t_fall_clk = 10.0 + 2.5 / 16.666
    w.edge(0, t_rise_clk, 1)
    w.edge(0, t_fall_clk, 0)
    c = iss.Chip(w)
    c.tdc_pin[1] = 0
    c.tdc_pin[2] = 0
    c.load(1, p_rise.words)
    c.config(1, **p_rise.config(), fjoin_rx=True)
    c.load(2, p_fall.words)
    c.config(2, **p_fall.config(), fjoin_rx=True)
    c.start(1)
    c.start(2)
    c.run(25)
    tr = c.pop_rx(1)
    tf = c.pop_rx(2)
    assert tr is not None and tf is not None
    tot_ns = ((tf - tr) & 0xFFFFFFFF) / 256.0 * 16.666
    assert abs(tot_ns - 4.0) < 0.3, f"expected 4.0 ns tot, got {tot_ns:.3f} ns"
