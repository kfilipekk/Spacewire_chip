#held out protocol test for i2s_tx on the model, checked by sigrok i2s decoder

import os
import sys

import pytest

sys.path.insert(0, os.path.dirname(__file__))
from iss import Chip  # noqa: E402
from pasm import assemble  # noqa: E402
from sigrok_check import (decode, flip, have_sigrok, spec, trace_to_vcd)  # noqa: E402

if not have_sigrok():
    pytest.skip("no sigrok-cli", allow_module_level=True)

CLK_HZ = 60_000_000
PINS = dict(sck=4, ws=5, sd=6)
SAMPLES = [
    (0x1234, 0xABCD),
    (0x0000, 0xFFFF),
    (0x8000, 0x7FFF),
    (0x55AA, 0xAA55),
    (0x0001, 0x8001),
    (0xF00F, 0x0FF0),
]


def prog_src():
    path = os.path.join(os.path.dirname(__file__), "..", "programs", "i2s_tx.pasm")
    return open(path).read()


def pack(samples):
    return [((l & 0xFFFF) << 16) | (r & 0xFFFF) for l, r in samples]


def nco_for_fs(fs_hz, bits=16):
    #two nco ticks per sck period
    f_sck = fs_hz * 2 * bits
    return round((1 << 32) * 2 * f_sck / CLK_HZ)


class I2sReceiver:
    #passive philips i2s monitor checking samples, word widths and edge timing
    def __init__(self, sck, ws, sd):
        self.sck, self.ws, self.sd = sck, ws, sd
        self.prev = None
        self.oldws = 1
        self.synced = False
        self.data = 0
        self.bits = 0
        self.got = []
        self.rises = []
        self.sd_on_rise = 0
        self.ws_on_rise = 0

    def drive(self, n, pad):
        sck = (pad >> self.sck) & 1
        ws = (pad >> self.ws) & 1
        sd = (pad >> self.sd) & 1
        if self.prev is not None:
            psck, pws, psd = self.prev
            if not psck and sck:
                self.rises.append(n)
                if sd != psd:
                    self.sd_on_rise += 1
                if ws != pws:
                    self.ws_on_rise += 1
                self.data = (self.data << 1) | sd
                self.bits += 1
                if ws != self.oldws:
                    if self.synced:
                        ch = "L" if self.oldws == 0 else "R"
                        self.got.append((ch, self.data, self.bits))
                    self.synced = True
                    self.data = 0
                    self.bits = 0
                    self.oldws = ws
        self.prev = (sck, ws, sd)
        return 0, 0


def run_i2s(samples, fs_hz, src=None, gap_after=None, gap_clocks=0):
    chip = Chip()
    rx = I2sReceiver(PINS["sck"], PINS["ws"], PINS["sd"])
    chip.devices.append(rx)
    prog = assemble(prog_src() if src is None else src)
    chip.load(0, prog.words)
    cfg = prog.config()
    cfg.update(out_base=PINS["sd"], side_base=PINS["sck"],
               out_right=False, nco_inc=nco_for_fs(fs_hz))
    chip.config(0, **cfg)
    chip.out = 1 << PINS["ws"]
    chip.dirs = (1 << PINS["sck"]) | (1 << PINS["ws"]) | (1 << PINS["sd"])
    chip.start(0)
    words = pack(samples)
    clocks_per_frame = round(CLK_HZ / fs_hz)
    total = clocks_per_frame * (len(samples) + 2) + gap_clocks
    pause_left = 0
    sent = 0
    for _ in range(total):
        if pause_left > 0:
            pause_left -= 1
        elif sent < len(words):
            if chip.push_tx(0, words[sent]):
                sent += 1
                if gap_after is not None and sent == gap_after:
                    pause_left = gap_clocks
        chip.step()
    return tuple(chip.trace), rx, len(prog.words)


def sigrok_i2s(tmp_path, name, trace):
    path = str(tmp_path / f"{name}.vcd")
    trace_to_vcd(trace, PINS, path, unit="ns")
    st = spec("i2s", sck="sck", ws="ws", sd="sd")
    ann = decode(path, st, "i2s=left:right:warnings")
    got, warnings = [], []
    for row, text, t0, t1 in ann:
        if "warning" in row.lower():
            warnings.append(text)
        else:
            #annotation text is "<channel>: <hex>"
            ch = "L" if text.startswith("L") else "R"
            val = int(text.split(":")[-1].strip(), 16)
            got.append((ch, val))
    return got, warnings


def expected_pairs(samples):
    out = []
    for l, r in samples:
        out.append(("L", l))
        out.append(("R", r))
    return out


def test_i2s_tx_48khz(tmp_path):
    trace, rx, nwords = run_i2s(SAMPLES, 48_000)
    assert nwords == 27
    got, warnings = sigrok_i2s(tmp_path, "i2s_48k", trace)
    want = expected_pairs(SAMPLES)
    assert warnings == []
    assert got == want
    assert [(c, v) for c, v, _ in rx.got] == want
    assert all(b == 16 for _, _, b in rx.got)
    assert rx.sd_on_rise == 0 and rx.ws_on_rise == 0
    #verify sck frequency against 1.536 mhz
    periods = [b - a for a, b in zip(rx.rises, rx.rises[1:])]
    mean_clks = sum(periods) / len(periods)
    f_sck = CLK_HZ / mean_clks
    assert set(periods) == {39, 40}
    assert abs(f_sck - 1_536_000) / 1_536_000 < 5e-4


def test_i2s_tx_192khz(tmp_path):
    trace, rx, _ = run_i2s(SAMPLES, 192_000)
    got, warnings = sigrok_i2s(tmp_path, "i2s_192k", trace)
    want = expected_pairs(SAMPLES)
    assert warnings == []
    assert got == want
    assert [(c, v) for c, v, _ in rx.got] == want
    assert rx.sd_on_rise == 0 and rx.ws_on_rise == 0
    periods = [b - a for a, b in zip(rx.rises, rx.rises[1:])]
    assert set(periods) == {9, 10}
    f_sck = CLK_HZ / (sum(periods) / len(periods))
    assert abs(f_sck - 6_144_000) / 6_144_000 < 5e-4


def test_i2s_tx_max_rate_312khz(tmp_path):
    #3 clocks per half period, sck = 10 mhz, 312.5 khz stereo 16 bit
    trace, rx, _ = run_i2s(SAMPLES, 312_500)
    got, warnings = sigrok_i2s(tmp_path, "i2s_312k", trace)
    want = expected_pairs(SAMPLES)
    assert warnings == []
    assert got == want
    assert [(c, v) for c, v, _ in rx.got] == want
    assert rx.sd_on_rise == 0 and rx.ws_on_rise == 0
    periods = [b - a for a, b in zip(rx.rises, rx.rises[1:])]
    assert set(periods) == {6}


def test_i2s_tx_underrun_resume(tmp_path):
    #pause between frames 2 and 3, engine holds sck=0 ws=0 then resumes cleanly
    trace, rx, _ = run_i2s(SAMPLES, 48_000, gap_after=2, gap_clocks=3000)
    got, warnings = sigrok_i2s(tmp_path, "i2s_gap", trace)
    want = expected_pairs(SAMPLES)
    assert warnings == []
    assert got == want
    assert [(c, v) for c, v, _ in rx.got] == want


def test_i2s_tx_broken(tmp_path):
    trace, rx, _ = run_i2s(SAMPLES, 48_000)
    want = expected_pairs(SAMPLES)
    #1. flip one data bit on sd around the 4th sck rising edge (bit 12 of left 0)
    rise = rx.rises[4]
    bad_trace = flip(trace, PINS["sd"], rise - 5, rise + 5)
    got_flip, warnings_flip = sigrok_i2s(tmp_path, "i2s_flip", bad_trace)
    assert warnings_flip == []
    assert got_flip != want
    assert got_flip[0] == ("L", SAMPLES[0][0] ^ (1 << 12))
    assert got_flip[1:] == want[1:]

    #2. break one program word: right channel 15 bits instead of 16
    bad_src = prog_src().replace("set x, 14       side 0b11", "set x, 13       side 0b11", 1)
    assert bad_src != prog_src()
    bad_prog_trace, _, _ = run_i2s(SAMPLES, 48_000, src=bad_src)
    got_prog, warnings_prog = sigrok_i2s(tmp_path, "i2s_badprog", bad_prog_trace)
    assert got_prog != want
    assert len(warnings_prog) > 0
