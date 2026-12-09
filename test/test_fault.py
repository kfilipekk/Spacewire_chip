#v2 fault tolerance on the rtl: tmr mode in lockstep with the model, an
#upset engine or pin register copy outvoted, named, counted and healed by a
#resync, the write lock on the latches, and fifos streamed in one spi frame

import os
import sys

import cocotb
from cocotb.triggers import ClockCycles, RisingEdge, Timer

from host import FLIP, HOLD
from lockstep import ENG_BASE, Chip, Lockstep, assemble, cfg_regs  # noqa: F401
from test_lockstep import prog, setup

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "tools"))
from test_iss import uart_decode  # noqa: E402
from test_programs import m1553_decode  # noqa: E402

GL = os.environ.get("GATES") == "yes"
TX, BIT = 4, 24
TMR, RESYNC, SEU, LOCK = 0x8018, 0x8019, 0x801A, 0x801B
M1553 = dict(out_right=False, set_count=2, lc_out=True, lc_msb=True, lc_poly=1 << 31,
             lc_diff=True, nco_inc=(1 << 32) // 8)


async def tmr_load(ls, name, **cfg):
    await ls.tmr(True)
    for e in range(3):
        await ls.program(e, prog(name), **cfg)


@cocotb.test(skip=GL)
async def tmr_m1553_pins_are_one_engines(dut):
    ls = await setup(dut)
    await tmr_load(ls, "m1553_tx", out_base=TX, set_base=TX, **M1553)
    await ls.pins(dirs=3 << TX)
    await ls.push(0, (1 << 16) | 0x0C22)
    await ls.push(0, 0xBEEF)
    await ls.run(2 * 8 * 44)
    #the same on one engine of the model alone
    one = Chip()
    p = assemble(prog("m1553_tx"))
    one.load(0, p.words)
    c = p.config()
    c.update(out_base=TX, set_base=TX, **M1553)
    one.config(0, **c)
    one.start(0)
    one.dirs = 3 << TX
    one.push_tx(0, (1 << 16) | 0x0C22)
    one.push_tx(0, 0xBEEF)
    one.run(2 * 8 * 44)
    assert ls.chip.trace == one.trace
    assert m1553_decode(ls.chip.trace, TX, TX + 1, 8) == [[(1, 0x0C22), (0, 0xBEEF)]]
    assert (await ls.h.read(TMR, 1))[0] & 0x70 == 0


@cocotb.test(skip=GL)
async def seu_outvoted_named_counted_and_healed(dut):
    #uart_tx on all three, engine 1's osr upset part way through the first
    #byte. the pins carry the right bytes, the fault names engine 1, the
    #count goes to 1 and uo[1] goes up. a resync from the host clears it,
    #then two more bytes go out with no fault
    ls = await setup(dut)
    await tmr_load(ls, "uart_tx", out_base=TX, side_base=TX, nco_inc=(1 << 32) // BIT)
    await ls.pins(dirs=1 << TX)
    for ch in b"Ok":
        await ls.push(0, ch)
    seen = {}

    def upset():
        ls.upset(1, "osr", 4)

    def check_and_resync():
        seen["fault"] = int(ls.top.tmr_fault.value)
        seen["irq"] = int(dut.uo_out.value) >> 1 & 1
        seen["t0"] = cocotb.utils.get_sim_time("ps")

        async def host():
            await ls.h.write(RESYNC, [1])
            #two more bytes in one frame, lo and hi in turn
            await ls.h.write(ENG_BASE + 8, [ord("h"), 0, ord("i"), 0], FLIP)

        async def heal():
            while not int(ls.top.rst_eng.value):
                await RisingEdge(dut.clk)
            seen["heal"] = round((cocotb.utils.get_sim_time("ps") - seen["t0"]) / 16666)
        cocotb.start_soon(host())
        cocotb.start_soon(heal())

    await ls.run(100 * BIT, at={3 * BIT + 5: upset, 24 * BIT: check_and_resync})
    assert seen["fault"] == 0b010 and seen["irq"] == 1, seen
    assert uart_decode(ls.chip.trace, TX, BIT) == b"Okhi"
    assert (ls.chip.fault, ls.chip.seu) == (0, 1)
    st, _, seu = await ls.h.read(TMR, 3)
    assert (st >> 4 & 7, seu, st & 1) == (0, 1, 1)
    assert int(dut.uo_out.value) >> 1 & 1 == 0
    dut._log.info(f"heal: restart {seen['heal']} clocks after the resync frame starts, spi at clk / 8")


@cocotb.test(skip=GL)
async def pin_copy_upset_outvoted_named_and_healed(dut):
    #uart_tx on all three, copy 1 of pin out flipped on the tx pin part way
    #through the first byte, then copy 2 on pin 9, which nothing writes. the
    #pads stay right, the fault names engines 1 and 2, the count goes to 2,
    #and a resync clears the fault and rewrites the copies equal
    ls = await setup(dut)
    await tmr_load(ls, "uart_tx", out_base=TX, side_base=TX, nco_inc=(1 << 32) // BIT)
    await ls.pins(dirs=1 << TX)
    for ch in b"Ok":
        await ls.push(0, ch)
    seen = {}

    def check_and_resync():
        seen["fault"] = int(ls.top.tmr_fault.value)
        seen["irq"] = int(dut.uo_out.value) >> 1 & 1
        seen["pin9"] = [c >> 9 & 1 for c in ls.copies("out")]

        async def host():
            await ls.h.write(RESYNC, [1])
            await ls.h.write(ENG_BASE + 8, [ord("h"), 0, ord("i"), 0], FLIP)
        cocotb.start_soon(host())

    await ls.run(100 * BIT, at={3 * BIT + 5: lambda: ls.upset_pin(1, "out", TX),
                                10 * BIT: lambda: ls.upset_pin(2, "out", 9),
                                24 * BIT: check_and_resync})
    assert seen == {"fault": 0b110, "irq": 1, "pin9": [0, 0, 1]}, seen
    assert uart_decode(ls.chip.trace, TX, BIT) == b"Okhi"
    assert (ls.chip.fault, ls.chip.seu) == (0, 2)
    assert len(set(ls.copies("out"))) == 1
    st, _, seu = await ls.h.read(TMR, 3)
    assert (st >> 4 & 7, seu) == (0, 2)


@cocotb.test(skip=GL)
async def pin_copy_upset_plain_mode(dut):
    #the same flips with tmr off. the copies are written alike, so the vote
    #masks them here too, but nothing is named or counted, and the idle pin
    #stays wrong in its copy
    ls = await setup(dut)
    await ls.program(0, prog("uart_tx"), out_base=TX, side_base=TX, nco_inc=(1 << 32) // BIT)
    await ls.pins(dirs=1 << TX)
    for ch in b"Ok":
        await ls.push(0, ch)
    await ls.run(26 * BIT, at={3 * BIT + 5: lambda: ls.upset_pin(1, "out", TX),
                               10 * BIT: lambda: ls.upset_pin(2, "out", 9)})
    assert uart_decode(ls.chip.trace, TX, BIT) == b"Ok"
    assert (ls.chip.fault, ls.chip.seu) == (0, 0)
    assert [c >> 9 & 1 for c in ls.copies("out")] == [0, 0, 1]
    st, _, seu = await ls.h.read(TMR, 3)
    assert (st >> 4 & 7, seu) == (0, 0)


async def strobes(dut, sig, n):
    #clocks a signal was nonzero over the next n
    hits = 0
    for _ in range(n):
        await RisingEdge(dut.clk)
        hits += int(sig.value) != 0
    return hits


async def written(dut, h, top, addr, words):
    #a write, and how many latch write enables it raised
    mon = cocotb.start_soon(strobes(dut, top.prog_we, 600))
    mon_c = cocotb.start_soon(strobes(dut, top.cfg_we, 600))
    await h.write(addr, words)
    await ClockCycles(dut.clk, 600 - 400)
    return await mon + await mon_c


@cocotb.test(skip=GL)
async def write_lock_blocks_loads(dut):
    ls = await setup(dut)
    h, top = ls.h, ls.top
    words = [0x1234, 0x5678]
    #shut from reset: no program word and no configuration lands
    assert await written(dut, h, top, 0, words) == 0
    assert await h.read(0, 2) == [0, 0]
    assert await written(dut, h, top, ENG_BASE + 4, [0x0300]) == 0
    #0xa5 and 0x5a with another write between them keep it shut
    await h.write(LOCK, [0xA5])
    await h.write(0x8001, [1])
    await h.write(LOCK, [0x5A])
    assert (await h.read(TMR, 1))[0] >> 8 & 1 == 0
    assert await written(dut, h, top, 0, words) == 0
    #the two on consecutive writes open it, in one frame with the address held
    await h.write(LOCK, [0xA5, 0x5A], HOLD)
    assert (await h.read(TMR, 1))[0] >> 8 & 1 == 1
    assert await written(dut, h, top, 0, words) == 2
    assert await h.read(0, 2) == words
    assert await written(dut, h, top, ENG_BASE + 4, [0x0300]) == 1
    #an engine running shuts it, and stopping it does not open it again
    await h.write(0x8016, [0b100])
    assert (await h.read(TMR, 1))[0] >> 8 & 1 == 0
    assert await written(dut, h, top, 64 * 2, words) == 0
    await h.unlock()
    assert (await h.read(TMR, 1))[0] >> 8 & 1 == 0
    await h.write(0x8016, [0])
    assert await written(dut, h, top, 64 * 2, words) == 0
    assert await h.read(64 * 2, 2) == [0, 0]
    await h.unlock()
    assert await written(dut, h, top, 64 * 2, words) == 2


ECHO = """
.wrap_target
    pull block
    mov isr, osr
    push block
.wrap
"""


@cocotb.test(skip=GL)
async def fifos_stream_in_one_frame(dut):
    #four 32 bit words into the tx fifo in two frames and back out of the
    #rx fifo in two, through an engine that echoes them. lo and hi alternate
    #at one address pair. the word the frame fetches ahead after the last
    #one must not pop, or the third word would be lost
    ls = await setup(dut)
    h = ls.h
    await ls.program(0, ECHO)
    vals = [0x11112222, 0x33334444, 0x55556666, 0x77778888]
    split = lambda vs: [x for v in vs for x in (v & 0xFFFF, v >> 16)]
    join = lambda w: [w[2 * i] | (w[2 * i + 1] << 16) for i in range(len(w) // 2)]
    await h.write(ENG_BASE + 8, split(vals[:2]), FLIP)
    await h.write(0x8016, [1])
    await ClockCycles(dut.clk, 20)
    await h.write(ENG_BASE + 8, split(vals[2:]), FLIP)
    await ClockCycles(dut.clk, 20)
    st = (await h.read(ENG_BASE + 12, 1))[0]
    assert (st & 7, st >> 4 & 7) == (1, 2), hex(st)
    assert join(await h.read(ENG_BASE + 10, 4, FLIP)) == vals[:2]
    await ClockCycles(dut.clk, 20)
    assert join(await h.read(ENG_BASE + 10, 4, FLIP)) == vals[2:]
    st = (await h.read(ENG_BASE + 12, 1))[0]
    assert (st & 7, st >> 4 & 7) == (0, 0), hex(st)
    #a held address: the last word stays, and reads repeat
    await h.write(0x8001, [1, 2, 3], HOLD)
    assert await h.read(0x8001, 3, HOLD) == [3, 3, 3]
    assert await h.read(0x8000, 2) == [0xC10C, 3]
