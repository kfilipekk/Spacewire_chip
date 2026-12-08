#rmap (host/rmap.py) against ecss-e-st-50-52c annex a's crc table and test
#patterns, and over the spacewire link on the model: the chip's spw_link and
#spw_ltx with the initiator on its host, spw_ref.py at the far end with the
#target behind it

import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
from rmap import (BAD_DATA_CRC, BAD_KEY, BAD_LOGICAL, EARLY_EOP, NOT_AUTHORISED, OK,  # noqa: E402
                  RMW_LENGTH, UNUSED_CODE, Initiator, Packets, Target, chars, command,
                  crc8, parse_reply, read_cmd, rmw_cmd, write_cmd)
from test_spw_link import Bench  # noqa: E402

H = bytes.fromhex
DATA1 = H("0123456789abcdef1011121314151617")
DATA2 = bytes(range(0xA0, 0xB0))
TGT_PATH = [0x11, 0x22, 0x33, 0x44, 0x55, 0x66, 0x77]
INI_PATH = [0x99, 0xAA, 0xBB, 0xCC, 0xDD, 0xEE, 0x00]
#annex a.4, byte for byte
A4 = [
    #non verified incrementing write with reply, then its reply
    (write_cmd(0xFE, 0x67, 0, 0xA0000000, DATA1, verify=False),
     H("fe016c0067000000a0000000000010") + b"\x9f" + DATA1 + b"\x56",
     H("67012c00fe0000ed")),
    #incrementing read, then its reply
    (read_cmd(0xFE, 0x67, 1, 0xA0000000, 16),
     H("fe014c0067000100a0000000000010c9"),
     H("67010c00fe0001000000106d") + DATA1 + b"\x56"),
    #the write with spacewire addresses both ways
    (write_cmd(0xFE, 0x67, 2, 0xA0000010, DATA2, verify=False, reply_to=INI_PATH,
               path=TGT_PATH),
     bytes(TGT_PATH) + H("fe016e00") + bytes([0] + INI_PATH) +
     H("67000200a0000010000010") + b"\x7f" + DATA2 + b"\xb4",
     bytes(INI_PATH) + H("67012e00fe00021d")),
    #the read with four byte addresses
    (read_cmd(0xFE, 0x67, 3, 0xA0000010, 16, reply_to=INI_PATH[:4], path=TGT_PATH[:4]),
     bytes(TGT_PATH[:4]) + H("fe014d0099aabbcc67000300a0000010000010f7"),
     bytes(INI_PATH[:4]) + H("67010d00fe00030000001052") + DATA2 + b"\xb4"),
]


def test_rmap_crc_table():
    #annex a.3's look up table is the crc of each byte from 0
    table = [crc8([i]) for i in range(256)]
    assert table[:8] == [0x00, 0x91, 0xE3, 0x72, 0x07, 0x96, 0xE4, 0x75]
    assert table[128:136] == [0xE0, 0x71, 0x03, 0x92, 0xE7, 0x76, 0x04, 0x95]
    assert table[248:] == [0xBA, 0x2B, 0x59, 0xC8, 0xBD, 0x2C, 0x5E, 0xCF]
    assert crc8(DATA1) == 0x56 and crc8(DATA2) == 0xB4
    assert crc8(DATA1 + b"\x56") == 0   #a block and its crc leave 0


def test_rmap_standard_test_patterns():
    t = Target(logical=0xFE, key=0x00, base=0xA0000000, size=0x20)
    for (built, want, want_reply), path in zip(A4, (0, 0, 7, 4)):
        assert built == want, built.hex()
        #a router takes the target spacewire address off on the way
        got = t.handle(built[path:])
        assert got == want_reply, got.hex()
    assert t.mem[:16] == DATA1 and t.mem[16:] == DATA2 and not t.errors
    r = parse_reply(A4[1][2])
    assert r["status"] == OK and r["tid"] == 1 and r["data"] == DATA1


def test_rmap_target_errors():
    t = Target(logical=0x30, key=0x5A, base=0x1000, size=64)
    ok = dict(key=0x5A)
    good = write_cmd(0x30, 0x40, 9, 0x1000, b"\x11\x22\x33\x44", **ok)
    st = lambda pkt, end="eop": parse_reply(t.handle(pkt, end))["status"]
    assert st(good) == OK and t.mem[:4] == b"\x11\x22\x33\x44"
    #header crc: discarded, no reply, recorded
    bad = bytearray(good)
    bad[15] ^= 1
    assert t.handle(bytes(bad)) is None and t.errors[-1] == ("header crc", None)
    #a header cut short, and an eep straight after the header
    assert t.handle(good[:10]) is None and t.errors[-1][0] == "early eop"
    assert t.handle(good[:16], "eep") is None and t.errors[-1][0] == "eep"
    w = lambda **kw: write_cmd(0x30, 0x40, 1, 0x1010, b"\xAA\xBB", **dict(ok, **kw))
    assert st(w(key=0x00)) == BAD_KEY
    assert st(write_cmd(0x31, 0x40, 1, 0x1010, b"\xAA", **ok)) == BAD_LOGICAL
    assert st(write_cmd(0x30, 0x40, 1, 0x2000, b"\xAA", **ok)) == NOT_AUTHORISED
    #verified: a data crc error writes nothing; unverified writes and reports
    pkt = bytearray(w())
    pkt[-1] ^= 0xFF
    assert st(bytes(pkt)) == BAD_DATA_CRC and t.mem[0x10:0x12] == b"\0\0"
    pkt = bytearray(w(verify=False))
    pkt[-1] ^= 0xFF
    assert st(bytes(pkt)) == BAD_DATA_CRC and t.mem[0x10:0x12] == b"\xAA\xBB"
    assert st(w()[:-2]) == EARLY_EOP
    assert st(command(0x30, 0b0110, 0x40, 1, 0x1000, 0, **ok)) == UNUSED_CODE
    assert st(command(0x30, 0b0111, 0x40, 1, 0x1000, 3, b"\1\2\3", **ok)) == RMW_LENGTH
    #a write with no reply asked gives none
    assert t.handle(w(reply=False)) is None
    #read modify write, the standard's figure 5-16
    t.mem[0x20] = 0b11100011
    r = parse_reply(t.handle(rmw_cmd(0x30, 0x40, 2, 0x1020, [0b10001000], [0b10001110], **ok)))
    assert r["data"] == bytes([0b11100011]) and t.mem[0x20] == 0b11101001
    #a single address read gives the one byte again
    t.handle(write_cmd(0x30, 0x40, 3, 0x1030, b"\x77", **ok))
    r = parse_reply(t.handle(read_cmd(0x30, 0x40, 4, 0x1030, 3, inc=False, **ok)))
    assert r["data"] == b"\x77\x77\x77"


class RmapBench(Bench):
    #the initiator on the chip's host, the target behind spw_ref
    def __init__(self, key=0x20):
        super().__init__()
        self.target = Target(logical=0xFE, key=key, base=0x40000000, size=256)
        self.ini = Initiator(ila=0x67, tla=0xFE, key=key)
        self.at_ref, self.at_host = Packets(), Packets()
        self.seen = [0, 0]
        assert self.run(4000, self.both_run)

    def pump(self):
        g = self.ref.got
        if len(g) > self.seen[0]:
            self.at_ref.feed(g[self.seen[0]:])
            self.seen[0] = len(g)
            while self.at_ref.out:
                rep = self.target.handle(*self.at_ref.out.pop(0))
                if rep is not None:
                    self.ref.queue += chars(rep)
        g = self.host.got
        if len(g) > self.seen[1]:
            self.at_host.feed(g[self.seen[1]:])
            self.seen[1] = len(g)
            while self.at_host.out:
                self.ini.take(*self.at_host.out.pop(0))

    def transact(self, cmd, mangle=None, clocks=8000):
        #send one command and run until its reply or clocks run out
        tid, pkt = cmd
        if mangle:
            pkt = mangle(bytearray(pkt))
        self.host.queue += chars(pkt)
        t0 = self.chip.n
        self.run(clocks, lambda: self.pump() or tid in self.ini.done)
        return self.ini.done.get(tid), self.chip.n - t0


def test_rmap_over_spacewire():
    b = RmapBench()
    data = bytes((i * 37 + 5) & 0xFF for i in range(32))
    r, took = b.transact(b.ini.write(0x40000010, data))
    assert r["status"] == OK and b.target.mem[0x10:0x30] == data
    print(f"32 byte verified write and its reply {took / 60:.1f} us")
    r, took = b.transact(b.ini.read(0x40000010, 32))
    assert r["status"] == OK and r["data"] == data
    print(f"32 byte read and its reply {took / 60:.1f} us")
    r, _ = b.transact(b.ini.rmw(0x40000010, b"\xF0\x0F", b"\xFF\x00"))
    assert r["data"] == data[:2] and b.target.mem[0x10:0x12] == bytes([0xF0, data[1]])
    #a flipped bit in the header crc: the target drops it, no reply comes
    hcrc = lambda p: p[:15] + bytes([p[15] ^ 0x01]) + p[16:]
    r, _ = b.transact(b.ini.write(0x40000040, b"\xDE\xAD"), mangle=hcrc, clocks=4000)
    assert r is None and b.target.errors[-1] == ("header crc", None)
    assert b.target.mem[0x40:0x42] == b"\0\0" and len(b.ini.pending) == 1
    #the wrong key: an invalid key reply, nothing written
    r, _ = b.transact(b.ini.write(0x40000040, b"\xDE\xAD", key=0x21))
    assert r["status"] == BAD_KEY and b.target.mem[0x40:0x42] == b"\0\0"
    #and the link stayed up all along
    r, _ = b.transact(b.ini.read(0x40000010, 4))
    assert r["data"] == bytes([0xF0]) + data[1:4]
    assert b.both_run() and not b.host.errors and not b.ref.errors and not b.ini.errors
