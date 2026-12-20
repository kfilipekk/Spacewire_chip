#v3.4 on the rtl: an upset in one copy of the host port's frame state or of
#a voted control flop is outvoted, the fault on uo[6] when asked for, and
#the ring's count at 0x8008 with no tdc channel taken
import os
import random
import sys

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, RisingEdge, Timer

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "tools"))
from bus import Pins  # noqa: E402
from host import Host  # noqa: E402
from lockstep import T_PS  # noqa: E402
from iss import RING_HALF_PS  # noqa: E402

GL = os.environ.get("GATES") == "yes"
WR_CNT, RING_CNT, CAP2, TMR, RESYNC = 0x8007, 0x8008, 0x8009, 0x8018, 0x8019
FW = 27  #frame state bits a copy: bits 26:21, rd 20, md 19:18, addr 17:2, fetch 1:0
NAMES = ["fetch[%d]" % i for i in range(2)] + ["addr[%d]" % i for i in range(16)] + \
        ["md[0]", "md[1]", "rd"] + ["bits[%d]" % i for i in range(6)]
WIN = 16384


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


def flip(cell):
    cell.value = int(cell.value) ^ 1


def fs(dut, copy, j):
    return getattr(dut.user_project.u_host.u_fs.b[j], "u_%d" % copy).Q


def copies(top, inst, w):
    b = getattr(top, inst).b
    return [[int(getattr(b[i], "u_%d" % c).Q.value) for i in range(w)] for c in range(3)]


async def upset_at(dut, clocks, cells):
    #single events on the kept flops a number of clocks into a frame
    await ClockCycles(dut.clk, clocks)
    await Timer(1, unit="ps")
    for c in cells:
        flip(c)


async def frame_with(dut, h, coro, clocks, cells):
    up = cocotb.start_soon(upset_at(dut, clocks, cells))
    await coro
    await up


@cocotb.test(skip=GL)
async def rev_cap2_and_plain_pins(dut):
    h = await boot(dut)
    assert (await h.read(0x8002, 1))[0] == 0x0340
    assert (await h.read(0x8003, 1))[0] == 0x3FFF
    assert (await h.read(CAP2, 1))[0] == 0x001F
    assert (await h.read(TMR, 1))[0] & 2 == 0, "fault pin off from reset"
    assert (await h.read(RING_CNT, 1))[0] == 0
    #uo[6] is pin 8 as before
    await h.write(0x8010, [1 << 8])
    await ClockCycles(dut.clk, 2)
    assert (int(dut.uo_out.value) >> 6) & 1 == 1
    await h.write(0x8010, [0])
    await ClockCycles(dut.clk, 2)
    assert (int(dut.uo_out.value) >> 6) & 1 == 0


@cocotb.test(skip=GL)
async def spi_frame_upset_in_one_copy_is_outvoted(dut):
    #every frame state bit upset in one copy part way through a write and a
    #read of program words: the words land where they should, all of them
    #counted, and read back right. the copies agree again a clock later
    h = await boot(dut)
    await h.unlock()
    rng = random.Random(34)
    top = dut.user_project
    base = 0
    for j in range(FW):
        c = j % 3
        words = [rng.getrandbits(16) for _ in range(4)]
        n0 = (await h.read(WR_CNT, 1))[0]
        #the header and a word and a half in, 8 clocks a bit
        await frame_with(dut, h, h.write(base, words), (5 * 8 + 4) * 8 + rng.randrange(8), [fs(dut, c, j)])
        n1 = (await h.read(WR_CNT, 1))[0]
        assert (n1 - n0) & 0xFF == 4, (NAMES[j], c, n0, n1)
        q = copies(top.u_host, "u_fs", FW)
        assert q[0] == q[1] == q[2], NAMES[j]
        got = []

        async def rd():
            got.extend(await h.read(base, 4))
        await frame_with(dut, h, rd(), (6 * 8 + 4) * 8 + rng.randrange(8), [fs(dut, (c + 1) % 3, j)])
        assert got == words, (NAMES[j], c, [hex(x) for x in got], [hex(x) for x in words])
        base = (base + 4) % 28


@cocotb.test(skip=GL)
async def spi_frame_upset_in_two_copies_is_not(dut):
    #the same upset in two copies of the bit count is the state: the frame
    #comes apart, which is what the vote saves the single copy port from
    h = await boot(dut)
    await h.unlock()
    words = [0x1111, 0x2222, 0x3333, 0x4444]
    n0 = (await h.read(WR_CNT, 1))[0]
    j = NAMES.index("bits[3]")
    await frame_with(dut, h, h.write(0, words), (5 * 8 + 4) * 8, [fs(dut, 0, j), fs(dut, 2, j)])
    n1 = (await h.read(WR_CNT, 1))[0]
    got = await h.read(0, 4)
    assert (n1 - n0) & 0xFF != 4 or got != words, (n0, n1, got)


@cocotb.test(skip=GL)
async def ctl_upset_in_one_copy_is_outvoted(dut):
    #wdt_safe, tmr, lk_open and fault_pin, each flipped in one copy: the vote
    #and the pads never move, and the copies agree a clock later
    h = await boot(dut)
    top = dut.user_project.u_core
    ctl = lambda c, b: getattr(top.u_ctl.b[b], "u_%d" % c).Q
    await h.write(0x8010, [0xFC00, 3, 0xFC00, 3])
    await ClockCycles(dut.clk, 2)
    oe, uo = int(dut.uio_oe.value), int(dut.uo_out.value)
    assert oe == 0xFF
    for b in range(4):
        for c in range(3):
            flip(ctl(c, b))
            await Timer(1, unit="ps")
            assert int(top.ctl_v.value) == 0, (b, c)
            assert (int(dut.uio_oe.value), int(dut.uo_out.value)) == (oe, uo), (b, c)
            await RisingEdge(dut.clk)
            await Timer(1, unit="ps")
            q = copies(top, "u_ctl", 4)
            assert q[0] == q[1] == q[2] == [0] * 4, (b, c, q)
    assert (await h.read(TMR, 1))[0] & 3 == 0
    assert (await h.read(0x8006, 1))[0] >> 9 & 1 == 0
    #a shut lock with one copy stuck open, put back every clock, still turns
    #a program write away
    old = (await h.read(0, 1))[0]

    async def stuck():
        while True:
            await RisingEdge(dut.clk)
            await Timer(1, unit="ps")
            ctl(1, 2).value = 1
    st = cocotb.start_soon(stuck())
    await h.write(0, [old ^ 0x1234])
    assert (await h.read(TMR, 1))[0] >> 8 & 1 == 0
    st.cancel()
    assert (await h.read(0, 1))[0] == old


@cocotb.test(skip=GL)
async def ctl_upset_in_two_copies_is_the_flop(dut):
    #wdt_safe set in two copies is the safe state, and it stays until a kick
    h = await boot(dut)
    top = dut.user_project.u_core
    await h.write(0x8010, [0xFC00, 3, 0xFC00, 3])
    await ClockCycles(dut.clk, 2)
    assert int(dut.uio_oe.value) == 0xFF
    await RisingEdge(dut.clk)
    await Timer(1, unit="ps")
    flip(top.u_ctl.b[0].u_0.Q)
    flip(top.u_ctl.b[0].u_2.Q)
    await Timer(1, unit="ps")
    assert int(dut.uio_oe.value) == 0
    await ClockCycles(dut.clk, 20)
    assert int(dut.uio_oe.value) == 0 and (int(dut.uo_out.value) >> 2) == 0
    assert (await h.read(0x8006, 1))[0] >> 9 & 1 == 1
    await h.write(0x8006, [0x8000])
    await ClockCycles(dut.clk, 2)
    assert int(dut.uio_oe.value) == 0xFF


@cocotb.test(skip=GL)
async def fault_pin_on_uo6(dut):
    #tmr mode, a voted pin copy upset: uo[6] stays pin 8 until fault_pin is
    #set, then shows the fault until a resync clears it
    h = await boot(dut)
    top = dut.user_project.u_core
    uo6 = lambda: (int(dut.uo_out.value) >> 6) & 1
    await h.write(0x8010, [1 << 8])
    await h.write(TMR, [1])
    await ClockCycles(dut.clk, 2)
    assert uo6() == 1
    #copy 1's out bit for pin 12, a uio pin, 30 kept flops a copy from pin 4
    q = top.u_pins.b[30 * 1 + 12 - 4].u_f.Q
    flip(q)
    await ClockCycles(dut.clk, 3)
    st = (await h.read(TMR, 1))[0]
    assert (st >> 4) & 7 == 0b010, hex(st)
    assert uo6() == 1, "fault pin off, uo[6] is still pin 8"
    await h.write(TMR, [3])
    await ClockCycles(dut.clk, 2)
    assert uo6() == 1
    await h.write(0x8010, [0])
    await ClockCycles(dut.clk, 2)
    assert uo6() == 1, "the fault, not pin 8"
    assert (int(dut.uo_out.value) >> 1) & 1 == 1
    await h.write(RESYNC, [0])
    await ClockCycles(dut.clk, 3)
    assert (await h.read(TMR, 1))[0] == 0x0003
    assert uo6() == 0
    #engine 2 fault also drives uo[6] (closes C8 coverage gap)
    q2 = top.u_pins.b[30 * 2 + 12 - 4].u_f.Q
    flip(q2)
    await ClockCycles(dut.clk, 3)
    st2 = (await h.read(TMR, 1))[0]
    assert (st2 >> 4) & 7 == 0b100, hex(st2)
    assert uo6() == 1, "engine 2 fault must drive uo[6]"
    await h.write(RESYNC, [0])
    await ClockCycles(dut.clk, 3)
    assert (await h.read(TMR, 1))[0] == 0x0003
    assert uo6() == 0
    await h.write(0x8010, [1 << 8])
    await ClockCycles(dut.clk, 2)
    assert uo6() == 0, "pin 8 does not reach uo[6] while it shows the fault"
    await h.write(TMR, [1])
    await ClockCycles(dut.clk, 2)
    assert uo6() == 1


@cocotb.test(skip=GL)
async def bist_fault_injector_live(dut):
    #0x8018 bits 13:12 flip copy 0/1/2 pin 4 without glitching uo[2],
    #raise uo[6] and seu_cnt, and block a second injection until resync
    h = await boot(dut)
    uo2 = lambda: (int(dut.uo_out.value) >> 2) & 1
    uo6 = lambda: (int(dut.uo_out.value) >> 6) & 1
    await h.write(0x8010, [1 << 4])
    await ClockCycles(dut.clk, 3)
    assert uo2() == 1
    #ignored while tmr is off
    await h.write(TMR, [(1 << 12)])
    await ClockCycles(dut.clk, 4)
    assert (await h.read(0x801A, 1))[0] == 0 and uo2() == 1
    await h.write(TMR, [3])
    await ClockCycles(dut.clk, 2)
    assert uo6() == 0 and uo2() == 1
    for k in range(3):
        seu0 = (await h.read(0x801A, 1))[0]
        await h.write(TMR, [3 | ((k + 1) << 12)])
        await ClockCycles(dut.clk, 3)
        assert uo2() == 1, ("voted pad glitched on copy", k)
        assert uo6() == 1, ("uo[6] did not rise on copy", k)
        st = (await h.read(TMR, 1))[0]
        assert (st >> 4) & 7 == (1 << k), (k, hex(st))
        assert (await h.read(0x801A, 1))[0] == seu0 + 1
        #second injection before resync must be blocked
        other = (k + 1) % 3
        await h.write(TMR, [3 | ((other + 1) << 12)])
        await ClockCycles(dut.clk, 3)
        assert uo2() == 1, ("second injection glitched pad", k, other)
        st2 = (await h.read(TMR, 1))[0]
        assert (st2 >> 4) & 7 == (1 << k), (k, other, hex(st2))
        assert (await h.read(0x801A, 1))[0] == seu0 + 1
        await h.write(RESYNC, [0])
        await ClockCycles(dut.clk, 3)
        assert uo6() == 0 and uo2() == 1


def ring_q(t, t_on):
    #the divider's output just before t, the ring started at t_on
    m = (t - 1 - t_on) // (32 * RING_HALF_PS)
    return 1 if m < 1 else 1 - m % 2


@cocotb.test(skip=GL)
async def ring_count_runs_alone(dut):
    #0x802f bit 13 runs the ring with every channel on its pin; 0x8008 is
    #its edges either way over each 16384 clock window, exactly what the
    #synchroniser sampled, and cal is left alone
    h = await boot(dut)
    tu = dut.user_project.u_core.u_time
    on = []

    async def watch():
        await RisingEdge(tu.ring_on)
        on.append(cocotb.utils.get_sim_time("ps"))
    cocotb.start_soon(watch())
    await h.write(0x802F, [1 << 13])
    assert on, "the ring did not start"
    t_on = on[0]
    assert (await h.read(0x802D, 1))[0] == 0 and (await h.read(0x802F, 1))[0] == 1 << 13
    for _ in range(2):
        #the edge on which win goes to 1 is the one that took the count
        while True:
            await RisingEdge(dut.clk)
            await Timer(1, unit="ps")
            if int(tu.win.value) == 1:
                break
    e_x = cocotb.utils.get_sim_time("ps") - 1
    got = (await h.read(RING_CNT, 1))[0]
    #the samples at the 16385 edges before the one ahead of it
    s = [ring_q(e_x - (2 + k) * T_PS, t_on) for k in range(WIN + 1)]
    want = sum(a != b for a, b in zip(s, s[1:]))
    assert got == want, (got, want)
    assert abs(got - WIN * T_PS / (32 * RING_HALF_PS)) <= 1, got
    assert (await h.read(0x802C, 1))[0] == 92, "cal as it was"
    #off again: the count goes to 0 once a whole window has passed
    await h.write(0x802F, [0])
    await ClockCycles(dut.clk, 2 * WIN + 10)
    assert (await h.read(RING_CNT, 1))[0] == 0
