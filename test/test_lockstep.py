#programs run on the rtl and the model together, compared every clock

import os

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles

from bus import Pins
from host import Host
from lockstep import ENG_BASE, T_PS, Lockstep, Waveform

GL = os.environ.get("GATES") == "yes"
HERE = os.path.dirname(__file__)
TX = 4


def prog(name):
    return open(os.path.join(HERE, "..", "programs", name + ".pasm")).read()


async def setup(dut, wave=None):
    cocotb.start_soon(Clock(dut.clk, T_PS, unit="ps").start())
    dut.ena.value = 1
    dut.uio_in.value = 0
    pins = Pins(dut.ui_in)
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1
    return Lockstep(dut, Host(dut, pins), wave)


async def rx_all(ls, e):
    #what the rtl pushed, against what the model pushed
    got = []
    while True:
        st = (await ls.h.read(ENG_BASE + 0x20 * e + 12, 1))[0]
        if (st >> 4) & 7 == 0:
            break
        lo, hi = await ls.h.read(ENG_BASE + 0x20 * e + 10, 2)
        got.append(lo | (hi << 16))
    want = []
    while True:
        v = ls.chip.pop_rx(e)
        if v is None:
            break
        want.append(v)
    assert got == want, (got, want)
    return got


@cocotb.test(skip=GL)
async def uart_tx(dut):
    ls = await setup(dut)
    await ls.program(0, prog("uart_tx"), out_base=TX, side_base=TX,
                     nco_inc=(1 << 32) // 24)
    await ls.pins(dirs=1 << TX)
    for ch in b"Ok":
        await ls.push(0, ch)
    await ls.run(600)


@cocotb.test(skip=GL)
async def spi_ctrl_against_a_fixed_miso(dut):
    w = Waveform()
    for i in range(40):
        w.edge(10, 3.4 + 7 * i, i & 1)  #miso on uio[0] toggles away
    ls = await setup(dut, w)
    await ls.program(0, prog("spi_ctrl"), side_base=4, out_base=5, set_base=6,
                     in_base=10, out_right=False, in_right=False)
    await ls.pins(out=1 << 6, dirs=0b111 << 4)
    for b in (0x9F, 0x3C):
        await ls.push(0, b << 24)
    await ls.run(300)
    await rx_all(ls, 0)


TIMEOUT = """
    set to, 50
    wait 1 gpio 3
    jmp f, gaveup
    set x, 1
    jmp done
gaveup:
    set x, 2
done:
    mov isr, x
    push
stop:
    jmp stop
"""


@cocotb.test(skip=GL)
async def timeout_flags(dut):
    ls = await setup(dut)
    await ls.program(0, TIMEOUT)
    await ls.run(120)
    assert await rx_all(ls, 0) == [2]


@cocotb.test(skip=GL)
async def pair_runs_a_long_program(dut):
    body = "\n".join(f"    set x, {i % 32}" for i in range(40))
    ls = await setup(dut)
    await ls.program(0, body + "\n    mov isr, x\n    push\nstop:\n    jmp stop\n", pair=True)
    await ls.run(80)
    assert await rx_all(ls, 0) == [39 % 32]


@cocotb.test(skip=GL)
async def irq_between_engines(dut):
    ls = await setup(dut)
    await ls.program(0, "    irq wait 1\n    set x, 7\n    mov isr, x\n    push\ns:\n    jmp s\n")
    await ls.program(1, "    wait 1 irq 1\n    set y, 9\n    mov isr, y\n    push\ns:\n    jmp s\n")
    await ls.run(40)
    assert await rx_all(ls, 1) == [9]
    assert await rx_all(ls, 0) == [7]


@cocotb.test(skip=GL)
async def deadline_and_timebase_agree(dut):
    src = """
    mov t, tb
    mov isr, tb
    push
    pull block
    mov x, osr
    add t, x
    wait time
    set pins, 1
s:
    jmp s
"""
    ls = await setup(dut)
    await ls.program(0, src, set_base=TX)
    await ls.pins(dirs=1 << TX)
    await ls.push(0, 200 << 8)
    await ls.run(260)
    await rx_all(ls, 0)
