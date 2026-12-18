#programs/i2c_doctor and host/i2c_doctor.py on the model, against an rc bus
#(tools/i2c_bus.py): capacitance from rise delays, the bus clear, stretches,
#nacks and the event log on the 48 bit timebase

import os
import sys

HERE = os.path.dirname(__file__)
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, "..", "host"))
import i2c_doctor as dr  # noqa: E402
from i2c_bus import Held, Jammed, Line, RcBus, Stretcher  # noqa: E402
from iss import PERIOD_PS, Chip, Waveform  # noqa: E402
from test_programs import I2cTarget, load, program  # noqa: E402

SDA, SCL = 10, 11
PINS = (1 << SDA) | (1 << SCL)
CFG = dict(out_base=SDA, in_base=SDA, set_base=SCL, in_right=False)
PF = 1e-12


class Port:
    #the doctor's port on the model: push an op, run to its answer
    def __init__(self, chip, e=0):
        self.chip, self.e = chip, e

    def tdc(self, line):
        self.chip.tdc_pin[1] = SDA if line == dr.SDA else SCL

    def op(self, word, answers=True):
        c, q = self.chip, self.chip.eng[self.e]
        while not c.push_tx(self.e, word):
            c.step()
        if not answers:
            while q.tx:
                c.step()
            while q.pc != dr.TOP:
                c.step()
            return None
        got = []
        while len(got) < 2:
            c.step()
            v = c.pop_rx(self.e)
            if v is not None:
                got.append(v)
        return got[0], got[1], q.f


def doctor(lines, targets=(), tick=100, tap=180, seed=1, tb0=0):
    #a tick every `tick` clocks paces clocks and line steps
    chip = Chip(Waveform(init=PINS))
    chip.tb0 = tb0
    chip.devices.append(RcBus(chip, lines, targets, seed))
    load(chip, 0, "i2c_doctor", nco_inc=(1 << 32) // tick, **CFG)
    chip.od |= PINS
    chip.tap_ps, chip.inv_ps = tap, tap // 4
    chip.cal = PERIOD_PS // tap
    return chip, dr.Doctor(Port(chip), start=tb0 << 8)


def bus(c_pf=100.0, r=4700.0, **kw):
    return Line(SDA, r=r, c=c_pf * PF, **kw), Line(SCL, r=r, c=c_pf * PF)


def test_program_fits_one_bank():
    p = program("i2c_doctor")
    assert len(p.words) == 32
    assert [p.labels[k] for k in ("lines", "top", "clock", "rise")] == \
        [dr.LINES, dr.TOP, dr.CLOCK, dr.RISE]


def test_release_lands_three_clocks_after_tb():
    #no load: the delay is the program's REL_LAT and the tdc's first tap
    sda, scl = bus(0.0)
    _, doc = doctor([sda, scl])
    for d in doc.delays(dr.SDA, 4):
        assert dr.REL_LAT <= d < dr.REL_LAT + 180 / PERIOD_PS * 2, d


NOISY = dict(vth=0.55, offset_ps=800, vnoise=0.002, jitter_ps=30)
LOADS = (20, 47, 100, 220, 400)


def cap_sweep(r, tap, seed):
    #the pad's threshold (0.55 vdd) and offset (0.8 ns) unknown to the host,
    #threshold noise 0.2% of vdd rms and 30 ps jitter. one 100 pf reference
    #added to a 50 pf bus gives k, then 16 rises a load
    sda, scl = bus(50.0, r, **NOISY)
    _, doc = doctor([sda, scl], tap=tap, seed=seed)
    bare = doc.delays(dr.SDA, 32)
    sda.c += 100 * PF
    doc.cal[dr.SDA].from_ref(bare, doc.delays(dr.SDA, 32), 100.0)
    out = []
    for c in LOADS:
        sda.c = c * PF
        m, sd = doc.capacitance(dr.SDA, 16)
        out.append((c, m - c, sd))
    return out


def test_capacitance_20_to_400_pf():
    #within 1 pf or 1% of c, whichever is more, at 2.2k and 4.7k, at the
    #model's 180 ps taps and at 140 ps
    worst, spread, low = 0.0, {}, {}
    for r in (4700, 2200):
        for tap in (180, 140):
            for seed in range(3):
                for c, err, sd in cap_sweep(r, tap, seed):
                    worst = max(worst, abs(err) / max(1.0, 0.01 * c))
                    spread[(r, c)] = max(spread.get((r, c), 0), sd)
                    if c == LOADS[0]:
                        low.setdefault(r, []).append(err)
                    assert abs(err) <= max(1.0, 0.01 * c), (r, tap, seed, c, err)
    print("worst error / max(1 pf, 1%%): %.3f" % worst)
    #at the lightest load the error is mostly the pad delay left in
    print("mean error at 20 pf:", {r: round(sum(e) / len(e), 2) for r, e in low.items()})
    print("worst one rise spread, pf:", {k: round(v, 2) for k, v in sorted(spread.items())})


def test_known_pullup_needs_the_threshold():
    #no parts: k from the pull-up and vth guessed at 0.5. right threshold,
    #only the pad offset is left; a 0.55 threshold reads c 15% high
    for vth, lo, hi in ((0.5, 0.0, 0.01), (0.55, 0.14, 0.16)):
        sda, scl = bus(220.0, 4700, vth=vth, offset_ps=800)
        _, doc = doctor([sda, scl])
        doc.cal[dr.SDA].from_r(4700, 0.5)
        m, _ = doc.capacitance(dr.SDA, 8)
        rel = m / 220 - 1
        print("vth %.2f: c reads %+.2f%%" % (vth, 100 * rel))
        assert lo <= rel < hi, (vth, rel)


def test_rise_time_against_um10204():
    #the 30% to 70% rise time from the delay, with the pull-up known so the
    #threshold comes out of the reference calibration
    sda, scl = bus(50.0, 4700, vth=0.55, offset_ps=800)
    _, doc = doctor([sda, scl])
    bare = doc.delays(dr.SDA, 8)
    sda.c += 100 * PF
    cal = doc.cal[dr.SDA]
    cal.from_ref(bare, doc.delays(dr.SDA, 8), 100.0)
    cal.r = 4700
    for c, ok in ((47, "fm"), (220, "sm"), (400, None)):
        sda.c = c * PF
        d = sum(doc.delays(dr.SDA, 8)) / 8
        tr = cal.rise_ns(d)
        want = dr.LN_30_70 * 4700 * c * 1e-3
        assert abs(tr / want - 1) < 0.01, (c, tr, want)
        fits = [m for m in ("fm+", "fm", "sm") if tr <= dr.TR_MAX_NS[m]]
        assert (fits[0] if fits else None) == ok, (c, tr)
        print("%d pf at 4.7k: tr %.0f ns, model %.0f" % (c, tr, want))


def test_fingertip_step():
    #a 100 pf bus at 4.7k, windows of 16: no step for three windows, then
    #5 pf more is one
    sda, scl = bus(100.0, 4700, **NOISY)
    _, doc = doctor([sda, scl])
    doc.cal[dr.SDA].from_r(4700, 0.55)
    base = doc.watch(dr.SDA)
    for _ in range(3):
        r = doc.watch(dr.SDA)
        assert not r["step"], r
    sda.c += 5 * PF
    r = doc.watch(dr.SDA)
    print("baseline %.2f pf, spread %.2f; after +5 pf change %.2f" % (base["mean"], base["spread"], r["change"]))
    assert r["step"] and abs(r["change"] - 5) < 0.5, r
    assert doc.log.kinds() == ["step"]


def test_bus_clear_frees_a_jammed_target():
    #held through n more clocks: the doctor sees sda held, clocks it free
    #in n, stops, and finds the line rising again. one that never lets go
    #is reported after nine clocks and the stop
    for n in (1, 4, 8, 9, 30):
        sda, scl = bus(100.0)
        jam = Jammed(SDA, SCL, n)
        _, doc = doctor([sda, scl], [jam])
        doc.cal[dr.SDA].from_r(4700)
        assert doc.delays(dr.SDA, 1, timeout=500) is None
        got = doc.clear()
        want = n if n <= 9 else None
        assert got == want, (n, got)
        assert doc.log.kinds() == ["held", "clear"]
        assert doc.log.events[1][2] == dict(clocks=want, freed=n <= 9)
        if n <= 9:
            m, _ = doc.capacitance(dr.SDA, 4)
            assert abs(m - 100) < 1, m


def test_stretch_and_its_timeout():
    #a target holding scl s clocks from each fall it sees, 2 clocks after
    #the pad: the low time comes back to within a clock; past the timeout
    #it is logged as scl held
    for s in (100, 600, 3000):
        sda, scl = bus(100.0)
        st = Stretcher(SCL, s)
        _, doc = doctor([sda, scl], [st])
        doc.mean[dr.SCL] = dr.REL_LAT + scl.delay_ps() / PERIOD_PS
        held = doc.stretch(timeout=2000)
        if s < 2000:
            low = dr.HOLD + held
            assert abs(low - (s + 2)) < 1, (s, low)
            assert doc.log.kinds() == ["stretch"]
        else:
            assert held is None and doc.log.kinds() == ["scl held"]


def test_clock_op_sees_scl_held_past_its_timeout():
    #a stretch longer than the clock op's timeout shows as scl low in its
    #samples, and the bus clear logs it
    sda, scl = bus(100.0)
    _, doc = doctor([sda, scl], [Stretcher(SCL, 800)])
    doc.clear(timeout=300)
    assert doc.log.kinds()[0] == "scl held", doc.log.text()


def test_nack_is_logged():
    sda, scl = bus(100.0)
    dev = I2cTarget(SCL, SDA, 0x50, {})
    _, doc = doctor([sda, scl], [Held(dev)])
    assert [doc.probe(a) for a in (0x50, 0x51, 0x50)] == [True, False, True]
    assert doc.log.kinds() == ["nack"] and doc.log.events[0][2] == dict(addr="0x51")


def test_log_on_the_48_bit_timebase():
    #tb starts 3000 clocks short of a 2^24 wrap, high bits set: a lockup,
    #its recovery, a stretch and a nack, each dated right across the wrap
    tb0 = (0x5A5A << 24) - 3000
    sda, scl = bus(100.0)
    dev = I2cTarget(SCL, SDA, 0x50, {})
    targets = [Jammed(SDA, SCL, 3), Held(dev), Stretcher(SCL, 120)]
    chip, doc = doctor([sda, scl], targets, tb0=tb0)
    assert doc.delays(dr.SDA, 1, timeout=500) is None
    assert doc.clear() == 3
    doc.mean[dr.SCL] = dr.REL_LAT + scl.delay_ps() / PERIOD_PS
    doc.stretch()
    assert not doc.probe(0x51)
    tbs = [tb for tb, _, _ in doc.log.events]
    assert doc.log.kinds() == ["held", "clear", "stretch", "nack"]
    assert tbs == sorted(tbs) and tbs[0] >= tb0 << 8 and tbs[-1] <= (tb0 + chip.n) << 8
    assert tbs[0] >> 32 == 0x5A59 and tbs[-1] >> 32 == 0x5A5A, [hex(t) for t in tbs]
    print(doc.log.text())
