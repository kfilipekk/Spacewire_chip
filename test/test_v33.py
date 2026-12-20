#v3.3 on the rtl: the host port's write count at 0x8007, which a lost write
#leaves short, and the revision and capability that say it is there
import os
import sys

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "tools"))
from bus import Pins  # noqa: E402
from host import HOLD, Host  # noqa: E402
from lockstep import T_PS  # noqa: E402

WR_CNT, SCRATCH, SPI_CFG = 0x8007, 0x8001, 0x8004


async def boot(dut):
    cocotb.start_soon(Clock(dut.clk, T_PS, unit="ps").start())
    dut.ena.value = 1
    dut.ui_in.value = 0x04
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 5)
    return Host(dut, Pins(dut.ui_in))


async def count(h):
    return (await h.read(WR_CNT, 1))[0]


@cocotb.test()
async def write_count_takes_every_word(dut):
    h = await boot(dut)
    assert (await h.read(0x8002, 1))[0] == 0x0340
    assert (await h.read(0x8003, 1))[0] == 0x3FFF
    assert await count(h) == 0
    await h.write(SCRATCH, [0x1234])
    assert await count(h) == 1
    await h.write(SCRATCH, [1, 2, 3], HOLD)
    assert await count(h) == 4
    await h.read(SCRATCH, 3)                 #reads do not count
    assert await count(h) == 4
    await h.write(SCRATCH, list(range(260)), HOLD)
    assert await count(h) == (4 + 260) & 0xFF, "wraps at 8 bits"


@cocotb.test()
async def write_count_misses_what_never_landed(dut):
    h = await boot(dut)
    #a frame cut short after the address and one byte strobes nothing
    await h._frame([0, SCRATCH >> 8, SCRATCH & 0xFF], [0x12])
    assert await count(h) == 0
    #one whole word then half of the next: only the whole one counts
    await h._frame([0, SCRATCH >> 8, SCRATCH & 0xFF], [0x00, 0x05, 0x00])
    assert await count(h) == 1
    #with the crc on, a word that fails it is turned away and not counted
    await h.write(SPI_CFG, [1])
    h.crc_en = True
    await h.write(SCRATCH, [0x0BAD], bad_crc=1)
    await h.write(SCRATCH, [0x0600D])
    assert await count(h) == 3, "the cfg write and the good word"
    assert (await h.read(SCRATCH, 1))[0] == 0x600D
