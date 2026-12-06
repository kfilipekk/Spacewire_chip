# SPDX-FileCopyrightText: © 2026 Krystian Filipek
# SPDX-License-Identifier: Apache-2.0

#host bus, program sram and the tdc line at 60 mhz

import os
import random
import sys

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, RisingEdge, Timer

from bus import Pins, Probe, Uart
from host import Host

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "tools"))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
from pasm import assemble  # noqa: E402
from pemu import DEFAULTS, ENG_BASE, cfg_regs  # noqa: E402

GL = os.environ.get("GATES") == "yes"
SDF = bool(os.environ.get("SDF"))  #gate level with real delays
T_PS = 16666
BUF_NS = float(os.environ.get("BUF_NS", "0.090"))
TAP_NS = 2 * BUF_NS  #two buffers a tap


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
async def program_memory_holds_every_bank(dut):
    pins, h = await start(dut)
    rng = random.Random(1)
    #bank b is 32 words at 64 * b
    banks = [[rng.randrange(0x10000) for _ in range(32)] for _ in range(3)]
    await h.unlock()
    for b, words in enumerate(banks):
        await h.write(64 * b, words)
    for b, words in enumerate(banks):
        assert await h.read(64 * b, 32) == words, b
    assert await h.read(64 * 2 + 5, 3) == banks[2][5:8]


@cocotb.test(skip=GL and not SDF)
async def tdc_code_tracks_the_edge(dut):
    pins, h = await start(dut)
    pps = pins.bit(3)
    pps.set(0)
    await ClockCycles(dut.clk, 5)  #reset comes out a couple of clocks late
    if SDF:
        #cal resets for 180 ps taps and masks the line past it: the placed
        #taps are shorter, so open the mask to the whole line
        await h.write(0x802C, [190])
    offs, codes = (2.0, 6.0, 10.0, 14.0), []
    for i, off in enumerate(offs):
        await RisingEdge(dut.clk)
        await Timer(off, unit="ns")
        pps.set(1)
        await ClockCycles(dut.clk, 20)
        code, hits = await h.read(0x8022, 2)
        code &= 0xFF
        pps.set(0)
        await ClockCycles(dut.clk, 20)
        want = (T_PS / 1000 - off) / TAP_NS
        dut._log.info(f"edge {off} ns after the clock: code {code}, want {want:.1f}")
        assert hits == 2 * i + 1  #the falls count too
        codes.append(code)
        if not SDF:
            assert abs(code - want) <= 2, (off, code, want)
    if SDF:
        #the placed line's own taps: the codes have to fall in a straight line
        tap = (offs[-1] - offs[0]) / (codes[0] - codes[-1])
        dut._log.info(f"delay line taps of {tap * 1000:.0f} ps from the sdf")
        assert 0.08 < tap < 0.25, tap
        for off, code in zip(offs, codes):
            assert abs(code - (codes[0] - (off - offs[0]) / tap)) <= 3, (off, code)


@cocotb.test(skip=GL)
async def ring_calibrates_the_taps(dut):
    #the ring on channel 1: its longest count in a window is a clock in
    #taps, 16.666 ns over 180 ps here
    pins, h = await start(dut)
    await h.write(0x802D, [31])
    await ClockCycles(dut.clk, 3 * (1 << 14))
    cal, _, recip = await h.read(0x802C, 3)
    dut._log.info(f"taps a clock {cal}, 2^16 over it {recip}")
    #an edge shows once it is past the first tap, so the count can reach one
    #more than a whole clock's worth
    whole = int(T_PS / 1000 / TAP_NS)
    assert whole <= cal <= whole + 1, cal
    assert recip == (1 << 16) // cal


async def load(h, e, name, **cfg):
    #what host/pemu.py does, over the cocotb spi driver
    prog = assemble(open(os.path.join(os.path.dirname(__file__), "..", "programs",
                                      name + ".pasm")).read())
    c = dict(DEFAULTS)
    c.update(prog.config())
    c.update(cfg)
    await h.unlock()
    await h.write(64 * e, prog.words)
    regs = cfg_regs(c)
    await h.write(ENG_BASE + 0x20 * e + 1, [regs[k] for k in range(1, 8)])
    await h.write(ENG_BASE + 0x20 * e + 13, [regs[k] for k in range(13, 17)])


@cocotb.test()
async def uart_both_ways_from_the_pins(dut):
    #only the chip's pins, so it runs the same on the gate level netlist:
    #uart_tx out on pin 4 (uo[2]), uart_rx in on pin 0 (ui[4])
    pins, h = await start(dut)
    bit = 32
    rx_in = pins.bit(4)
    rx_in.set(1)
    await load(h, 0, "uart_tx", out_base=4, side_base=4, nco_inc=(1 << 32) // bit)
    await load(h, 1, "uart_rx", in_base=0, nco_inc=(1 << 32) // bit)
    await h.write(0x8012, [1 << 4, 0])      #pin 4 an output
    await h.write(0x8016, [0b011])
    out = cocotb.start_soon(Uart(dut.clk, bit, rx=Probe(dut.uo_out, 2)).recv(2))
    for ch in b"hi":
        await h.write(ENG_BASE + 8, [ch, 0])
    assert await out == b"hi"
    await Uart(dut.clk, bit, tx=rx_in).send(b"\x5a")
    await ClockCycles(dut.clk, 4 * bit)
    lo, hi = await h.read(ENG_BASE + 0x20 + 10, 2)
    assert lo & 0xFF == 0x5A, hex(lo)
