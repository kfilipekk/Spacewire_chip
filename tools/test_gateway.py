#the chip as a gateway from a cubesat bus to a spacecraft bus, on the model.
#chip a: can_rx (29 bit identifiers) on engine 0 paired with 1's bank,
#m1553_tx on engine 2. a csp packet over can to the gateway's bridge port
#says a remote terminal, a subaddress and data words; the host sends them
#as a bus controller to remote terminal message. chip b runs m1553_rt as
#that terminal and answers with its status, with no host in the loop. the
#can sender is can_ref.py's node with a csp node behind it

import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
from can import CanRx, rx_define  # noqa: E402
from can_ref import CanNode  # noqa: E402
from csp import Node, Packet, add_crc  # noqa: E402
from iss import Chip, Waveform  # noqa: E402
from pasm import assemble  # noqa: E402
from pemu import m1553_rt_define, m1553_status  # noqa: E402
from test_m1553_rt import ECHO, command, raw, rt_words  # noqa: E402
from test_programs import m1553_tx  # noqa: E402

HERE = os.path.dirname(__file__)
BUS, BIT = 10, 60     #can at 1 mbit/s
HALF = 30             #1553 at 1 mbit/s
TX = 4                #1553 tx and tx-bar, both chips
RX = 0                #chip b's receiver
GW, OBC, BRIDGE = 10, 20, 10   #csp addresses and the bridge port
RT = 5


def asm(name, defines=None):
    return assemble(open(os.path.join(HERE, "..", "programs", name + ".pasm")).read(), defines)


class Cable:
    #chip b's transceiver: chip a's tx lines, and its own a little later
    def __init__(self, a, b):
        self.a, self.b = a, b

    def drive(self, n, pad):
        v = (self.a.trace[-1] >> TX) & 3 if self.a.trace else 0
        if n >= ECHO:
            v |= (self.b.trace[n - ECHO] >> TX) & 3
        return 3 << RX, v << RX


def bridge(p):
    #a bridge packet: rt, subaddress, then 16 bit words big endian, to a
    #receive command and its data words as m1553_tx takes them
    rt, sa, d = p.data[0], p.data[1], p.data[2:]
    words = [(d[i] << 8) | d[i + 1] for i in range(0, len(d), 2)]
    return [(1 << 16) | command(rt, 0, sa, len(words))] + words


def test_csp_over_can_to_1553():
    a = Chip(Waveform(init=1 << BUS))
    rx = asm("can_rx", rx_define(True))
    a.load(0, rx.words)
    c = rx.config()
    c.update(in_base=BUS, side_base=BUS, in_right=False, out_right=True, pair=True,
             nco_inc=(1 << 32) // BIT, lc_in=True, pll_on=True, pll_p=2, lc_msb=True,
             lc_poly=0x4599 << 17, lc_stuff=5)
    a.config(0, **c)
    a.start(0)
    a.od |= 1 << BUS
    a.dirs |= 1 << BUS
    a.out |= 1 << BUS
    m1553_tx(a, 2, TX, HALF)
    node = CanNode(BUS, BIT * 0.997)
    a.devices.append(node)

    b = Chip()
    rt = asm("m1553_rt", m1553_rt_define(RT))
    b.load(0, rt.words)
    c = rt.config()
    c.update(pair=True, in_base=RX, in_right=False, out_right=False, out_base=TX, set_base=TX,
             set_count=2, nco_inc=(1 << 32) // HALF, lc_in=True, lc_out=True, lc_diff=True,
             lc_poly=1)
    b.config(0, **c)
    b.start(0)
    b.devices.append(Cable(a, b))
    b.push_tx(0, m1553_status(RT))

    obc, gw = Node(OBC), Node(GW)
    words = [0x1234, 0xBEEF, 0x0000, 0xFFFF, 0x8001, 0x5A5A, 0x0F0F, 0xC3C3]
    data = bytes([RT, 3]) + b"".join(w.to_bytes(2, "big") for w in words)
    p = add_crc(Packet(OBC, GW, BRIDGE, 40, data))
    frames = obc.frames(p)
    node.queue = [(cid, d, True) for cid, d in frames]
    canrx, feed, got = CanRx(), [], []
    sent_at = None
    for _ in range(80000):
        a.step()
        b.step()
        v = a.pop_rx(0)
        if v is not None:
            canrx.feed(v)
            while canrx.frames:
                cid, ext, d, good = canrx.frames.pop(0)
                assert ext and good
                gw.take(cid, d)
                if gw.got:
                    feed = bridge(gw.got.pop())
                    sent_at = a.n
        if feed and a.push_tx(2, feed[0]):
            feed.pop(0)
        v = b.pop_rx(0)
        if v is not None:
            got.append(v)
        if sent_at and len(got) == 9 and b.n > sent_at + 11 * 40 * HALF:
            break
    assert len(frames) == 4 and len(node.sent) == 4 and not node.errors
    assert not gw.errors
    #the terminal took the command and every word, and answered
    cmd = command(RT, 0, 3, len(words))
    assert got == [raw(1, cmd)] + [raw(0, w) for w in words], [hex(g) for g in got]
    status = rt_words(b.trace, sent_at, b.n, HALF)
    assert [(s, w, ok) for s, w, ok, _ in status] == [(1, RT << 11, True)]
    print(f"csp packet in {len(frames)} can frames to a 1553 message of {len(words)} words,"
          f" the status {(status[0][3] - sent_at) / 60:.0f} us after the last can frame")
