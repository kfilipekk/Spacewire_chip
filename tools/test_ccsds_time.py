#host/ccsds_time.py against bytes worked by hand from the field layouts in
#ccsds 301.0-b-4, 3.2 (cuc) and 3.3 (cds), and a stamp of the model's
#turned into a cds time with picoseconds and back

import datetime
import os
import sys

import pytest

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
from ccsds_time import cds_decode, cds_encode, cds_from_ps, cds_to_ps, cuc_decode, cuc_encode  # noqa: E402

#days from the 1958 january 1 epoch to 2000 january 1: 42 years, ten of
#them leap (1960 to 1996)
Y2000 = 42 * 365 + 10


def test_epoch_days():
    assert Y2000 == 15340 == 0x3BEC
    assert (datetime.date(2000, 1, 1) - datetime.date(1958, 1, 1)).days == Y2000


@pytest.mark.parametrize("args,kw,want", [
    #level 1, 4 coarse and 2 fine: p-field 0 001 11 10. 10^9 s and a half
    ((1000000000, 0.5), {}, "1e 3b9aca00 8000"),
    #level 2, 4 and 3: 0 010 11 11, 2^-24 s the least step
    ((0x01020304, 1), {"fine": 3, "level": 2}, "2f 01020304 000001"),
    #one coarse octet and no fine: 0 001 00 00
    ((0xFF,), {"coarse": 1, "fine": 0}, "10 ff"),
    #5 coarse and 4 fine need the second octet: 1 001 11 11, then 0 01 001 00
    ((1 << 32, 0.25), {"coarse": 5, "fine": 4}, "9f 24 0100000000 40000000"),
    #a fraction that rounds up to the next second
    ((7, 1 - 2 ** -20), {}, "1e 00000008 0000"),
])
def test_cuc(args, kw, want):
    b = cuc_encode(*args, **kw)
    assert b.hex() == want.replace(" ", "")
    s, f, n, level = cuc_decode(b)
    if not want.startswith("1e 00000008"):
        frac = args[1] if len(args) > 1 else 0
        assert s == args[0] and level == kw.get("level", 1)
        assert f == (frac if isinstance(frac, int) else round(frac * (1 << (8 * n))))


@pytest.mark.parametrize("args,kw,want", [
    #p-field 0 100 0 0 10: level 1, 16 bit day, picoseconds. 2000 january 1
    #12:00:00 and 123456789 ps: 43200000 ms of the day
    ((Y2000, 43200000, 123456789), {}, "42 3bec 02932e00 075bcd15"),
    #0 100 0 0 01, microseconds: day 1, 1 ms and 999 us
    ((1, 1, 999), {"res": 1}, "41 0001 00000001 03e7"),
    #0 100 0 0 00, no submillisecond field
    ((0, 0), {"res": 0}, "40 0000 00000000"),
    #0 100 1 1 10, level 2 and a 24 bit day
    ((0x123456, 86399999, 999999999), {"day24": True, "level": 2}, "4e 123456 05265bff 3b9ac9ff"),
    #a day with a leap second runs to 86400999 ms
    ((Y2000, 86400500, 0), {}, "42 3bec 05265df4 00000000"),
])
def test_cds(args, kw, want):
    b = cds_encode(*args, **kw)
    assert b.hex() == want.replace(" ", "")
    day, ms, sub, res, level = cds_decode(b)
    assert (day, ms) == args[:2] and sub == (args[2] if len(args) > 2 else 0)
    assert res == kw.get("res", 2) and level == kw.get("level", 1)


def test_cds_out_of_range():
    for bad in [dict(day=1 << 16, ms=0), dict(day=0, ms=86401000), dict(day=0, ms=0, sub=10 ** 9)]:
        with pytest.raises(AssertionError):
            cds_encode(**bad)
    with pytest.raises(AssertionError):
        cds_decode(bytes([0x43, 0, 0, 0, 0, 0, 0]))   #11: reserved


def test_a_stamp_as_cds():
    #the master's second the slave puts on its tick, test_spw_timecode.py:
    #a whole second from the epoch and a stamp's fraction of a 60 mhz clock,
    #to the picosecond, there and back
    sec = (Y2000 * 86400 + 43200) * 10 ** 12
    stamp = 37 * 256 + 101                 #24.8 clocks after the second
    ps = sec + (stamp * 10 ** 12) // (60_000_000 * 256)
    assert ps - sec == 623242              #9573 / 256 clocks of 16666.67 ps
    b = cds_from_ps(ps)
    assert b.hex() == "423bec02932e00" + "0009828a"
    assert cds_to_ps(b) == ps
