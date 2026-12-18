#the playground's examples: a program from programs/ (or web/examples/) and
#a setup that runs it. a setup is plain python with everything in
#tools/test_programs.py in scope, PROGRAM the editor's program name, and has
#to leave the model in `chip` and the pins to draw in `show`

UART = '''\
#8n1 on uo[2], 52 clocks a bit (1.15 Mbaud at 60 MHz)
tx, bit = 4, 52
chip = Chip()
load(chip, 0, PROGRAM, out_base=tx, side_base=tx, nco_inc=(1 << 32) // bit)
chip.dirs |= 1 << tx
msg = list(b"hello, orbit")
for _ in range(10 * bit * (len(msg) + 2)):
    if msg and chip.push_tx(0, msg[0]):     #the tx fifo is 2 deep
        msg.pop(0)
    chip.step()
print("a uart receiver reads:", uart_decode(chip.trace, tx, bit))
show = {"tx": tx}
'''

SPI = '''\
#mode 0 controller against a device model that answers 3c a5 81
sck, mosi, cs, miso = 4, 5, 6, 0
chip = Chip()
dev = SpiTarget(sck, mosi, miso, cs, [0x3C, 0xA5, 0x81])
chip.devices.append(dev)
load(chip, 0, PROGRAM, side_base=sck, out_base=mosi, set_base=cs,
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
print("device got:", [hex(b) for b in dev.got])
print("engine got:", [hex(b) for b in got])
show = {"cs": cs, "sck": sck, "mosi": mosi, "miso": miso}
'''

I2C = '''\
#open drain sda and scl against a register device at 0x50: write de ad
#from register 0x10, then read them back
sda, scl = 10, 11
chip = Chip(Waveform(init=(1 << sda) | (1 << scl)))
regs = {}
chip.devices.append(I2cTarget(scl, sda, 0x50, regs))
load(chip, 0, PROGRAM, out_base=sda, set_base=sda, in_base=sda,
     side_base=scl, in_right=False)
chip.od |= (1 << sda) | (1 << scl)
chip.dirs |= (1 << sda) | (1 << scl)
chip.out |= (1 << sda) | (1 << scl)
words = [i2c_word(0x50 << 1, start=True), i2c_word(0x10), i2c_word(0xDE),
         i2c_word(0xAD, stop=True),
         i2c_word(0x50 << 1, start=True), i2c_word(0x10),
         i2c_word((0x50 << 1) | 1, start=True), i2c_word(0xFF, ack=0),
         i2c_word(0xFF, ack=1, stop=True)]
got = []
for _ in range(5200):
    if words and chip.push_tx(0, words[0]):
        words.pop(0)
    chip.step()
    v = chip.pop_rx(0)
    if v is not None:
        got.append(v & 0x1FF)
print("device registers:", {hex(k): hex(v) for k, v in regs.items()})
print("read back:", [hex(g >> 1) for g in got[-2:]], "acks:", [1 - (g & 1) for g in got[:6]])
show = {"scl": scl, "sda": sda}
'''

CAN = '''\
#a can frame between two engines on one open drain bus: can_tx in the
#editor on engine 0, can_rx from programs/ on engine 1, which acks it. the
#line code unit stuffs a bit after five alike and works out the crc-15
bus, bit = 10, 30
lc = dict(lc_msb=True, lc_poly=0x4599 << 17, lc_stuff=5)
chip = Chip(Waveform(init=1 << bus))
load(chip, 0, PROGRAM, out_base=bus, set_base=bus, in_base=bus,
     out_right=False, nco_inc=(1 << 32) // bit, lc_out=True, **lc)
load(chip, 1, "can_rx", in_base=bus, side_base=bus, in_right=False, out_right=True,
     pair=True, nco_inc=(1 << 32) // bit, lc_in=True, pll_on=True, pll_p=2, **lc)
chip.od |= 1 << bus
chip.dirs |= 1 << bus
chip.out |= 1 << bus
frame = can_frame(0x123, b"\\x00\\x00\\xff\\x55")
words = [len(frame) - 1]
for k in range(0, len(frame), 32):
    chunk = frame[k:k + 32]
    words.append(sum(b << (31 - i) for i, b in enumerate(chunk)))
rx, ack = [], []
for _ in range(bit * (len(frame) + 60)):
    if words and chip.push_tx(0, words[0]):
        words.pop(0)
    chip.step()
    for e, out in ((0, ack), (1, rx)):
        v = chip.pop_rx(e)
        if v is not None:
            out.append(v)
print("id 0x123, data 00 00 ff 55,", len(frame), "bits before stuffing")
print("receiver words:", [hex(w) for w in rx])
print("transmitter saw the ack:", ack == [0])
show = {"can bus": bus}
'''

M1553 = '''\
#mil-std-1553b bus controller: a command word and two data words, manchester
#ii biphase at 1 Mbit/s with the 3 us syncs, out as a differential pair
half = 30
chip = Chip()
m1553_tx(chip, 0, 4, half)
msg = [(1, 0x0C22), (0, 0xBEEF), (0, 0x1234)]
feed = [(cmd << 16) | data for cmd, data in msg]
for _ in range(2 * half * (20 * len(msg) + 8)):
    if feed and chip.push_tx(0, feed[0]):
        feed.pop(0)
    chip.step()
for message in m1553_decode(chip.trace, 4, 5, half):
    for cmd, word in message:
        print("command" if cmd else "data   ", hex(word), "parity ok")
show = {"bus a": 4, "bus a not": 5}
'''

SPW = '''\
#spacewire, ecss-e-st-50-12c: data and strobe at 10 Mbit/s (6 clocks a
#bit) from engine 0, received by spw_rx on engine 2 off the same pins
base, bit = 10, 6
msg = [0x12, 0x34, "eop", ("time", 0x2A), 0xFE, "eep", 0x00, 0x80, "eop"]
chip = Chip()
spw_tx(chip, 0, base, bit)
spw_rx(chip, 2, base)
got = spw_tx_run(chip, spw_tx_words(msg), bit * 200, rx=2)
print("sent:    ", msg)
print("received:", strip_nulls(spw_from_words(got)))
show = {"data": base, "strobe": base + 1}
'''

PPS = '''\
#time stamps: pulses on the pps pin (ui[3]) at fractions of a clock, stamped
#by tdc channel 0. a stamp is 24.8 fixed point clocks, one unit 65 ps. the
#model's taps are 180 ps (the routed layout's are about 140 ps typical)
import random
random.seed(1)
w = Waveform()
true = []
for k in range(8):
    t = 200 * (k + 1) + random.random()
    w.edge(isa.PPS, t, 1)
    w.edge(isa.PPS, t + 50, 0)
    true.append(t)
chip = Chip(w)
load(chip, 0, PROGRAM)
stamps = []
for _ in range(1900):
    chip.step()
    v = chip.pop_rx(0)
    if v is not None:
        stamps.append(v / 256)
#the stamps sit a fixed few clocks from the pins: take it out with the mean
off = sum(s - t for s, t in zip(stamps, true)) / len(stamps)
for s, t in zip(stamps, true):
    print(f"edge at {t:10.4f} clocks, stamp {s:10.4f}, error {(s - t - off) * PERIOD_PS:+6.0f} ps")
show = {"pps": isa.PPS}
'''

MANCHESTER = '''\
#a protocol the chip was not built for. 0x55 first is 802.3's preamble: its
#bits alternate, so every edge is mid bit and the decoder finds its phase
tx, half = 4, 8
chip = Chip()
load(chip, 0, PROGRAM, out_base=tx, nco_inc=(1 << 32) // half)
chip.dirs |= 1 << tx
msg = list(b"\\x55\\xd5hi")
feed = list(msg)
for _ in range(2 * half * 8 * (len(msg) + 1)):
    if feed and chip.push_tx(0, feed[0]):
        feed.pop(0)
    chip.step()
lv = [(w >> tx) & 1 for w in chip.trace]
t0 = next(n for n in range(1, len(lv)) if lv[n] != lv[n - 1])
bits = [lv[t0 + 2 * half * k + half // 2] for k in range(8 * len(msg))]
got = bytes(sum(b << i for i, b in enumerate(bits[8 * j:8 * j + 8])) for j in range(len(msg)))
print("decoded:", got)
show = {"manchester": tx}
'''

I2C_TARGET = '''\
#the i2c controller program on engine 0 (pins 10, 11) talks to i2c_target
#on engine 1, paired (12, 13); a wired and joins the pairs, as an open drain
#bus does. two bytes written, then a repeated start and one byte read
from test_i2c_target import CSCL, CSDA, bus
chip, target = bus(reads=[0x7E])
ctl = [i2c_word(0x50 << 1, start=True), i2c_word(0x22), i2c_word(0x33),
       i2c_word((0x50 << 1) | 1, start=True), i2c_word(0xFF, ack=1, stop=True)]
got, wrote, go = [], [], False
for _ in range(1000):
    if target and chip.push_tx(1, target[0]):
        target.pop(0)
    elif chip.eng[1].pc:
        go = True     #the target has its address, the controller can start
    if go and ctl and chip.push_tx(0, ctl[0]):
        ctl.pop(0)
    chip.step()
    for e, out in ((0, got), (1, wrote)):
        v = chip.pop_rx(e)
        if v is not None:
            out.append(v)
print("target got:", [hex(b & 0xFF) for b in wrote])
print("controller read:", hex(got[-1] >> 1), "acks:", [1 - (g & 1) for g in got[:4]])
show = {"scl": CSCL, "sda": CSDA}
'''

EXAMPLES = {
    "manchester": {"title": "Your own protocol: Manchester", "program": "manchester", "setup": MANCHESTER},
    "spw": {"title": "SpaceWire, engine to engine", "program": "spw_tx", "setup": SPW},
    "m1553": {"title": "MIL-STD-1553B bus controller", "program": "m1553_tx", "setup": M1553},
    "pps": {"title": "Sub-nanosecond time stamps (TDC)", "program": "pps_stamp", "setup": PPS},
    "can": {"title": "CAN frame with ack", "program": "can_tx", "setup": CAN},
    "uart": {"title": "UART transmit", "program": "uart_tx", "setup": UART},
    "spi": {"title": "SPI controller", "program": "spi_ctrl", "setup": SPI},
    "i2c": {"title": "I2C write and read back", "program": "i2c", "setup": I2C},
    "i2c_target": {"title": "I2C target, engine to engine", "program": "i2c_target", "setup": I2C_TARGET},
}
