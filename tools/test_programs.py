#the protocol programs in programs/ on the model, against device models

import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
from iss import Chip, Waveform  # noqa: E402
from pasm import assemble  # noqa: E402
from test_iss import uart_decode  # noqa: E402

HERE = os.path.dirname(__file__)


def program(name):
    return assemble(open(os.path.join(HERE, "..", "programs", name + ".pasm")).read())


def load(chip, e, name, **cfg):
    prog = program(name)
    chip.load(e, prog.words)
    c = prog.config()
    c.update(cfg)
    chip.config(e, **c)
    chip.start(e)


def test_uart_tx_program():
    chip = Chip()
    tx, bit = 4, 52
    load(chip, 0, "uart_tx", out_base=tx, side_base=tx, nco_inc=(1 << 32) // bit)
    chip.dirs |= 1 << tx
    for ch in b"ok":
        chip.push_tx(0, ch)
    chip.run(30 * bit)
    assert uart_decode(chip.trace, tx, bit) == b"ok"


def test_uart_rx_survives_a_fast_sender():
    #the sender runs 2% fast against the engine's nco, the resync on every
    #start edge keeps each byte's samples mid bit
    rx, bit = 0, 64
    sent_bit = bit / 1.02
    w = Waveform(init=1 << rx)
    t = 50.0
    msg = b"\x55\xa3\x00\xff"
    for byte in msg:
        levels = [0] + [(byte >> i) & 1 for i in range(8)] + [1]
        for lvl in levels:
            w.edge(rx, t, lvl)
            t += sent_bit
        t += 3 * sent_bit
    chip = Chip(w)
    load(chip, 0, "uart_rx", in_base=rx, nco_inc=(1 << 32) // bit)
    got = []
    for _ in range(int(t) + 4 * bit):
        chip.step()
        v = chip.pop_rx(0)
        if v is not None:
            got.append(v)
    assert bytes(got) == msg, got


class SpiTarget:
    #mode 0 device: latches mosi as sck rises, moves miso on as sck falls
    def __init__(self, sck, mosi, miso, cs, replies):
        self.sck, self.mosi, self.miso, self.cs = sck, mosi, miso, cs
        self.replies = list(replies)
        self.got = []
        self.prev = None
        self.out = 0xFF
        self.cnt = 0
        self.cur = 0
        self.level = 1

    def drive(self, n, pad):
        bit = lambda p: (pad >> p) & 1
        if self.prev is not None:
            psck, pcs = (self.prev >> self.sck) & 1, (self.prev >> self.cs) & 1
            if pcs and not bit(self.cs):
                self.out = self.replies.pop(0) if self.replies else 0xFF
                self.cnt, self.cur = 0, 0
                self.level = (self.out >> 7) & 1
            elif not bit(self.cs):
                if not psck and bit(self.sck):
                    self.cur = (self.cur << 1) | bit(self.mosi)
                    self.cnt += 1
                    if self.cnt == 8:
                        self.got.append(self.cur)
                if psck and not bit(self.sck) and self.cnt < 8:
                    self.level = (self.out >> (7 - self.cnt)) & 1
        self.prev = pad
        return 1 << self.miso, self.level << self.miso


def test_spi_controller_both_ways():
    sck, mosi, cs, miso = 4, 5, 6, 0
    chip = Chip()
    dev = SpiTarget(sck, mosi, miso, cs, [0x3C, 0xA5, 0x81])
    chip.devices.append(dev)
    load(chip, 0, "spi_ctrl", side_base=sck, out_base=mosi, set_base=cs,
         in_base=miso, out_right=False, in_right=False)
    chip.dirs |= (1 << sck) | (1 << mosi) | (1 << cs)
    chip.out |= 1 << cs
    feed = [b << 24 for b in (0x9F, 0x12, 0xF0)]
    got = []
    for _ in range(400):
        if feed and chip.push_tx(0, feed[0]):
            feed.pop(0)
        chip.step()
        v = chip.pop_rx(0)
        if v is not None:
            got.append(v & 0xFF)
    assert dev.got == [0x9F, 0x12, 0xF0], dev.got
    assert got == [0x3C, 0xA5, 0x81], got


class I2cTarget:
    #a register device on open drain sda/scl. write [reg, data..] stores
    #from reg on, a read returns from the pointer. it holds sda low for an
    #ack or a 0 bit, from scl falling until the next scl fall
    def __init__(self, scl, sda, addr, regs=None):
        self.scl, self.sda, self.addr = scl, sda, addr
        self.regs = regs if regs is not None else {}
        self.prev = None
        self.low = False
        self.state = "idle"
        self.bits = self.cur = 0
        self.ptr = 0
        self.nbyte = 0
        self.read = False
        self.out = 0
        self.ack_next = False

    def drive(self, n, pad):
        scl, sda = (pad >> self.scl) & 1, (pad >> self.sda) & 1
        if self.prev is not None:
            pscl, psda = self.prev
            if pscl and scl and psda and not sda:
                self.state, self.bits, self.cur, self.nbyte = "addr", 0, 0, 0
                self.low = False
            elif pscl and scl and not psda and sda:
                self.state, self.low = "idle", False
            elif not pscl and scl and self.state in ("addr", "write"):
                self.cur = (self.cur << 1) | sda
                self.bits += 1
            elif not pscl and scl and self.state == "ackwait":
                #the controller acks to ask for another byte
                self.state = "next" if sda == 0 else "idle"
            elif pscl and not scl:
                self.low = False
                if self.state in ("addr", "write") and self.bits == 8:
                    self._byte(self.cur)
                    self.bits, self.cur = 0, 0
                elif self.state == "ack":
                    self.state = "read" if self.read else "write"
                    if self.read:
                        self._load()
                elif self.state == "next":
                    self.state = "read"
                    self._load()
                elif self.state == "read":
                    if self.bits < 8:
                        self.low = not ((self.out >> (7 - self.bits)) & 1)
                        self.bits += 1
                    else:
                        self.state = "ackwait"
        self.prev = (scl, sda)
        return 1 << self.sda, (0 if self.low else 1) << self.sda

    def _load(self):
        self.out = self.regs.get(self.ptr, 0xFF)
        self.ptr = (self.ptr + 1) & 0xFF
        self.low = not (self.out >> 7) & 1
        self.bits = 1

    def _byte(self, b):
        if self.state == "addr":
            if b >> 1 != self.addr:
                self.state = "idle"
                return
            self.read = bool(b & 1)
        elif self.nbyte == 1:
            self.ptr = b
        else:
            self.regs[self.ptr] = b
            self.ptr = (self.ptr + 1) & 0xFF
        self.nbyte += 1
        self.state, self.low = "ack", True


def i2c_word(byte, ack=1, start=False, stop=False):
    #nine bits in send order from bit 2, msb of the byte first
    w = int(start) | (int(stop) << 1)
    for i in range(8):
        w |= ((byte >> (7 - i)) & 1) << (2 + i)
    return w | (ack << 10)


def run_i2c(words, regs):
    sda, scl = 10, 11
    chip = Chip(Waveform(init=(1 << sda) | (1 << scl)))
    dev = I2cTarget(scl, sda, 0x50, regs)
    chip.devices.append(dev)
    load(chip, 0, "i2c", out_base=sda, set_base=sda, in_base=sda,
         side_base=scl, in_right=False)
    chip.od |= (1 << sda) | (1 << scl)
    chip.dirs |= (1 << sda) | (1 << scl)
    chip.out |= (1 << sda) | (1 << scl)
    got = []
    pending = list(words)
    for _ in range(6000):
        if pending and chip.push_tx(0, pending[0]):
            pending.pop(0)
        chip.step()
        v = chip.pop_rx(0)
        if v is not None:
            got.append(v & 0x1FF)
    return got, dev


def test_i2c_write_then_read_back():
    regs = {}
    got, dev = run_i2c([
        i2c_word(0x50 << 1, start=True), i2c_word(0x10),
        i2c_word(0xDE), i2c_word(0xAD, stop=True),
    ], regs)
    assert regs == {0x10: 0xDE, 0x11: 0xAD}, regs
    assert all(g & 1 == 0 for g in got), [hex(g) for g in got]  #all acked
    got, dev = run_i2c([
        i2c_word(0x50 << 1, start=True), i2c_word(0x10),
        i2c_word((0x50 << 1) | 1, start=True),
        i2c_word(0xFF, ack=0), i2c_word(0xFF, ack=1, stop=True),
    ], dict(regs))
    assert [g >> 1 for g in got[3:]] == [0xDE, 0xAD], [hex(g) for g in got]


def test_i2c_wrong_address_is_not_acked():
    got, _ = run_i2c([i2c_word(0x51 << 1, start=True, stop=True)], {})
    assert got[0] & 1 == 1


def ws2812_decode(trace, pin):
    #bits from the length of each high pulse, against the 0.6 us split
    bits, n, level = [], 0, [(v >> pin) & 1 for v in trace]
    while n < len(level):
        if level[n]:
            k = n
            while k < len(level) and level[k]:
                k += 1
            bits.append(int((k - n) / 60 > 0.6))
            n = k
        n += 1
    return bits


def test_ws2812_two_leds():
    chip = Chip()
    pin = 4
    load(chip, 0, "ws2812", side_base=pin, out_right=False, pull_thresh=24,
         nco_inc=round((1 << 32) / 25))  #60 mhz, 25 clocks a tick
    chip.dirs |= 1 << pin
    leds = [0x12A5F0, 0xFF0081]
    feed = [g << 8 for g in leds]
    for _ in range(80 * 24 * 3):
        if feed and chip.push_tx(0, feed[0]):
            feed.pop(0)
        chip.step()
    bits = ws2812_decode(chip.trace, pin)
    want = [(g >> (23 - i)) & 1 for g in leds for i in range(24)]
    assert bits == want


class OneWireDevice:
    #answers a reset with a presence pulse, then takes bits from each slot
    #at 30 us, or with bits queued to send holds the line for a 0
    US = 60

    def __init__(self, pin, send=b""):
        self.pin = pin
        self.send = [(b >> i) & 1 for b in send for i in range(8)]
        self.got = []
        self.prev = 1
        self.fall = None
        self.hold_until = -1
        self.presence = None
        self.slot = None
        self.resets = 0

    def drive(self, n, pad):
        us = self.US
        bus = (pad >> self.pin) & 1
        mine = n < self.hold_until
        if self.prev and not bus and not mine:
            self.fall = n
            self.slot = n
            if self.send:
                if not self.send[0]:
                    self.hold_until = n + 30 * us
        if not self.prev and bus and self.fall is not None:
            if n - self.fall > 400 * us:
                self.resets += 1
                self.got = []  #a reset starts over, its own fall read as a 0
                self.presence = n + 30 * us
                self.slot = None
            self.fall = None
        if self.presence is not None and n >= self.presence:
            self.hold_until = n + 120 * us
            self.presence = None
        if self.slot is not None and n - self.slot == 30 * us:
            if self.send:
                self.send.pop(0)
            else:
                self.got.append(bus)
            self.slot = None
        self.prev = bus
        low = n < self.hold_until
        return 1 << self.pin, (0 if low else 1) << self.pin


def test_onewire_reset_write_read():
    pin = 10
    us = 60
    chip = Chip(Waveform(init=1 << pin))
    dev = OneWireDevice(pin)
    chip.devices.append(dev)
    load(chip, 0, "onewire", side_base=pin, out_base=pin, in_base=pin,
         nco_inc=(1 << 32) // (3 * us))
    chip.od |= 1 << pin
    chip.dirs |= 1 << pin
    chip.out |= 1 << pin
    reset = 1 | ((480 * us) << 1) | ((69 * us) << 16)
    feed = [reset, 0xCC << 1]
    got = []

    def go(clocks):
        for _ in range(clocks):
            if feed and chip.push_tx(0, feed[0]):
                feed.pop(0)
            chip.step()
            v = chip.pop_rx(0)
            if v is not None:
                got.append(v)
    go(1100 * us + 8 * 70 * us)
    assert dev.resets == 1
    assert got[0] >> 31 == 0  #present
    assert sum(b << i for i, b in enumerate(dev.got)) == 0xCC
    dev.send = [(0xA5 >> i) & 1 for i in range(8)]
    feed.append(0xFF << 1)
    go(8 * 70 * us)
    assert got[1] >> 24 == 0xCC  #a write reads back what went out
    assert got[2] >> 24 == 0xA5, hex(got[2])


def can_crc(bits):
    crc = 0
    for b in bits:
        fb = ((crc >> 14) & 1) ^ b
        crc = (crc << 1) & 0x7FFF
        if fb:
            crc ^= 0x4599
    return crc


def can_frame(ident, data):
    bits = [0] + [(ident >> (10 - i)) & 1 for i in range(11)] + [0, 0, 0]
    bits += [(len(data) >> (3 - i)) & 1 for i in range(4)]
    bits += [(b >> (7 - i)) & 1 for b in data for i in range(8)]
    return bits


def test_can_frame_between_two_engines():
    bus, bit = 10, 30
    lc = dict(lc_msb=True, lc_poly=0x4599 << 17, lc_stuff=5)
    chip = Chip(Waveform(init=1 << bus))
    load(chip, 0, "can_tx", out_base=bus, set_base=bus, in_base=bus,
         out_right=False, nco_inc=(1 << 32) // bit, lc_out=True, **lc)
    load(chip, 1, "can_rx", in_base=bus, side_base=bus, in_right=False, out_right=True,
         pair=True, nco_inc=(1 << 32) // bit, lc_in=True, pll_on=True, pll_p=2, **lc)
    chip.od |= 1 << bus
    chip.dirs |= 1 << bus
    chip.out |= 1 << bus
    frame = can_frame(0x123, b"\x00\x00\xff\x55")  #zeros to make it stuff
    words = [len(frame) - 1]
    for k in range(0, len(frame), 32):
        chunk = frame[k:k + 32]
        words.append(sum(b << (31 - i) for i, b in enumerate(chunk)))
    feed, rx, ack = list(words), [], []
    for _ in range(bit * (len(frame) + 60)):
        if feed and chip.push_tx(0, feed[0]):
            feed.pop(0)
        chip.step()
        for e, out in ((0, ack), (1, rx)):
            v = chip.pop_rx(e)
            if v is not None:
                out.append(v)
    crc = can_crc(frame)
    want = frame + [(crc >> (14 - i)) & 1 for i in range(15)]
    #full words, then what was left over at the bottom of the last one
    full, rest = divmod(len(want), 32)
    got = [(w >> (31 - i)) & 1 for w in rx[:full] for i in range(32)]
    got += [(rx[full] >> (rest - 1 - i)) & 1 for i in range(rest)]
    assert got == want
    assert rx[full + 1] == 0   #crc remainder
    assert ack == [0]          #the receiver acked


def nec_wave(pin, frames, ms, t=50.0):
    #receiver output: low for each 562 us burst. a frame is a 9 ms burst,
    #4.5 ms space, 32 bits lsb first and a last burst
    w = Waveform(init=1 << pin)

    def mark(t, low, space):
        w.edge(pin, t, 0)
        w.edge(pin, t + low, 1)
        return t + low + space

    for f in frames:
        t = mark(t, 9 * ms, 4.5 * ms)
        for i in range(32):
            t = mark(t, 0.5625 * ms, (1.6875 if (f >> i) & 1 else 0.5625) * ms)
        t = mark(t, 0.5625 * ms, 40 * ms)
    return w, t


def test_nec_from_time_stamps():
    ms = 600  #a slow clock keeps the run short, the program only sees the split
    frames = [0xF708FB04, 0x00FF00FF]
    w, end = nec_wave(0, frames, ms)
    chip = Chip(w)
    load(chip, 0, "nec_rx", push_thresh=32)
    chip.push_tx(0, int(1.7 * ms * 256))
    got = []
    for _ in range(int(end)):
        chip.step()
        v = chip.pop_rx(0)
        if v is not None:
            got.append(v)
    assert got == frames, [hex(g) for g in got]


def i2c_timing_wave(sda, scl, setups, bit=60, t=20.31):
    #scl a 60 clock square wave, sda moving the given setup before each rise
    w = Waveform(init=(1 << sda) | (1 << scl))
    level = 1
    for s in setups:
        w.edge(scl, t, 0)
        level ^= 1
        w.edge(sda, t + bit / 2 - s, level)
        w.edge(scl, t + bit / 2, 1)
        t += bit
    return w, t


def test_i2c_setup_times_to_a_tap():
    setups = [18.13, 9.6, 25.07]   #clocks, 302, 160 and 418 ns
    w, end = i2c_timing_wave(10, 11, setups)
    chip = Chip(w)
    chip.tdc_pin[1:] = [10, 11]
    chip.cal = 92
    load(chip, 0, "i2c_setup")
    got = []
    for _ in range(int(end) + 20):
        chip.step()
        v = chip.pop_rx(0)
        if v is not None:
            got.append(v / 256)
    assert len(got) == len(setups)
    for g, s in zip(got, setups):
        assert abs(g - s) < 4 / 256, (g, s)


def spi_frames(frames, mosi=0, sck=1, cs=2, half=8, t=20.3):
    #a mode 0 controller as a waveform. gives it and the sck rise times
    w = Waveform(init=1 << cs)
    rises = []
    for data in frames:
        w.edge(cs, t, 0)
        t += half
        for byte in data:
            for i in range(8):
                w.edge(mosi, t, (byte >> (7 - i)) & 1)
                w.edge(sck, t + half, 1)
                rises.append(t + half)
                w.edge(sck, t + 2 * half, 0)
                t += 2 * half
        t += half
        w.edge(cs, t, 1)
        t += 4 * half
    return w, rises, t


def test_spi_target_both_ways():
    w, rises, end = spi_frames([b"\x9f\x00", b"\x55"])
    chip = Chip(w)
    miso = 4
    load(chip, 0, "spi_target", in_base=0, out_base=miso, jmp_pin=2,
         in_right=False, out_right=False)
    chip.dirs |= 1 << miso
    feed = [0xA5 << 24, 0x3C << 24]
    got = []
    for _ in range(int(end) + 10):
        if feed and chip.push_tx(0, feed[0]):
            feed.pop(0)
        chip.step()
        v = chip.pop_rx(0)
        if v is not None:
            got.append(v & 0xFF)
    assert got == [0x9F, 0x00, 0x55]
    bits = [(chip.trace[int(r) + 1] >> miso) & 1 for r in rises[:16]]
    out = [sum(b << (7 - i) for i, b in enumerate(bits[k:k + 8])) for k in (0, 8)]
    assert out == [0xA5, 0x3C], [hex(o) for o in out]


def usb_crc16(data):
    #crc-16/usb: reflected 0x8005, init and xorout ffff
    crc = 0xFFFF
    for b in data:
        crc ^= b
        for _ in range(8):
            crc = (crc >> 1) ^ (0xA001 if crc & 1 else 0)
    return crc ^ 0xFFFF


def usb_decode(trace, dm, dp, bit):
    #a low speed receiver of its own: wait for the line to leave j, sample
    #mid bit, undo nrzi and the stuff bits, stop at se0. bytes and se0 bits
    state = lambda n: ((trace[n] >> dm) & 1, (trace[n] >> dp) & 1)
    n = next(i for i in range(len(trace)) if state(i) == (0, 1))
    n += bit // 2
    prev, run, bits, se0 = (1, 0), 0, [], 0
    while n < len(trace):
        s = state(n)
        if s == (0, 0):
            se0 += 1
        elif se0:
            break
        else:
            b = int(s == prev)
            prev = s
            if run == 6:
                assert b == 0, "a stuff bit that is not 0"
                run = 0
            else:
                bits.append(b)
                run = run + 1 if b else 0
        n += bit
    data = [sum(bits[8 * k + i] << i for i in range(8)) for k in range(len(bits) // 8)]
    return data, se0


def usb_send(packets, bit=40):
    dm = 4
    chip = Chip()
    load(chip, 0, "usb_ls_tx", out_base=dm, set_base=dm, set_count=2, pair=True,
         nco_inc=(1 << 32) // bit, lc_out=True, lc_nrzi=True, lc_ones=True,
         lc_stuff=6, lc_diff=True, lc_poly=0xA001)
    chip.out |= 1 << dm  #idle j before the engine takes the pins
    feed = []
    for pid, data in packets:
        feed.append(((8 * len(data)) << 16) | 0xFFFF)
        feed.append(0x80 | (pid << 8))
        padded = bytes(data) + bytes(-len(data) % 4)
        feed += [int.from_bytes(padded[k:k + 4], "little") for k in range(0, len(padded), 4)]
    for _ in range(bit * 120 * len(packets)):
        if feed and chip.push_tx(0, feed[0]):
            feed.pop(0)
        chip.step()
    return usb_decode(chip.trace, dm, dm + 1, bit)


def test_usb_ls_data_packet():
    report = [0, 0, 0x04, 0, 0, 0, 0, 0]  #a keyboard report, the a key
    got, se0 = usb_send([(0xC3, report)])
    crc = usb_crc16(report)
    assert got == [0x80, 0xC3] + report + [crc & 0xFF, crc >> 8], [hex(g) for g in got]
    assert se0 == 2


def test_usb_ls_handshake_and_stuffing():
    got, se0 = usb_send([(0x4B, [0xFF] * 4)])  #ones, so it has to stuff
    crc = usb_crc16([0xFF] * 4)
    assert got == [0x80, 0x4B] + [0xFF] * 4 + [crc & 0xFF, crc >> 8], [hex(g) for g in got]
    got, se0 = usb_send([(0xD2, [])])
    assert got == [0x80, 0xD2] and se0 == 2, got


def test_usb_ls_loop_back():
    #the transmitter on engines 0 and 1, the receiver on 2, on the uio pins
    bit, dm = 40, 10
    lc = dict(lc_nrzi=True, lc_ones=True, lc_stuff=6)
    chip = Chip(Waveform(init=1 << dm))
    load(chip, 0, "usb_ls_tx", out_base=dm, set_base=dm, set_count=2, pair=True,
         nco_inc=(1 << 32) // bit, lc_out=True, lc_diff=True, lc_poly=0xA001, **lc)
    load(chip, 2, "usb_ls_rx", in_base=dm, nco_inc=(1 << 32) // bit, lc_in=True,
         pll_on=True, pll_p=0, **lc)
    chip.out |= 1 << dm  #j when the transmitter takes the pins
    report = [0x02, 0, 0x04, 0xFF, 0xFF, 0, 0, 0]
    feed = [(64 << 16) | 0xFFFF, 0x80 | (0xC3 << 8),
            int.from_bytes(bytes(report[:4]), "little"), int.from_bytes(bytes(report[4:]), "little")]
    got = []
    for _ in range(bit * 120):
        if feed and chip.push_tx(0, feed[0]):
            feed.pop(0)
        chip.step()
        v = chip.pop_rx(2)
        if v is not None:
            got.append(v)
    crc = usb_crc16(report)
    assert got[-1] == 0xFFFFFFFF
    assert [g >> 24 for g in got[:-1]] == [0x80, 0xC3] + report + [crc & 0xFF, crc >> 8], \
        [hex(g >> 24) for g in got]


def tone(pin, freq, t0, t1, phase=0.37):
    #a square wave of freq cycles a clock from t0 to t1
    w = Waveform()
    n = 0
    while True:
        t = t0 + (n + phase) / freq
        if t > t1:
            break
        w.edge(pin, t, 1)
        w.edge(pin, t + 0.5 / freq, 0)
        n += 1
    return w


def count_freq(freq, cycles, pin=0):
    chip = Chip(tone(pin, freq, 10, 10 + (cycles + 30) / freq))
    chip.tdc_pin[1] = pin
    chip.cal = 92
    load(chip, 0, "freq_count", in_base=pin)
    chip.push_tx(0, cycles - 1)
    got = []
    for _ in range(int((cycles + 20) / freq) + 40):
        chip.step()
        v = chip.pop_rx(0)
        if v is not None:
            got.append(v)
    t0, t1 = got[:2]
    return cycles / (((t1 - t0) & 0xFFFFFFFF) / 256)


def test_reciprocal_counter_to_a_tap_over_the_gate():
    #a 1 mhz tone at 60 mhz is 1/60 of a clock a cycle. 1000 cycles take
    #60000 clocks, so a tap of error is 180 ps in 1 ms, 0.18 ppm
    for f_hz in (1_000_000, 1_000_037.5, 999_123.0):
        f = f_hz / 60e6
        got = count_freq(f, 1000)
        assert abs(got / f - 1) < 0.5e-6, (f_hz, got * 60e6)


def leo_doppler(t, carrier=145.825e6, alt=420e3, max_el=60.0):
    #a circular orbit passing a ground station, the pass centred on t = 0:
    #doppler from the range rate. alt in m, max elevation in degrees
    import math
    re_, mu, c = 6371e3, 3.986e14, 299792458.0
    rs = re_ + alt
    w = math.sqrt(mu / rs ** 3)
    #cross track angle that gives max_el at closest approach
    el = math.radians(max_el)
    lam = math.acos(re_ * math.cos(el) / rs) - el  #earth central angle
    def pos(tt):
        a = w * tt
        return (rs * math.sin(a), rs * math.cos(a) * math.sin(lam), rs * math.cos(a) * math.cos(lam))
    g = (0.0, 0.0, re_)
    def rng(tt):
        p = pos(tt)
        return math.dist(p, g)
    h = 1e-3
    rate = (rng(t + h) - rng(t - h)) / (2 * h)
    return -carrier * rate / c


def test_doppler_pass_from_a_1_mhz_if():
    #a pass sampled every minute, a 1000 cycle gate each on the 1 mhz if.
    #the chip's frequencies against the true doppler, then the time of
    #closest approach from where it crosses zero
    clock, f_if = 60e6, 1e6
    times = [-300 + 60 * k for k in range(11)]
    truth = [leo_doppler(t) for t in times]
    meas = [count_freq((f_if + d) / clock, 1000) * clock - f_if for d in truth]
    assert max(abs(m - d) for m, d in zip(meas, truth)) < 1.0, list(zip(meas, truth))
    assert truth[0] > 2500 and truth[-1] < -2500   #the s curve, about 3 khz each way
    k = next(i for i in range(len(meas) - 1) if meas[i] > 0 >= meas[i + 1])
    tca = times[k] + 60 * meas[k] / (meas[k] - meas[k + 1])
    assert abs(tca) < 2.0, tca


def m1553_halves(cmd, data, parity=None):
    #a word as 40 half bit levels, 1 the bus positive. the sync is 1.5 bits
    #each way, positive first for command/status, then manchester ii (a 1
    #positive then negative) msb first and an odd parity bit
    if parity is None:
        parity = 1 - bin(data).count("1") % 2
    halves = [1, 1, 1, 0, 0, 0] if cmd else [0, 0, 0, 1, 1, 1]
    for b in [(data >> (15 - i)) & 1 for i in range(16)] + [parity]:
        halves += [b, 1 - b]
    return halves


def m1553_wave(msgs, pa=10, pb=11, half=30, t=20.37, gap=8):
    #a transceiver's outputs: pa high while positive, pb while negative,
    #both low between messages. words in a message back to back
    w = Waveform()
    for msg in msgs:
        level = None
        for word in msg:
            for lvl in m1553_halves(*word):
                if lvl != level:
                    w.edge(pa, t, lvl)
                    w.edge(pb, t, 1 - lvl)
                    level = lvl
                t += half
        w.edge(pa, t, 0)
        w.edge(pb, t, 0)
        t += gap * 2 * half
    return w, t


def m1553_decode(trace, pa, pb, half):
    #messages from a pin trace: runs of one bus state, each a whole number
    #of half bits to a clock, cut into 40 half bit words
    state = [((v >> pa) & 1) - ((v >> pb) & 1) for v in trace]
    assert all(not ((v >> pa) & 1 and (v >> pb) & 1) for v in trace), "both lines high"
    runs, n = [], 0
    while n < len(state):
        k = n
        while k < len(state) and state[k] == state[n]:
            k += 1
        runs.append((state[n], k - n))
        n = k
    msgs, halves = [], []
    for s, length in runs + [(0, 0)]:
        if s:
            k = round(length / half)
            assert abs(length - k * half) <= 1, (s, length)
            halves += [int(s > 0)] * k
            continue
        if not halves:
            continue
        assert len(halves) % 40 == 0, len(halves)
        msg = []
        for i in range(0, len(halves), 40):
            h = halves[i:i + 40]
            assert h[:6] in ([1, 1, 1, 0, 0, 0], [0, 0, 0, 1, 1, 1]), h[:6]
            bits = []
            for j in range(6, 40, 2):
                assert h[j] != h[j + 1], "no transition mid bit"
                bits.append(h[j])
            data = sum(b << (15 - j) for j, b in enumerate(bits[:16]))
            assert sum(bits) % 2 == 1, "parity"
            msg.append((h[0], data))
        msgs.append(msg)
        halves = []
    return msgs


def m1553_tx(chip, e, base, half):
    load(chip, e, "m1553_tx", out_base=base, set_base=base, set_count=2,
         out_right=False, nco_inc=(1 << 32) // half, lc_out=True, lc_msb=True,
         lc_poly=1 << 31, lc_diff=True)
    chip.dirs |= 3 << base


def m1553_rx(chip, e, half):
    load(chip, e, "m1553_rx", in_base=10, in_right=False, nco_inc=(1 << 32) // half,
         lc_in=True, lc_poly=1)


def m1553_send(msgs, half=30, gap=8):
    #each message queued as its words are taken, then left to run dry
    chip = Chip()
    m1553_tx(chip, 0, 4, half)
    for msg in msgs:
        feed = [(cmd << 16) | data for cmd, data in msg]
        for _ in range(2 * half * (20 * len(msg) + gap)):
            if feed and chip.push_tx(0, feed[0]):
                feed.pop(0)
            chip.step()
    return m1553_decode(chip.trace, 4, 5, half)


def test_m1553_tx_message_and_gap():
    msgs = [[(1, 0x0C22), (0, 0xBEEF), (0, 0x0000)], [(1, 0xFFFF)], [(0, 0x8001)]]
    assert m1553_send(msgs) == msgs


def m1553_receive(msgs, half=30, speed=1.0):
    w, end = m1553_wave(msgs, half=half / speed)
    chip = Chip(w)
    m1553_rx(chip, 0, half)
    got = []
    for _ in range(int(end) + 2 * half):
        chip.step()
        v = chip.pop_rx(0)
        if v is not None:
            got.append(v)
    return got


def m1553_want(msgs):
    out = []
    for msg in msgs:
        for word in msg:
            cmd, data = word[:2]
            bad = len(word) > 2 and word[2] != 1 - bin(data).count("1") % 2
            out.append((bad << 17) | (cmd << 16) | data)
    return out


#a command, data words, one with its parity flipped, a status alone, and a
#data sync straight off idle, which the two lines make visible
M1553_MSGS = [[(1, 0x0C22), (0, 0xBEEF), (0, 0x1234, 1), (0, 0x8000)],
              [(1, 0x0800)], [(0, 0x5A5A)]]


def test_m1553_rx_both_syncs_and_bad_parity():
    got = m1553_receive(M1553_MSGS)
    assert got == m1553_want(M1553_MSGS), [hex(g) for g in got]


def test_m1553_rx_off_frequency_sender():
    #0.5% fast or slow, the sync's middle edge puts each word back on time
    for speed in (1.005, 0.995):
        got = m1553_receive(M1553_MSGS, speed=speed)
        assert got == m1553_want(M1553_MSGS), (speed, [hex(g) for g in got])


def test_m1553_tx_to_rx_between_engines():
    for half in (30, 8):
        chip = Chip()
        m1553_tx(chip, 0, 10, half)
        m1553_rx(chip, 1, half)
        msgs = [[(1, 0x0C22), (0, 0xBEEF), (0, 0x0001)], [(1, 0xFFFF)]]
        got = []
        for msg in msgs:
            feed = [(cmd << 16) | data for cmd, data in msg]
            for _ in range(2 * half * (20 * len(msg) + 8)):
                if feed and chip.push_tx(0, feed[0]):
                    feed.pop(0)
                chip.step()
                v = chip.pop_rx(1)
                if v is not None:
                    got.append(v)
        assert got == m1553_want(msgs), (half, [hex(g) for g in got])


SPW_CODE = {"fct": (0, 0), "eop": (0, 1), "eep": (1, 0), "esc": (1, 1)}  #bits as sent
SPW_NAME = {v: k for k, v in SPW_CODE.items()}


def spw_chars(chars):
    #a null is esc then fct, a time code esc then the time as data
    out = []
    for c in chars:
        if c == "null":
            out += ["esc", "fct"]
        elif isinstance(c, tuple) and c[0] == "time":
            out += ["esc", c[1]]
        else:
            out.append(c)
    return out


def spw_join(chars):
    #the other way, an esc and what follows it
    out = []
    for c in chars:
        if out and out[-1] == "esc" and c == "fct":
            out[-1] = "null"
        elif out and out[-1] == "esc" and isinstance(c, int):
            out[-1] = ("time", c)
        else:
            out.append(c)
    return out


def spw_bits(chars):
    #bits on the wire, and each character as (parity, flag, body, bad). data
    #is an int sent lsb first, a control code a name. the parity bit makes
    #the last character's body and this one's parity and flag odd, the link
    #starting with no body. ("bad", c) sends c with it flipped
    bits, frames, prev = [], [], []
    for c in spw_chars(chars):
        bad = int(isinstance(c, tuple))
        c = c[1] if bad else c
        f = int(isinstance(c, str))
        body = list(SPW_CODE[c]) if f else [(c >> i) & 1 for i in range(8)]
        p = (1 + sum(prev) + f + bad) % 2
        frames.append((p, f, body, bad))
        bits += [p, f] + body
        prev = body
    return bits, frames


def spw_wave(chars, d=0, s=1, bit=6.0, t=20.37, skew=0.0):
    #data and strobe from reset, both low: data is the bit, strobe changes
    #when data does not, skew clocks late
    w = Waveform()
    dl = sl = 0
    for b in spw_bits(chars)[0]:
        if b != dl:
            w.edge(d, t, b)
            dl = b
        else:
            sl ^= 1
            w.edge(s, t + skew, sl)
        t += bit
    return w, t


def spw_decode(trace, d, s):
    #a receiver of its own on a pin trace: a bit on each change of data xor
    #strobe, characters framed from the first, the parity checked. gives the
    #characters, ("bad", c) for a parity error, and the clocks between bits
    bits, when, prev = [], [], 0
    for n, v in enumerate(trace):
        dv, sv = (v >> d) & 1, (v >> s) & 1
        if dv ^ sv != prev:
            bits.append(dv)
            when.append(n)
            prev ^= 1
    chars, k, last = [], 0, []
    while k + 2 <= len(bits):
        p, f = bits[k], bits[k + 1]
        body = bits[k + 2:k + (4 if f else 10)]
        if len(body) < (2 if f else 8):
            break
        c = SPW_NAME[tuple(body)] if f else sum(b << i for i, b in enumerate(body))
        chars.append(c if (sum(last) + p + f) % 2 else ("bad", c))
        last = body
        k += 2 + len(body)
    return spw_join(chars), [b - a for a, b in zip(when, when[1:])]


def spw_rx_word(p, f, body, bad):
    return p | (f << 1) | (bad << 2) | sum(b << (3 + i) for i, b in enumerate(body))


def spw_from_words(words):
    #the host's side of spw_rx
    chars = []
    for w in words:
        if (w >> 1) & 1:
            c = SPW_NAME[((w >> 3) & 1, (w >> 4) & 1)]
        else:
            c = (w >> 3) & 0xFF
        chars.append(("bad", c) if (w >> 2) & 1 else c)
    return spw_join(chars)


def spw_tx_frame(chars):
    #one word for spw_tx: the bits from a link start, a null on the end if
    #the last data or code has odd parity, then the stop bit
    bits, frames = spw_bits(chars)
    if sum(frames[-1][2]) % 2:
        bits = spw_bits(chars + ["null"])[0]
    return bits


def spw_tx_words(chars):
    #the host's side of spw_tx: as many whole characters a word as fit in
    #30 bits, a time code's esc kept with its time
    words, cur = [], []
    for c in chars:
        if cur and len(spw_tx_frame(cur + [c])) > 30:
            words.append(cur)
            cur = []
        cur.append(c)
    words += [cur] if cur else []
    out = []
    for w in words:
        bits = spw_tx_frame(w)
        out.append(sum(b << i for i, b in enumerate(bits)) | (1 << len(bits)))
    return out


def spw_rx(chip, e, base):
    chip.xor_pins = (base, base + 1)
    load(chip, e, "spw_rx", in_base=base, jmp_pin=base, lc_in=True, lc_poly=1)


def spw_receive(chars, **kw):
    w, end = spw_wave(chars, **kw)
    chip = Chip(w)
    spw_rx(chip, 0, 0)
    got = []
    for _ in range(int(end) + 20):
        chip.step()
        v = chip.pop_rx(0)
        if v is not None:
            got.append(v)
    return got


SPW_MSG = ["null"] * 3 + [0x00, 0xA5, 0xFF, 0x3C, "eop", 0x81, "eep", ("time", 0x15), "fct", "null"]


def test_spw_encoder_against_its_decoder():
    w, end = spw_wave(SPW_MSG + [("bad", 0x42)])
    trace = [w.word(n) for n in range(int(end) + 1)]
    got, gaps = spw_decode(trace, 0, 1)
    assert got == SPW_MSG + [("bad", 0x42)]
    assert set(gaps) == {6}


def test_spw_rx_nulls_data_eop():
    #10 mbit/s, 6 clocks a bit, the rate a link starts at
    got = spw_receive(SPW_MSG)
    assert got == [spw_rx_word(*f) for f in spw_bits(SPW_MSG)[1]], [hex(g) for g in got]
    assert spw_from_words(got) == SPW_MSG


def test_spw_rx_parity_error():
    msg = ["null", 0x5A, ("bad", 0x5A), ("bad", "eop"), "null", 0x01]
    got = spw_receive(msg)
    assert [(g >> 2) & 1 for g in got] == [0, 0, 0, 1, 1, 0, 0, 0]
    assert spw_from_words(got) == msg


def test_spw_rx_rates_skew_and_jitter():
    #clocked by data xor strobe, so any rate down to 4 clocks a bit, 15
    #mbit/s; at 10 mbit/s strobe 2 clocks (33 ns) late, or edges 0.9 clocks
    #either way
    import random
    for bit in (30, 8, 6, 5, 4.7, 4.3, 4):
        assert spw_from_words(spw_receive(SPW_MSG, bit=bit)) == SPW_MSG, bit
    assert spw_from_words(spw_receive(SPW_MSG, skew=2.0)) == SPW_MSG
    rng = random.Random(3)
    w = Waveform()
    shaky = spw_wave(SPW_MSG)[0]
    for pin, lst in shaky.tr.items():
        for t, lvl in lst:
            w.edge(pin, t + rng.uniform(-0.9, 0.9), lvl)
    chip = Chip(w)
    spw_rx(chip, 0, 0)
    got = []
    for _ in range(len(spw_bits(SPW_MSG)[0]) * 6 + 40):
        chip.step()
        v = chip.pop_rx(0)
        if v is not None:
            got.append(v)
    assert spw_from_words(got) == SPW_MSG


def spw_tx(chip, e, base, bit):
    load(chip, e, "spw_tx", out_base=base, out_count=2, lc_out=True, lc_diff=True,
         nco_inc=(1 << 32) // bit)
    chip.dirs |= 3 << base


def strip_nulls(chars):
    #the nulls sent while the fifo was empty, and a last one cut short
    if chars and chars[-1] == "esc":
        chars = chars[:-1]
    return [c for c in chars if c != "null"]


def spw_tx_run(chip, words, clocks, hold=(), rx=None):
    #feed words as the fifo takes them, none while the clock is in hold
    got = []
    for n in range(clocks):
        if words and n not in hold and chip.push_tx(0, words[0]):
            words.pop(0)
        chip.step()
        v = chip.pop_rx(rx) if rx is not None else None
        if v is not None:
            got.append(v)
    return got


SPW_TX_MSG = [0x00, 0xA5, 0xFF, "eop", ("time", 0x00), ("time", 0x3F), "fct", 0x3C, "eep",
              0x81, 0x01, 0x02, 0x03, 0x07]


def test_spw_tx_host_words():
    words = spw_tx_words(SPW_TX_MSG)
    for w in words:
        assert w >> 31 == 0 and w.bit_length() % 2  #whole pairs, the stop bit
    bits = [b for w in words for b in ((w >> i) & 1 for i in range(w.bit_length() - 1))]
    trace, d, s = [], 0, 0
    for b in bits:
        s ^= b == d
        d = b
        trace.append(d | (s << 1))
    got, _ = spw_decode(trace, 0, 1)
    assert strip_nulls(got) == SPW_TX_MSG and got[-1] == "null", got  #0x07 is odd
    assert len(words) < len(SPW_TX_MSG) / 2


def test_spw_tx_characters_and_nulls():
    #10 mbit/s, 6 clocks a bit, the rate a link starts at, and 5, the fastest
    #it keeps up. a hold on the host halfway through puts nulls between words
    for bit in (6, 5, 12):
        chip = Chip()
        spw_tx(chip, 0, 4, bit)
        spw_tx_run(chip, spw_tx_words(SPW_TX_MSG), bit * 260, hold=range(bit * 40, bit * 100))
        got, gaps = spw_decode(chip.trace, 4, 5)
        assert not any(isinstance(c, tuple) and c[0] == "bad" for c in got), got
        assert strip_nulls(got) == SPW_TX_MSG, (bit, got)
        assert "null" in got[got.index(0x81):got.index(0x01)], got
        assert got[-6:-1] == ["null"] * 5, got
        assert set(gaps) == {bit}, (bit, set(gaps))


def test_spw_tx_to_rx_between_engines():
    base = 10
    msg = [0x12, 0x34, "eop", ("time", 0x2A), 0xFE, "eep", 0x00, 0x80, "eop"]
    for bit in (6, 5):
        chip = Chip()
        spw_tx(chip, 0, base, bit)
        spw_rx(chip, 2, base)
        got = spw_tx_run(chip, spw_tx_words(msg), bit * 200, rx=2)
        chars = spw_from_words(got)
        assert not any(isinstance(c, tuple) and c[0] == "bad" for c in chars)
        assert strip_nulls(chars) == msg, chars
        assert chars[-3:] == ["null"] * 3, chars


def ds_skew_fit(deltas, bit):
    #each data to strobe time is n bits plus the skew. n from the nominal
    #bit, then a least squares line through them gives both
    n = [round(d / bit) for d in deltas]
    k = len(n)
    mn, md = sum(n) / k, sum(deltas) / k
    period = sum((a - mn) * (b - md) for a, b in zip(n, deltas)) / sum((a - mn) ** 2 for a in n)
    return period, md - period * mn


def test_ds_skew_to_a_tap():
    #strobe 1.3 ns late on a link 100 ppm off 10 mbit/s
    clock_ps = 1e6 / 60
    skew = 1300 / clock_ps
    bit = 6 * (1 + 100e-6)
    w, end = spw_wave(SPW_MSG, bit=bit, skew=skew)
    chip = Chip(w)
    chip.tdc_pin[1:] = [0, 1]
    chip.cal = 92
    load(chip, 0, "ds_skew")
    got = []
    for _ in range(int(end)):
        chip.step()
        v = chip.pop_rx(0)
        if v is not None:
            got.append(v / 256)
    assert len(got) > 20
    period, fit = ds_skew_fit(got, 6)
    assert abs(period - bit) < 1e-3, period
    assert abs(fit * clock_ps - 1300) < 180, fit * clock_ps
    for g in got:
        assert abs((g - round(g / bit) * bit) * clock_ps - 1300) < 2 * 180, g
