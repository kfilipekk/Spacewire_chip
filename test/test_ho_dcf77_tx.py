#dcf77_tx on the rtl in lockstep with the model. the scaled nco setting has
#a 20 ms tick on a 1 khz clock: tick every 20 clocks, 1 second is 1000 clocks.

import os

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles

from bus import Pins
from host import Host
from lockstep import T_PS, Lockstep

GL = os.environ.get("GATES") == "yes"
HERE = os.path.dirname(__file__)
TX = 4
SCALED_INC = round((1 << 32) * 50 / 1000)
RUN_CLOCKS = 4000


def prog(name):
    return open(os.path.join(HERE, "..", "programs", name + ".pasm")).read()


def dcf77_word(minute, hour, day, weekday, month, year, special=0):
    b = [0] * 59

    def put(lo, n, v):
        for i in range(n):
            b[lo + i] = (v >> i) & 1

    for i in range(14):
        b[1 + i] = (special >> i) & 1
    b[20] = 1
    put(21, 4, minute % 10)
    put(25, 3, minute // 10)
    b[28] = sum(b[21:28]) & 1
    put(29, 4, hour % 10)
    put(33, 2, hour // 10)
    b[35] = sum(b[29:35]) & 1
    put(36, 4, day % 10)
    put(40, 2, day // 10)
    put(42, 3, weekday)
    put(45, 4, month % 10)
    put(49, 1, month // 10)
    put(50, 4, year % 10)
    put(54, 4, year // 10)
    b[58] = sum(b[36:58]) & 1
    return sum(v << i for i, v in enumerate(b))


async def setup(dut, wave=None):
    cocotb.start_soon(Clock(dut.clk, T_PS, unit="ps").start())
    dut.ena.value = 1
    dut.uio_in.value = 0
    pins = Pins(dut.ui_in)
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1
    return Lockstep(dut, Host(dut, pins), wave)


def pin_edges(trace, pin, level):
    return [n for n in range(1, len(trace))
            if (trace[n] >> pin) & 1 == level and (trace[n - 1] >> pin) & 1 != level]


@cocotb.test(skip=GL)
async def dcf77_tx_rtl_lockstep(dut):
    ls = await setup(dut)
    word = dcf77_word(45, 23, 18, 5, 12, 26, special=0b101)
    await ls.program(0, prog("dcf77_tx"), side_base=TX, out_right=True,
                     pull_thresh=32, nco_inc=SCALED_INC)
    await ls.pins(dirs=1 << TX)
    await ls.push(0, word & 0xFFFFFFFF)
    await ls.push(0, word >> 32)
    await ls.run(RUN_CLOCKS)
    trace = ls.chip.trace
    rises = pin_edges(trace, TX, 1)
    falls = pin_edges(trace, TX, 0)
    assert len(rises) == 4 and len(falls) == 4, (rises, falls)
    assert [b - a for a, b in zip(rises, rises[1:])] == [1000] * 3, rises
    bits = [(word >> k) & 1 for k in range(4)]
    for k, (r, f) in enumerate(zip(rises, falls)):
        want = 100 if bits[k] == 0 else 200
        assert abs((f - r) - want) <= 4, (k, f - r, want)
