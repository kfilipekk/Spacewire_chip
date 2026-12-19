#v3.3: the host port's write count (0x8007) on the model, and write_checked
#in host/pemu.py against a port that drops frames as the host port can

import os
import sys

import pytest

sys.path.insert(0, os.path.dirname(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
import pemu  # noqa: E402
from iss import Chip  # noqa: E402


def test_model_rev_cap_and_count():
    c = Chip()
    assert c.host_read(0x8002) == 0x0330
    assert c.host_read(0x8003) == 0x3FFF
    assert c.host_read(0x8007) == 0
    for k in range(300):
        c.host_write(0x8010, k)
    assert c.host_read(0x8007) == 300 & 0xFF


class Port:
    #the count as the rtl keeps it: every word of a write frame once, none of
    #a frame that is dropped (cut short, or its bit count upset)
    def __init__(self, drop=()):
        self.cnt, self.n, self.drop = 0, 0, set(drop)

    def xfer(self, f):
        self.n += 1
        if f[0] & 0x80:
            out = bytearray(len(f))
            if (f[1] << 8) | f[2] == pemu.WR_CNT:
                out[5] = self.cnt
            return bytes(out)
        if self.n not in self.drop:
            self.cnt = (self.cnt + (len(f) - 3) // 2) & 0xFF
        return bytes(len(f))


def test_write_checked_passes_when_every_word_lands():
    p = pemu.Pemu(Port().xfer)
    p.write_checked(0x8001, [1, 2, 3])
    p.write_checked(0x8001, list(range(300)))   #the count wraps, the check does too
    assert p.write_count() == 303 & 0xFF


def test_write_checked_sees_a_dropped_frame():
    #frame 2 is the write, between the two reads of the count
    p = pemu.Pemu(Port(drop={2}).xfer)
    with pytest.raises(IOError, match="took 0"):
        p.write_checked(0x8001, [0xBEEF])
