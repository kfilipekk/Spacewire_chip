#v3.2 rtl lockstep and hardware feature tests: rev/cap, fjoin_tx/rx,
#ch2 vernier trim, uo[3] skew trim, spi crc-8, watchdog, short-pulse tot
import os
import sys

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, Edge, RisingEdge, Timer

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "tools"))
from pasm import assemble  # noqa: E402
from bus import Pins  # noqa: E402
from host import Host, FLIP, HOLD  # noqa: E402
from lockstep import Lockstep, T_PS  # noqa: E402

PROG = os.path.join(os.path.dirname(__file__), "..", "programs")
ENG = 0x8100
GL = os.environ.get("GATES") == "yes"


async def boot(dut):
    cocotb.start_soon(Clock(dut.clk, T_PS, unit="ps").start())
    dut.ena.value = 1
    dut.ui_in.value = 0x04
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 5)
    pins = Pins(dut.ui_in)
    return Host(dut, pins)


@cocotb.test()
async def rev_cap_and_prog_readback(dut):
    #verify v3.2 rev/cap constants and zero-flop u_eng.ir program readback
    h = await boot(dut)
    assert (await h.read(0x8000, 1))[0] == 0xC10C
    assert (await h.read(0x8002, 1))[0] == 0x0330
    assert (await h.read(0x8003, 1))[0] == 0x3FFF
    assert (await h.read(0x801F, 1))[0] == 0x0001
    await h.unlock()
    pat = [0x1234, 0x5678, 0x9ABC, 0xDEF0]
    await h.write(0, pat)
    got = await h.read(0, len(pat))
    assert got == pat, f"prog readback {got} != {pat}"


@cocotb.test(skip=GL)
async def fjoin_tx_rx_lockstep(dut):
    #4-deep joined tx on engine 0 feeding pin 4 -> 4-deep joined rx on engine 1
    h = await boot(dut)
    ls = Lockstep(dut, h)
    p_tx = assemble("""
    .program ptx
    .wrap_target
        pull block
        out pins, 1
        mov x, osr
    .wrap
    """)
    p_rx = assemble("""
    .program prx
        set x, 4
    .wrap_target
    next:
        mov isr, x
        push block
        jmp x--, next
    .wrap
    """)
    await ls.program(0, p_tx, out_base=4, out_count=1, fjoin_tx=True)
    await ls.program(1, p_rx, fjoin_rx=True)
    #pre-fill 4 words into engine 0's joined tx fifo before start
    words = [0xA1A1A1A1, 0xB2B2B2B2, 0xC3C3C3C3, 0xD4D4D4D4]
    await h.write(ENG + 8, [x for v in words for x in (v & 0xFFFF, v >> 16)], FLIP)
    for v in words:
        assert ls.chip.push_tx(0, v)
    st0 = (await h.read(ENG + 12, 1))[0]
    assert (st0 & 7) == 4, f"expected tx level 4, got {st0 & 7}"
    await ls.run(30)
    st1 = (await h.read(ENG + 0x20 + 12, 1))[0]
    assert ((st1 >> 4) & 7) == 4, f"expected rx level 4, got {(st1 >> 4) & 7}"
    got = []
    for _ in range(4):
        lo, hi = await h.read(ENG + 0x20 + 10, 2)
        got.append(lo | (hi << 16))
    assert got == [4, 3, 2, 1], f"joined rx got {got}"


@cocotb.test(skip=GL)
async def vernier_ch2_and_uo3_skew_sweep(dut):
    #ch2 vernier trim monotonically increases ch2-ch1 delay on shared test pulse
    h = await boot(dut)
    await h.write(0x802D, [30 | (30 << 8)])  #ch1/ch2 = test pulse
    await h.write(0x802F, [1 << 11])          #interleave=1
    diffs = []
    for trim in (0, 2, 4, 8, 12):
        await h.write(0x801F, [trim])
        await h.write(0x802F, [(1 << 11) | 0x8000])  #toggle test pulse
        await ClockCycles(dut.clk, 6)
        c1 = (await h.read(0x8026, 1))[0] & 0xFF
        c2 = (await h.read(0x802A, 1))[0] & 0xFF
        diffs.append(c1 - c2)
    assert diffs == sorted(diffs) and diffs[-1] > diffs[0], f"ch2 vernier sweep not monotonic: {diffs}"

    #uo[3] skew trim monotonically delays uo_out[3] relative to pin_out[5]
    await h.write(0x8010, [0])
    dlys = []
    for trim in (0, 1, 4, 8, 15):
        await h.write(0x801F, [1 | (trim << 4)])
        await h.write(0x8010, [0])
        await ClockCycles(dut.clk, 2)
        t_pin = [None]
        t_pad = [None]

        async def watch_pad():
            while True:
                await Edge(dut.uo_out)
                if (int(dut.uo_out.value) >> 3) & 1:
                    t_pad[0] = cocotb.utils.get_sim_time("ps")
                    return

        async def watch_pin():
            while True:
                await Edge(dut.user_project.u_core.pin_out)
                if (int(dut.user_project.u_core.pin_out.value) >> 5) & 1:
                    t_pin[0] = cocotb.utils.get_sim_time("ps")
                    return

        t1 = cocotb.start_soon(watch_pin())
        t2 = cocotb.start_soon(watch_pad())
        await h.write(0x8010, [1 << 5])
        await t1
        await t2
        dlys.append(t_pad[0] - t_pin[0])
    #2 inverters * 45 ps = 90 ps per trim unit
    assert dlys == [90 * t for t in (0, 1, 4, 8, 15)], f"uo3 delays {dlys}"


@cocotb.test()
async def spi_crc8_accept_and_reject(dut):
    h = await boot(dut)
    await h.write(0x8001, [0x1111])
    assert (await h.read(0x8001, 1))[0] == 0x1111
    #enable spi write crc-8
    await h.write(0x8004, [1])
    h.crc_en = True
    #valid crc-8 write commits (single and multi-word burst)
    await h.write(0x8001, [0x2222])
    assert (await h.read(0x8001, 1))[0] == 0x2222
    await h.write(0x8010, [0x0030, 0x0001])
    assert (await h.read(0x8010, 2)) == [0x0030, 0x0001]
    #corrupted crc-8 frame is rejected, increments counter, sets err and irq
    await h.write(0x8001, [0x9999], bad_crc=0x01)
    assert (await h.read(0x8001, 1))[0] == 0x2222  #old value preserved
    st = (await h.read(0x8004, 1))[0]
    assert (st & 3) == 3 and (st >> 8) == 1, f"spi_cfg {st:04x}"
    assert (int(dut.uo_out.value) >> 1) & 1 == 1, "host_irq not raised on crc err"
    #clear error + disable crc
    await h.write(0x8004, [2])
    h.crc_en = False
    assert (await h.read(0x8004, 1))[0] == 0


@cocotb.test(skip=GL)
async def wdt_safe_hiz_and_auto_resync(dut):
    h = await boot(dut)
    #drive bidir pin 10 high and output pin 6 high, then let wdt expire in safe mode
    await h.write(0x8010, [(1 << 6) | (1 << 10)])
    await h.write(0x8012, [1 << 10])
    assert int(dut.uio_oe.value) == 0x01
    assert (int(dut.uo_out.value) >> 4) & 1 == 1
    await h.write(0x8005, [2])  #load=2 ticks (/16 = 32..48 clocks)
    await h.write(0x8006, [1])  #en=1, mode=0 (safe), presc=0
    await ClockCycles(dut.clk, 70)
    st = (await h.read(0x8006, 1))[0]
    assert (st >> 8 & 1) == 1 and (st >> 9 & 1) == 1, f"wdt_ctrl {st:04x}"
    assert int(dut.uio_oe.value) == 0x00, "wdt_safe did not tri-state uio_oe"
    assert (int(dut.uo_out.value) >> 2) == 0, "wdt_safe did not force uo[7:2] low"
    assert (int(dut.uo_out.value) >> 1) & 1 == 1, "host_irq not raised on wdt_fired"
    #kick clears safe and restores pins
    await h.write(0x8006, [0x8000])  #disable + kick
    await ClockCycles(dut.clk, 2)
    assert int(dut.uio_oe.value) == 0x01

    #mode=1 autonomous tmr resync restarts engines on timeout
    ls = Lockstep(dut, h)
    p = assemble(".program p\n.wrap_target\n jmp x--, loop\nloop:\n.wrap")
    await ls.tmr(True)
    for e in range(3):
        await ls.program(e, p)
    await h.write(0x8019, [1])  #resync run all 3
    await h.write(0x8005, [1])
    await h.write(0x8006, [3])  #en=1, mode=1 (auto resync), presc=0
    await ClockCycles(dut.clk, 50)
    st = (await h.read(0x8006, 1))[0]
    assert (st >> 8 & 1) == 1 and (st >> 9 & 1) == 0, f"wdt resync ctrl {st:04x}"
    assert (await h.read(0x8016, 1))[0] == 7


@cocotb.test(skip=GL)
async def muon_tot_short_rtl_lockstep(dut):
    h = await boot(dut)
    ls = Lockstep(dut, h)
    src = open(os.path.join(PROG, "muon_tot_short.pasm")).read()
    p_rise = assemble(src, defines={"CH": 33, "EDGE": 1})
    p_fall = assemble(src, defines={"CH": 34, "EDGE": 2})
    await ls.tdc(0, 0)
    await ls.program(1, p_rise, fjoin_rx=True)
    await ls.program(2, p_fall, fjoin_rx=True)
    ls.wave.edge(0, 10.0 - 1.5 / 16.666, 1)
    ls.wave.edge(0, 10.0 + 2.5 / 16.666, 0)
    rx = await ls.run(25, drain=[1, 2])
    assert len(rx[1]) == 1 and len(rx[2]) == 1
    tot_ns = ((rx[2][0] - rx[1][0]) & 0xFFFFFFFF) / 256.0 * 16.666
    assert abs(tot_ns - 4.0) < 0.3, f"rtl short tot {tot_ns:.3f} ns"
