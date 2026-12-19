#held out protocol i2s_tx on the rtl in lockstep with tools/iss.py

import os

import cocotb
from cocotb.triggers import ClockCycles

from host import FLIP
from lockstep import ENG_BASE
from test_lockstep import prog, setup

GL = os.environ.get("GATES") == "yes"
CLK_HZ = 60_000_000
SCK, WS, SD = 4, 5, 6
SAMPLES = [
    (0x1234, 0xABCD),
    (0x0000, 0xFFFF),
    (0x8000, 0x7FFF),
    (0x55AA, 0xAA55),
]


def nco_for_fs(fs_hz, bits=16):
    #two nco ticks per sck period
    return round((1 << 32) * 2 * fs_hz * 2 * bits / CLK_HZ)


def pack(samples):
    return [((l & 0xFFFF) << 16) | (r & 0xFFFF) for l, r in samples]


def decode_trace(trace):
    #philips i2s receiver checking samples, word widths and edge timing
    prev, oldws, synced = None, 1, False
    data, bits = 0, 0
    got, rises = [], []
    sd_on_rise = ws_on_rise = 0
    for n, pad in enumerate(trace):
        sck = (pad >> SCK) & 1
        ws = (pad >> WS) & 1
        sd = (pad >> SD) & 1
        if prev is not None:
            psck, pws, psd = prev
            if not psck and sck:
                rises.append(n)
                if sd != psd:
                    sd_on_rise += 1
                if ws != pws:
                    ws_on_rise += 1
                data = (data << 1) | sd
                bits += 1
                if ws != oldws:
                    if synced:
                        got.append(("L" if oldws == 0 else "R", data, bits))
                    synced = True
                    data = bits = 0
                    oldws = ws
        prev = (sck, ws, sd)
    return got, rises, sd_on_rise, ws_on_rise


def check_trace(trace, samples, want_periods, fs_hz):
    got, rises, sd_bad, ws_bad = decode_trace(trace)
    want = [x for l, r in samples for x in (("L", l), ("R", r))]
    assert [(c, v) for c, v, _ in got] == want, got
    assert all(b == 16 for _, _, b in got), got
    assert sd_bad == 0 and ws_bad == 0, (sd_bad, ws_bad)
    periods = [b - a for a, b in zip(rises, rises[1:])]
    assert set(periods) == want_periods, sorted(set(periods))
    f_sck = CLK_HZ / (sum(periods) / len(periods))
    f_want = fs_hz * 32
    assert abs(f_sck - f_want) / f_want < 5e-4, (f_sck, f_want)
    return len(got), f_sck


@cocotb.test(skip=GL)
async def i2s_tx_48khz_rtl_lockstep(dut):
    words = pack(SAMPLES)
    ls = await setup(dut)
    await ls.program(0, prog("i2s_tx"), out_base=SD, side_base=SCK,
                     out_right=False, nco_inc=nco_for_fs(48_000))
    await ls.pins(out=1 << WS, dirs=(1 << SCK) | (1 << WS) | (1 << SD))
    #pre-load first two stereo frames, stream two more over spi while running
    await ls.push(0, words[0])
    await ls.push(0, words[1])

    async def feed_host():
        #frame 0 pops on clock 1, so fifo has space right after start
        await ls.h.write(ENG_BASE + 8, [words[2] & 0xFFFF, words[2] >> 16], FLIP)
        await ClockCycles(dut.clk, 1250)
        await ls.h.write(ENG_BASE + 8, [words[3] & 0xFFFF, words[3] >> 16], FLIP)

    await ls.run(5400, host=feed_host)
    n, f_sck = check_trace(ls.chip.trace, SAMPLES, {39, 40}, 48_000)
    dut._log.info(f"48 khz rtl lockstep: {n} samples at sck={f_sck:.1f} hz")


@cocotb.test(skip=GL)
async def i2s_tx_192khz_rtl_lockstep(dut):
    words = pack(SAMPLES)
    ls = await setup(dut)
    await ls.program(0, prog("i2s_tx"), out_base=SD, side_base=SCK,
                     out_right=False, fjoin_tx=True, nco_inc=nco_for_fs(192_000))
    await ls.pins(out=1 << WS, dirs=(1 << SCK) | (1 << WS) | (1 << SD))
    for w in words:
        await ls.push(0, w)
    await ls.run(1500)
    n, f_sck = check_trace(ls.chip.trace, SAMPLES, {9, 10}, 192_000)
    dut._log.info(f"192 khz rtl lockstep: {n} samples at sck={f_sck:.1f} hz")
