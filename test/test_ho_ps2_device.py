#heldout ps2_device on the rtl in lockstep with the model: one byte sent,
#aborted by a host clock low before the parity clock, then resent whole

import os

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles

from bus import Pins
from host import Host
from lockstep import T_PS, Lockstep, Waveform

GL = os.environ.get("GATES") == "yes"
HERE = os.path.dirname(__file__)
CLK, DATA = 10, 11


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


def decode(trace, since=0, clk=CLK, data=DATA):
    #sample data on clk falling, start on 0, 8 bits lsb first, odd parity, stop.
    #since drops the partial frame before the host's abort.
    falls = [n for n in range(1, len(trace))
             if (trace[n] >> clk) & 1 == 0 and (trace[n - 1] >> clk) & 1 == 1]
    used = [n for n in falls if n >= since]
    bits = [(trace[n] >> data) & 1 for n in used]
    got, errors = [], 0
    i = 0
    while i < len(bits):
        if bits[i] == 1:
            i += 1  #idle clock with data high
            continue
        if i + 11 > len(bits):
            break
        b = bits[i:i + 11]
        val = sum(x << k for k, x in enumerate(b[1:9]))
        if b[0] != 0 or b[10] != 1 or (sum(b[1:9]) + b[9]) % 2 != 1:
            errors += 1
        got.append(val)
        i += 11
    return got, errors, len(used)


@cocotb.test(skip=GL)
async def ps2_abort_and_resend(dut):
    #host pulls clk low at clock 3000 while the first bit is low, before the
    #parity clock, and lets go at clock 9000. the device aborts and resends
    w = Waveform(init=(1 << CLK) | (1 << DATA))
    w.edge(CLK, 3000.37, 0)
    w.edge(CLK, 9000.37, 1)
    ls = await setup(dut, w)
    await ls.program(0, prog("ps2_device"), side_base=CLK, side_n=1, side_opt=True,
                     set_base=DATA, set_count=1, out_base=DATA, out_count=1,
                     in_base=CLK, jmp_pin=CLK, pair=True, nco_inc=(1 << 32) // 2000)
    await ls.pins(out=(1 << CLK) | (1 << DATA), dirs=(1 << CLK) | (1 << DATA),
                  od=(1 << CLK) | (1 << DATA))
    await ls.push(0, 0x1C)
    await ls.run(56000)
    got, errors, nfalls = decode(ls.chip.trace, since=9100)
    assert got == [0x1C] and errors == 0
    assert nfalls == 12  #the full resent frame, 11 bits and the idle clock
    all_falls = [n for n in range(1, len(ls.chip.trace))
                 if (ls.chip.trace[n] >> CLK) & 1 == 0
                 and (ls.chip.trace[n - 1] >> CLK) & 1 == 1]
    assert len(all_falls) == 13  #plus the one start clock before the abort
