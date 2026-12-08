#cubesat space protocol as libcsp v2.0 has it (github.com/libcsp/libcsp,
#tag v2.0: src/csp_id.c, src/csp_crc32.c, src/interfaces/csp_if_can.c,
#include/csp/interfaces/csp_if_can.h): the csp 1 (32 bit) and csp 2 (48
#bit) headers, the crc32 option, and csp over can, cfp 1 for csp 1 and
#cfp 2 for csp 2, on 29 bit identifiers. a node answers ping on port 1.
#runs under micropython too

PRIO_CRITICAL, PRIO_HIGH, PRIO_NORM, PRIO_LOW = range(4)
PING = 1
F_CRC32, F_RDP, F_HMAC, F_FRAG = 0x01, 0x02, 0x08, 0x10
CAN_MTU = 8


class Packet:
    def __init__(self, src, dst, dport, sport, data=b"", pri=PRIO_NORM, flags=0):
        self.pri, self.src, self.dst = pri, src, dst
        self.dport, self.sport, self.flags = dport, sport, flags
        self.data = bytes(data)

    def key(self):
        return (self.pri, self.src, self.dst, self.dport, self.sport, self.flags, self.data)

    def __eq__(self, o):
        return isinstance(o, Packet) and self.key() == o.key()

    def __repr__(self):
        return "Packet(%d -> %d:%d from :%d, pri %d, flags %#x, %d bytes)" % (
            self.src, self.dst, self.dport, self.sport, self.pri, self.flags, len(self.data))


def _be(v, n):
    return bytes((v >> (8 * (n - 1 - i))) & 0xFF for i in range(n))


def _int(b):
    v = 0
    for x in b:
        v = (v << 8) | x
    return v


#csp 1: prio 31:30, src 29:25, dst 24:20, dport 19:14, sport 13:8, flags 7:0
def header1(p):
    return _be((p.pri & 3) << 30 | (p.src & 31) << 25 | (p.dst & 31) << 20
               | (p.dport & 63) << 14 | (p.sport & 63) << 8 | (p.flags & 255), 4)


def parse1(b, data=b""):
    v = _int(b[:4])
    return Packet((v >> 25) & 31, (v >> 20) & 31, (v >> 14) & 63, (v >> 8) & 63, data,
                  v >> 30, v & 255)


#csp 2, 48 bits: prio 47:46, dst 45:32, src 31:18, dport 17:12, sport
#11:6, flags 5:0
def header2(p):
    return _be((p.pri & 3) << 46 | (p.dst & 0x3FFF) << 32 | (p.src & 0x3FFF) << 18
               | (p.dport & 63) << 12 | (p.sport & 63) << 6 | (p.flags & 63), 6)


def parse2(b, data=b""):
    v = _int(b[:6])
    return Packet((v >> 18) & 0x3FFF, (v >> 32) & 0x3FFF, (v >> 12) & 63, (v >> 6) & 63, data,
                  v >> 46, v & 63)


def crc32c(data, crc=0xFFFFFFFF):
    #crc-32c (castagnoli), reflected 0x82f63b78, init and xorout all ones
    for b in data:
        crc ^= b
        for _ in range(8):
            crc = (crc >> 1) ^ (0x82F63B78 if crc & 1 else 0)
    return crc ^ 0xFFFFFFFF


def add_crc(p):
    #v2.0's csp_crc32_append: over the data only, big endian after it
    p.data += _be(crc32c(p.data), 4)
    p.flags |= F_CRC32
    return p


def check_crc(p):
    #strips the crc, false when it does not match
    if len(p.data) < 4 or _be(crc32c(p.data[:-4]), 4) != p.data[-4:]:
        return False
    p.data = p.data[:-4]
    return True


#cfp 1, csp 1 over can: src 28:24, dst 23:19, type 18 (0 begin, 1 more),
#remain 17:10, id 9:0. the first frame has the csp header, a 16 bit length
#and up to 2 bytes, the rest 8 each
BEGIN, MORE = 0, 1


def cfp1_id(src, dst, typ, remain, ident):
    return (src & 31) << 24 | (dst & 31) << 19 | typ << 18 | (remain & 255) << 10 | ident & 1023


def cfp1_frames(p, ident):
    n = len(p.data)
    first = p.data[:2]
    out = [(cfp1_id(p.src, p.dst, BEGIN, (n + 5) // 8, ident),
            header1(p) + _be(n, 2) + first)]
    sent = len(first)
    while sent < n:
        k = min(8, n - sent)
        out.append((cfp1_id(p.src, p.dst, MORE, (n - sent - k + 7) // 8, ident),
                    p.data[sent:sent + k]))
        sent += k
    return out


#cfp 2, csp 2 over can: prio 28:27, dst 26:13, sender 12:7, sender count
#6:5, fragment count 4:2, begin 1, end 0. the first frame carries the rest
#of the csp 2 header (src, ports, flags) in 4 bytes and up to 4 bytes,
#fragments 8 bytes each. v2.0 masks the sender with 0x1f though the field
#is 6 bits; so does this
def cfp2_id(pri, dst, sender, sc, fc, begin, end):
    return ((pri & 3) << 27 | (dst & 0x3FFF) << 13 | (sender & 0x1F) << 7 | (sc & 3) << 5
            | (fc & 7) << 2 | begin << 1 | end)


def cfp2_frames(p, sender, sc):
    n = len(p.data)
    ext = _be((p.src & 0x3FFF) << 18 | (p.dport & 63) << 12 | (p.sport & 63) << 6
              | (p.flags & 63), 4)
    first = p.data[:4]
    out = [(cfp2_id(p.pri, p.dst, sender, sc, 0, 1, int(len(first) == n)), ext + first)]
    sent, fc = len(first), 1
    while sent < n:
        k = min(8, n - sent)
        out.append((cfp2_id(p.pri, p.dst, sender, sc, fc, 0, int(sent + k == n)),
                    p.data[sent:sent + k]))
        sent += k
        fc += 1
    return out


class Cfp1Rx:
    #frames into packets as csp_can1_rx: by src, dst and id, a begin
    #starts one, remain must count down, done when the length is in
    CONN = (31 << 24) | (31 << 19) | 1023

    def __init__(self):
        self.bufs = {}
        self.errors = []

    def take(self, cid, data):
        k = cid & self.CONN
        typ, remain = (cid >> 18) & 1, (cid >> 10) & 255
        if typ == BEGIN:
            if len(data) < 6:
                self.errors.append("short begin")
                self.bufs.pop(k, None)
                return None
            self.bufs[k] = [parse1(data[:4]), _int(data[4:6]), remain + 1, b""]
            data = data[6:]
        b = self.bufs.get(k)
        if b is None:
            self.errors.append("no begin")
            return None
        if remain != b[2] - 1:
            self.errors.append("frame lost")
            del self.bufs[k]
            return None
        b[2] -= 1
        b[3] += bytes(data)
        if len(b[3]) > b[1]:
            self.errors.append("overflow")
            del self.bufs[k]
            return None
        if len(b[3]) < b[1]:
            return None
        del self.bufs[k]
        b[0].data = b[3]
        return b[0]


class Cfp2Rx:
    #as csp_can2_rx: by prio, dst, sender and sender count, fragment counts
    #in order from 1, done on end
    CONN = (3 << 27) | (0x3FFF << 13) | (0x1F << 7) | (3 << 5)

    def __init__(self):
        self.bufs = {}
        self.errors = []

    def take(self, cid, data):
        k = cid & self.CONN
        if (cid >> 1) & 1:
            if len(data) < 4:
                self.errors.append("short begin")
                self.bufs.pop(k, None)
                return None
            self.bufs[k] = [_be(cid >> 13, 2) + bytes(data[:4]), 1]
            data = data[4:]
        else:
            b = self.bufs.get(k)
            if b is None:
                self.errors.append("no begin")
                return None
            if (cid >> 2) & 7 != b[1]:
                self.errors.append("frame lost")
                del self.bufs[k]
                return None
            b[1] = (b[1] + 1) & 7
        self.bufs[k][0] += bytes(data)
        if not cid & 1:
            return None
        f = self.bufs.pop(k)[0]
        return parse2(f[:6], f[6:])


class Node:
    #a csp node on can: frames to send for a packet, and packets out of the
    #frames it hears. ping is answered, everything else lands in got
    def __init__(self, addr, version=2):
        self.addr, self.version = addr, version
        self.rx = Cfp2Rx() if version == 2 else Cfp1Rx()
        self.count = 0
        self.got = []
        self.errors = []

    def frames(self, p):
        self.count += 1
        if self.version == 2:
            return cfp2_frames(p, self.addr, self.count - 1)
        return cfp1_frames(p, self.count - 1)

    def mine(self, cid):
        if self.version == 2:
            return (cid >> 13) & 0x3FFF in (self.addr, 0x3FFF)
        return (cid >> 19) & 31 in (self.addr, 31)

    def take(self, cid, data):
        #one can frame in, the frames of any answer out
        if not self.mine(cid):
            return []
        p = self.rx.take(cid, data)
        if p is None:
            return []
        if p.flags & F_CRC32 and not check_crc(p):
            self.errors.append("crc32")
            return []
        if p.dport != PING:
            self.got.append(p)
            return []
        #the ping service: the same data back, the same options
        r = Packet(self.addr, p.src, p.sport, p.dport, p.data, p.pri, p.flags & ~F_CRC32)
        if p.flags & F_CRC32:
            add_crc(r)
        return self.frames(r)
