#programs/i2c_doctor on the rtl against the model, on an rc bus
#(tools/i2c_bus.py) whose edges follow what the chip does, so the waveform
#grows as the run goes

import os
import sys

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, Lock, RisingEdge, Timer

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
from bus import Pins  # noqa: E402
from host import Host  # noqa: E402
from lockstep import ENG_BASE, T_PS, Lockstep, Waveform  # noqa: E402

GL = os.environ.get("GATES") == "yes"
HERE = os.path.dirname(__file__)
SDA, SCL = 10, 11
PINS = (1 << SDA) | (1 << SCL)
TICK = 60


class LiveLockstep(Lockstep):
    #edges reach the rtl a clock at a time: at clock m those in [m, m + 1).
    #the bus adds each at least a clock ahead and may take one back before
    #it comes, so each is looked up again when it is due
    async def _wave(self, t0):
        lo, m = -1e9, 0
        while True:
            for p, lst in list(self.wave.tr.items()):
                for t, lvl in [e for e in lst if lo <= e[0] < m + 1]:
                    cocotb.start_soon(self._fire(t0, p, t, lvl))
            lo, m = m + 1, m + 1
            await Timer(t0 + m * T_PS - cocotb.utils.get_sim_time("ps"), unit="ps")

    async def _fire(self, t0, p, t, lvl):
        dt = t0 + int(t * T_PS) - cocotb.utils.get_sim_time("ps")
        if dt > 0:
            await Timer(dt, unit="ps")
        if (t, lvl) in self.wave.tr.get(p, []):
            self.ext = (self.ext & ~(1 << p)) | (lvl << p)
            self.ext_changed.set()


async def setup(dut, targets):
    from i2c_bus import Line, RcBus
    cocotb.start_soon(Clock(dut.clk, T_PS, unit="ps").start())
    dut.ena.value = 1
    dut.uio_in.value = 0
    pins = Pins(dut.ui_in)
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1
    ls = LiveLockstep(dut, Host(dut, pins), Waveform(init=PINS))
    await ls.tdc(SDA, 0)
    await ls.tdc_cal(92)
    with open(os.path.join(HERE, "..", "programs", "i2c_doctor.pasm")) as f:
        src = f.read()
    await ls.program(0, src, out_base=SDA, in_base=SDA, set_base=SCL, in_right=False,
                     nco_inc=(1 << 32) // TICK)
    await ls.pins(od=PINS)
    lines = [Line(SDA, 4700, 100e-12, vnoise=0.002), Line(SCL, 4700, 100e-12)]
    ls.chip.devices.append(RcBus(ls.chip, lines, targets, seed=3))
    return ls, lines


async def ops(ls, words):
    #the first two go in before the start, the rest as the fifo has room.
    #these writes and the drain's reads share the spi port, one at a time
    for w in words[:2]:
        await ls.push(0, w)
    lock = Lock()

    def locked(f):
        async def g(*a, **k):
            async with lock:
                return await f(*a, **k)
        return g
    ls.h.read, ls.h.write = locked(ls.h.read), locked(ls.h.write)

    async def host():
        for w in words[2:]:
            while len(ls.chip.eng[0].tx) >= 2:
                await RisingEdge(ls.dut.clk)
            await ls.h.write(ENG_BASE + 8, [w & 0xFFFF, w >> 16])
    return host


@cocotb.test(skip=GL)
async def i2c_doctor_clears_a_jammed_bus(dut):
    #a target holds sda through 4 more clocks: the doctor's rise times out
    #with f set, its nine clocks show sda free after 4, a stop, and sda
    #then rises through 4.7k and 100 pf
    from i2c_bus import Jammed
    import i2c_doctor as dr
    ls, (sda, _) = await setup(dut, [Jammed(SDA, SCL, 4)])
    host = await ops(ls, [dr.rise_word(300, dr.SDA), dr.clock_word(2000),
                          dr.lines_word(dr.STOP), dr.rise_word(2000, dr.SDA)])
    flags = []
    got = await ls.run(2 * 9 * TICK + 4 * TICK + 2600, drain=0, host=host,
                       until=lambda: flags.append(ls.chip.eng[0].f) and False)
    assert len(got) == 6, got
    assert 1 in flags[:1000], "the first rise timed out"
    s = dr.samples(got[2])
    assert [d for d, _ in s] == [0, 0, 0, 0, 1, 1, 1, 1, 1] and all(c for _, c in s), s
    #the last crossing the bus made, from the pad letting go
    pin, n, t = ls.chip.devices[0].crossings[-1]
    d = dr.span(got[5], got[4])
    assert pin == SDA and 0 <= d - (dr.REL_LAT + t - n) < 2 * 180 / T_PS, (d, n, t)
    dut._log.info(f"sda rise after the clear: {d:.4f} clocks, rc {sda.delay_ps() / T_PS:.4f} with no noise")


@cocotb.test(skip=GL)
async def i2c_doctor_waits_out_a_stretch(dut):
    #a target holding scl 150 clocks from each fall: the clock op waits it
    #out every clock, and an scl rise times the stretch
    from i2c_bus import Stretcher
    import i2c_doctor as dr
    ls, (_, scl) = await setup(dut, [Stretcher(SCL, 150)])
    await ls.tdc(SCL, 0)
    host = await ops(ls, [dr.clock_word(2000, 0x0A5), dr.rise_word(2000, dr.SCL)])
    got = await ls.run(9 * (150 + 2 * TICK) + 1800, drain=0, host=host)
    assert len(got) == 4, got
    s = dr.samples(got[0])
    assert [d for d, _ in s] == [0, 1, 0, 1, 0, 0, 1, 0, 1] and all(c for _, c in s), s
    low = dr.HOLD + dr.span(got[3], got[2]) - dr.REL_LAT - scl.delay_ps() / T_PS
    assert abs(low - 152) < 1, low
    dut._log.info(f"scl held {low:.3f} clocks from the doctor's pull")
