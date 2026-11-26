# SPDX-FileCopyrightText: © 2026 Krystian Filipek
# SPDX-License-Identifier: Apache-2.0

#host bus, program sram and the tdc line at 60 mhz

import os
import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, RisingEdge, Timer

from bus import Pins
from host import Host

GL = os.environ.get("GATES") == "yes"
T_PS = 16666
BUF_NS = float(os.environ.get("BUF_NS", "0.150"))


async def start(dut):
    cocotb.start_soon(Clock(dut.clk, T_PS, unit="ps").start())
    dut.ena.value = 1
    dut.uio_in.value = 0
    pins = Pins(dut.ui_in)
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1
    return pins, Host(dut, pins)


@cocotb.test()
async def id_and_scratch(dut):
    pins, h = await start(dut)
    assert await h.read(0x8000, 1) == [0xC10C]
    await h.write(0x8001, [0xBEEF])
    assert await h.read(0x8000, 2) == [0xC10C, 0xBEEF]


@cocotb.test()
async def program_memory_holds_four_banks(dut):
    pins, h = await start(dut)
    rng = random.Random(1)
    words = [rng.randrange(0x10000) for _ in range(256)]
    await h.write(0x0000, words)
    assert await h.read(0x0000, 256) == words
    assert await h.read(0x0042, 3) == words[0x42:0x45]


@cocotb.test(skip=GL)
async def tdc_code_tracks_the_edge(dut):
    pins, h = await start(dut)
    pps = pins.bit(3)
    pps.set(0)
    last = None
    for i, off in enumerate((2.0, 6.0, 10.0, 14.0)):
        await RisingEdge(dut.clk)
        await Timer(off, unit="ns")
        pps.set(1)
        await ClockCycles(dut.clk, 20)
        pps.set(0)
        await ClockCycles(dut.clk, 20)
        code, hits = await h.read(0x8002, 2)
        want = (T_PS / 1000 - off) / BUF_NS
        dut._log.info(f"edge {off} ns after the clock: code {code}, want {want:.1f}")
        assert hits == i + 1
        assert abs(code - want) <= 2, (off, code, want)
