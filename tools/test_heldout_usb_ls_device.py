#held out trial, usb_ls_device: a low speed usb device on the three engines
#answering a usb host model's setup get_descriptor. usb_ls_dev_rx on engine
#2 raises irq 0 on in, data0 and data1, and usb_ls_dev_tx, paired on engines
#0 and 1, answers three bit times after that packet's end of packet with the
#reply the host software queued, or a nak with none. the host software
#(Firmware) reads the receiver's words over a model of the spi port, parses
#the request and queues the descriptor. checked by the host model (pids,
#crcs, turnaround within 7.5 bit times) and by sigrok usb_packet

import os
import sys

import pytest

sys.path.insert(0, os.path.dirname(__file__))
from iss import Chip, Waveform  # noqa: E402
from pasm import assemble  # noqa: E402
from sigrok_check import decode, flip, have_sigrok, spec, trace_to_vcd  # noqa: E402
from test_programs import usb_crc16  # noqa: E402

HERE = os.path.dirname(__file__)
DM, DP = 10, 11          #uio[0] d-, uio[1] d+
BIT = 40                 #clocks a bit, 1.5 mbit/s at 60 mhz
BUS = (1 << DM) | (1 << DP)
J, K, SE0 = (1, 0), (0, 1), (0, 0)   #(d-, d+), low speed
PID = dict(OUT=0xE1, IN=0x69, SETUP=0x2D, DATA0=0xC3, DATA1=0x4B, ACK=0xD2,
           NAK=0x5A, STALL=0x1E)
NAME = {v: k for k, v in PID.items()}
#a low speed device descriptor, the pid.codes test vid 0x1209
DEVICE_DESC = bytes([0x12, 0x01, 0x10, 0x01, 0x00, 0x00, 0x00, 0x08, 0x09, 0x12,
                     0x01, 0x00, 0x00, 0x01, 0x01, 0x02, 0x00, 0x01])
#spi port at clk / 8: a 32 bit rx read is a frame of 8 bytes, a write of n
#words in one flip frame 3 + 4n bytes, 64 clocks a byte and 16 for cs
READ_CLKS = 8 * 64 + 16
TURN_MAX = 7.5           #bit times from the host's se0 to j to the reply's sync
TURN_MIN = 2.0


def src(name):
    return open(os.path.join(HERE, "..", "programs", name + ".pasm")).read()


def crc5(v, n=11):
    #usb token crc5: reflected 0x05, init and xorout 1f
    crc = 0x1F
    for i in range(n):
        b = (v >> i) & 1
        crc = (crc >> 1) ^ 0x14 if (crc ^ b) & 1 else crc >> 1
    return crc ^ 0x1F


def token(pid, addr=0, ep=0):
    v = addr | (ep << 7)
    v |= crc5(v) << 11
    return [0x80, PID[pid], v & 0xFF, v >> 8]


def data(pid, payload):
    crc = usb_crc16(payload)
    return [0x80, PID[pid]] + list(payload) + [crc & 0xFF, crc >> 8]


def handshake(pid):
    return [0x80, PID[pid]]


def get_descriptor(wlength, kind=1, index=0):
    return [0x80, 0x06, index, kind, 0, 0, wlength & 0xFF, wlength >> 8]


def line(packet):
    #a packet as line states a bit: lsb first, a 0 after six 1s, nrzi from j,
    #then se0 se0 j
    out, run, lvl = [], 0, J
    for byte in packet:
        for i in range(8):
            b = (byte >> i) & 1
            bits = [b] + ([0] if b and run == 5 else [])
            run = 0 if not b or run == 5 else run + 1
            for x in bits:
                if not x:
                    lvl = K if lvl == J else J
                out.append(lvl)
    return out + [SE0, SE0, J]


def unline(states, sop, end, bit):
    #the host's receiver: samples half a bit after each edge and every bit
    #after, undoes nrzi and the stuff bits, stops at se0. bytes, error text
    bits, prev, run, err = [], J, 0, None
    edge, k = sop, 0
    n = sop
    while n < end:
        if states[n] != states[n - 1]:
            edge, k = n, 0
        if n == round(edge + (k + 0.5) * bit):
            s = states[n]
            k += 1
            if s == SE0:
                break
            b = int(s == prev)
            prev = s
            if run == 6:
                if b:
                    err = "stuff error"
                run = 0
            else:
                bits.append(b)
                run = run + 1 if b else 0
        n += 1
    if len(bits) % 8:
        err = err or f"{len(bits)} bits"
    return [sum(bits[8 * j + i] << i for i in range(8)) for j in range(len(bits) // 8)], err


def check(packet):
    #what is wrong with a received packet, or None
    if len(packet) < 2 or packet[0] != 0x80:
        return "sync"
    pid = packet[1]
    if (pid >> 4) != (~pid & 0xF):
        return "pid check"
    if pid & 3 == 1:
        v = packet[2] | (packet[3] << 8) if len(packet) == 4 else None
        if v is None or crc5(v & 0x7FF) != v >> 11:
            return "token"
    elif pid & 3 == 3:
        if len(packet) < 4 or usb_crc16(packet[2:-2]) != packet[-2] | (packet[-1] << 8):
            return "crc16"
    elif len(packet) != 2:
        return "length"
    return None


class UsbHost:
    #a low speed host port on d- and d+: push pull while it sends, let go
    #otherwise, when the device's 1.5k pull up on d- holds the bus at j. it
    #runs a control read: setup, data0 with the request, then ins until the
    #descriptor is in, each nak retried, then the status stage, out and a
    #zero length data1, until acked. bit is its own bit time in clocks
    def __init__(self, request, bit=BIT, gap=8, retry=30, tries=12, keepalive=False):
        self.request, self.bit, self.gap, self.retry, self.tries = request, bit, gap, retry, tries
        self.keepalive = keepalive   #a low speed keep alive, se0 se0 j, before each transaction
        self.n, self.last = 0, J
        self.states = {}
        self.driving = False
        self.done = False
        self.log = []        #(who, packet, first clock)
        self.turns = []      #(what answered, clocks from se0 to j to sync)
        self.errors = []
        self.naks = 0
        self.got = []
        self.eop = None
        self.gen = None

    def drive(self, n, pad):
        self.n = n
        self.last = ((pad >> DM) & 1, (pad >> DP) & 1)
        if n:
            self.states[n - 1] = self.last
        if self.gen is None:
            self.gen = self.script()
            lvl = next(self.gen)
        else:
            lvl = self.gen.send(None)
        self.driving = lvl is not None
        lvl = lvl or J
        return BUS, (lvl[0] << DM) | (lvl[1] << DP)

    def idle(self, bits):
        end = self.n + round(bits * self.bit)
        while self.n < end:
            yield None

    def send(self, packet):
        if packet:
            self.log.append(("host", packet, self.n))
        t = self.n
        states = line(packet)
        for i, s in enumerate(states):
            if i == len(states) - 1:
                self.eop = self.n  #se0 to j, on the pins from this clock
            t += self.bit
            while self.n < round(t):
                yield s

    def receive(self):
        #the device's packet, or None on the 16 bit time timeout
        while self.last != K:
            if self.n - self.eop > 16 * self.bit:
                self.errors.append(f"timeout at {self.n}")
                return None
            yield None
        sop = self.n - 1
        turn = sop - self.eop
        se0 = False
        while True:
            yield None
            if self.last == SE0:
                se0 = True
            elif se0 and self.last == J:
                break
            if self.n - sop > 120 * self.bit:
                self.errors.append(f"no end of packet at {self.n}")
                return None
        end = self.n - 1
        self.eop_dev = end
        packet, err = unline(self.states, sop, end, BIT)
        self.log.append(("device", packet, sop))
        bad = err or check(packet)
        self.turns.append(("?" if bad else NAME.get(packet[1], "?"), turn))
        if bad:
            self.errors.append(f"{bad} in {packet} at {sop}")
            return None
        return packet

    def after_device(self, bits):
        #the host waits this long after the device's end of packet
        end = self.eop_dev + round(bits * self.bit)
        while self.n < end:
            yield None

    def script(self):
        yield from self.transfer()
        while True:
            yield None

    def alive(self):
        if self.keepalive:
            yield from self.send([])
            yield from self.idle(self.gap)

    def transfer(self):
        yield from self.idle(12)
        yield from self.alive()
        yield from self.send(token("SETUP"))
        yield from self.idle(4)
        yield from self.send(data("DATA0", self.request))
        r = yield from self.receive()
        if not r or r[1] != PID["ACK"]:
            self.errors.append(f"setup answered {r}")
            return
        want = self.request[6] | (self.request[7] << 8)
        toggle, tries = 1, 0
        while len(self.got) < want and tries < self.tries:
            yield from self.idle(self.gap)
            yield from self.alive()
            yield from self.send(token("IN"))
            r = yield from self.receive()
            if r is None:
                return
            if r[1] == PID["NAK"]:
                self.naks += 1
                tries += 1
                yield from self.after_device(self.retry)
                continue
            if r[1] != PID["DATA1" if toggle else "DATA0"]:
                self.errors.append(f"data stage answered {r}")
                return
            yield from self.after_device(3)
            yield from self.send(handshake("ACK"))
            self.got += r[2:-2]
            toggle ^= 1
            if len(r) - 4 < 8:
                break
        tries = 0
        while tries < self.tries:
            yield from self.idle(self.gap)
            yield from self.alive()
            yield from self.send(token("OUT"))
            yield from self.idle(4)
            yield from self.send(data("DATA1", []))
            r = yield from self.receive()
            if r is None:
                return
            if r[1] == PID["ACK"]:
                self.done = True
                break
            self.naks += 1
            tries += 1
            yield from self.after_device(self.retry)


def reply(pid, payload=()):
    #a reply as the transmitter takes it: one word, then the data
    words = [((8 * len(payload)) << 16) | (PID[pid] << 8) | 0x80]
    p = bytes(payload) + bytes(-len(payload) % 4)
    return words + [int.from_bytes(p[k:k + 4], "little") for k in range(0, len(p), 4)]


class RxWords:
    #the receiver's words into packets: 24 bit words with the low byte 0,
    #then one with what was left on top and the bits less 15 in 8:0
    def __init__(self):
        self.words = []
        self.dropped = 0

    def feed(self, w):
        if w & 0xFF == 0:
            self.words.append(w)
            return None
        nbits = (w & 0x1FF) + 15
        full, self.words = self.words, []
        bits = []
        for f in full:
            bits += [(f >> (8 + i)) & 1 for i in range(24)]
        k = nbits - 24 * len(full)
        if nbits < 16 or not 0 <= k < 24:
            self.dropped += 1   #a keep alive's se0, or a broken packet
            return None
        bits += [(w >> (32 - k + i)) & 1 for i in range(k)]
        return [sum(bits[8 * j + i] << i for i in range(8)) for j in range(len(bits) // 8)]


class Firmware:
    #the host software behind the spi port: one control read of a
    #descriptor, then the status stage. the receiver hears the device's own
    #packets too: the one after an in or a host data packet is the device's
    def __init__(self, desc=DEVICE_DESC):
        self.desc = desc
        self.rx = RxWords()
        self.own_next = False
        self.state = "idle"
        self.requests = []
        self.packets = []    #(own, packet)
        self.errors = []

    def start(self):
        return [reply("ACK")]  #the setup's handshake, queued ahead

    def word(self, w):
        p = self.rx.feed(w)
        return [] if p is None else self.packet(p)

    def packet(self, p):
        own = self.own_next
        pid = p[1] if len(p) > 1 else None
        self.own_next = pid == PID["IN"] or (not own and pid in (PID["DATA0"], PID["DATA1"]))
        self.packets.append((own, p))
        if own:
            return []
        if check(p):
            self.errors.append(f"bad packet {p}")
            return []
        if pid == PID["SETUP"]:
            self.state = "setup"
        elif pid == PID["DATA0"] and self.state == "setup":
            req = p[2:-2]
            self.requests.append(req)
            if req[:2] == [0x80, 0x06] and req[3] == 1:
                self.reply = self.desc[:req[6] | (req[7] << 8)]
                self.off, self.toggle, self.state = 0, 1, "in"
                return [self.chunk()]
            self.errors.append(f"request {req}")
        elif pid == PID["ACK"] and self.state == "in":
            self.off += 8
            self.toggle ^= 1
            if self.off < len(self.reply):
                return [self.chunk()]
            self.state = "status"
            return [reply("ACK")]
        elif pid == PID["DATA1"] and self.state == "status":
            self.state = "done"
        return []

    def chunk(self):
        return reply("DATA1" if self.toggle else "DATA0", self.reply[self.off:self.off + 8])


LC = dict(lc_nrzi=True, lc_ones=True, lc_stuff=6)
TX_CFG = dict(out_base=DM, set_base=DM, set_count=2, pair=True, in_right=False, fjoin_tx=True,
              nco_inc=(1 << 32) // BIT, lc_out=True, lc_diff=True, lc_poly=0xA001, **LC)
RX_CFG = dict(in_base=DM, jmp_pin=19, push_thresh=24, fjoin_rx=True, nco_inc=(1 << 32) // BIT,
              lc_in=True, pll_on=True, pll_p=0, **LC)


def setup_chip(chip, tx_src=None):
    for e, (s, cfg) in {0: (tx_src or src("usb_ls_dev_tx"), TX_CFG), 2: (src("usb_ls_dev_rx"), RX_CFG)}.items():
        prog = assemble(s)
        chip.load(e, prog.words)
        c = prog.config()
        c.update(cfg)
        chip.config(e, **c)
    chip.xor_pins = (DM, DP)   #pin 19 low only in se0
    chip.out |= 1 << DM        #j when the transmitter takes the pins


def rx_waiting(chip, pushes):
    #the receiver held on a push into a full fifo, losing bits
    e = chip.eng[2]
    if e.pc not in pushes or len(e.rx) < chip._fifo_caps(e)[1]:
        return False
    return not pushes[e.pc] or e.isr_cnt >= e.cfg["push_thresh"]


def exchange(wlength=8, bit=BIT, tx_src=None, clocks=60000, slow=0, keepalive=False):
    #slow: clocks the host software takes over each reply, on top of the spi
    chip = Chip(Waveform(init=1 << DM))
    host = UsbHost(get_descriptor(wlength), bit=bit, keepalive=keepalive)
    chip.devices.append(host)
    setup_chip(chip, tx_src)
    fw = Firmware()
    for burst in fw.start():
        for w in burst:
            assert chip.push_tx(0, w)
    for e in (0, 2):
        chip.start(e)
    rx = assemble(src("usb_ls_dev_rx"))
    pushes = {a: (w >> 6) & 1 for a, w in enumerate(rx.words) if w >> 13 == 4 and (w >> 7) & 3 == 0}
    #one spi port: a reply goes out in one flip frame once the host software
    #has it, reads of the receiver's words fit around it
    pend, bursts, port, conflicts, waits, tail = [], [], 0, 0, 0, None
    for n in range(clocks):
        chip.step()
        if host.driving and chip.dirs & BUS:
            conflicts += 1
        waits += rx_waiting(chip, pushes)
        while pend and pend[0][0] <= n:
            if not chip.push_tx(0, pend.pop(0)[1]):
                fw.errors.append(f"tx fifo full at {n}")
        if bursts and n >= max(port, bursts[0][0]):
            words = bursts.pop(0)[1]
            t = n + 16 + 24 * 8
            pend += [(t + 32 * 8 * (i + 1), v) for i, v in enumerate(words)]
            port = t + 32 * 8 * len(words) + 16
        elif n >= port and chip.eng[2].rx and (not bursts or bursts[0][0] >= n + READ_CLKS):
            w = chip.pop_rx(2)
            port = n + READ_CLKS
            bursts += [(port + slow, b) for b in fw.word(w)]
        if host.done and tail is None:
            tail = n + 20 * BIT
        if tail is not None and n >= tail and not chip.eng[2].rx and not pend:
            break
    return chip, host, fw, dict(conflicts=conflicts, waits=waits, clocks=n + 1)


USB_DEC = [spec("usb_signalling", dp="dp", dm="dm", signalling="low-speed"),
           spec("usb_packet", signalling="low-speed")]
USB_PINS = {"dm": DM, "dp": DP}


def fields(packet):
    #what sigrok's usb_packet should print for a packet
    pid = NAME[packet[1]]
    out = ["SYNC: 00000001", f"PID: {pid}"]
    if pid in ("SETUP", "IN", "OUT"):
        v = packet[2] | (packet[3] << 8)
        out += [f"Address: {v & 0x7F}", f"Endpoint: {(v >> 7) & 0xF}", "CRC5: 0x%02X" % (v >> 11)]
    elif pid in ("DATA0", "DATA1"):
        out += [f"Databyte: {b:02X}" for b in packet[2:-2]]
        out.append("CRC16: 0x%04X" % (packet[-2] | (packet[-1] << 8)))
    return out


def sigrok_fields(path):
    return [t for r, t, _, _ in decode(path, USB_DEC, "usb_packet") if r == "Packet fields"]


def summary(host, fw, info):
    turns = ", ".join(f"{w} {c} ({c / BIT:.2f} bits)" for w, c in host.turns)
    return (f"naks {host.naks}, turnarounds {turns}, conflicts {info['conflicts']},"
            f" receiver waits {info['waits']}, clocks {info['clocks']}")


def test_crc5_known():
    #setup to address 0 endpoint 0 is 2d 00 10 on the wire
    assert token("SETUP") == [0x80, 0x2D, 0x00, 0x10]
    assert token("IN", 0x15, 0xE)[2:] == [0x15, 0x07 | (crc5(0x15 | 0xE << 7) << 3)]


def test_programs_fit():
    rx, tx = assemble(src("usb_ls_dev_rx")), assemble(src("usb_ls_dev_tx"))
    assert len(rx.words) <= 32 and len(tx.words) <= 64
    print(f"usb_ls_dev_rx {len(rx.words)} words, usb_ls_dev_tx {len(tx.words)} words (paired)")


def test_get_descriptor():
    chip, host, fw, info = exchange()
    print(summary(host, fw, info))
    assert host.errors == [] and fw.errors == [], (host.errors, fw.errors)
    assert host.done
    assert fw.requests == [get_descriptor(8)]
    assert bytes(host.got) == DEVICE_DESC[:8]
    assert [w for w, _ in host.turns if w != "NAK"] == ["ACK", "DATA1", "ACK"]
    for w, c in host.turns:
        assert TURN_MIN * BIT <= c <= TURN_MAX * BIT, (w, c)
    assert info["conflicts"] == 0
    assert info["waits"] == 0
    #the host software heard every packet on the bus, the device's too
    assert [p for _, p in fw.packets] == [p for _, p, _ in host.log]
    assert [o for o, _ in fw.packets] == [who == "device" for who, _, _ in host.log]


def test_whole_device_descriptor():
    #18 bytes in three data packets, data1, data0, data1, each queued by the
    #host software once the last was acked
    chip, host, fw, info = exchange(wlength=18, clocks=120000)
    print(summary(host, fw, info))
    assert host.errors == [] and fw.errors == [], (host.errors, fw.errors)
    assert host.done and bytes(host.got) == DEVICE_DESC
    assert [w for w, _ in host.turns if w != "NAK"] == ["ACK", "DATA1", "DATA0", "DATA1", "ACK"]
    assert all(TURN_MIN * BIT <= c <= TURN_MAX * BIT for _, c in host.turns)


def test_slow_host_software_naks():
    #the descriptor queued 100 us late: the device naks the ins until it is
    #there, and the status stage until its ack is
    chip, host, fw, info = exchange(slow=6000, clocks=120000)
    print(summary(host, fw, info))
    assert host.errors == [] and fw.errors == [], (host.errors, fw.errors)
    assert host.done and bytes(host.got) == DEVICE_DESC[:8]
    assert host.naks >= 2
    assert [w for w, _ in host.turns if w != "NAK"] == ["ACK", "DATA1", "ACK"]
    assert all(TURN_MIN * BIT <= c <= TURN_MAX * BIT for _, c in host.turns)
    assert info["conflicts"] == 0 and info["waits"] == 0


def test_keep_alives_ignored():
    #a keep alive before each transaction: the receiver gives a word the
    #host software drops, the transmitter is not started
    chip, host, fw, info = exchange(keepalive=True)
    print(summary(host, fw, info), f"dropped {fw.rx.dropped}")
    assert host.errors == [] and fw.errors == [], (host.errors, fw.errors)
    assert host.done and bytes(host.got) == DEVICE_DESC[:8]
    assert fw.rx.dropped == 3
    assert [w for w, _ in host.turns] == ["ACK", "DATA1", "ACK"]
    assert all(TURN_MIN * BIT <= c <= TURN_MAX * BIT for _, c in host.turns)
    assert info["conflicts"] == 0 and info["waits"] == 0


@pytest.mark.parametrize("ppm", [-15000, 15000])
def test_host_clock_off(ppm):
    #a host 1.5% slow or fast, the edge of the low speed tolerance
    chip, host, fw, info = exchange(bit=BIT * (1 + ppm * 1e-6))
    print(ppm, summary(host, fw, info))
    assert host.errors == [] and fw.errors == [], (host.errors, fw.errors)
    assert host.done and bytes(host.got) == DEVICE_DESC[:8]
    assert all(TURN_MIN * BIT <= c <= TURN_MAX * BIT for _, c in host.turns)


def test_late_reply_is_caught():
    #five more bit times before the reply: past 7.5 bit times
    late = src("usb_ls_dev_tx").replace("    set pindirs, 3", "    wait tick\n" * 5 + "    set pindirs, 3")
    chip, host, fw, info = exchange(tx_src=late)
    print(summary(host, fw, info))
    assert host.turns and all(c > TURN_MAX * BIT for _, c in host.turns)


needs_sigrok = pytest.mark.skipif(not have_sigrok(), reason="no sigrok-cli")


@needs_sigrok
def test_sigrok_decodes_the_exchange(tmp_path):
    chip, host, fw, info = exchange()
    p = trace_to_vcd(chip.trace, USB_PINS, str(tmp_path / "usb_dev.vcd"))
    got = sigrok_fields(p)
    want = sum((fields(pk) for _, pk, _ in host.log), [])
    assert got == want, (got, want)
    assert decode(p, USB_DEC[0], "usb_signalling=error") == []
    names = [t[5:] for t in got if t.startswith("PID: ")]
    shown = [x for x in names if x != "NAK"]
    assert shown == ["SETUP", "DATA0", "ACK"] + ["IN"] * (1 + host.naks) + ["DATA1", "ACK", "OUT", "DATA1", "ACK"]
    desc = [t for t in got if t.startswith("Databyte: ")][8:]
    assert desc == [f"Databyte: {b:02X}" for b in DEVICE_DESC[:8]]
    print(f"sigrok: {len(names)} packets, pids {' '.join(names)}")


@needs_sigrok
def test_sigrok_sees_a_flipped_bit(tmp_path):
    #j and k swapped over one bit of the descriptor in the device's data1
    chip, host, fw, info = exchange()
    sop = next(n for who, pk, n in host.log if who == "device" and pk[1] == PID["DATA1"])
    n = sop + (8 + 8 + 13) * BIT    #sync, pid, then bit 5 of the second byte
    bad = flip(flip(chip.trace, DM, n, n + BIT), DP, n, n + BIT)
    got = sigrok_fields(trace_to_vcd(bad, USB_PINS, str(tmp_path / "flip.vcd")))
    want = sum((fields(pk) for _, pk, _ in host.log), [])
    assert got != want
    assert any("ERROR" in t for t in got), got
