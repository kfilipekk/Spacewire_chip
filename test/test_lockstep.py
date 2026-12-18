#programs run on the rtl and the model together, compared every clock

import os

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, Edge, RisingEdge, Timer

from bus import Pins
from host import Host
from lockstep import ENG_BASE, T_PS, Lockstep, Waveform

GL = os.environ.get("GATES") == "yes"
HERE = os.path.dirname(__file__)
TX = 4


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


async def rx_all(ls, e):
    #what the rtl pushed, against what the model pushed. the rtl runs on
    #after the model stops, so only what was there at the first look counts
    st = (await ls.h.read(ENG_BASE + 0x20 * e + 12, 1))[0]
    got = []
    for _ in range((st >> 4) & 7):
        lo, hi = await ls.h.read(ENG_BASE + 0x20 * e + 10, 2)
        got.append(lo | (hi << 16))
    want = []
    while True:
        v = ls.chip.pop_rx(e)
        if v is None:
            break
        want.append(v)
    assert got[:len(want)] == want, (got, want)
    return want


@cocotb.test(skip=GL)
async def uart_tx(dut):
    ls = await setup(dut)
    await ls.program(0, prog("uart_tx"), out_base=TX, side_base=TX,
                     nco_inc=(1 << 32) // 24)
    await ls.pins(dirs=1 << TX)
    for ch in b"Ok":
        await ls.push(0, ch)
    await ls.run(600)


@cocotb.test(skip=GL)
async def spi_ctrl_against_a_fixed_miso(dut):
    w = Waveform()
    for i in range(40):
        w.edge(10, 3.4 + 7 * i, i & 1)  #miso on uio[0] toggles away
    ls = await setup(dut, w)
    await ls.program(0, prog("spi_ctrl"), side_base=4, out_base=5, set_base=6,
                     in_base=10, out_right=False, in_right=False)
    await ls.pins(out=1 << 6, dirs=0b111 << 4)
    for b in (0x9F, 0x3C):
        await ls.push(0, b << 24)
    await ls.run(300)
    await rx_all(ls, 0)


TIMEOUT = """
    set to, 50
    wait 1 gpio 3
    jmp f, gaveup
    set x, 1
    jmp done
gaveup:
    set x, 2
done:
    mov isr, x
    push
stop:
    jmp stop
"""


@cocotb.test(skip=GL)
async def timeout_flags(dut):
    ls = await setup(dut)
    await ls.program(0, TIMEOUT)
    await ls.run(120)
    assert await rx_all(ls, 0) == [2]


@cocotb.test(skip=GL)
async def pair_runs_a_long_program(dut):
    body = "\n".join(f"    set x, {i % 32}" for i in range(40))
    ls = await setup(dut)
    await ls.program(0, body + "\n    mov isr, x\n    push\nstop:\n    jmp stop\n", pair=True)
    await ls.run(80)
    assert await rx_all(ls, 0) == [39 % 32]


@cocotb.test(skip=GL)
async def irq_between_engines(dut):
    ls = await setup(dut)
    await ls.program(0, "    irq wait 1\n    set x, 7\n    mov isr, x\n    push\ns:\n    jmp s\n")
    await ls.program(1, "    wait 1 irq 1\n    set y, 9\n    mov isr, y\n    push\ns:\n    jmp s\n")
    await ls.run(40)
    assert await rx_all(ls, 1) == [9]
    assert await rx_all(ls, 0) == [7]


@cocotb.test(skip=GL)
async def deadline_and_timebase_agree(dut):
    src = """
    mov t, tb
    mov isr, tb
    push
    pull block
    mov x, osr
    add t, x
    wait time
    set pins, 1
s:
    jmp s
"""
    ls = await setup(dut)
    await ls.program(0, src, set_base=TX)
    await ls.pins(dirs=1 << TX)
    await ls.push(0, 200 << 8)
    await ls.run(260)
    await rx_all(ls, 0)


@cocotb.test(skip=GL)
async def nrzi_stuffing_loop_back(dut):
    from test_lc import USB_RX, USB_TX
    lc = dict(lc_nrzi=True, lc_ones=True, lc_stuff=6, lc_poly=0xA001)
    inc = (1 << 32) // 8
    ls = await setup(dut)
    await ls.program(0, USB_TX, out_base=TX, nco_inc=inc, lc_out=True, **lc)
    await ls.program(1, USB_RX, in_base=TX, nco_inc=inc, lc_in=True, pll_on=True, **lc)
    await ls.pins(out=1 << TX, dirs=1 << TX)
    for b in (0x80, 0xFF):
        await ls.push(0, b)
    await ls.run(8 * 8 * 3)
    got = await rx_all(ls, 1)
    assert got[:2] == [0x80, 0xFF], got


@cocotb.test(skip=GL)
async def loop_follows_a_fast_sender(dut):
    import random
    from test_lc import SAMPLER
    rng = random.Random(5)
    bit = 20
    w = Waveform(init=1)
    t, lvl = 30.37, 1  #off the clock edge, or rtl and model race
    for b in [0] + [rng.randrange(2) for _ in range(63)]:
        if b != lvl:
            w.edge(0, t, b)
            lvl = b
        t += bit / 1.03
    ls = await setup(dut, w)
    await ls.program(0, SAMPLER, in_base=0, nco_inc=(1 << 32) // bit, push_thresh=32,
                     in_right=False, pll_on=True, pll_p=2, pll_i=8)
    await ls.run(int(t) + 2 * bit)
    assert len(await rx_all(ls, 0)) == 2


@cocotb.test(skip=GL)
async def ws2812(dut):
    ls = await setup(dut)
    await ls.program(0, prog("ws2812"), side_base=TX, out_right=False, pull_thresh=24,
                     nco_inc=(1 << 32) // 6)
    await ls.pins(dirs=1 << TX)
    for g in (0x12A5F0, 0x0F0081):
        await ls.push(0, g << 8)
    await ls.run(6 * 3 * 50)


@cocotb.test(skip=GL)
async def can_between_two_engines(dut):
    from test_programs import can_frame
    bus, bit = 10, 24
    lc = dict(lc_msb=True, lc_poly=0x4599 << 17, lc_stuff=5)
    ls = await setup(dut, Waveform(init=1 << bus))
    await ls.program(0, prog("can_tx"), out_base=bus, set_base=bus, in_base=bus,
                     out_right=False, nco_inc=(1 << 32) // bit, lc_out=True, **lc)
    await ls.program(1, prog("can_rx"), in_base=bus, side_base=bus, in_right=False,
                     pair=True, nco_inc=(1 << 32) // bit, lc_in=True, pll_on=True,
                     pll_p=2, **lc)
    await ls.pins(out=1 << bus, dirs=1 << bus, od=1 << bus)
    frame = can_frame(0x123, b"\x00")
    await ls.push(0, len(frame) - 1)
    await ls.push(0, sum(b << (31 - i) for i, b in enumerate(frame)))
    await ls.run(bit * (len(frame) + 40))
    assert (await rx_all(ls, 0)) == [0]  #acked
    await rx_all(ls, 1)


@cocotb.test(skip=GL)
async def onewire_slots(dut):
    #nobody on the line, short timings so it runs in a few thousand clocks
    pin = 10
    ls = await setup(dut, Waveform(init=1 << pin))
    await ls.program(0, prog("onewire"), side_base=pin, out_base=pin, in_base=pin,
                     nco_inc=(1 << 32) // 4)
    await ls.pins(out=1 << pin, dirs=1 << pin, od=1 << pin)
    await ls.push(0, 1 | (300 << 1) | (40 << 16))
    await ls.push(0, 0x5A << 1)
    await ls.run(300 * 2 + 40 + 8 * 4 * 26 + 100)
    got = await rx_all(ls, 0)
    assert got[0] >> 31 == 1 and got[1] >> 24 == 0x5A, [hex(g) for g in got]


@cocotb.test(skip=GL)
async def nec_from_time_stamps(dut):
    from test_programs import nec_wave
    ms = 40
    w, end = nec_wave(0, [0xF708FB04], ms, t=20.37)
    ls = await setup(dut, w)
    await ls.program(0, prog("nec_rx"), push_thresh=32)
    await ls.push(0, int(1.7 * ms * 256))
    await ls.run(int(end))
    assert await rx_all(ls, 0) == [0xF708FB04]


@cocotb.test(skip=GL)
async def tdc_interval_between_two_pins(dut):
    from test_iss import INTERVAL
    w = Waveform()
    w.edge(0, 60.3, 1)
    w.edge(1, 100.71, 1)
    ls = await setup(dut, w)
    await ls.tdc(0, 1)
    await ls.program(0, INTERVAL)
    await ls.run(200)
    got = await rx_all(ls, 0)
    assert abs(got[0] / 256 - 40.41) < 4 / 256, got[0] / 256


@cocotb.test(skip=GL)
async def tdc_stamps_the_pps(dut):
    src = """
.program pps
    set stsel, 32
    wait stamp
    mov isr, stamp
    push
    set edge, 2
    wait stamp
    mov isr, stamp
    push
stop:
    jmp stop
"""
    w = Waveform()
    w.edge(18, 30.57, 1)
    w.edge(18, 50.12, 0)
    ls = await setup(dut, w)
    await ls.tdc_cal(92)
    await ls.program(0, src)
    await ls.run(100)
    rise, fall = await rx_all(ls, 0)
    assert abs((fall - rise) / 256 - 19.55) < 4 / 256


@cocotb.test(skip=GL)
async def pps_discipline_scaled(dut):
    #pps_stamp on channel 0 next to freq_count on channel 1, with a second
    #scaled down to 1200 clocks so four pulses run in a minute, and the
    #crystal 25 ppm fast, 2.8 taps a second. the host takes each stamp off
    #between pulses, as it would once a second
    from test_gps import IF_PIN, S, scaled, scaled_check
    ls = await setup(dut, scaled())
    await ls.tdc(IF_PIN, 0)
    await ls.tdc_cal(92)
    await ls.program(0, prog("pps_stamp"))
    await ls.program(1, prog("freq_count"), in_base=IF_PIN)
    await ls.push(1, 200 - 1)
    pps = []

    async def drain():
        while not int(ls.top.enable.value):
            await RisingEdge(dut.clk)
        for k in range(4):
            await ClockCycles(dut.clk, 500 + k * S - ls.chip.n)
            want = ls.chip.pop_rx(0)
            lo, hi = await ls.h.read(ENG_BASE + 10, 2)
            assert lo | (hi << 16) == want, (hex(lo | (hi << 16)), hex(want))
            pps.append(want)
    cocotb.start_soon(drain())
    await ls.run(3 * S + 1100)
    assert len(pps) == 4, pps
    scaled_check(pps, await rx_all(ls, 1))


@cocotb.test(skip=GL)
async def i2c_setup_times(dut):
    from test_programs import i2c_timing_wave
    setups = [18.13, 9.6]
    w, end = i2c_timing_wave(10, 11, setups)
    ls = await setup(dut, w)
    await ls.tdc(10, 11)
    await ls.tdc_cal(92)
    await ls.program(0, prog("i2c_setup"))
    await ls.run(int(end) + 20)
    got = await rx_all(ls, 0)
    assert [abs(g / 256 - s) < 4 / 256 for g, s in zip(got, setups)] == [True, True], got


@cocotb.test(skip=GL)
async def spi_target(dut):
    from test_programs import spi_frames
    w, rises, end = spi_frames([b"\x9f\x01", b"\x55"])
    ls = await setup(dut, w)
    await ls.program(0, prog("spi_target"), in_base=0, out_base=4, jmp_pin=2,
                     in_right=False, out_right=False)
    await ls.pins(dirs=1 << 4)
    await ls.push(0, 0xA5 << 24)
    await ls.run(int(end) + 10)
    got = [g & 0xFF for g in await rx_all(ls, 0)]
    assert got == [0x9F, 0x01], got  #the fifo holds two


async def i2c_pair(dut, ctl, target):
    #i2c controller on engine 0 (pins 10, 11) and i2c_target on engine 1
    #paired (12, 13), the pairs joined by a wired and
    from test_i2c_target import CSCL, CSDA, TSCL, TSDA, Wire
    pins = sum(1 << p for p in (CSDA, CSCL, TSDA, TSCL))
    ls = await setup(dut, Waveform(init=pins))
    await ls.program(0, prog("i2c"), out_base=CSDA, set_base=CSDA, in_base=CSDA,
                     side_base=CSCL, in_right=False)
    await ls.program(1, prog("i2c_target"), in_base=TSDA, out_base=TSDA, set_base=TSDA,
                     jmp_pin=TSDA, in_right=False, out_right=False, pair=True)
    await ls.pins(out=pins, dirs=pins, od=pins)
    ls.chip.devices.append(Wire(ls.chip, [(CSDA, TSDA), (CSCL, TSCL)]))
    for v in target:
        await ls.push(1, v)
    for v in ctl:
        await ls.push(0, v)
    await ls.run(700)
    return [g & 0x1FF for g in await rx_all(ls, 0)], [g & 0xFF for g in await rx_all(ls, 1)]


@cocotb.test(skip=GL)
async def i2c_target_write(dut):
    from test_programs import i2c_word
    got, wrote = await i2c_pair(dut, [i2c_word(0x50 << 1, start=True), i2c_word(0xC5, stop=True)],
                                [0x50 << 25])
    assert wrote == [0xC5], wrote
    assert [g & 1 for g in got] == [0, 0], got  #both acked


@cocotb.test(skip=GL)
async def i2c_target_read(dut):
    from test_programs import i2c_word
    got, wrote = await i2c_pair(dut, [i2c_word((0x50 << 1) | 1, start=True),
                                      i2c_word(0xFF, ack=1, stop=True)],
                                [0x50 << 25, 0x96 << 24])
    assert wrote == [], wrote
    assert got[0] & 1 == 0 and got[1] >> 1 == 0x96, got


@cocotb.test(skip=GL)
async def usb_ls_data_packet(dut):
    bit, dm = 16, 4
    ls = await setup(dut)
    await ls.program(0, prog("usb_ls_tx"), out_base=dm, set_base=dm, set_count=2, pair=True,
                     nco_inc=(1 << 32) // bit, lc_out=True, lc_nrzi=True, lc_ones=True,
                     lc_stuff=6, lc_diff=True, lc_poly=0xA001)
    await ls.pins(out=1 << dm)
    await ls.push(0, (32 << 16) | 0xFFFF)
    await ls.push(0, 0x80 | (0xC3 << 8))
    await ls.run(bit * 40)


@cocotb.test(skip=GL)
async def usb_ls_loop_back(dut):
    bit, dm = 16, 10
    lc = dict(lc_nrzi=True, lc_ones=True, lc_stuff=6)
    ls = await setup(dut, Waveform(init=1 << dm))
    await ls.program(0, prog("usb_ls_tx"), out_base=dm, set_base=dm, set_count=2, pair=True,
                     nco_inc=(1 << 32) // bit, lc_out=True, lc_diff=True, lc_poly=0xA001, **lc)
    await ls.program(2, prog("usb_ls_rx"), in_base=dm, nco_inc=(1 << 32) // bit, lc_in=True,
                     pll_on=True, **lc)
    await ls.pins(out=1 << dm)
    await ls.push(0, 0xFFFF)                 #a handshake, no data
    await ls.push(0, 0x80 | (0xD2 << 8))     #ack
    await ls.run(bit * 30)
    got = await rx_all(ls, 2)
    assert [g >> 24 for g in got] == [0x80, 0xD2], [hex(g) for g in got]


@cocotb.test(skip=GL)
async def reciprocal_counter(dut):
    from test_programs import tone
    f = (1e6 + 3168.0) / 60e6   #a doppler shifted 1 mhz if
    ls = await setup(dut, tone(0, f, 10, 10 + 230 / f))
    await ls.tdc(0, 0)
    await ls.tdc_cal(92)
    await ls.program(0, prog("freq_count"), in_base=0)
    await ls.push(0, 200 - 1)
    await ls.run(int(215 / f))
    t0, t1 = await rx_all(ls, 0)
    got = 200 / (((t1 - t0) & 0xFFFFFFFF) / 256)
    assert abs(got / f - 1) < 3e-6, got * 60e6


M1553 = dict(out_right=False, set_count=2, lc_out=True, lc_msb=True, lc_poly=1 << 31,
             lc_diff=True, nco_inc=(1 << 32) // 8)  #8 clocks a half bit


@cocotb.test(skip=GL)
async def m1553_tx_words(dut):
    from test_programs import m1553_decode
    ls = await setup(dut)
    await ls.program(0, prog("m1553_tx"), out_base=TX, set_base=TX, **M1553)
    await ls.pins(dirs=3 << TX)
    await ls.push(0, (1 << 16) | 0x0C22)
    await ls.push(0, 0xBEEF)
    await ls.run(2 * 8 * 44)
    assert m1553_decode(ls.chip.trace, TX, TX + 1, 8) == [[(1, 0x0C22), (0, 0xBEEF)]]


@cocotb.test(skip=GL)
async def m1553_loop_back(dut):
    bus = 10
    ls = await setup(dut)
    await ls.program(0, prog("m1553_tx"), out_base=bus, set_base=bus, **M1553)
    await ls.program(1, prog("m1553_rx"), in_base=bus, in_right=False, lc_in=True, lc_poly=1,
                     nco_inc=M1553["nco_inc"])
    await ls.pins(dirs=3 << bus)
    await ls.push(0, (1 << 16) | 0x0C22)
    await ls.push(0, 0xBEEF)
    await ls.run(2 * 8 * 46)
    assert await rx_all(ls, 1) == [(1 << 16) | 0x0C22, 0xBEEF]


@cocotb.test(skip=GL)
async def m1553_rt_answers(dut):
    #a receive command and its data word in, the status out on chip, at 12
    #clocks a half bit
    from pasm import assemble
    from pemu import m1553_rt_define, m1553_status
    from test_m1553_rt import command, halves, raw, rt_words
    half, w, t = 12, Waveform(), 20.37
    words = [(1, command(5, 0, 3, 1)), (0, 0x1234)]
    for word in words:
        for h in halves(*word):
            w.edge(0, t, h)
            w.edge(1, t, 1 - h)
            t += half
    w.edge(0, t, 0)
    w.edge(1, t, 0)
    ls = await setup(dut, w)
    rt = assemble(prog("m1553_rt"), m1553_rt_define(5))
    await ls.program(0, rt, pair=True, in_right=False, out_right=False, out_base=TX,
                     set_base=TX, set_count=2, nco_inc=(1 << 32) // half, lc_in=True,
                     lc_out=True, lc_diff=True, lc_poly=1)
    await ls.push(0, m1553_status(5))
    await ls.run(int(t) + 60 * half)
    got = rt_words(ls.chip.trace, t, len(ls.chip.trace) - 40 * half, half)
    assert [g[:3] for g in got] == [(1, 5 << 11, True)], got
    assert await rx_all(ls, 0) == [raw(*x) for x in words]


@cocotb.test(skip=GL)
async def spw_rx_characters(dut):
    from test_programs import spw_bits, spw_rx_word, spw_wave
    msg = [0xA5, ("bad", "eop"), "null", 0x3C]
    w, end = spw_wave(msg)
    ls = await setup(dut, w)
    await ls.xor(0, 1)
    await ls.program(0, prog("spw_rx"), in_base=0, jmp_pin=0, lc_in=True, lc_poly=1)
    await ls.run(int(end) + 10)
    want = [spw_rx_word(*f) for f in spw_bits(msg)[1]]
    assert await rx_all(ls, 0) == want[:2]  #the fifo holds two


@cocotb.test(skip=GL)
async def ds_skew_by_tdc(dut):
    from test_programs import spw_wave
    w, end = spw_wave(["null", 0x5A], skew=1300 / T_PS)  #strobe 1.3 ns late
    ls = await setup(dut, w)
    await ls.tdc(0, 1)
    await ls.tdc_cal(92)
    await ls.program(0, prog("ds_skew"))
    await ls.run(int(end))
    got = [g / 256 for g in await rx_all(ls, 0)]
    assert len(got) == 2
    for g in got:
        assert abs((g - round(g / 6) * 6) * T_PS - 1300) < 2 * 180, g


@cocotb.test(skip=GL)
async def aoa_phase_between_two_tones(dut):
    #a doppler shifted 1 mhz if on two pins, b 0.21 clocks ahead of a, so
    #each time is just short of a period and wraps to minus that
    from interferometer import offset, wrap
    from test_programs import tone
    f, lag = (1e6 + 2345.0) / 60e6, -0.21
    w = tone(0, f, 10.3, 10.3 + 6 / f)
    for t, lvl in tone(1, f, 10.3, 10.3 + 6 / f, phase=0.37 + lag * f).tr[1]:
        w.edge(1, t, lvl)
    ls = await setup(dut, w)
    await ls.tdc(0, 1)
    await ls.tdc_cal(92)
    await ls.program(0, prog("aoa_phase"))
    await ls.run(int(4 / f))
    got = [wrap(offset(g), 1 / f) for g in await rx_all(ls, 0)]
    assert len(got) == 2
    for g in got:
        assert abs(g - lag) < 4 / 256, g


@cocotb.test(skip=GL)
async def spw_tx_to_rx(dut):
    #10 mbit/s, two words of characters then nulls from the program
    from test_programs import spw_decode, spw_from_words, spw_tx_words, strip_nulls
    bit, base = 6, 10
    msg = [0xC3, "eop", ("time", 0x2A), 0x5A]
    ls = await setup(dut)
    await ls.xor(base, base + 1)
    await ls.program(0, prog("spw_tx"), out_base=base, out_count=2, lc_out=True, lc_diff=True,
                     nco_inc=(1 << 32) // bit)
    await ls.program(2, prog("spw_rx"), in_base=base, jmp_pin=base, lc_in=True, lc_poly=1)
    await ls.pins(dirs=3 << base)
    words = spw_tx_words(msg)
    assert len(words) == 2
    for w in words:
        await ls.push(0, w)
    await ls.run(bit * 80)
    got, gaps = spw_decode(ls.chip.trace, base, base + 1)
    assert strip_nulls(got) == msg and got.count("null") >= 3, got  #eop is odd
    assert set(gaps) == {bit}
    assert spw_from_words(await rx_all(ls, 2)) == [0xC3, "eop"]  #the fifo holds two
async def cable(ls, src, dst, delay_ps, left):
    #output pin src back on input pin dst delay_ps later, a wire looped at
    #the far end. edges in flight overlap, so each gets its own timer. left
    #takes the timebase each edge left the pad on
    async def land(lvl):
        await Timer(delay_ps, unit="ps")
        ls.ext = (ls.ext & ~(1 << dst)) | (lvl << dst)
        ls.ext_changed.set()

    last = 0
    while True:
        await Edge(ls.dut.uo_out)
        if not ls.dut.uo_out.value.is_resolvable:
            continue
        lvl = (int(ls.dut.uo_out.value) >> (src - 2)) & 1  #uo[7:2] are pins 4 to 9
        if lvl != last:
            last = lvl
            cocotb.start_soon(land(lvl))
            await Timer(1, unit="ps")
            left.append(int(ls.top.tb.value))


@cocotb.test(skip=GL)
async def cable_meter(dut):
    #tt_ping through 23.47 ns of cable and the pads. the model gets the same
    #cable as a waveform from a run of its own, the rtl its own edge back
    #uo[2] leaves through the dtc, its lead at code 0 on top of the cable
    from iss import dtc_ps
    from test_timing import CAL, FIX, PAD_PS, RX, meter_wave
    from timing import TX_LAT, flight
    delay = PAD_PS + 23470
    ls = await setup(dut, meter_wave(delay + dtc_ps(0)))
    ls.wave = Waveform()  #nothing driven from the waveform on the rtl side
    left = []
    cocotb.start_soon(cable(ls, TX, RX, delay, left))
    await ls.tdc(RX, 0)
    await ls.tdc_cal(CAL)
    await ls.program(0, prog("tt_ping"), set_base=TX)
    await ls.pins(dirs=1 << TX)
    await ls.push(0, 20 << 8)
    await ls.run(60)
    sent, back = await rx_all(ls, 0)
    assert left[0] == (sent >> 8) + TX_LAT, (left, sent >> 8)
    rt = flight(sent, back, FIX) * T_PS
    assert abs(rt - delay - dtc_ps(0)) < 91, rt


@cocotb.test(skip=GL)
async def afsk_to_ax25(dut):
    #a squared bell 202 tone to a crc checked frame, demodulator on engine 0
    #driving the tone level onto uo[2], hdlc on engine 1 reading it there.
    #scaled to 80 clocks a bit (750 kbaud, mark 750 khz, space 1.375 mhz)
    #so a frame runs in seconds; at 1200 baud a bit is 50000. the tdc
    #channels look away from the tone, their delay lines are slow to simulate
    from ax25 import frames
    from test_ax25 import LEVEL, SPLIT, TONE, afsk, hdlc_bits, nrzi, ui_frame
    bit = 80
    frame = ui_frame("RS0ISS", "CQ", [], b">ISS")
    w, end = afsk(nrzi(hdlc_bits([frame], pre=2, post=1)), pin=TONE, bit=bit, jitter=1.0)
    ls = await setup(dut, w)
    await ls.tdc(3, 3)
    await ls.program(0, prog("afsk_demod"), set_base=LEVEL)
    await ls.program(1, prog("ax25_rx"), in_base=LEVEL, push_thresh=8,
                     nco_inc=(1 << 32) // bit, pll_on=True, pll_p=2, lc_in=True,
                     lc_nrzi=True, lc_ones=True, lc_stuff=5, lc_poly=0x8408)
    await ls.push(0, int(SPLIT * bit * 256))
    await ls.push(1, 0xFFFF)
    got = await ls.run(int(end) + 4 * bit, drain=1)
    assert frames(got) == [(frame, True)], [hex(g) for g in got]


@cocotb.test(skip=GL)
async def one_pass_three_engines(dut):
    #tools/test_pass.py's three engines at once on the rtl, scaled: a pps
    #every 1500 clocks on pin 18, both antennas' if at 2.5 mhz with 3.17
    #khz of doppler on pins 0 and 1, west 7.41 clocks behind east. pps_stamp
    #on channel 0, freq_count on channel 1 and pin 0 over 100 cycles,
    #aoa_phase on channels 1 then 2, and a host draining all three as uo[1]
    #asks. aoa pushes faster than spi reads, so it waits on its fifo
    from interferometer import offset, wrap
    from test_programs import tone
    f, lag, n = (2.5e6 + 3170.0) / 60e6, 7.41, 100
    pps = [180.37 + 1500.29 * k for k in range(5)]
    w = tone(0, f, 10.3, 7100)
    for t, lvl in tone(1, f, 10.3 + lag, 7100).tr[1]:
        w.edge(1, t, lvl)
    for t in pps:
        w.edge(18, t, 1)
        w.edge(18, t + 100, 0)
    ls = await setup(dut, w)
    await ls.tdc(0, 1)
    await ls.tdc_cal(92)
    await ls.program(0, prog("pps_stamp"))
    await ls.program(1, prog("freq_count"), in_base=0)
    await ls.program(2, prog("aoa_phase"))
    await ls.push(1, n - 1)
    got = await ls.run(7000, drain=(0, 1, 2))
    tap = 180 / T_PS

    def at(s):
        #a stamp as a clock since the run started
        return ((s - (ls.chip.tb0 << 8)) & 0xFFFFFFFF) / 256

    #each pulse to a tap
    assert len(got[0]) == 5, got[0]
    for s, t in zip(got[0], pps):
        assert abs(at(s) - t) < tap, (at(s), t)
    #freq_count's stamps are east rises, two gates back to back each n
    #periods to a tap or two
    rises = [t for t, lvl in w.tr[0] if lvl]
    assert len(got[1]) >= 4, got[1]
    for s in got[1]:
        assert min(abs(at(s) - r) for r in rises) < tap, at(s)
    gates = [((t1 - t0) & 0xFFFFFFFF) / 256 / n * f - 1 for t0, t1 in zip(got[1][0:4:2], got[1][1:4:2])]
    for g in gates:
        assert abs(g) < 2 * tap / n * f, gates
    #aoa_phase took east on the same channel at the same time
    phases = [wrap(offset(g), 1 / f) for g in got[2]]
    assert len(phases) >= 4, phases
    for p in phases:
        assert abs(p - lag) < 2 * tap, p
    print(f"pps {len(got[0])}, gates {', '.join(f'{g * 1e6:+.2f}' for g in gates)} ppm, aoa words {len(phases)},"
          f" worst {max(abs(p - lag) for p in phases) / tap:.2f} taps")


@cocotb.test(skip=GL)
async def dtc_codes_climb_into_ch1(dut):
    #pin 4 on a deadline 16 clocks and 1/256 on each edge, channel 1 on the
    #dtc's output. the host's codes 0, 85 and 170 for a few edges each,
    #then auto at 255 units a clock, so t's fraction, a step an edge, makes
    #every code 1 to 255: each code's delay over code 0's is the code in
    #units, and the delay climbs with it. the engine reads every stamp, so
    #the model's are the rtl's
    from iss import SRC_DTC
    from test_dtc_cal import SWEEP, climb, landings
    ls = await setup(dut)
    await ls.tdc(SRC_DTC, 0)
    await ls.program(0, SWEEP, set_base=TX)
    await ls.push(0, 16 * 256 + 1)

    async def edges(k):
        seen = len(ls.chip.dtc_edges)
        while len(ls.chip.dtc_edges) < seen + k:
            await RisingEdge(dut.clk)

    async def host():
        for c in (85, 170):
            await edges(2)
            await ls.h.write(0x802F, [c])
        await edges(2)
        await ls.h.write(0x802E, [255])
        await ls.h.write(0x802F, [1 << 10])
    await ls.run(300 * 16 + 2000, host=host)
    got = landings(ls.chip)
    codes = set(c for c, _ in got)
    assert codes == set(range(256)), sorted(set(range(256)) - codes)
    dut._log.info(f"{len(got)} edges, worst {climb(got):.0f} ps off code x unit")


@cocotb.test(skip=GL)
async def frac_clock_lands_at_t(dut):
    #programs/frac_clock with auto on, a half period of 4 clocks and 1/256,
    #so t's fraction takes every value: the code follows it clock for clock
    #in both, uo[2]'s edges in the rtl are the model's to a picosecond, and
    #each lands its deadline and 4 clocks on to within a unit
    from iss import dtc_ps
    from test_dtc_cal import LAT, UNIT_PS, UNITS, jitter
    half = 4 * 256 + 1
    ls = await setup(dut)
    await ls.dtc(auto=True, cal=UNITS)
    await ls.program(0, prog("frac_clock"), set_base=TX)
    await ls.push(0, half)
    edges = []

    async def watch():
        while True:
            await Edge(ls.top.dtc_q)
            edges.append(cocotb.utils.get_sim_time("ps"))
    await ClockCycles(dut.clk, 2)
    w = cocotb.start_soon(watch())
    #t from reset, then tb, then every deadline
    ts = [0]

    def t_at(n):
        t = ls.chip.eng[0].t
        if ts[-1] != t:
            ts.append(t)
    await ls.run(256 * 4 + 120, at={n: (lambda n=n: t_at(n)) for n in range(256 * 4 + 120)})
    w.cancel()
    chip = ls.chip
    end = cocotb.utils.get_sim_time("ps") - ls.t0
    model = [ps for ps, _, _ in chip.dtc_edges if ps < end]
    rtl = [e - ls.t0 for e in edges]
    assert len(model) >= 256 and len(rtl) == len(model), (len(rtl), len(model))
    assert max(abs(a - b) for a, b in zip(rtl, model)) <= 2, list(zip(rtl, model))[:8]
    late = [ps - ((t / 256 - chip.tb0 + LAT) * T_PS + dtc_ps(0)) for ps, t in zip(model, ts[2:])]
    assert max(map(abs, late)) < UNIT_PS, late
    fr = sorted(set(t & 255 for t in ts[2:len(model) + 2]))
    assert fr == list(range(256)), len(fr)
    dut._log.info(f"{len(late)} edges, worst {max(map(abs, late)):.0f} ps from t, jitter {jitter(late):.0f} ps")


STAMP2 = """
.program stamp2
    set stsel, {}
    set edge, 3
    wait stamp
    mov isr, stamp
    push
    wait stamp
    mov isr, stamp
    push
stop:
    jmp stop
"""


@cocotb.test(skip=GL)
async def pulse_into_all_three(dut):
    #one pulse picked on all three channels, fired twice from the host
    #while the engines run: each channel stamps both edges, alike
    from iss import SRC_PULSE
    ls = await setup(dut)
    await ls.tdc(SRC_PULSE, SRC_PULSE)
    await ls.dtc(ch0=2)
    for e in range(3):
        await ls.program(e, STAMP2.format(32 + e))

    async def fire():
        for _ in range(2):
            await ls.h.write(0x802F, [(2 << 8) | 0x8000])
            await ClockCycles(dut.clk, 20)
    await ls.run(800, host=fire)
    got = [await rx_all(ls, e) for e in range(3)]
    assert len(got[0]) == 2 and got[0] == got[1] == got[2], got
    #it leaves on a clock edge, so it is a clock of taps by the next
    assert ls.chip.tdc_last[0][2] == T_PS // 180


@cocotb.test(skip=GL)
async def ring_into_ch0_and_ch2(dut):
    #the ring on channels 0 and 2 at once, its edges 16 ring periods apart
    from iss import RING_HALF_PS, SRC_RING
    ls = await setup(dut)
    await ls.tdc(0, SRC_RING)
    await ls.dtc(ch0=1)
    await ls.program(0, STAMP2.format(32))
    await ls.program(2, STAMP2.format(34))
    await ls.run(100)
    a, b = await rx_all(ls, 0), await rx_all(ls, 2)
    assert len(a) == 2 and a == b, (a, b)
    gap = ((a[1] - a[0]) & 0xFFFFFFFF) / 256 * T_PS
    assert abs(gap - 32 * RING_HALF_PS) < 180, gap


STAMP_X = """
.program stamp_x
    set stsel, {}
    set edge, 1
.wrap_target
    wait stamp
    mov x, stamp
.wrap
"""

STAMP_LOOP = """
.program stamp_loop
    set stsel, {}
    set edge, 1
.wrap_target
    wait stamp
    mov isr, stamp
    push
.wrap
"""


@cocotb.test(skip=GL)
async def tdc_interleaved_half_tap(dut):
    #sweep rising edges into ch1 with tdc_interleave=1 (0x802f bit 11).
    #ch2 sees ch1 delayed by half a tap (90 ps = half of 180 ps), so ch1
    #and ch2 codes and stamps match rtl vs model clock-for-clock, codes
    #differ by 0 or 1 tap as phase sweeps, and combining them halves
    #quantization error
    from tdc_cal import combine_interleaved
    n_edges = 36
    w = Waveform()
    edges = []
    for i in range(n_edges):
        off_ps = 1000 + 25 * i  #900 ps = 5 full taps in 25 ps steps
        clk = 20 + 20 * i
        t_clk = clk - off_ps / T_PS
        w.edge(0, t_clk, 1)
        w.edge(0, t_clk + 5.0, 0)
        edges.append((clk, int(t_clk * T_PS)))
    ls = await setup(dut, w)
    await ls.tdc(0, 3)  #ch2's mux ignored while interleave is set
    await ls.tdc_cal(92)
    await ls.dtc(interleave=True)
    assert ((await ls.h.read(0x802F, 1))[0] >> 11) & 1 == 1
    await ls.program(1, STAMP_X.format(33))
    await ls.program(2, STAMP_X.format(34))

    rtl_codes = {1: [], 2: []}
    tu = ls.top.u_time

    def sample_codes(n):
        hv = int(tu.hit_v.value)
        cd = int(tu.code.value)
        rv = int(tu.rise_v.value)
        if hv & 0b010 and rv & 0b010:
            rtl_codes[1].append((cd >> 8) & 0xFF)
        if hv & 0b100 and rv & 0b100:
            rtl_codes[2].append(cd & 0xFF)

    total = 20 * n_edges + 40
    await ls.run(total, at={n: (lambda n=n: sample_codes(n)) for n in range(total)})

    h1 = [cd for n, hs in sorted(ls.chip.tdc_hits.items()) for k, lvl, _, cd in hs if k == 1 and lvl == 1]
    h2 = [cd for n, hs in sorted(ls.chip.tdc_hits.items()) for k, lvl, _, cd in hs if k == 2 and lvl == 1]
    assert len(h1) == n_edges and len(h2) == n_edges, (len(h1), len(h2))
    #every rising code in rtl matches the model
    assert rtl_codes[1] == h1 and rtl_codes[2] == h2
    diffs = [c1 - c2 for c1, c2 in zip(h1, h2)]
    assert set(diffs) == {0, 1}, diffs

    clk_hz = 1e12 / T_PS
    cal_exact = T_PS / 180.0
    e1, e12 = [], []
    for (clk, edge_ps), c1, c2 in zip(edges, h1, h2):
        true_dt = clk * T_PS - edge_ps
        e1.append((c1 + 0.5) * 180.0 - true_dt)
        e12.append(combine_interleaved(c1, c2, cal_exact, clock_hz=clk_hz) - true_dt)
    rms = lambda xs: (sum(x * x for x in xs) / len(xs)) ** 0.5
    s_rms, s_max = rms(e1), max(abs(x) for x in e1)
    i_rms, i_max = rms(e12), max(abs(x) for x in e12)
    dut._log.info(f"single rms {s_rms:.1f} max {s_max:.1f}, interleaved rms {i_rms:.1f} max {i_max:.1f} ps")
    assert i_rms < s_rms * 0.55 and i_max < s_max * 0.55


@cocotb.test(skip=GL)
async def tdc_bg_cal_ch2_while_ch1_live(dut):
    #ch2 runs the ring with bg_cal=1 (0x802f bit 12) while ch1 stamps live
    #external pulses. starting from cal=60 (below the true 92) exercises
    #ch2's mask bypass and proves cal/recip update in lockstep with zero
    #dropped hits on ch1
    from iss import SRC_RING
    n_pulses = 20
    w = Waveform()
    for i in range(n_pulses):
        #keep edges away from exact integer clock edges
        t = 500 + 800 * i + 0.25 + (i % 5) * 0.12
        w.edge(0, t, 1)
        w.edge(0, t + 20.0, 0)
    ls = await setup(dut, w)
    await ls.tdc_cal(60)
    await ls.tdc(0, SRC_RING)
    await ls.dtc(bg_cal=True)
    assert ((await ls.h.read(0x802F, 1))[0] >> 12) & 1 == 1
    await ls.program(1, STAMP_LOOP.format(33))
    #cross one full 16384-clock window plus divider settle, checking cal/recip
    #and engine state on every single clock
    got = await ls.run(17000, drain=1)
    assert len(got) == n_pulses, len(got)
    cal, _, recip = await ls.h.read(0x802C, 3)
    whole = T_PS // 180
    dut._log.info(f"bg_cal updated cal={cal} recip={recip}, ch1 captured {len(got)}/{n_pulses} pulses")
    assert whole <= cal <= whole + 1, cal
    assert recip == (1 << 16) // cal
    assert (cal, recip) == (ls.chip.cal, ls.chip.recip)


@cocotb.test(skip=GL)
async def spw_link_startup_and_disconnect(dut):
    #ecss-e-st-50-12c clause 8 link layer (spw_link paired on engines 0+1,
    #spw_ltx on engine 2) against spw_ref in rtl lockstep: startup to run
    #with null/fct/credit exchange, bidirectional packet exchange over spi,
    #disconnect detection within 727-1000 ns, and clean re-initialization
    from host import FLIP
    from spw_link import LINK_RESET, NULL_WORD, SpwLinkHost
    from spw_ref import SpwRef

    nco = (1 << 32) // 6 + 1
    attn = 6
    tx_base = 10  #uio[0:1] avoids pin 4's 256-tap dtc delay line in icarus
    ns = T_PS / 1000.0
    ls = await setup(dut)
    await ls.tdc(3, 3)  #keep tdc delay lines quiet during ds traffic
    await ls.xor(0, 1)
    await ls.program(0, prog("spw_link"), pair=True, in_base=0, jmp_pin=0,
                     in_right=False, lc_in=True, lc_poly=1, side_base=attn, nco_inc=nco)
    await ls.program(2, prog("spw_ltx"), out_base=tx_base, out_count=2, lc_out=True,
                     lc_diff=True, jmp_pin=attn, nco_inc=nco)
    await ls.pins(dirs=3 << tx_base)
    await ls.push(2, NULL_WORD)
    await ls.restart(0, LINK_RESET)

    ref = SpwRef(tx=(0, 1), rx=(tx_base, tx_base + 1), rx_space=16)
    ls.chip.devices.append(ref)
    spw_host = SpwLinkHost(rx_space=16)

    log = []
    resets = []
    prev_pc = [LINK_RESET]
    done = [False]
    info = {}

    def chip_state():
        pad = ls.chip.trace[-1]
        pins = (pad >> attn) & 3
        pc = ls.chip.eng[0].pc
        if pins == 3:
            return "ErrorReset" if LINK_RESET <= pc <= 58 else "ErrorWait"
        return {0: "Started", 1: "Connecting", 2: "Run"}[pins]

    def last_edge(before):
        tr = ls.chip.trace
        for k in range(before - 1, 0, -1):
            if (tr[k] ^ tr[k - 1]) & 3:
                return k
        return 0

    def track():
        pc = ls.chip.eng[0].pc
        if pc == LINK_RESET and prev_pc[0] != LINK_RESET:
            resets.append(ls.chip.n)
        prev_pc[0] = pc
        st = chip_state()
        if ls.chip.n > 6 and (not log or log[-1][1] != st):
            log.append((ls.chip.n, st))
        return done[0]

    async def host():
        #wait for both ends to complete clause 8 initialization into run
        while not (log and log[-1][1] == "Run" and ref.state == "Run"):
            await RisingEdge(dut.clk)
        info["init_log"] = [st for _, st in log]
        info["init_ref_log"] = [st for _, st in ref.log]
        info["init_clk"] = ls.chip.n
        info["init_ref_err"] = list(ref.errors)

        out_pkt = [0x5A, 0xC3, "eop"]
        in_pkt = [0xA5, "eop"]
        tx_words = []

        async def poll_once():
            pins = (int(dut.uo_out.value) >> (attn - 2)) & 3
            rx_buf = []
            if int(dut.uo_out.value) >> 1 & 1:
                st0 = (await ls.h.read(ENG_BASE + 12, 1))[0]
                n = (st0 >> 4) & 7
                if n:
                    raw = await ls.h.read(ENG_BASE + 10, 2 * n, FLIP)
                    for i in range(n):
                        rx_buf.append(raw[2 * i] | (raw[2 * i + 1] << 16))
            spw_host.poll(pins,
                          lambda: rx_buf.pop(0) if rx_buf else None,
                          lambda w: (tx_words.append(w), True)[1],
                          lambda: None)
            if tx_words:
                #stream up to 2 words in one flip frame; engine 2 drains a word
                #in ~60 clocks, faster than one spi frame
                chunk = tx_words[:2]
                del tx_words[:2]
                body = [x for w in chunk for x in (w & 0xFFFF, w >> 16)]
                await ls.h.write(ENG_BASE + 0x40 + 8, body, FLIP)

        #drain the run fct first so credit reaches 16 and rx fifo is empty
        while spw_host.tx_credit < 16:
            await poll_once()
            await ClockCycles(dut.clk, 10)

        #exchange bidirectional n-char + eop packets in run
        spw_host.queue = list(out_pkt)
        spw_host.times = [0x2A]   #a time code, out ahead of the packet
        ref.queue = list(in_pkt)
        while not (ref.got == [("time", 0x2A)] + out_pkt and spw_host.got == in_pkt):
            await poll_once()
            await ClockCycles(dut.clk, 10)

        info["credit_host"] = spw_host.tx_credit
        info["credit_ref"] = ref.tx_credit
        info["got_ref"] = list(ref.got)
        info["got_host"] = list(spw_host.got)
        info["pre_disc_ref_err"] = list(ref.errors)
        info["pre_disc_host_err"] = list(spw_host.errors)

        #cut d/s from far end and measure disconnect detection latency
        before = len(resets)
        cut = ls.chip.n
        ref.cut = cut
        while len(resets) == before:
            await RisingEdge(dut.clk)
        info["disc_clks"] = resets[-1] - last_edge(cut + 1)
        info["disc_ns"] = info["disc_clks"] * ns
        #wait for errorreset to be logged and ref to drop, then restore cable
        while not (log and log[-1][1] == "ErrorReset"):
            await RisingEdge(dut.clk)
        relink_idx = len(log) - 1
        while ref.state != "ErrorReset":
            await RisingEdge(dut.clk)
        ref.cut = None

        #re-initialize cleanly back to run at both ends
        while not (len(log) > relink_idx and log[-1][1] == "Run" and ref.state == "Run"):
            await RisingEdge(dut.clk)
        info["relink_log"] = [st for _, st in log[relink_idx:]]
        await ClockCycles(dut.clk, 120)
        info["end_run"] = (chip_state() == "Run" and ref.state == "Run")
        info["end_ref_err"] = list(ref.errors)
        done[0] = True

    await ls.run(7000, host=host, until=track)
    assert done[0], (chip_state(), ref.state, log)
    assert info["init_log"] == ["ErrorReset", "ErrorWait", "Started", "Connecting", "Run"], info["init_log"]
    assert info["init_ref_log"] == ["ErrorReset", "ErrorWait", "Ready", "Started", "Connecting", "Run"], info["init_ref_log"]
    assert not info["init_ref_err"] and not info["pre_disc_ref_err"] and not info["pre_disc_host_err"], info
    assert info["got_ref"] == [("time", 0x2A), 0x5A, 0xC3, "eop"], info["got_ref"]
    assert info["got_host"] == [0xA5, "eop"], info["got_host"]
    assert 727.0 <= info["disc_ns"] <= 1000.0, info["disc_ns"]
    assert info["relink_log"] == ["ErrorReset", "ErrorWait", "Started", "Connecting", "Run"], info["relink_log"]
    assert info["end_run"], info
    assert all(why == "disconnect" for _, why, _ in info["end_ref_err"]), info["end_ref_err"]
    dut._log.info(f"spw_link: init {info['init_clk']} clks, disc {info['disc_ns']:.0f} ns, "
                  f"relinked in {ls.chip.n} total clks")
