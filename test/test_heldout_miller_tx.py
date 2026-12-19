#held out protocol miller_tx on the rtl in lockstep with tools/iss.py

import os

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles

from bus import Pins
from host import FLIP, Host
from lockstep import ENG_BASE, T_PS, Lockstep

GL = os.environ.get("GATES") == "yes"
HERE = os.path.dirname(__file__)
TX = 4


def prog(name):
    with open(os.path.join(HERE, "..", "programs", name + ".pasm")) as f:
        return f.read()


async def setup(dut):
    cocotb.start_soon(Clock(dut.clk, T_PS, unit="ps").start())
    dut.ena.value = 1
    dut.uio_in.value = 0
    pins = Pins(dut.ui_in)
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1
    return Lockstep(dut, Host(dut, pins))


def int_bits(val, n):
    return [(val >> i) & 1 for i in range(n)]


def bytes_bits(data):
    return [(b >> i) & 1 for b in data for i in range(8)]


def miller_decode(trace, pin, half_bit):
    #decode standard miller frames from edge clocks; each frame is start 0,
    #data bits, stop 0 separated by >= 3 bit cells (6 half bits) idle
    edges = [n for n in range(1, len(trace))
             if ((trace[n] >> pin) & 1) != ((trace[n - 1] >> pin) & 1)]
    frames = []
    i = 0
    bit = 2 * half_bit
    while i < len(edges):
        bits = [0]
        prev = 0
        t = edges[i]
        i += 1
        while i < len(edges):
            dt = edges[i] - t
            if dt >= 3 * bit - half_bit // 2:
                break
            units = round(dt / half_bit)
            assert abs(dt - units * half_bit) <= 1, (dt, half_bit)
            t = edges[i]
            i += 1
            if prev == 0:
                if units == 2:
                    bits.append(0)
                    prev = 0
                elif units == 3:
                    bits.append(1)
                    prev = 1
                else:
                    raise AssertionError(f"bad delta {units} half bits after 0")
            else:
                if units == 2:
                    bits.append(1)
                    prev = 1
                elif units == 3:
                    bits.extend([0, 0])
                    prev = 0
                elif units == 4:
                    bits.extend([0, 1])
                    prev = 1
                else:
                    raise AssertionError(f"bad delta {units} half bits after 1")
        if prev == 1:
            bits.append(0)
        frames.append(bits)
    return frames


@cocotb.test(skip=GL)
async def miller_tx_max_rate(dut):
    #3.75 mbaud (8 clocks/half bit), exact worst-case path on rtl in lockstep
    half_bit = 8
    ls = await setup(dut)
    await ls.program(0, prog("miller_tx"), out_base=TX, nco_inc=(1 << 32) // half_bit)
    await ls.pins(dirs=1 << TX)
    await ls.push(0, 16)
    await ls.push(0, 0xA500)
    await ls.run(2 * half_bit * 25)
    got = miller_decode(ls.chip.trace, TX, half_bit)
    assert got == [[0] + int_bits(0xA500, 16) + [0]], got


@cocotb.test(skip=GL)
async def miller_tx_multiword_stream(dut):
    #1.5 mbaud (20 clocks/half bit): stream a 40 bit two-word frame and a
    #back-to-back 8 bit frame ending in 1 over spi while running in lockstep
    half_bit = 20
    ls = await setup(dut)
    await ls.program(0, prog("miller_tx"), out_base=TX, nco_inc=(1 << 32) // half_bit)
    await ls.pins(dirs=1 << TX)
    await ls.push(0, 40)
    await ls.push(0, 0x81FF0055)

    async def feed():
        #initial two words were pulled at start; stream next two in one flip burst
        await ls.h.write(ENG_BASE + 8, [0x3C, 0, 8, 0], FLIP)
        while ((await ls.h.read(ENG_BASE + 12, 1))[0] & 7) >= 2:
            await ClockCycles(dut.clk, 32)
        await ls.h.write(ENG_BASE + 8, [0x81, 0])

    await ls.run(2 * half_bit * 72, host=feed)
    got = miller_decode(ls.chip.trace, TX, half_bit)
    want = [
        [0] + bytes_bits(b"\x55\x00\xff\x81\x3c") + [0],
        [0] + int_bits(0x81, 8) + [0],
    ]
    assert got == want, got
