#heldout protocol ps2_device on the model, with a ps/2 host device model,
#sigrok's ps2 decoder and host inhibit and abort scenarios

import os
import sys
from functools import lru_cache

import pytest

sys.path.insert(0, os.path.dirname(__file__))
from iss import Chip, Waveform  # noqa: E402
from pasm import assemble  # noqa: E402
from sigrok_check import decode, flip, have_sigrok, spec, texts, trace_to_vcd  # noqa: E402

HERE = os.path.dirname(__file__)
CLK, DATA = 10, 11
HALF = 2000
MSG = [0x1C, 0xA5, 0x00, 0xFF]


def source():
    return open(os.path.join(HERE, "..", "programs", "ps2_device.pasm")).read()


def ps2_load(chip, src=None, half=HALF):
    prog = assemble(src if src is not None else source())
    chip.load(0, prog.words)
    c = prog.config()
    c.update(dict(side_base=CLK, side_n=1, side_opt=True, set_base=DATA, set_count=1,
                  out_base=DATA, out_count=1, in_base=CLK, jmp_pin=CLK, pair=True,
                  nco_inc=(1 << 32) // half))
    chip.config(0, **c)
    chip.dirs |= (1 << CLK) | (1 << DATA)
    chip.od |= (1 << CLK) | (1 << DATA)
    chip.out |= (1 << CLK) | (1 << DATA)
    chip.start(0)
    return prog


class PS2Host:
    #a ps/2 host on the two open drain pins: samples data on clk falling,
    #checks start, odd parity and stop, and can hold clk low to inhibit.
    #pre holds clk low from the start for pre clocks. abort_bits pulls clk
    #low for hold clocks once that many bits of a frame have been sampled,
    #which discards the partial frame and expects the whole byte again.
    def __init__(self, pre=0, abort_bits=None, hold=6000):
        self.pre, self.abort_bits, self.hold = pre, abort_bits, hold
        self.prev = None
        self.bits = []
        self.got = []
        self.errors = []
        self.ignored = 0
        self.falls = 0
        self.aborted = False
        self.until = 0

    def drive(self, n, pad):
        clk, data = (pad >> CLK) & 1, (pad >> DATA) & 1
        if self.prev is not None and self.prev == 1 and clk == 0 and n >= self.until:
            self.falls += 1
            if not self.bits:
                if data == 0:
                    self.bits = [0]
                else:
                    self.ignored += 1  #an idle clock with data high
            else:
                self.bits.append(data)
                if len(self.bits) == 11:
                    b = self.bits
                    val = sum(x << i for i, x in enumerate(b[1:9]))
                    if b[0] != 0 or b[10] != 1 or ((sum(b[1:9]) + b[9]) % 2) != 1:
                        self.errors.append(b)
                    self.got.append(val)
                    self.bits = []
        self.prev = clk
        if (self.abort_bits is not None and not self.aborted
                and len(self.bits) >= self.abort_bits):
            self.aborted = True
            self.until = max(self.until, n + self.hold)
            self.bits = []
        if n < self.pre:
            self.until = max(self.until, self.pre)
        if n < self.until:
            return 1 << CLK, 0
        return 0, 0


def run(chip, clocks, feed):
    q = list(feed)
    for _ in range(clocks):
        if q and chip.push_tx(0, q[0]):
            q.pop(0)
        chip.step()


def make_chip(host=None, src=None, half=HALF):
    chip = Chip(Waveform(init=(1 << CLK) | (1 << DATA)))
    if host is not None:
        chip.devices.append(host)
    ps2_load(chip, src=src, half=half)
    return chip


def falls(trace, pin=CLK):
    return [n for n in range(1, len(trace))
            if (trace[n] >> pin) & 1 == 0 and (trace[n - 1] >> pin) & 1 == 1]


def ps2_words(path):
    dec = spec("ps2", clk="clk", data="data")
    return [int(t.split(": ")[1], 16) for t in texts(path, dec, "ps2=word")]


def ps2_field(path, what):
    return texts(path, spec("ps2", clk="clk", data="data"), "ps2=" + what)


def write_vcd(tmp_path, name, trace):
    return trace_to_vcd(trace, {"clk": CLK, "data": DATA}, str(tmp_path / (name + ".vcd")))


@lru_cache(None)
def basic_run():
    host = PS2Host()
    chip = make_chip(host)
    run(chip, 230000, MSG)
    return tuple(chip.trace), list(host.got), list(host.errors), host.falls


def test_host_model_receives_every_byte():
    trace, got, errors, _ = basic_run()
    assert got == MSG
    assert errors == []
    #twelve clock falls a byte: eleven frame bits and one idle clock
    assert len(falls(trace)) == 12 * len(MSG)


@pytest.mark.skipif(not have_sigrok(), reason="no sigrok-cli")
def test_sigrok_reads_sent_bytes(tmp_path):
    host = PS2Host(pre=5000)  #host holds clk low first, then lets frames run
    chip = make_chip(host)
    run(chip, 230000, MSG)
    assert host.got == MSG and host.errors == []
    path = write_vcd(tmp_path, "ps2", chip.trace)
    assert ps2_words(path) == MSG
    assert len(ps2_field(path, "parity-ok")) == len(MSG)
    assert ps2_field(path, "parity-err") == []


@pytest.mark.skipif(not have_sigrok(), reason="no sigrok-cli")
def test_sigrok_one_bit_flipped_is_read_differently(tmp_path):
    trace, got, errors, _ = basic_run()
    assert got == MSG and errors == []
    p = write_vcd(tmp_path, "good", trace)
    good = ps2_words(p)
    assert good == MSG
    #data bit 3 of the first byte, held low or high around its clock fall
    f = falls(trace)[4]
    bad = flip(trace, DATA, f - 500, f + 500)
    p = write_vcd(tmp_path, "bad", bad)
    got_bad = ps2_words(p)
    assert got_bad != good
    assert got_bad[0] == MSG[0] ^ 0x08
    assert ps2_field(p, "parity-err") != []


@pytest.mark.skipif(not have_sigrok(), reason="no sigrok-cli")
def test_sigrok_one_program_word_changed_is_read_differently(tmp_path):
    good_src = source()
    bad_src = good_src.replace("set x, 19", "set x, 18")
    assert good_src != bad_src
    a, b = assemble(good_src).words, assemble(bad_src).words
    assert len(a) == len(b)
    assert sum(x != y for x, y in zip(a, b)) == 1
    host = PS2Host()
    chip = make_chip(host, src=bad_src)
    run(chip, 230000, MSG)
    path = write_vcd(tmp_path, "badprog", chip.trace)
    got = ps2_words(path)
    assert got != MSG
    #the changed shift count leaves no complete valid frame as sent
    assert ps2_field(path, "parity-err") != [] or len(got) != len(MSG)


def test_host_inhibit_before_a_frame_keeps_data_idle():
    host = PS2Host(pre=6000)
    chip = make_chip(host)
    run(chip, 125000, MSG[:2])
    assert host.got == MSG[:2]
    assert host.errors == []
    #while the host holds clk low the device does not touch data
    assert all((chip.trace[n] >> DATA) & 1 == 1 for n in range(6000))
    assert host.falls == 12 * 2


@pytest.mark.parametrize("half", [1800, 2000, 2400, 3000])
def test_clock_rates_from_10_to_16_7_khz(half):
    host = PS2Host()
    chip = make_chip(host, half=half)
    clocks = 12 * 2 * half + 6 * half
    run(chip, clocks, MSG[:1])
    assert host.got == MSG[:1]
    assert host.errors == []
    fs = falls(chip.trace)
    #bit period inside a frame, in clocks, then in hz at 60 mhz
    periods = [fs[i + 1] - fs[i] for i in range(2, 9)]
    period = sum(periods) / len(periods)
    rate = 60e6 / period
    assert 10000 <= rate <= 16700
    assert abs(rate - 60e6 / (2 * half)) < 0.002 * rate


@pytest.mark.parametrize("abort_bits", [4, 9])
def test_host_abort_before_10th_clock_resends_whole_byte(abort_bits):
    host = PS2Host(abort_bits=abort_bits, hold=6000)
    chip = make_chip(host)
    run(chip, 180000, MSG[:2])
    assert host.aborted
    assert host.got == MSG[:2]
    assert host.errors == []
    #the partial frame is abort_bits falls and each resent byte is 12
    assert host.falls == abort_bits + 12 * 2
    assert host.ignored == 2  #only the two complete frames reach the idle clock
