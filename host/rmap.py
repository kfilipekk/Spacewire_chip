#spacewire rmap, ecss-e-st-50-52c (5 february 2010): commands and replies
#for write, read and read-modify-write, the crc, a target with a memory and
#a key, and an initiator. packets are bytes from the target logical address
#on, the eop or eep apart, as spw_link's host gives and takes them
#
#runs under micropython too

PROTOCOL = 0x01
DEFAULT_LA = 0xFE
#instruction: packet type 7:6, command 5:2, reply address length 1:0
CMD = 0x40
WRITE, VERIFY, REPLY, INC = 0x20, 0x10, 0x08, 0x04
RMW = VERIFY | REPLY | INC
#table 5-1: command codes that are not used
UNUSED = (0b0000, 0b0001, 0b0100, 0b0101, 0b0110)
#table 5-4
OK, GENERAL, UNUSED_CODE, BAD_KEY, BAD_DATA_CRC, EARLY_EOP, TOO_MUCH, EEP = range(8)
VERIFY_OVERRUN, NOT_AUTHORISED, RMW_LENGTH, BAD_LOGICAL = 9, 10, 11, 12
STATUS = {OK: "ok", GENERAL: "general error", UNUSED_CODE: "unused packet type or command",
          BAD_KEY: "invalid key", BAD_DATA_CRC: "invalid data crc", EARLY_EOP: "early eop",
          TOO_MUCH: "too much data", EEP: "eep", VERIFY_OVERRUN: "verify buffer overrun",
          NOT_AUTHORISED: "not implemented or not authorised",
          RMW_LENGTH: "rmw data length error", BAD_LOGICAL: "invalid target logical address"}


def crc8(data, crc=0):
    #x^8 + x^2 + x + 1 from 0, each byte lsb first as spacewire sends it, so
    #the polynomial reflected (0xe0) and shifted right. annex a's table and
    #test patterns
    for b in data:
        crc ^= b
        for _ in range(8):
            crc = (crc >> 1) ^ (0xE0 if crc & 1 else 0)
    return crc


def _be(v, n):
    return [(v >> (8 * (n - 1 - i))) & 0xFF for i in range(n)]


def _int(b):
    v = 0
    for x in b:
        v = (v << 8) | x
    return v


def reply_field(path):
    #a reply spacewire address as the command's reply address field, padded
    #with leading zeros to 0, 4, 8 or 12 bytes
    path = list(path)
    if len(path) > 12:
        raise ValueError("reply address over 12 bytes")
    return [0] * (-len(path) % 4) + path


def reply_path(field):
    #5.1.6: leading zeros dropped, all zeros a single zero
    field = list(field)
    if not field:
        return []
    k = 0
    while k < len(field) and field[k] == 0:
        k += 1
    return field[k:] or [0]


def command(tla, code, ila, tid, addr, length, data=None, key=0, ext=0, reply_to=(),
            path=()):
    #code is the 4 bit command field. data and the mask after it for a
    #write or rmw, with the data crc; none for a read. path is the target
    #spacewire address, outside the header crc
    ra = reply_field(reply_to)
    h = [tla, PROTOCOL, CMD | (code << 2) | (len(ra) // 4), key] + ra
    h += [ila] + _be(tid, 2) + [ext] + _be(addr, 4) + _be(length, 3)
    out = list(path) + h + [crc8(h)]
    if data is not None:
        out += list(data) + [crc8(data)]
    return bytes(out)


def write_cmd(tla, ila, tid, addr, data, verify=True, reply=True, inc=True, **kw):
    code = (WRITE | VERIFY * verify | REPLY * reply | INC * inc) >> 2
    return command(tla, code, ila, tid, addr, len(data), bytes(data), **kw)


def read_cmd(tla, ila, tid, addr, n, inc=True, **kw):
    return command(tla, (REPLY | INC * inc) >> 2, ila, tid, addr, n, **kw)


def rmw_cmd(tla, ila, tid, addr, data, mask, **kw):
    if len(data) != len(mask):
        raise ValueError("data and mask differ in length")
    return command(tla, RMW >> 2, ila, tid, addr, 2 * len(data), bytes(data) + bytes(mask), **kw)


def header_len(instr):
    return 16 + 4 * (instr & 3)


def parse_command(pkt):
    #the header of a command from its target logical address, or None when
    #short. crc_ok says whether its header crc checks
    if len(pkt) < 3 or len(pkt) < header_len(pkt[2]):
        return None
    instr = pkt[2]
    n = header_len(instr)
    ra = pkt[4:n - 12]
    t = pkt[n - 12:n]
    return {"tla": pkt[0], "pid": pkt[1], "instr": instr, "type": instr >> 6,
            "code": (instr >> 2) & 15, "key": pkt[3], "reply_to": reply_path(ra),
            "ila": t[0], "tid": _int(t[1:3]), "ext": t[3], "addr": _int(t[4:8]),
            "length": _int(t[8:11]), "crc_ok": crc8(pkt[:n]) == 0, "hlen": n}


def reply(c, status, data=None):
    #the reply to a parsed command: a write's has no data, a read's and an
    #rmw's carry what was read
    h = [c["ila"], PROTOCOL, c["instr"] & 0x3F, status, c["tla"]] + _be(c["tid"], 2)
    if c["code"] & (WRITE >> 2):
        return bytes(c["reply_to"] + h + [crc8(h)])
    data = bytes(data or b"")
    h += [0] + _be(len(data), 3)
    return bytes(c["reply_to"] + h + [crc8(h)] + list(data) + [crc8(data)])


class RmapError(Exception):
    pass


def parse_reply(pkt):
    #a reply from its initiator logical address on. raises on a bad header,
    #crc or length; the status is the target's
    if len(pkt) < 8 or pkt[1] != PROTOCOL:
        raise RmapError("not an rmap reply")
    instr = pkt[2]
    if instr >> 6 != 0:
        raise RmapError("not a reply")
    r = {"ila": pkt[0], "instr": instr, "code": (instr >> 2) & 15, "status": pkt[3],
         "tla": pkt[4], "tid": _int(pkt[5:7]), "data": None}
    if r["code"] & (WRITE >> 2):
        if crc8(pkt[:8]) != 0:
            raise RmapError("header crc")
        if len(pkt) != 8:
            raise RmapError("write reply length")
        return r
    if len(pkt) < 12 or crc8(pkt[:12]) != 0:
        raise RmapError("header crc")
    n = _int(pkt[8:11])
    if len(pkt) != 12 + n + 1:
        raise RmapError("read reply length")
    if crc8(pkt[12:]) != 0:
        raise RmapError("data crc")
    r["data"] = bytes(pkt[12:12 + n])
    return r


class Target:
    #an rmap target over a memory: one logical address, one key, a window
    #of 40 bit addresses. errors keeps the error information the standard
    #asks a target to gather, as (what, transaction id or None)
    def __init__(self, logical=DEFAULT_LA, key=0x00, base=0, size=4096, verify_buffer=256):
        self.logical, self.key = logical, key
        self.base, self.mem = base, bytearray(size)
        self.verify_buffer = verify_buffer
        self.errors = []

    def _span(self, c, n):
        a = (c["ext"] << 32) | c["addr"]
        if a < self.base or a + (n if c["code"] & (INC >> 2) else 1) > self.base + len(self.mem):
            return None
        return a - self.base

    def _put(self, at, data, inc):
        for i, b in enumerate(data):
            self.mem[at + i * inc] = b

    def _get(self, at, n, inc):
        return bytes(self.mem[at + i * inc] for i in range(n))

    def handle(self, pkt, end="eop"):
        #one packet in, the reply out or None
        c = parse_command(pkt)
        if c is None:
            if len(pkt) >= 2 and pkt[1] == PROTOCOL:
                self.errors.append(("early eop" if end == "eop" else "eep", None))
            return None
        if c["pid"] != PROTOCOL:
            return None
        if not c["crc_ok"]:
            self.errors.append(("header crc", None))
            return None
        rest = pkt[c["hlen"]:]
        if end == "eep" and not rest:
            self.errors.append(("eep", c["tid"]))
            return None
        if c["type"] != 1:
            if c["type"] != 0:
                self.errors.append(("unused packet type", c["tid"]))
            return None
        st, data = self._run(c, rest, end)
        if st:
            self.errors.append((STATUS[st], c["tid"]))
        return reply(c, st, data) if c["code"] & (REPLY >> 2) else None

    def _run(self, c, rest, end):
        code, n = c["code"], c["length"]
        inc = int(bool(code & (INC >> 2)))
        if code in UNUSED:
            return UNUSED_CODE, None
        if c["key"] != self.key:
            return BAD_KEY, None
        if c["tla"] != self.logical:
            return BAD_LOGICAL, None
        if code & (WRITE >> 2):
            at = self._span(c, n)
            if at is None:
                return NOT_AUTHORISED, None
            if code & (VERIFY >> 2):
                if n > self.verify_buffer:
                    return VERIFY_OVERRUN, None
                st = self._check(rest, n, end)
                if st == OK:
                    self._put(at, rest[:n], inc)
                return st, None
            #unverified: what arrives is written, errors after
            self._put(at, rest[:n], inc)
            return self._check(rest, n, end), None
        if code == RMW >> 2:
            if n not in (0, 2, 4, 6, 8):
                return RMW_LENGTH, None
            at = self._span(c, n // 2)
            if at is None:
                return NOT_AUTHORISED, None
            st = self._check(rest, n, end)
            if st:
                return st, None
            old = self._get(at, n // 2, 1)
            new = bytes((d & m) | (o & ~m & 0xFF) for d, m, o in
                        zip(rest[:n // 2], rest[n // 2:n], old))
            self._put(at, new, 1)
            return OK, old
        if rest:
            return TOO_MUCH, None
        at = self._span(c, n)
        if at is None:
            return NOT_AUTHORISED, None
        return OK, self._get(at, n, inc)

    def _check(self, rest, n, end):
        if end == "eep":
            return EEP
        if len(rest) < n + 1:
            return EARLY_EOP
        if len(rest) > n + 1:
            return TOO_MUCH
        return OK if crc8(rest) == 0 else BAD_DATA_CRC


class Initiator:
    #builds commands with fresh transaction ids and matches the replies.
    #done maps a transaction id to its parsed reply
    def __init__(self, ila=DEFAULT_LA, tla=DEFAULT_LA, key=0x00, reply_to=()):
        self.ila, self.tla, self.key, self.reply_to = ila, tla, key, tuple(reply_to)
        self.tid = 0
        self.pending = {}
        self.done = {}
        self.errors = []

    def _cmd(self, build, kind, *a, **kw):
        tid = self.tid
        self.tid = (self.tid + 1) & 0xFFFF
        kw.setdefault("key", self.key)
        kw.setdefault("reply_to", self.reply_to)
        tla = kw.pop("tla", self.tla)
        pkt = build(tla, self.ila, tid, *a, **kw)
        self.pending[tid] = kind
        return tid, pkt

    def write(self, addr, data, **kw):
        return self._cmd(write_cmd, "write", addr, data, **kw)

    def read(self, addr, n, **kw):
        return self._cmd(read_cmd, "read", addr, n, **kw)

    def rmw(self, addr, data, mask, **kw):
        return self._cmd(rmw_cmd, "rmw", addr, data, mask, **kw)

    def take(self, pkt, end="eop"):
        #a packet from the target: the reply, or None when it was dropped
        if end != "eop":
            self.errors.append("eep")
            return None
        try:
            r = parse_reply(pkt)
        except RmapError as e:
            self.errors.append(str(e))
            return None
        if r["ila"] != self.ila or r["tid"] not in self.pending:
            self.errors.append("unexpected reply")
            return None
        del self.pending[r["tid"]]
        self.done[r["tid"]] = r
        return r


def chars(pkt, end="eop"):
    #a packet as the link's n-chars
    return list(pkt) + [end]


class Packets:
    #n-chars from a link back into packets: (bytes, "eop" or "eep"). time
    #codes are not part of any packet and are dropped
    def __init__(self):
        self.buf = []
        self.out = []

    def feed(self, cs):
        for c in cs:
            if c in ("eop", "eep"):
                self.out.append((bytes(self.buf), c))
                self.buf = []
            elif isinstance(c, int):
                self.buf.append(c)
