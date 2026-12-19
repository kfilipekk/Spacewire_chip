#bus flight recorder: turns host measurements into ccsds 133.0-b-2 space
#packets for a cubesat to store and downlink unchanged. runs under cpython
#and micropython, standard library only.
#
#packet: 6 byte primary header, then a secondary header with a cuc time from
#host/ccsds_time.py (4 coarse and 2 fine octets, no p-field), the payload,
#and a crc-16/ccitt-false field (poly 0x1021, init 0xffff) over header,
#secondary header and payload. primary header: version 0, type 0 (telemetry),
#secondary header flag 1, 11 bit apid, sequence flags 0b11, 14 bit sequence
#count per apid, packet data length = bytes after the primary header - 1.
#
#apids: 0x100 housekeeping, 0x101 events.
#
#housekeeping payload, 22 bytes, big endian ('>BBHHBBHHhHHi'):
#  off size type field
#  0   1    u8   tmr mode
#  1   1    u8   engines off the vote, bit e for engine e
#  2   2    u16  upset count
#  4   2    u16  spi crc rejects
#  6   1    u8   watchdog fired
#  7   1    u8   watchdog safe
#  8   2    u16  i2c bus capacitance, pf x 100
#  10  2    u16  i2c rise time, ns
#  12  2    i16  spacewire skew, ps
#  14  2    u16  spacewire disconnect, ns
#  16  2    u16  spacewire rate, kbit/s
#  18  4    i32  time code offset, ps
#not measured: a missing or None source value goes out as all bits one,
#0xff for u8 fields, 0xffff for u16 fields; a signed field takes its most
#negative value, -32768 for i16 and -2^31 for i32, since -1 is a real reading
#
#event payload, 9 bytes, big endian: event id u16 ('>H'), severity u8,
#48 bit chip time u48 (6 bytes, big endian). severity: 0 info, 1 low,
#2 medium, 3 high.
#event ids:
#  0x0001 engine_off  low     new engine off the vote
#  0x0002 upset_step  medium  upset count changed
#  0x0003 crc_step    low     spi crc reject count changed
#  0x0004 watchdog    high    watchdog fired
#  0x0101 lockup      high    i2c line held (log kinds held, scl held)
#  0x0102 recovery    medium  i2c bus cleared (log kind clear)
#  0x0103 stretch     low     i2c clock stretched
#  0x0104 nack        low     i2c address not acked
#  0x0105 cap_step    medium  i2c capacitance step (log kind step)
#
#sources: a dict (or list) of callables, each returning a dict. tick merges
#the dicts; hk fields use the names in the table above plus i2c_cap_pf in pf
#(encoded x100), and chip_time (48 bit) for derived event times. an optional
#'events' value is a list of dicts kind, time (chip time), severity. the
#recorder keeps the count it has already sent, so a growing log list works.
#every tick emits fault change events, then source events, then housekeeping
#on its period. sequence counts are per apid and wrap at 2^14.

import struct

from ccsds_time import cuc_decode, cuc_encode

HK_APID, EV_APID = 0x100, 0x101
HK_FMT = ">BBHHBBHHhHHi"
NOT_MEASURED_U = 0xFFFF
NOT_MEASURED_S16, NOT_MEASURED_S32 = -(1 << 15), -(1 << 31)
SEVERITY = {"info": 0, "low": 1, "medium": 2, "high": 3}
EVENTS = {
    "engine_off": (0x0001, "low"),
    "upset_step": (0x0002, "medium"),
    "crc_step": (0x0003, "low"),
    "watchdog": (0x0004, "high"),
    "lockup": (0x0101, "high"),
    "recovery": (0x0102, "medium"),
    "stretch": (0x0103, "low"),
    "nack": (0x0104, "low"),
    "cap_step": (0x0105, "medium"),
}
ALIAS = {"held": "lockup", "scl held": "lockup", "clear": "recovery", "step": "cap_step"}


def crc16(data):
    #crc-16/ccitt-false: poly 0x1021, init 0xffff, no reflection
    c = 0xFFFF
    for b in data:
        c ^= b << 8
        for _ in range(8):
            if c & 0x8000:
                c = ((c << 1) ^ 0x1021) & 0xFFFF
            else:
                c = (c << 1) & 0xFFFF
    return c


def packet(apid, seq, t_seconds, t_frac, payload):
    #a ccsds space packet with cuc secondary header and packet error control
    if not 0 <= apid <= 0x7FF:
        raise ValueError("apid range")
    if not 0 <= seq <= 0x3FFF:
        raise ValueError("sequence count range")
    payload = bytes(payload)
    dlen = 6 + len(payload) + 2 - 1
    if dlen > 0xFFFF:
        raise ValueError("payload too long")
    h = struct.pack(">HHH", (1 << 11) | apid, 0xC000 | seq, dlen)
    #cuc p-field stripped: 4 coarse and 2 fine octets
    sec = cuc_encode(t_seconds, t_frac, coarse=4, fine=2, level=1)
    assert len(sec) == 7
    body = h + sec[1:] + payload
    return body + struct.pack(">H", crc16(body))


def parse(b):
    #checks length and crc, returns the header, time and payload fields
    b = bytes(b)
    if len(b) < 7:
        raise ValueError("packet too short")
    w0, w1, dlen = struct.unpack(">HHH", b[:6])
    if len(b) != dlen + 7:
        raise ValueError("length")
    if crc16(b[:-2]) != struct.unpack(">H", b[-2:])[0]:
        raise ValueError("crc")
    if (w0 >> 13) & 7 or (w0 >> 12) & 1 or not ((w0 >> 11) & 1):
        raise ValueError("header fields")
    sec = b[6:12]
    #put back the fixed p-field: level 1, 4 coarse, 2 fine
    seconds, fine, _n, _level = cuc_decode(bytes([0x1E]) + sec)
    return {"version": (w0 >> 13) & 7, "type": (w0 >> 12) & 1,
            "sec_hdr": (w0 >> 11) & 1, "apid": w0 & 0x7FF,
            "seq_flags": (w1 >> 14) & 3, "seq": w1 & 0x3FFF,
            "length": dlen, "t_seconds": seconds, "t_frac": fine,
            "payload": b[12:-2]}


def housekeeping_payload(vals):
    #vals keys as in the module header table; else not measured
    def u(k, sentinel=NOT_MEASURED_U):
        v = vals.get(k)
        return sentinel if v is None else int(round(v))

    def s(k, sentinel=NOT_MEASURED_S16):
        v = vals.get(k)
        return sentinel if v is None else int(round(v))

    cap = vals.get("i2c_cap_pf")
    cap = NOT_MEASURED_U if cap is None else int(round(cap * 100))
    return struct.pack(HK_FMT, u("tmr_mode", 0xFF), u("engines_off", 0xFF),
                       u("upset_count"), u("spi_crc_rejects"),
                       u("wdt_fired", 0xFF), u("wdt_safe", 0xFF), cap,
                       u("i2c_rise_ns"), s("spw_skew_ps"), u("spw_disconnect_ns"),
                       u("spw_rate_kbps"), s("time_offset_ps", NOT_MEASURED_S32))


def event_payload(kind, severity, chip_time):
    #kind is an entry of EVENTS, an alias, or an id; severity a name or code
    if kind in ALIAS:
        kind = ALIAS[kind]
    if kind in EVENTS:
        eid, defsev = EVENTS[kind]
        sev = SEVERITY[defsev if severity is None else severity]
    else:
        eid = int(kind)
        sev = SEVERITY[severity] if isinstance(severity, str) else int(severity)
    t = int(chip_time) & 0xFFFFFFFFFFFF
    return struct.pack(">HB", eid, sev) + t.to_bytes(6, "big")


def _split_time(t):
    s = int(t)
    f = int(round((t - s) * 65536))
    if f >= 65536:
        s, f = s + 1, 0
    return s, f


class FlightRecorder:
    def __init__(self, sources, period=10.0):
        #sources: dict or list of callables returning dicts
        self.sources = list(sources.values()) if isinstance(sources, dict) else list(sources)
        self.period = period
        self.seq = {}
        self.last_hk = None
        self.prev = None
        self.seen_events = 0

    def _next_seq(self, apid):
        s = self.seq.get(apid, 0)
        self.seq[apid] = (s + 1) & 0x3FFF
        return s

    def _collect(self):
        snap = {}
        for fn in self.sources:
            d = fn()
            if d:
                snap.update(d)
        return snap

    def _emit(self, out, kind, severity, chip_time, t):
        sec, frac = _split_time(t)
        out.append(packet(EV_APID, self._next_seq(EV_APID), sec, frac,
                          event_payload(kind, severity, chip_time)))

    def tick(self, t):
        #collect sources, return the list of packets to send at time t (s)
        snap = self._collect()
        chip_time = snap.get("chip_time", 0)
        out = []
        if self.prev is not None:
            p = self.prev
            po, co = p.get("engines_off"), snap.get("engines_off")
            if po is not None and co is not None and co & ~po & 0x7:
                self._emit(out, "engine_off", None, chip_time, t)
            for k, kind in (("upset_count", "upset_step"), ("spi_crc_rejects", "crc_step")):
                a, b = p.get(k), snap.get(k)
                if a is not None and b is not None and a != b:
                    self._emit(out, kind, None, chip_time, t)
            pf, cf = p.get("wdt_fired"), snap.get("wdt_fired")
            if pf is not None and cf is not None and not pf and cf:
                self._emit(out, "watchdog", None, chip_time, t)
        evs = snap.get("events") or []
        if len(evs) < self.seen_events:
            self.seen_events = 0
        for e in evs[self.seen_events:]:
            self._emit(out, e["kind"], e.get("severity"), e.get("time", chip_time), t)
        self.seen_events = len(evs)
        if self.last_hk is None or t >= self.last_hk + self.period:
            sec, frac = _split_time(t)
            out.append(packet(HK_APID, self._next_seq(HK_APID), sec, frac,
                              housekeeping_payload(snap)))
            self.last_hk = t
        self.prev = snap
        return out
