#held out protocol miller_tx on the model, checked by sigrok's miller decoder

import os
import sys
from functools import lru_cache

import pytest

sys.path.insert(0, os.path.dirname(__file__))
from iss import Chip  # noqa: E402
from pasm import assemble  # noqa: E402
from sigrok_check import decode, flip, have_sigrok, spec, trace_to_vcd  # noqa: E402

if not have_sigrok():
    pytest.skip("no sigrok-cli", allow_module_level=True)

CLK_HZ = 60_000_000
PIN = 4


def prog_src():
    p = os.path.join(os.path.dirname(__file__), "..", "programs", "miller_tx.pasm")
    return open(p).read()


def pack_frame(bits):
    #nbits followed by 32 bit words, lsb first
    words = [len(bits)]
    for k in range(0, len(bits), 32):
        chunk = bits[k:k + 32]
        words.append(sum((b & 1) << i for i, b in enumerate(chunk)))
    return words


def int_bits(val, n):
    return [(val >> i) & 1 for i in range(n)]


def bytes_bits(data):
    return [(b >> i) & 1 for b in data for i in range(8)]


def nco_for_baud(baud):
    return round((1 << 32) * 2 * baud / CLK_HZ)


def run_miller(frames, baud, words=None):
    #frames: list of bit lists. runs miller_tx on engine 0 and returns trace
    prog = assemble(prog_src())
    chip = Chip()
    chip.load(0, prog.words if words is None else words)
    cfg = prog.config()
    cfg.update(out_base=PIN, nco_inc=nco_for_baud(baud))
    chip.config(0, **cfg)
    chip.dirs |= 1 << PIN
    chip.start(0)
    feed = []
    for bits in frames:
        feed.extend(pack_frame(bits))
    half_bit = CLK_HZ / (2 * baud)
    #each frame: start 0 + data + stop 0 + 3 idle bit cells, plus trailing margin
    total_bits = sum(len(f) + 5 for f in frames) + 6
    clocks = int(total_bits * 2 * half_bit) + 100
    for _ in range(clocks):
        if feed and chip.push_tx(0, feed[0]):
            feed.pop(0)
        chip.step()
    assert not feed, f"unfed words left: {len(feed)}"
    return tuple(chip.trace)


def sigrok_miller(tmp_path, name, trace, baud):
    vcd = trace_to_vcd(trace, {"data": PIN}, str(tmp_path / f"{name}.vcd"))
    dec = spec("miller", data="data", baudrate=round(baud), edge="either")
    ann = decode(vcd, dec, "miller=bit:bitstring")
    bitstrings = [text for row, text, _, _ in ann if row == "Bitstring"]
    return bitstrings, ann


def want_bitstring(bits):
    #sigrok formats start 0 + data + stop 0 in groups of 4 with trailing space on /4
    full = [0] + list(bits) + [0]
    s = ""
    for i, b in enumerate(full, 1):
        s += str(b)
        if i % 4 == 0:
            s += " "
    return s


def edge_clocks(trace, pin=PIN):
    return [n for n in range(1, len(trace))
            if ((trace[n] >> pin) & 1) != ((trace[n - 1] >> pin) & 1)]


#realistic multi-frame scenarios covering all bit pairs, runs, word boundaries
FRAMES_106K = (
    int_bits(0x26, 7),                       #7 bit short frame (iso 14443a reqa)
    int_bits(0xA500, 16),                    #consecutive 0s, 01, 10, 11
    bytes_bits(b"\x55\x00\xff\x81\x3c"),     #40 bit multi-word frame
    int_bits(0x81, 8),                       #ends with 1 (edge-less stop 0)
)

FRAMES_FAST = (
    [0],                                     #single 0 bit
    [1],                                     #single 1 bit
    int_bits(0xA55A00FF, 32),                #exact 32 bit word boundary
    bytes_bits(b"\xef\xbe\xad\xde\xaa\x55\xff\x00"),  #64 bit two-word frame
)


@lru_cache(None)
def trace_106k():
    return run_miller(FRAMES_106K, 106_000)


def test_miller_tx_106k_sigrok(tmp_path):
    bitstrings, ann = sigrok_miller(tmp_path, "m106k", trace_106k(), 106_000)
    assert "ERROR" not in bitstrings, ann
    assert bitstrings == [want_bitstring(f) for f in FRAMES_106K]


@pytest.mark.parametrize("baud", [1_000_000, 3_750_000])
def test_miller_tx_high_rates(tmp_path, baud):
    trace = run_miller(FRAMES_FAST, baud)
    bitstrings, ann = sigrok_miller(tmp_path, f"m{baud}", trace, baud)
    assert "ERROR" not in bitstrings, ann
    assert bitstrings == [want_bitstring(f) for f in FRAMES_FAST]
    #at 3.75 mbaud (exact 8 clocks/half-bit), every intra-frame edge delta
    #must be exactly 16, 24 or 32 clocks with zero jitter
    if baud == 3_750_000:
        es = edge_clocks(trace)
        intra = [b - a for a, b in zip(es, es[1:]) if b - a < 48]
        assert set(intra) == {16, 24, 32}, set(intra)


def test_miller_tx_broken_trace(tmp_path):
    #invert one half-bit cell inside the first frame so sigrok sees a wrong
    #edge interval and disagrees with the sent bitstrings
    trace = trace_106k()
    es = edge_clocks(trace)
    half_bit = round(CLK_HZ / (2 * 106_000))
    bad = flip(trace, PIN, es[0] + half_bit, es[0] + 2 * half_bit)
    got, _ = sigrok_miller(tmp_path, "flip", bad, 106_000)
    assert got != [want_bitstring(f) for f in FRAMES_106K]


def test_miller_tx_broken_program(tmp_path):
    #replace the 0-after-0 branch word with nop so consecutive zeros lose their edge
    prog = assemble(prog_src())
    words = list(prog.words)
    words[prog.labels["zero"]] = assemble("nop").words[0]
    trace = run_miller(FRAMES_106K, 106_000, words=words)
    got, _ = sigrok_miller(tmp_path, "prog", trace, 106_000)
    assert got != [want_bitstring(f) for f in FRAMES_106K]
