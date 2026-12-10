#v3.1 core rtl lockstep tests: sigma-delta vcxo dac, hardware debugger
#(single-step + 6-bit pc breakpoint), and pin 19 hardware coincidence mode

import os

import cocotb
from cocotb.triggers import ClockCycles, RisingEdge, Timer

from lockstep import ENG_BASE, Waveform
from test_lockstep import setup

GL = os.environ.get("GATES") == "yes"
DAC_VAL, DAC_CTRL, DBG_STEP = 0x801C, 0x801D, 0x801E


@cocotb.test(skip=GL)
async def dac_manual_duty_cycle_and_pin9_mux(dut):
    ls = await setup(dut)
    h = ls.h
    #dac disabled: uo[7] follows pin 9
    await ls.pins(out=1 << 9)
    await ClockCycles(dut.clk, 2)
    assert int(dut.uo_out.value) >> 7 & 1 == 1
    await ls.pins(out=0)
    await ClockCycles(dut.clk, 2)
    assert int(dut.uo_out.value) >> 7 & 1 == 0

    #dac enabled at 25% (0x4000) in lockstep, then 75% (0xc000)
    await ls.program(0, ".wrap_target\n nop\n.wrap")
    await ls.dac(0x4000, en=True, auto=False)
    assert await h.read(DAC_VAL, 2) == [0x4000, 1]
    seen = []

    def sample(n):
        seen.append(int(dut.uo_out.value) >> 7 & 1)

    await ls.run(512, at={n: (lambda n=n: sample(n)) for n in range(512)})
    assert sum(seen) == 128, sum(seen)

    #switch to 75% (0xc000) and verify exact duty cycle over 256 clocks
    await ls.dac(0xC000, en=True, auto=False)
    assert await h.read(DAC_VAL, 1) == [0xC000]
    ones = 0
    for _ in range(256):
        await RisingEdge(dut.clk)
        await Timer(1, unit="ps")
        ones += int(dut.uo_out.value) >> 7 & 1
    assert ones == 192, ones

    #disable dac: uo[7] returns to pin 9 and dac_acc/dac_out clear
    await ls.pins(out=1 << 9)
    await ls.dac(0xC000, en=False, auto=False)
    await ClockCycles(dut.clk, 3)
    assert int(dut.uo_out.value) >> 7 & 1 == 1
    assert int(ls.top.dac_acc.value) == 0 and int(ls.top.dac_out.value) == 0


@cocotb.test(skip=GL)
async def dac_auto_latches_engine0_y_on_irq7(dut):
    prog = """
    .wrap_target
        pull block
        out y, 32
        irq 7
    .wrap
    """
    ls = await setup(dut)
    await ls.program(0, prog)
    await ls.push(0, 0x1234A000)
    await ls.dac(0x0000, en=True, auto=True)
    assert await ls.h.read(DAC_CTRL, 1) == [0b11]
    ones = []

    await ls.run(300, at={n: (lambda: ones.append(int(dut.uo_out.value) >> 7 & 1))
                          for n in range(20, 276)})
    assert ls.chip.dac_val == 0xA000
    assert await ls.h.read(DAC_VAL, 1) == [0xA000]
    assert sum(ones) == 160, sum(ones)  #256 * 0xa000 / 0x10000 = 160


@cocotb.test(skip=GL)
async def debugger_single_step_one_clock(dut):
    prog = """
    .wrap_target
        set x, 1
        set x, 2
        set x, 3
        set y, 7
    .wrap
    """
    ls = await setup(dut)
    await ls.program(0, prog)
    snaps = []

    async def host():
        for _ in range(4):
            await ls.h.write(DBG_STEP, [1])
            await ClockCycles(dut.clk, 5)
            st = (await ls.h.read(ENG_BASE + 12, 1))[0]
            snaps.append((st >> 10, ls.chip.eng[0].x, ls.chip.eng[0].y))

    await ls.run(3500, host=host, start=False)
    assert snaps == [(1, 1, 0), (2, 2, 0), (3, 3, 0), (0, 3, 7)], snaps
    assert int(ls.top.enable.value) == 0


@cocotb.test(skip=GL)
async def debugger_breakpoint_halts_and_resumes(dut):
    prog = """
    .wrap_target
        set x, 10
        set x, 11
        set x, 12
        set x, 31
        set y, 5
    .wrap
    """
    ls = await setup(dut)
    await ls.program(0, prog)
    await ls.breakpoint(0, 3, True)
    assert await ls.h.read(ENG_BASE + 17, 1) == [3 | (1 << 8)]
    seen = {}

    async def host():
        while not (int(dut.uo_out.value) >> 1 & 1):
            await RisingEdge(dut.clk)
        seen["hit1_irq"] = int(dut.uo_out.value) >> 1 & 1
        seen["hit1_reg"] = (await ls.h.read(DBG_STEP, 1))[0]
        seen["hit1_bp"] = (await ls.h.read(ENG_BASE + 17, 1))[0]
        seen["hit1_pc_x"] = (ls.chip.eng[0].pc, ls.chip.eng[0].x)
        #single-step across the armed breakpoint
        await ls.h.write(DBG_STEP, [1])
        await ClockCycles(dut.clk, 10)
        seen["after_step"] = (ls.chip.eng[0].pc, ls.chip.eng[0].x,
                              (await ls.h.read(DBG_STEP, 1))[0],
                              int(dut.uo_out.value) >> 1 & 1)
        #resume with breakpoint still armed: wraps around and halts at pc=3 again
        await ls.h.write(0x8016, [1])
        while not (int(dut.uo_out.value) >> 1 & 1):
            await RisingEdge(dut.clk)
        seen["hit2"] = (ls.chip.eng[0].pc, ls.chip.eng[0].x, ls.chip.eng[0].y,
                        (await ls.h.read(DBG_STEP, 1))[0])

    await ls.run(3500, host=host)
    assert seen["hit1_irq"] == 1
    assert seen["hit1_reg"] == 1
    assert seen["hit1_bp"] == (3 | (1 << 8) | (1 << 9))
    assert seen["hit1_pc_x"] == (3, 12)
    assert seen["after_step"] == (4, 31, 0, 0)
    assert seen["hit2"] == (3, 12, 5, 1)


@cocotb.test(skip=GL)
async def pin19_coincidence_and_vs_xor(dut):
    combos = [(0, 0), (0, 1), (1, 0), (1, 1)]
    for mode_and in (False, True):
        w = Waveform()
        for i, (a, b) in enumerate(combos):
            w.edge(0, 4.3 + 8 * i, a)
            w.edge(1, 4.3 + 8 * i, b)
        ls = await setup(dut, w)
        await ls.program(0, ".wrap_target\n nop\n.wrap")
        await ls.xor(0, 1, mode_and=mode_and)
        want_reg = 0 | (1 << 8) | (int(mode_and) << 15)
        assert await ls.h.read(0x8017, 1) == [want_reg]
        got = {}

        def capture(i):
            got[i] = (int(ls.top.pad.value) >> 19) & 1

        await ls.run(48, at={4 + 8 * i + 2: (lambda i=i: capture(i)) for i in range(4)})
        for i, (a, b) in enumerate(combos):
            want = (a & b) if mode_and else (a ^ b)
            assert got[i] == want, (mode_and, (a, b), got[i], want)
