#host/flight_recorder.py: packet bytes worked by hand from ccsds 133.0-b-2
#and the layout in the module header, round trips, crc and sequence wrap,
#and a 100 tick scenario with fault, log and capacitance changes

import os
import struct
import sys

import pytest

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
from flight_recorder import (EV_APID, HK_APID, FlightRecorder, crc16,  # noqa: E402
                             event_payload, housekeeping_payload, packet, parse)


def test_crc_check_value():
    #crc-16/ccitt-false check value over the ascii digits 123456789 is 0x29b1
    assert crc16(b"123456789") == 0x29B1


def test_packet_bytes_hand_worked():
    #packet(apid=0x123, seq=0x2a5, t_seconds=1000000000, t_frac=0x8000,
    #payload=de ad):
    #primary header word 0: version 0, type 0, sec hdr 1, apid 0x123
    #  0 0 1 00100100011 = 0b0000100100100011 = 0x0923 -> 09 23
    #word 1: seq flags 11, seq 0x2a5 -> 0b11 001010100101 = 0xc2a5 -> c2 a5
    #word 2: data length = 6 sec + 2 payload + 2 crc - 1 = 9 -> 00 09
    #secondary header: 1e is the stripped cuc p-field (0 001 11 10), then
    #  1000000000 = 0x3b9aca00 and fine 0x8000 -> 3b 9a ca 00 80 00
    #payload: de ad
    #crc from 0xffff over the 14 bytes, register after each byte:
    #  09 -> 70d9, 23 -> b396, c2 -> f8b6, a5 -> 3d58, 00 -> bffe,
    #  09 -> 391d, 3b -> 3d42, 9a -> 870d, ca -> 9469, 00 -> aa3d,
    #  80 -> b828, 00 -> 0ed3, de -> 187d, ad -> 8a7e -> 8a 7e
    want = bytes.fromhex("0923c2a500093b9aca008000dead8a7e")
    assert packet(0x123, 0x2A5, 1000000000, 0x8000, b"\xde\xad") == want


def test_parse_round_trip():
    p = packet(0x123, 0x2A5, 1000000000, 0x8000, b"\xde\xad")
    r = parse(p)
    assert r["version"] == 0 and r["type"] == 0 and r["sec_hdr"] == 1
    assert r["apid"] == 0x123 and r["seq"] == 0x2A5 and r["seq_flags"] == 3
    assert r["t_seconds"] == 1000000000 and r["t_frac"] == 0x8000
    assert r["payload"] == b"\xde\xad"
    assert r["length"] == len(p) - 7
    #an empty payload also round trips
    q = packet(0x100, 0, 5, 0, b"")
    r2 = parse(q)
    assert r2["payload"] == b"" and r2["t_seconds"] == 5 and r2["t_frac"] == 0


def test_corrupted_byte_fails_crc():
    p = bytearray(packet(0x123, 0x2A5, 1000000000, 0x8000, b"\xde\xad"))
    p[8] ^= 0x01
    with pytest.raises(ValueError, match="crc"):
        parse(bytes(p))
    #a cut or extended packet fails the length check
    good = packet(0x100, 0, 5, 0, b"\x01")
    with pytest.raises(ValueError, match="length"):
        parse(good[:-1])
    with pytest.raises(ValueError, match="length"):
        parse(good + b"\x00")


def test_sequence_wrap():
    #housekeeping every tick: sequence counts are 14 bit and wrap per apid
    fr = FlightRecorder({}, period=0)
    seqs = []
    for i in range((1 << 14) + 2):
        for p in fr.tick(i):
            r = parse(p)
            assert r["apid"] == HK_APID
            seqs.append(r["seq"])
    assert seqs == list(range(1 << 14)) + [0, 1]
    #the event apid counts on its own
    ev = FlightRecorder({"ev": lambda: {"events": [{"kind": "nack", "time": 9}]}},
                        period=1000)
    got = ev.tick(0)
    assert [parse(p)["apid"] for p in got] == [EV_APID, HK_APID]
    assert parse(got[0])["seq"] == 0 and parse(got[1])["seq"] == 0


def test_not_measured():
    #missing fields go out as all bits one
    v = struct.unpack(">BBHHBBHHhHHi", housekeeping_payload({}))
    assert v == (0xFF, 0xFF, 0xFFFF, 0xFFFF, 0xFF, 0xFF,
                 0xFFFF, 0xFFFF, -32768, 0xFFFF, 0xFFFF, -(1 << 31))


def test_scenario():
    #100 ticks, period 10 s: housekeeping at t = 0, 10, ..., 90. changes:
    #t=20 upset count step 0 -> 1, t=35 engine 1 off the vote, t=50 i2c
    #lockup, t=60 recovery, t=75 capacitance 40 -> 45 pf with a Trend step
    base = dict(tmr_mode=1, engines_off=0, upset_count=0, spi_crc_rejects=0,
                wdt_fired=0, wdt_safe=0, i2c_cap_pf=40.0, i2c_rise_ns=120,
                spw_skew_ps=-250, spw_disconnect_ns=830, spw_rate_kbps=4000,
                time_offset_ps=-123456)
    log = []
    seen = {}

    def hk_source():
        n = seen["n"]
        d = dict(base)
        d["chip_time"] = 0x1000000000 + n
        if n >= 20:
            d["upset_count"] = 1
        if n >= 35:
            d["engines_off"] = 0b010
        if n >= 75:
            d["i2c_cap_pf"] = 45.0
        if n == 50:
            log.append({"kind": "lockup", "time": 0x010203040506})
        if n == 60:
            log.append({"kind": "recovery", "time": 0x010203040507})
        if n == 75:
            log.append({"kind": "step", "time": 0x010203040508})
        d["events"] = list(log)
        return d

    fr = FlightRecorder({"hk": hk_source}, period=10)
    events, houses, at_tick = [], [], {}
    for n in range(100):
        seen["n"] = n
        for p in fr.tick(n):
            r = parse(p)
            if r["apid"] == EV_APID:
                eid, sev = struct.unpack(">HB", r["payload"][:3])
                events.append((eid, sev, r["payload"][3:], r["seq"], r["t_seconds"]))
            else:
                assert r["apid"] == HK_APID
                houses.append(n)
                at_tick[n] = struct.unpack(">BBHHBBHHhHHi", r["payload"])
                assert r["t_seconds"] == n
                assert r["seq"] == len(houses) - 1
    def ebytes(t):
        return t.to_bytes(6, "big")
    want = [
        (0x0002, 2, ebytes(0x1000000000 + 20), 0, 20),   #upset step
        (0x0001, 1, ebytes(0x1000000000 + 35), 1, 35),   #engine off vote
        (0x0101, 3, ebytes(0x010203040506), 2, 50),      #i2c lockup
        (0x0102, 2, ebytes(0x010203040507), 3, 60),      #i2c recovery
        (0x0105, 2, ebytes(0x010203040508), 4, 75),      #cap step from trend
    ]
    assert events == want
    assert houses == list(range(0, 100, 10))
    for n in houses:
        cap = 45.0 if n >= 75 else 40.0
        assert at_tick[n] == (1, 0b010 if n >= 35 else 0,
                              1 if n >= 20 else 0, 0, 0, 0,
                              int(round(cap * 100)), 120, -250, 830, 4000, -123456)


def test_event_payload_alias():
    #the i2c doctor log kind 'step' maps to the capacitance step event
    assert event_payload("step", None, 0x010203040506) == \
        event_payload("cap_step", "medium", 0x010203040506)
