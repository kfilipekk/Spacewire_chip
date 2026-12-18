#the protocol programs on the model, read back by sigrok's own decoders.
#each family has a case where sigrok must agree with what the test sent,
#and one with the trace or a program word broken where it must not

import os
import sys
from functools import lru_cache

import pytest

sys.path.insert(0, os.path.dirname(__file__))
from iss import Chip, Waveform  # noqa: E402
from pasm import assemble  # noqa: E402
from sigrok_check import (clock_at, decode, flip, have_sigrok, spec, texts,  # noqa: E402
                          trace_to_vcd)
import test_programs as tp  # noqa: E402
import test_i2c_target as ti  # noqa: E402

if not have_sigrok():
    pytest.skip("no sigrok-cli", allow_module_level=True)

MHZ = 60


def run(chip, clocks, feed=None, rx=(0,)):
    #feed each engine's words as its fifo takes them, collect what comes back
    feed = {e: list(w) for e, w in (feed or {}).items()}
    got = {e: [] for e in rx}
    for _ in range(clocks):
        for e, q in feed.items():
            if q and chip.push_tx(e, q[0]):
                q.pop(0)
        chip.step()
        for e in rx:
            v = chip.pop_rx(e)
            if v is not None:
                got[e].append(v)
    return got


def load_src(chip, e, src, **cfg):
    prog = assemble(src)
    chip.load(e, prog.words)
    c = prog.config()
    c.update(cfg)
    chip.config(e, **c)
    chip.start(e)


def src(name):
    return open(os.path.join(os.path.dirname(__file__), "..", "programs", name + ".pasm")).read()


def edges(trace, pin, level):
    #clocks where the pin has just gone to level
    return [n for n in range(1, len(trace))
            if (trace[n] >> pin) & 1 == level and (trace[n - 1] >> pin) & 1 != level]


def around(marks, n):
    #the two marks either side of clock n
    return max(m for m in marks if m <= n), min(m for m in marks if m > n)


def vcd(tmp_path, name, trace, pins, **kw):
    return trace_to_vcd(trace, pins, str(tmp_path / (name + ".vcd")), **kw)


#uart

UART_BIT = 52
UART_MSG = b"pemu\x00\xff\x55"


@lru_cache(None)
def uart_tx_trace(x=7):
    chip = Chip()
    tx = 4
    load_src(chip, 0, src("uart_tx").replace("set x, 7", f"set x, {x}"),
             out_base=tx, side_base=tx, nco_inc=(1 << 32) // UART_BIT)
    chip.dirs |= 1 << tx
    run(chip, 12 * UART_BIT * len(UART_MSG), {0: list(UART_MSG)})
    return tuple(chip.trace)


def uart_bytes(path, baud):
    return [int(t, 16) for t in texts(path, spec("uart", rx="tx", baudrate=round(baud),
                                                 format="hex"), "uart=rx-data")]


def test_uart_tx(tmp_path):
    p = vcd(tmp_path, "uart", uart_tx_trace(), {"tx": 4})
    assert bytes(uart_bytes(p, MHZ * 1e6 / UART_BIT)) == UART_MSG
    assert texts(p, spec("uart", rx="tx", baudrate=round(MHZ * 1e6 / UART_BIT)),
                 "uart=rx-warnings") == []


def test_uart_tx_broken(tmp_path):
    trace = uart_tx_trace()
    start = edges(trace, 4, 0)[0]
    bad = flip(trace, 4, start + 4 * UART_BIT, start + 5 * UART_BIT)  #data bit 3
    got = uart_bytes(vcd(tmp_path, "flip", bad, {"tx": 4}), MHZ * 1e6 / UART_BIT)
    assert got[0] == UART_MSG[0] ^ 0x08 and bytes(got) != UART_MSG
    #a program word broken: seven data bits a frame
    got = uart_bytes(vcd(tmp_path, "seven", uart_tx_trace(6), {"tx": 4}), MHZ * 1e6 / UART_BIT)
    assert bytes(got) != UART_MSG


@lru_cache(None)
def uart_rx_run():
    #the 2% fast sender of test_uart_rx_survives_a_fast_sender
    rx, bit = 0, 64
    sent = bit / 1.02
    w = Waveform(init=1 << rx)
    t = 50.0
    msg = b"\x55\xa3\x00\xff"
    for byte in msg:
        for lvl in [0] + [(byte >> i) & 1 for i in range(8)] + [1]:
            w.edge(rx, t, lvl)
            t += sent
        t += 3 * sent
    chip = Chip(w)
    tp.load(chip, 0, "uart_rx", in_base=rx, nco_inc=(1 << 32) // bit)
    got = run(chip, int(t) + 4 * bit)[0]
    return tuple(chip.trace), bytes(got), msg, MHZ * 1e6 / sent


def test_uart_rx(tmp_path):
    trace, got, msg, baud = uart_rx_run()
    assert got == msg
    assert bytes(uart_bytes(vcd(tmp_path, "rx", trace, {"tx": 0}), baud)) == got


def test_uart_rx_broken(tmp_path):
    trace, got, msg, baud = uart_rx_run()
    start = edges(trace, 0, 0)[1]
    bit = 64 / 1.02
    bad = flip(trace, 0, round(start + 2.2 * bit), round(start + 2.8 * bit))  #data bit 1
    assert bytes(uart_bytes(vcd(tmp_path, "rx", bad, {"tx": 0}), baud)) != got


#spi

SPI = dict(clk=4, mosi=5, cs=6, miso=0)
SPI_DEC = spec("spi", clk="clk", mosi="mosi", miso="miso", cs="cs", cpol=0, cpha=0,
               bitorder="msb-first", wordsize=8)


@lru_cache(None)
def spi_ctrl_run():
    sck, mosi, cs, miso = SPI["clk"], SPI["mosi"], SPI["cs"], SPI["miso"]
    chip = Chip()
    dev = tp.SpiTarget(sck, mosi, miso, cs, [0x3C, 0xA5, 0x81])
    chip.devices.append(dev)
    tp.load(chip, 0, "spi_ctrl", side_base=sck, out_base=mosi, set_base=cs,
            in_base=miso, out_right=False, in_right=False)
    chip.dirs |= (1 << sck) | (1 << mosi) | (1 << cs)
    chip.out |= 1 << cs
    got = run(chip, 400, {0: [b << 24 for b in (0x9F, 0x12, 0xF0)]})[0]
    return tuple(chip.trace), [g & 0xFF for g in got]


def spi_rows(path, dec=SPI_DEC):
    ann = decode(path, dec, "spi=mosi-data:miso-data")
    rows = {"MOSI data": [], "MISO data": []}
    for row, text, _, _ in ann:
        rows[row].append(int(text, 16))
    return rows["MOSI data"], rows["MISO data"]


def test_spi_ctrl(tmp_path):
    trace, got = spi_ctrl_run()
    mosi, miso = spi_rows(vcd(tmp_path, "spi", trace, SPI))
    assert mosi == [0x9F, 0x12, 0xF0]
    assert miso == got == [0x3C, 0xA5, 0x81]


def test_spi_ctrl_broken(tmp_path):
    trace, got = spi_ctrl_run()
    p = vcd(tmp_path, "spi", trace, SPI)
    mid = clock_at(decode(p, SPI_DEC, "spi=mosi-data")[1][2]) + 20
    a, b = around(edges(trace, SPI["clk"], 0), mid)
    mosi, _ = spi_rows(vcd(tmp_path, "flip", flip(trace, SPI["mosi"], a, b), SPI))
    assert mosi != [0x9F, 0x12, 0xF0]
    #the right bytes read in the wrong mode do not decode either
    mosi, _ = spi_rows(p, SPI_DEC.replace("cpha=0", "cpha=1"))
    assert mosi != [0x9F, 0x12, 0xF0]


@lru_cache(None)
def spi_target_run():
    w, rises, end = tp.spi_frames([b"\x9f\x00", b"\x55"])
    chip = Chip(w)
    miso = 4
    tp.load(chip, 0, "spi_target", in_base=0, out_base=miso, jmp_pin=2,
            in_right=False, out_right=False)
    chip.dirs |= 1 << miso
    got = run(chip, int(end) + 10, {0: [0xA5 << 24, 0x3C << 24]})[0]
    return tuple(chip.trace), [g & 0xFF for g in got]


SPI_T = dict(mosi=0, clk=1, cs=2, miso=4)


def test_spi_target(tmp_path):
    trace, got = spi_target_run()
    mosi, miso = spi_rows(vcd(tmp_path, "spit", trace, SPI_T))
    assert mosi == got == [0x9F, 0x00, 0x55]
    #the replies, then the next reply's first bit out of an empty fifo
    assert miso[:2] == [0xA5, 0x3C]


def test_spi_target_broken(tmp_path):
    trace, got = spi_target_run()
    rise = edges(trace, SPI_T["clk"], 1)[3]
    bad = flip(trace, SPI_T["miso"], rise - 2, rise + 2)
    _, miso = spi_rows(vcd(tmp_path, "flip", bad, SPI_T))
    assert miso[:2] != [0xA5, 0x3C]


#i2c

I2C_SHOW = "i2c=start:repeat-start:stop:ack:nack:address-read:address-write:data-read:data-write"


def i2c_events(path):
    #the r/w bit has an annotation of its own, the address says it already
    return [t for t in texts(path, spec("i2c", scl="scl", sda="sda"), I2C_SHOW)
            if t not in ("Read", "Write")]


def i2c_flip(trace, sda, scl, path, text):
    #one sda bit inside the byte annotated text, moved only while scl is low
    ann = [a for a in decode(path, spec("i2c", scl="scl", sda="sda"), I2C_SHOW) if a[1] == text]
    a, b = around(edges(trace, scl, 0), clock_at((ann[0][2] + ann[0][3]) / 2))
    return flip(trace, sda, a, b)


W, R = tp.i2c_word, 0x50 << 1


@lru_cache(None)
def i2c_ctrl_run():
    #a write of de ad to 10, then a read back from it through a repeated start
    sda, scl = 10, 11
    chip = Chip(Waveform(init=(1 << sda) | (1 << scl)))
    dev = tp.I2cTarget(scl, sda, 0x50, {})
    chip.devices.append(dev)
    tp.load(chip, 0, "i2c", out_base=sda, set_base=sda, in_base=sda,
            side_base=scl, in_right=False)
    chip.od |= (1 << sda) | (1 << scl)
    chip.dirs |= (1 << sda) | (1 << scl)
    chip.out |= (1 << sda) | (1 << scl)
    words = [W(R, start=True), W(0x10), W(0xDE), W(0xAD, stop=True),
             W(R, start=True), W(0x10), W(R | 1, start=True),
             W(0xFF, ack=0), W(0xFF, ack=1, stop=True)]
    got = run(chip, 13000, {0: words})[0]
    return tuple(chip.trace), [g & 0x1FF for g in got], dict(dev.regs)


I2C_WANT = ["Start", "Address write: 50", "ACK", "Data write: 10", "ACK",
            "Data write: DE", "ACK", "Data write: AD", "ACK", "Stop",
            "Start", "Address write: 50", "ACK", "Data write: 10", "ACK",
            "Start repeat", "Address read: 50", "ACK", "Data read: DE", "ACK",
            "Data read: AD", "NACK", "Stop"]


def test_i2c_ctrl(tmp_path):
    trace, got, regs = i2c_ctrl_run()
    assert regs == {0x10: 0xDE, 0x11: 0xAD}
    assert [g >> 1 for g in got[-2:]] == [0xDE, 0xAD]
    assert i2c_events(vcd(tmp_path, "i2c", trace, {"sda": 10, "scl": 11})) == I2C_WANT


def test_i2c_ctrl_broken(tmp_path):
    trace, got, regs = i2c_ctrl_run()
    p = vcd(tmp_path, "i2c", trace, {"sda": 10, "scl": 11})
    bad = i2c_flip(trace, 10, 11, p, "Data write: DE")
    ev = i2c_events(vcd(tmp_path, "flip", bad, {"sda": 10, "scl": 11}))
    assert "Data write: DE" not in ev and ev != I2C_WANT


TI_CASES = {
    "write": ([W(R, start=True), W(0x10), W(0xDE), W(0xAD, stop=True)], (),
              ["Start", "Address write: 50", "ACK", "Data write: 10", "ACK",
               "Data write: DE", "ACK", "Data write: AD", "ACK", "Stop"]),
    "read": ([W(R | 1, start=True), W(0xFF, ack=0), W(0xFF, ack=0), W(0xFF, ack=1, stop=True)],
             (0xA5, 0x3C, 0x81),
             ["Start", "Address read: 50", "ACK", "Data read: A5", "ACK",
              "Data read: 3C", "ACK", "Data read: 81", "NACK", "Stop"]),
    "restart": ([W(R, start=True), W(0x22), W(R | 1, start=True), W(0xFF, ack=1, stop=True)],
                (0x7E,),
                ["Start", "Address write: 50", "ACK", "Data write: 22", "ACK",
                 "Start repeat", "Address read: 50", "ACK", "Data read: 7E", "NACK", "Stop"]),
    "other": ([W(0x51 << 1, start=True), W(0x10, stop=True)], (),
              ["Start", "Address write: 51", "NACK", "Data write: 10", "NACK", "Stop"]),
}


@lru_cache(None)
def i2c_target_run(case):
    #test_i2c_target's bus: the controller program against the target program
    words, reads, _ = TI_CASES[case]
    chip, target = ti.bus(ti.ADDR, reads)
    ctl, wrote, go = list(words), [], False
    for _ in range(6000):
        if target and chip.push_tx(1, target[0]):
            target.pop(0)
        elif chip.eng[1].pc:
            go = True
        if go and ctl and chip.push_tx(0, ctl[0]):
            ctl.pop(0)
        chip.step()
        chip.pop_rx(0)
        v = chip.pop_rx(1)
        if v is not None:
            wrote.append(v & 0xFF)
    return tuple(chip.trace), wrote


TI_PINS = {"sda": ti.CSDA, "scl": ti.CSCL}


@pytest.mark.parametrize("case", list(TI_CASES))
def test_i2c_target(tmp_path, case):
    trace, wrote = i2c_target_run(case)
    want = TI_CASES[case][2]
    assert i2c_events(vcd(tmp_path, "i2ct", trace, TI_PINS)) == want
    #the target takes every byte written to its own address
    mine = case != "other"
    assert wrote == [int(t[-2:], 16) for t in want if mine and t.startswith("Data write")]


def test_i2c_target_broken(tmp_path):
    trace, wrote = i2c_target_run("read")
    p = vcd(tmp_path, "i2ct", trace, TI_PINS)
    bad = i2c_flip(trace, ti.CSDA, ti.CSCL, p, "Data read: 3C")
    ev = i2c_events(vcd(tmp_path, "flip", bad, TI_PINS))
    assert "Data read: 3C" not in ev and ev != TI_CASES["read"][2]


#can

CAN_BIT = 30
CAN_DATA = b"\x00\x00\xff\x55"


@lru_cache(None)
def can_run():
    bus, bit = 10, CAN_BIT
    lc = dict(lc_msb=True, lc_poly=0x4599 << 17, lc_stuff=5)
    chip = Chip(Waveform(init=1 << bus))
    tp.load(chip, 0, "can_tx", out_base=bus, set_base=bus, in_base=bus,
            out_right=False, nco_inc=(1 << 32) // bit, lc_out=True, **lc)
    tp.load(chip, 1, "can_rx", in_base=bus, side_base=bus, in_right=False, out_right=True,
            pair=True, nco_inc=(1 << 32) // bit, lc_in=True, pll_on=True, pll_p=2, **lc)
    chip.od |= 1 << bus
    chip.dirs |= 1 << bus
    chip.out |= 1 << bus
    frame = tp.can_frame(0x123, CAN_DATA)
    words = [len(frame) - 1]
    for k in range(0, len(frame), 32):
        words.append(sum(b << (31 - i) for i, b in enumerate(frame[k:k + 32])))
    run(chip, bit * (len(frame) + 60), {0: words}, rx=(0, 1))
    return tuple(chip.trace), tp.can_crc(frame)


CAN_DEC = spec("can", can_rx="can", nominal_bitrate=MHZ * 10 ** 6 // CAN_BIT, sample_point=70)


def can_fields(path):
    return texts(path, CAN_DEC, "can=fields:warnings")


def can_want(crc):
    return (["Start of frame", "Identifier: 291 (0x123)",
             "Remote transmission request: data frame",
             "Identifier extension bit: standard frame", "Reserved bit 0: 0",
             f"Data length code: {len(CAN_DATA)}"]
            + [f"Data byte {i}: 0x{b:02x}" for i, b in enumerate(CAN_DATA)]
            + [f"CRC-15 sequence: 0x{crc:04x}", "CRC delimiter: 1",
               "ACK slot: ACK", "ACK delimiter: 1", "End of frame"])


def test_can(tmp_path):
    trace, crc = can_run()
    #sigrok undoes the stuffing itself but its crc check is a todo that
    #passes everything, so the crc is ours, held to the crc-15/can check
    #value of the reveng catalogue
    nine = [(c >> (7 - i)) & 1 for c in b"123456789" for i in range(8)]
    assert tp.can_crc(nine) == 0x059E
    assert can_fields(vcd(tmp_path, "can", trace, {"can": 10})) == can_want(crc)


def test_can_broken(tmp_path):
    trace, crc = can_run()
    p = vcd(tmp_path, "can", trace, {"can": 10})
    ann = decode(p, CAN_DEC, "can=fields")
    sof = clock_at(ann[0][2])
    byte3 = next(a for a in ann if a[1].startswith("Data byte 3"))
    k = int((clock_at(byte3[2]) - sof) / CAN_BIT) + 4
    bad = flip(trace, 10, sof + k * CAN_BIT, sof + (k + 1) * CAN_BIT)
    got = can_fields(vcd(tmp_path, "flip", bad, {"can": 10}))
    assert got != can_want(crc) and "Data byte 3: 0x55" not in got


#1-wire

US = 60


@lru_cache(None)
def onewire_run():
    pin = 10
    chip = Chip(Waveform(init=1 << pin))
    dev = tp.OneWireDevice(pin)
    chip.devices.append(dev)
    tp.load(chip, 0, "onewire", side_base=pin, out_base=pin, in_base=pin,
            nco_inc=(1 << 32) // (3 * US))
    chip.od |= 1 << pin
    chip.dirs |= 1 << pin
    chip.out |= 1 << pin
    reset = 1 | ((480 * US) << 1) | ((69 * US) << 16)
    got = run(chip, 1100 * US + 8 * 70 * US, {0: [reset, 0xCC << 1]})[0]
    dev.send = [(0xA5 >> i) & 1 for i in range(8)]
    got += run(chip, 8 * 70 * US, {0: [0xFF << 1]})[0]
    return tuple(chip.trace), got


OW_DEC = [spec("onewire_link", owr="owr", overdrive="no"), "onewire_network"]


def test_onewire(tmp_path):
    trace, got = onewire_run()
    assert got[0] >> 31 == 0 and got[2] >> 24 == 0xA5
    p = vcd(tmp_path, "ow", trace, {"owr": 10})
    assert texts(p, OW_DEC[0], "onewire_link=warnings") == []
    assert texts(p, OW_DEC, "onewire_network") == [
        "Reset/presence: true", "ROM command: 0xcc 'Skip ROM'", "Data: 0xa5"]


def test_onewire_broken(tmp_path):
    #bit 2 of cc, a 1, held low to 30 us is read as a 0
    trace, got = onewire_run()
    p = vcd(tmp_path, "ow", trace, {"owr": 10})
    slot = decode(p, OW_DEC[0], "onewire_link=bit")[2]
    fall = clock_at(slot[2])
    rise = next(n for n in edges(trace, 10, 1) if n > fall)
    bad = flip(trace, 10, rise, fall + 30 * US)
    assert texts(vcd(tmp_path, "flip", bad, {"owr": 10}), OW_DEC, "onewire_network")[1] == \
        "ROM command: 0xc8 'unrecognized'"


#nec, the program reads time stamps of a receiver's output

NEC_MS = 600
NEC_FRAMES = (0xF708FB04, 0x00FF00FF)


@lru_cache(None)
def nec_run():
    w, end = tp.nec_wave(0, NEC_FRAMES, NEC_MS)
    chip = Chip(w)
    tp.load(chip, 0, "nec_rx", push_thresh=32)
    chip.push_tx(0, int(1.7 * NEC_MS * 256))
    got = run(chip, int(end))[0]
    return tuple(chip.trace), got


def nec_vcd(tmp_path, name, trace):
    #the test runs a 600 khz clock, 600 clocks to the ms
    return vcd(tmp_path, name, trace, {"ir": 0}, clock_ps=1e9 / NEC_MS, unit="us")


def nec_frames(path):
    #a frame is a leader then the four bytes, anything else in between drops it
    f = texts(path, spec("ir_nec", ir="ir", polarity="active-low"), "ir_nec=fields:warnings")
    keys = ["Address", "Address#", "Command", "Command#"]
    out, cur = [], None
    for t in f:
        name = t.split(":")[0]
        if t == "Leader code":
            cur = []
        elif cur is not None and name == keys[len(cur)]:
            cur.append(int(t.split("0x")[1], 16))
            if len(cur) == 4:
                out.append(cur[0] | cur[1] << 8 | cur[2] << 16 | cur[3] << 24)
                cur = None
        else:
            cur = None
    return out, f


def test_nec(tmp_path):
    trace, got = nec_run()
    frames, f = nec_frames(nec_vcd(tmp_path, "nec", trace))
    assert frames == got == list(NEC_FRAMES), f


def test_nec_broken(tmp_path):
    #one 562 us burst of the first frame's data dropped
    trace, got = nec_run()
    falls = edges(trace, 0, 0)
    bad = flip(trace, 0, falls[5], falls[5] + int(0.5625 * NEC_MS))
    frames, f = nec_frames(nec_vcd(tmp_path, "flip", bad))
    assert frames != got


#ws2812

WS_LEDS = (0x12A5F0, 0xFF0081)


@lru_cache(None)
def ws2812_run():
    pin = 4
    chip = Chip()
    tp.load(chip, 0, "ws2812", side_base=pin, out_right=False, pull_thresh=24,
            nco_inc=round((1 << 32) / 25))
    chip.dirs |= 1 << pin
    #the decoder shows the last led only after a reset, over 50 us low
    run(chip, 80 * 24 * 3 + 60 * MHZ, {0: [g << 8 for g in WS_LEDS]})
    return tuple(chip.trace)


def rgb(grb):
    return "#%02x%02x%02x" % ((grb >> 8) & 0xFF, grb >> 16, grb & 0xFF)


def ws_leds(path):
    return texts(path, spec("rgb_led_ws281x", din="din"), "rgb_led_ws281x=rgb")


def test_ws2812(tmp_path):
    trace = ws2812_run()
    assert ws_leds(vcd(tmp_path, "ws", trace, {"din": 4})) == [rgb(g) for g in WS_LEDS]


def test_ws2812_broken(tmp_path):
    #the first bit, a 0, held high to 0.9 us reads as a 1
    trace = ws2812_run()
    rise = edges(trace, 4, 1)[0]
    fall = edges(trace, 4, 0)[0]
    bad = flip(trace, 4, fall, rise + 54)
    got = ws_leds(vcd(tmp_path, "flip", bad, {"din": 4}))
    assert got[0] == rgb(WS_LEDS[0] | 1 << 23) and got != [rgb(g) for g in WS_LEDS]


#usb low speed

USB_BIT = 40
USB_PACKETS = ((0xC3, (0, 0, 0x04, 0, 0, 0, 0, 0)), (0x4B, (0xFF,) * 4), (0xD2, ()))


@lru_cache(None)
def usb_run():
    dm = 4
    chip = Chip()
    tp.load(chip, 0, "usb_ls_tx", out_base=dm, set_base=dm, set_count=2, pair=True,
            nco_inc=(1 << 32) // USB_BIT, lc_out=True, lc_nrzi=True, lc_ones=True,
            lc_stuff=6, lc_diff=True, lc_poly=0xA001)
    chip.out |= 1 << dm
    feed = []
    for pid, data in USB_PACKETS:
        feed.append(((8 * len(data)) << 16) | 0xFFFF)
        feed.append(0x80 | (pid << 8))
        padded = bytes(data) + bytes(-len(data) % 4)
        feed += [int.from_bytes(padded[k:k + 4], "little") for k in range(0, len(padded), 4)]
    run(chip, USB_BIT * 120 * len(USB_PACKETS), {0: feed})
    return tuple(chip.trace)


USB_DEC = [spec("usb_signalling", dp="dp", dm="dm", signalling="low-speed"),
           spec("usb_packet", signalling="low-speed")]
USB_PINS = {"dm": 4, "dp": 5}


def usb_want():
    out = []
    for pid, data in USB_PACKETS:
        name = {0xC3: "DATA0", 0x4B: "DATA1", 0xD2: "ACK"}[pid]
        out.append("SYNC: 00000001")
        out.append(f"PID: {name}")
        if pid != 0xD2:
            out += [f"Databyte: {b:02X}" for b in data]
            out.append("CRC16: 0x%04X" % tp.usb_crc16(data))
    return out


def usb_fields(path):
    return [t for r, t, _, _ in decode(path, USB_DEC, "usb_packet") if r == "Packet fields"]


def test_usb_ls_tx(tmp_path):
    p = vcd(tmp_path, "usb", usb_run(), USB_PINS)
    assert usb_fields(p) == usb_want()
    assert texts(p, USB_DEC[0], "usb_signalling=error") == []


def test_usb_ls_tx_broken(tmp_path):
    #j and k swapped over one bit of the data0 payload
    trace = usb_run()
    p = vcd(tmp_path, "usb", trace, USB_PINS)
    sop = clock_at(decode(p, USB_DEC, "usb_packet")[0][2])
    n = sop + (8 + 8 + 19) * USB_BIT  #sync, pid, then bit 3 of the third byte
    bad = flip(flip(trace, 4, n, n + USB_BIT), 5, n, n + USB_BIT)
    got = usb_fields(vcd(tmp_path, "flip", bad, USB_PINS))
    assert got != usb_want()
    assert any("ERROR" in t for t in got) or "Databyte: 04" not in got
