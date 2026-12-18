#spacewire time codes on a deadline in rtl lockstep: spw_tx_yield sending
#data on uio[1:0], spw_tc taking the line for a code on its deadline, and
#spw_tc_stamp stamping it back in on ui[5:4] through a cable looped at the
#far end. the rtl gets its own d and s back, the model the same cable from
#its own pins as it runs (tools/test_spw_timecode.py's Wire), and the two
#are compared every clock, stamps and all

import os
import sys

import cocotb
from cocotb.triggers import Edge, Timer

from test_lockstep import GL, prog, rx_all, setup
from host import FLIP
from lockstep import ENG_BASE, T_PS, Waveform

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "tools"))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))

TX, TICK, RX = 10, 4, 0
NCO = (1 << 32) // 6 + 1
DELAY = 23882        #ps, the pads and a cable there and back, half a tap off a code's edge


async def loop_back(ls, delay_ps, left):
    #uio[1:0] back on ui[5:4] delay_ps later, each edge on a timer of its
    #own, and the timebase each change left the pads on
    async def land(k, lvl):
        await Timer(delay_ps, unit="ps")
        ls.ext = (ls.ext & ~(1 << (RX + k))) | (lvl << (RX + k))
        ls.ext_changed.set()

    last = 0
    while True:
        await Edge(ls.dut.uio_out)
        if not ls.dut.uio_out.value.is_resolvable:
            continue
        v = (int(ls.dut.uio_out.value) >> (TX - 10)) & 3
        ch, last = v ^ last, v
        for k in range(2):
            if ch >> k & 1:
                cocotb.start_soon(land(k, v >> k & 1))
        if ch:
            await Timer(1, unit="ps")
            left.append((int(ls.top.tb.value), v))


@cocotb.test(skip=GL)
async def time_code_on_its_deadline(dut):
    from spw_time import LEAD, TX_LAT, words
    from test_programs import spw_tx_words
    from test_spw_timecode import Wire
    ls = await setup(dut)
    ls.wave = Waveform()  #the model's cable comes from its own pins, below
    left = []
    cocotb.start_soon(loop_back(ls, DELAY, left))
    await ls.xor(RX, RX + 1)
    await ls.tdc(RX + 1, 3)
    await ls.tdc_cal(92)
    await ls.program(0, prog("spw_tc_stamp"), in_base=RX, jmp_pin=RX)
    await ls.program(1, prog("spw_tc"), out_base=TX, out_count=2, lc_out=True, lc_diff=True,
                     set_base=TICK, fjoin_tx=True)
    await ls.program(2, prog("spw_tx_yield"), out_base=TX, out_count=2, lc_out=True,
                     lc_diff=True, jmp_pin=TICK, in_base=TICK, nco_inc=NCO)
    await ls.pins(dirs=3 << TX)
    for w in spw_tx_words(list(range(0x30, 0x36))):
        await ls.push(2, w)
    wire = Wire(ls.chip, ls.chip, DELAY, out=TX, inp=RX)
    sec, took = [], []

    async def host():
        #once the engines run and tb is known, the three words in one frame
        #for a tick 1400 clocks on
        n0 = ls.chip.n
        sec.append(((ls.chip.tb0 + n0 + 1400) & 0xFFFFFF) << 8)
        body = [x for w in words(sec[0], 0x2A) for x in (w & 0xFFFF, w >> 16)]
        await ls.h.write(ENG_BASE + 0x20 + 8, body, FLIP)
        took.append(ls.chip.n - n0)

    clocks = 2200
    await ls.run(clocks, host=host, at={n: wire.update for n in range(clocks)})
    assert took[0] < 1400 - 100, took
    t, stamp = await rx_all(ls, 0)
    assert t >> 24 == 0x2A, hex(t)
    d = ((sec[0] >> 8) + LEAD) & 0xFFFFFF
    #the code's first edge, strobe rising, left the rtl's pads TX_LAT clocks
    #after the deadline, and came back the cable later to within a tap
    first = [(tb - d, v) for tb, v in left if tb >= d][0]
    assert first == (TX_LAT, 0b10), first
    back = ((stamp - ((d + TX_LAT) << 8)) & 0xFFFFFFFF) / 256 * T_PS
    assert abs(back - DELAY) < 180, back
    dut._log.info(f"code 0x2a left {first[0]} clocks after its deadline, stamped {back:.0f} ps"
                  f" later for a {DELAY} ps loop")
