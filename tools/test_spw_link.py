#the spacewire link layer (spw_link on engine 0 paired, spw_ltx on engine 2,
#host/spw_link.py) against an independent link end (spw_ref.py) over the
#d and s pins, on the model

import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
from iss import Chip  # noqa: E402
from spw_link import LINK_RESET, NULL_WORD, SpwLinkHost, rx_char, tx_word  # noqa: E402
from spw_ref import SpwRef  # noqa: E402
from test_programs import program  # noqa: E402

NCO = (1 << 32) // 6 + 1   #a tick every 6 clocks, 10 mbit/s
NS = 1e9 / 60e6
ATTN = 6                   #then off on 7; tx on 4 and 5, rx on 0 and 1


class Bench:
    def __init__(self, **ref):
        chip = self.chip = Chip()
        chip.xor_pins = (0, 1)
        p = program("spw_link")
        assert len(p.words) == 64
        chip.load(0, p.words)
        c = p.config()
        c.update(pair=True, in_base=0, jmp_pin=0, in_right=False, lc_in=True, lc_poly=1,
                 side_base=ATTN, nco_inc=NCO)
        chip.config(0, **c)
        t = program("spw_ltx")
        assert len(t.words) <= 32
        chip.load(2, t.words)
        c = t.config()
        c.update(out_base=4, out_count=2, lc_out=True, lc_diff=True, jmp_pin=ATTN, nco_inc=NCO)
        chip.config(2, **c)
        chip.push_tx(2, NULL_WORD)
        chip.start(0, LINK_RESET)
        chip.start(2)
        self.ref = SpwRef(**ref)
        chip.devices.append(self.ref)
        self.host = SpwLinkHost()
        self.log = []      #(clock, chip state)
        self.resets = []   #clocks engine 0 came back to reset

    def state(self):
        pad = self.chip.trace[-1]
        pins = (pad >> ATTN) & 3
        pc = self.chip.eng[0].pc
        if pins == 3:
            return "ErrorReset" if LINK_RESET <= pc <= 58 else "ErrorWait"
        return {0: "Started", 1: "Connecting", 2: "Run"}[pins]

    def restart(self):
        e = self.chip.eng[0]
        e.pc, e.delay, e.to_cnt = LINK_RESET, 0, 0
        self.resets.append(self.chip.n)

    def relink(self, clocks=8000):
        #through errorreset and back to run at both ends
        return self.run(clocks, lambda: self.state() == "ErrorReset") and \
            self.run(clocks, self.both_run)

    def run(self, clocks, until=None):
        chip = self.chip
        for _ in range(clocks):
            pc0 = chip.eng[0].pc
            chip.step()
            if chip.eng[0].pc == LINK_RESET and pc0 != LINK_RESET:
                self.resets.append(chip.n)
            st = self.state()
            if chip.n > 6 and (not self.log or self.log[-1][1] != st):  #side set out
                self.log.append((chip.n, st))
            pad = chip.trace[-1]
            self.host.poll((pad >> ATTN) & 3, lambda: chip.pop_rx(0),
                           lambda w: chip.push_tx(2, w), self.restart)
            if until and until():
                return True
        return False

    def both_run(self):
        return self.state() == "Run" and self.ref.state == "Run"

    def durations(self):
        return [(st, b - a) for (a, st), (b, _) in zip(self.log, self.log[1:])]

    def last_edge(self, before):
        #the last clock the far end moved d or s before a clock
        tr = self.chip.trace
        for n in range(before - 1, 0, -1):
            if (tr[n] ^ tr[n - 1]) & 3:
                return n
        return 0


def test_spw_link_words():
    p = program("spw_link")
    lab = p.labels
    #where each state's null and fct land, y and 63 - y
    assert lab["run_null"] == 63 and lab["fctr"] == 0 and lab["reset"] == 53
    assert 63 - lab["ew_null"] == 42 and 63 - lab["st_null"] == 54
    assert 63 - lab["cn_null"] == lab["cn_fct"] and lab["fbu"] + 2 == lab["fbw"]
    assert program("spw_ltx").words and len(program("spw_ltx").words) == 28
    assert rx_char(0b0101000000) == "eop" and tx_word("fct") == 0b10010 and NULL_WORD == 302


def test_spw_link_starts_both_ends():
    b = Bench()
    assert b.run(4000, b.both_run)
    n = b.chip.n
    b.run(2000)
    assert b.both_run() and not b.ref.errors and not b.resets[1:]
    seq = [st for _, st in b.log]
    assert seq == ["ErrorReset", "ErrorWait", "Started", "Connecting", "Run"], seq
    d = dict(b.durations())
    reset = b.log[1][0] - 1                #from the first instruction
    assert 384 <= reset <= 388, d          #64 ticks of 6 clocks
    assert 768 <= d["ErrorWait"] <= 780, d
    print(f"to run {n * NS / 1000:.2f} us, errorreset {reset * NS:.0f} ns,"
          f" errorwait {d['ErrorWait'] * NS:.0f} ns, the far end in run at "
          f"{b.ref.log[-1][0] * NS / 1000:.2f} us")


def test_spw_link_far_end_later():
    #nothing on the far end for 60 us: started times out, round again
    #for 60 us, and over a spread of offsets
    took = []
    for late in range(3600, 3648, 6):
        b = Bench(start=late)
        assert b.run(late + 9000, b.both_run), late
        d = b.durations()
        started = [t for st, t in d if st == "Started"]
        assert all(768 <= t <= 780 for t in started[:-1]), d
        assert all(376 <= t <= 388 for st, t in d if st == "ErrorReset"), d
        took.append(b.chip.n - late)
        b.run(1000)
        assert b.both_run() and not b.host.errors
    print(f"started {started[0] * NS:.0f} ns, run {min(took) * NS / 1000:.1f} to "
          f"{max(took) * NS / 1000:.1f} us after the far end starts")


def test_spw_link_disconnect():
    #in run with data flowing, the far end's d and s stop. measured from
    #their last edge to engine 0 back at reset, and the link comes back
    seen = []
    for k in range(14):
        b = Bench()
        assert b.run(4000, b.both_run)
        b.ref.queue = list(range(40))
        b.host.queue = list(range(40))
        b.run(300 + 7 * k)
        cut = b.chip.n
        b.ref.cut = cut
        before = len(b.resets)
        assert b.run(300, lambda: len(b.resets) > before)
        seen.append(b.resets[-1] - b.last_edge(cut + 1))
        b.ref.cut = None
        assert b.relink()
    lo, hi = min(seen) * NS, max(seen) * NS
    assert 727 <= lo and hi <= 1000, seen
    print(f"disconnect detected {lo:.0f} to {hi:.0f} ns after the last edge")


def test_spw_link_parity_error():
    b = Bench()
    assert b.run(4000, b.both_run)
    b.ref.queue = [0x11, 0x22, 0x33]
    b.ref.bad_next = True
    before = len(b.resets)
    assert b.run(400, lambda: len(b.resets) > before)
    assert b.host.got == []        #the bad one never reached the host
    assert b.relink()
    b.ref.queue = [0x44, "eop"]
    b.run(600)
    assert b.host.got[-2:] == [0x44, "eop"], b.host.got


def test_spw_link_credit_stall_and_resume():
    #the far end grants one fct, 8 characters, and then holds
    b = Bench(rx_space=8)
    b.ref.hold_fcts = True
    assert b.run(4000, b.both_run)
    msg = list(range(1, 21))
    b.host.queue = list(msg)
    b.run(1500)
    assert b.ref.got == msg[:8] and len(b.host.queue) == 12 and b.host.tx_credit == 0
    b.ref.hold_fcts = False
    b.run(2500)
    assert b.ref.got == msg and not b.ref.errors, (b.ref.got, b.ref.errors)
    assert b.both_run()


def test_spw_link_credit_error():
    #the far end sends more fcts than 56 characters of credit
    b = Bench()
    assert b.run(4000, b.both_run)
    b.run(300)
    b.ref.extra_fcts = 2
    before = len(b.resets)
    assert b.run(400, lambda: len(b.resets) > before)
    assert b.host.errors == ["credit"]
    assert b.relink()


def test_spw_link_packets_both_ways():
    b = Bench()
    assert b.run(4000, b.both_run)
    out = [0x00, 0xA5, 0xFF, 0x3C, "eop", 0x81, 0x7E, "eep", 0x01, "eop"]
    back = [0x5A, 0xC3, "eop", ("time", 0x15), 0x10, 0x20, 0x30, "eop"]
    b.host.queue = list(out)
    b.ref.queue = list(back)
    b.run(3000)
    assert b.ref.got == out, b.ref.got
    assert b.host.got == back, b.host.got
    assert b.both_run() and not b.ref.errors and not b.host.errors


def test_spw_link_sends_time_codes():
    #time codes go out ahead of the n-chars queued with them, and the far
    #end takes each as a time code, not a data character
    b = Bench()
    assert b.run(4000, b.both_run)
    b.host.times = [0x15, 0x3F, 0xC0]
    b.host.queue = [0x11, "eop"]
    b.run(2000)
    assert b.ref.got == [("time", 0x15), ("time", 0x3F), ("time", 0xC0), 0x11, "eop"], b.ref.got
    assert b.both_run() and not b.ref.errors and not b.host.errors


def test_spw_link_connecting_times_out():
    #the far end sends nulls and never an fct
    b = Bench()
    b.ref.no_fcts = True
    assert b.run(6000, lambda: [st for _, st in b.log][-2:] == ["Connecting", "ErrorReset"])
    d = [t for st, t in b.durations() if st == "Connecting"]
    assert 800 <= d[-1] <= 830, d          #17 nulls of 48 clocks
    print(f"connecting timed out after {d[-1] * NS:.0f} ns of nulls")


def test_spw_link_escape_error():
    b = Bench()
    assert b.run(4000, b.both_run)
    b.ref.inject = ["esc", "eop"]
    before = len(b.resets)
    assert b.run(400, lambda: len(b.resets) > before)
    assert b.host.got == [] and b.relink()
