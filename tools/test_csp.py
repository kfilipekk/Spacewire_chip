#csp (host/csp.py) against libcsp v2.0's field layouts, and over can on the
#model: can_tx and can_rx (29 bit identifiers) on the chip with a csp node
#on its host, against can_ref.py's node with a second csp node behind it

import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
from can import CanRx, rx_define, tx_words  # noqa: E402
from can_ref import CanNode  # noqa: E402
from csp import (F_CRC32, MORE, PING, PRIO_HIGH, Cfp1Rx, Cfp2Rx, Node, Packet,  # noqa: E402
                 add_crc, cfp1_frames, cfp1_id, cfp2_frames, cfp2_id, check_crc, crc32c,
                 header1, header2, parse1, parse2)
from iss import Chip, Waveform  # noqa: E402
from pasm import assemble  # noqa: E402
from test_programs import program  # noqa: E402

HERE = os.path.dirname(__file__)
BUS = 10
BIT = 60      #1 mbit/s
NEAR, FAR = 10, 20


def test_csp_headers():
    #worked by hand from csp_id.c's offsets
    p = Packet(src=0x0123, dst=0x0A0B, dport=PING, sport=33, pri=PRIO_HIGH, flags=F_CRC32)
    assert header2(p) == bytes.fromhex("4a0b048c1841")
    assert parse2(header2(p), b"x") == Packet(0x0123, 0x0A0B, 1, 33, b"x", 1, 1)
    p = Packet(src=10, dst=20, dport=PING, sport=33, pri=2, flags=F_CRC32)
    assert header1(p) == bytes.fromhex("95406101")
    assert parse1(header1(p)) == p


def test_csp_crc32c():
    #the crc-32c check value, and csp_crc32.c's table
    assert crc32c(b"123456789") == 0xE3069283
    tab = lambda i: crc32c([i], 0) ^ 0xFFFFFFFF
    assert [tab(i) for i in (1, 2, 128, 255)] == [0xF26B8303, 0xE13B70F7, 0x82F63B78, 0xAD7D5351]
    p = add_crc(Packet(1, 2, 3, 4, b"telemetry"))
    assert p.data[-4:] == crc32c(b"telemetry").to_bytes(4, "big") and p.flags & F_CRC32
    q = Packet(1, 2, 3, 4, p.data[:-1] + bytes([p.data[-1] ^ 1]))
    assert check_crc(p) and p.data == b"telemetry" and not check_crc(q)


def test_cfp_frames():
    data = bytes(range(20))
    #cfp 1: 6 + 2 bytes, then 8, 8, 2 with remain counting down to 0
    p = Packet(NEAR, FAR, 7, 40, data, pri=2)
    fr = cfp1_frames(p, 5)
    assert fr[0][0] == 0x0AA00C05 == cfp1_id(NEAR, FAR, 0, 3, 5)
    assert fr[0][1] == header1(p) + b"\x00\x14" + data[:2]
    assert [len(d) for _, d in fr] == [8, 8, 8, 2]
    assert [(c >> 18) & 1 for c, _ in fr] == [0, MORE, MORE, MORE]
    assert [(c >> 10) & 255 for c, _ in fr] == [3, 2, 1, 0]
    rx = Cfp1Rx()
    assert [rx.take(*f) for f in fr][-1] == p
    #cfp 2: 4 header + 4 bytes, then 8, 8; fragment counts 0, 1, 2, end last
    fr = cfp2_frames(p, NEAR, 0)
    assert fr[0][0] == 0x10028502 == cfp2_id(2, FAR, NEAR, 0, 0, 1, 0)
    assert fr[0][1][:4] == header2(p)[2:] and fr[0][1][4:] == data[:4]
    assert [len(d) for _, d in fr] == [8, 8, 8]
    assert [(c >> 2) & 7 for c, _ in fr] == [0, 1, 2] and [c & 3 for c, _ in fr] == [2, 0, 1]
    rx = Cfp2Rx()
    assert [rx.take(*f) for f in fr][-1] == p
    #a fragment lost drops the packet
    rx = Cfp2Rx()
    assert rx.take(*fr[0]) is None and rx.take(*fr[2]) is None
    assert rx.errors == ["frame lost"] and not rx.bufs
    #a short packet is one frame with begin and end
    assert [c & 3 for c, _ in cfp2_frames(Packet(1, 2, 1, 3, b"ab"), 1, 0)] == [3]


class CanBench:
    #engine 0 can_tx, engine 1 can_rx paired with 2's bank, one open drain
    #bus pin, and the far node on it. near is the chip host's csp node
    def __init__(self, version=2, speed=1.0):
        chip = self.chip = Chip(Waveform(init=1 << BUS))
        lc = dict(lc_msb=True, lc_poly=0x4599 << 17, lc_stuff=5, nco_inc=(1 << 32) // BIT)
        self._load(0, program("can_tx"), out_base=BUS, set_base=BUS, in_base=BUS,
                   out_right=False, lc_out=True, **lc)
        rx = assemble(open(os.path.join(HERE, "..", "programs", "can_rx.pasm")).read(),
                      rx_define(True))
        self._load(1, rx, in_base=BUS, side_base=BUS, in_right=False, out_right=True,
                   pair=True, lc_in=True, pll_on=True, pll_p=2, **lc)
        chip.od |= 1 << BUS
        chip.dirs |= 1 << BUS
        chip.out |= 1 << BUS
        self.node = CanNode(BUS, BIT * speed)
        chip.devices.append(self.node)
        self.near, self.far = Node(NEAR, version), Node(FAR, version)
        self.rx = CanRx()
        self.feed, self.acks = [], []
        self.seen = [0, 0]
        self.chip.run(12 * BIT)   #the far node waits for 11 quiet bits

    def _load(self, e, prog, **cfg):
        self.chip.load(e, prog.words)
        c = prog.config()
        c.update(cfg)
        self.chip.config(e, **c)
        self.chip.start(e)

    def send(self, frames):
        self.feed += [w for cid, d in frames for w in tx_words(cid, d)]

    def step(self):
        chip = self.chip
        if self.feed and chip.push_tx(0, self.feed[0]):
            self.feed.pop(0)
        chip.step()
        v = chip.pop_rx(0)
        if v is not None:
            self.acks.append(v)
        v = chip.pop_rx(1)
        if v is not None:
            self.rx.feed(v)
            for cid, ext, data, good in self.rx.frames[self.seen[0]:]:
                assert ext and good
                self.send(self.near.take(cid, data))
            self.seen[0] = len(self.rx.frames)
        got = self.node.got
        for cid, data, _ in got[self.seen[1]:]:
            self.node.queue += [(c, d, True) for c, d in self.far.take(cid, data)]
        self.seen[1] = len(got)

    def run(self, clocks, until):
        for _ in range(clocks):
            self.step()
            if until():
                return True
        return False


def ping(b, data, flags=0):
    p = Packet(NEAR, FAR, PING, 33, data, flags=flags)
    if flags & F_CRC32:
        add_crc(p)
    frames = b.near.frames(p)
    b.send(frames)
    t0 = b.chip.n
    n = len(b.near.got)
    assert b.run(400 * BIT * len(frames), lambda: len(b.near.got) > n)
    us = (b.chip.n - t0) / 60
    b.run(10 * BIT, lambda: False)   #the last frame's eof
    return b.near.got[-1], len(frames), us


def test_csp_ping_over_can():
    b = CanBench()
    r, nf, us = ping(b, b"\x00\x01\x02\x03")
    assert r == Packet(FAR, NEAR, 33, PING, b"\x00\x01\x02\x03") and nf == 1
    assert b.acks == [0] and not b.node.errors and not b.far.rx.errors
    print(f"ping, one frame each way, {us:.0f} us round trip")


def test_csp_fragments_over_can():
    #40 bytes and a crc32, 6 frames each way, the far node 0.4% slow
    b = CanBench(speed=1.004)
    data = bytes((7 * i + 3) & 0xFF for i in range(40))
    r, nf, us = ping(b, data, F_CRC32)
    assert nf == 6 and r.data == data and r.flags & F_CRC32
    assert (r.src, r.dst, r.dport) == (FAR, NEAR, 33)
    assert b.acks == [0] * 6 and len(b.node.sent) == 6 and not b.node.errors
    assert not b.near.errors and not b.far.errors
    print(f"44 bytes out and back over can, {us:.0f} us")


def test_csp1_fragments_over_can():
    #csp 1 and cfp 1 the same way, 20 bytes in 4 frames
    b = CanBench(version=1, speed=0.996)
    data = bytes(range(100, 120))
    r, nf, _ = ping(b, data)
    assert nf == 4 and r.data == data and (r.src, r.dst) == (FAR, NEAR)
    assert not b.node.errors and not b.far.rx.errors and not b.near.rx.errors
