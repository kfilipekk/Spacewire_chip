#dcf77_tx on the model, decoded by sigrok's dcf77 decoder. scaling: one
#model clock is treated as 1 ms, so the 20 ms nco tick is 20 clocks and
#nco_inc = round(2^32 * 50 / 1000). vcd timescale is 1 us (1000 us a clock).
#the 60 mhz nco setting is checked on the model in its own test.

import os
import sys
from functools import lru_cache

import pytest

sys.path.insert(0, os.path.dirname(__file__))
from iss import Chip  # noqa: E402
from pasm import assemble  # noqa: E402
from sigrok_check import have_sigrok, spec, texts, trace_to_vcd  # noqa: E402

if not have_sigrok():
    pytest.skip("no sigrok-cli", allow_module_level=True)

HERE = os.path.dirname(__file__)
PIN = 4
TICKS = 50
CLOCK_PS = 1e9
SCALED_INC = round((1 << 32) * TICKS / 1000)
NCO_60 = round((1 << 32) * TICKS / 60e6)
RUN_SECONDS = 119
RUN_CLOCKS = RUN_SECONDS * 1000

DEC = spec("dcf77", data="data")
PINS = {"data": PIN}


def src():
    return open(os.path.join(HERE, "..", "programs", "dcf77_tx.pasm")).read()


def dcf77_word(minute, hour, day, weekday, month, year, special=0):
    b = [0] * 59

    def put(lo, n, v):
        for i in range(n):
            b[lo + i] = (v >> i) & 1

    for i in range(14):
        b[1 + i] = (special >> i) & 1
    b[20] = 1
    put(21, 4, minute % 10)
    put(25, 3, minute // 10)
    b[28] = sum(b[21:28]) & 1
    put(29, 4, hour % 10)
    put(33, 2, hour // 10)
    b[35] = sum(b[29:35]) & 1
    put(36, 4, day % 10)
    put(40, 2, day // 10)
    put(42, 3, weekday)
    put(45, 4, month % 10)
    put(49, 1, month // 10)
    put(50, 4, year % 10)
    put(54, 4, year // 10)
    b[58] = sum(b[36:58]) & 1
    return sum(v << i for i, v in enumerate(b))


def split(word):
    return [word & 0xFFFFFFFF, word >> 32]


def run(src_text, words, clocks):
    prog = assemble(src_text)
    chip = Chip()
    chip.load(0, prog.words)
    c = prog.config()
    c.update(side_base=PIN, out_right=True, pull_thresh=32, nco_inc=SCALED_INC)
    chip.config(0, **c)
    chip.dirs |= 1 << PIN
    chip.start(0)
    q = list(words)
    for _ in range(clocks):
        if q and chip.push_tx(0, q[0]):
            q.pop(0)
        chip.step()
    assert not q, "program took all host words"
    return tuple(chip.trace)


MIN_A = dcf77_word(44, 23, 18, 5, 12, 26)
MIN_B = dcf77_word(45, 23, 18, 5, 12, 26)
WORDS = split(MIN_A) + split(MIN_B)


@lru_cache(None)
def good_trace():
    return run(src(), WORDS, RUN_CLOCKS)


def dcf77_fields(path):
    return texts(path, DEC, "dcf77=fields")


def dcf77_bits(path):
    out = []
    for t in texts(path, DEC, "dcf77=bits"):
        if t.startswith("Bit "):
            out.append(int(t.split(": ")[1]))
    return out


WANT_FIELDS = [
    "Start of minute (always 0)",
    "Special bits: 00000000000000",
    "Call bit: not set",
    "Summer time announcement: not active",
    "CEST: not in effect",
    "CET: not in effect",
    "Leap second announcement: not active",
    "Start of encoded time (always 1)",
    "Minutes: 45",
    "Minute parity: OK",
    "Hours: 23",
    "Hour parity: OK",
    "Day: 18",
    "Day of week: 5 (Friday)",
    "Month: 12 (December)",
    "Year: 26",
    "Date parity: OK",
]


def test_dcf77_tx(tmp_path):
    assert len(assemble(src()).words) == 23
    vcd = trace_to_vcd(good_trace(), PINS, str(tmp_path / "dcf77.vcd"),
                       clock_ps=CLOCK_PS, unit="us")
    assert dcf77_fields(vcd) == WANT_FIELDS
    assert dcf77_bits(vcd) == [(MIN_B >> k) & 1 for k in range(59)]
    assert texts(vcd, DEC, "dcf77=warnings") == []


def test_dcf77_tx_broken(tmp_path):
    #one program word changed: the 1 bit pulse is set to 100 ms
    broken = src().replace("set x, 9", "set x, 4", 1)
    assert broken != src()
    trace = run(broken, WORDS, RUN_CLOCKS)
    vcd = trace_to_vcd(trace, PINS, str(tmp_path / "broken.vcd"),
                       clock_ps=CLOCK_PS, unit="us")
    fields = dcf77_fields(vcd)
    assert fields != WANT_FIELDS
    assert "Minutes: 45" not in fields
    assert dcf77_bits(vcd) != [(MIN_B >> k) & 1 for k in range(59)]


def test_nco_60mhz_tick_period():
    prog = assemble("""
.wrap_target
    wait tick
    mov isr, tb
    push
.wrap
""")
    chip = Chip()
    chip.load(0, prog.words)
    c = prog.config()
    c.update(nco_inc=NCO_60)
    chip.config(0, **c)
    chip.start(0)
    chip.eng[0].nco = (1 << 32) - NCO_60
    while len(chip.eng[0].rx) < 2:
        chip.step()
    a, b = chip.pop_rx(0), chip.pop_rx(0)
    period = ((b - a) & 0xFFFFFFFF) / 256
    want = (1 << 32) / NCO_60
    assert abs(period - want) < 2, period
    ms = period / 60e6 * 1000
    assert abs(ms - 20) < 0.01, ms
