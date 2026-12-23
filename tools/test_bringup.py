#bring-up on the model and register-only backend: every step passes and numbers are sane
import os
import sys
sys.path.insert(0, os.path.dirname(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
from bringup import run, to_json, to_markdown
from iss import Chip, PERIOD_PS, TAP_PS


class RegOnlyHost:
    #pemu-like read/write transport over Chip, without exposing model internals
    def __init__(self):
        self._c = Chip()
        self._c.ring_ps = 0
        self._scr = 0
        self._tmr = 0

    def read(self, addr, n):
        out = []
        for i in range(n):
            a = addr + i
            if a == 0x8000:
                out.append(0xC10C)
            elif a == 0x8001:
                out.append(self._scr)
            elif a == 0x801A:
                out.append(self._c.seu & 0xFFFF)
            else:
                self._c.run(8)
                out.append(int(self._c.host_read(a)) & 0xFFFF)
        return out

    def write(self, addr, words):
        for i, w in enumerate(words):
            a = addr + i
            w = int(w) & 0xFFFF
            if a == 0x8001:
                self._scr = w
                self._c.wr_cnt = (self._c.wr_cnt + 1) & 0xFF
            elif a == 0x8019:
                self._c.resync((w >> 8) & 0x3F, bool(w & 1))
                self._c.wr_cnt = (self._c.wr_cnt + 1) & 0xFF
            else:
                self._c.host_write(a, w)
                self._c.step()
        if addr in (0x802D, 0x802F):
            self._c.tdc_snap0 = [None, None, None]
        self._c.run(8)


def test_bringup_passes():
    chip = Chip()
    rep = run(chip)
    steps = rep.get("steps", {})
    for k in ("id", "spi", "ring", "tdc", "dtc", "skew", "proto",
              "interleave", "bg_cal", "dac", "debug", "pin19", "v34", "health"):
        assert k in steps, (k, sorted(steps))
        assert steps[k].get("result") == "pass", (k, steps[k])
    assert steps["id"]["rev"] == 0x0340 and steps["id"]["cap2"] == 0x001F
    assert steps["v34"]["bist_fault"] == 2 and steps["v34"]["bist_blocked"] and steps["v34"]["bist_cleared"]
    #cal near the model's taps a clock
    cal = steps["ring"]["cal"]
    want = round(PERIOD_PS / TAP_PS)
    assert abs(cal - want) <= 4, (cal, want)
    recip = steps["ring"]["recip"]
    assert recip == (1 << 16) // cal, (recip, cal)
    #per channel means near one tap, dnl small
    for ch in (0, 1, 2):
        m = steps["tdc"]["ch%d_mean_ps" % ch]
        assert abs(m - TAP_PS) < TAP_PS * 0.3, (ch, m)
        assert steps["tdc"]["ch%d_dnl" % ch] < 2.5, steps["tdc"]
    #weights grow and codes climb
    w = steps["dtc"]["weights_ps"]
    assert len(w) == 8, w
    for i in range(7):
        assert w[i + 1] > w[i], w
    assert steps["dtc"]["monotonic"]
    #skew small, under a few taps
    assert steps["skew"]["max_ps"] < 600, steps["skew"]
    #v3.1 checks on the model
    assert steps["interleave"]["dh1"] >= 4 and steps["interleave"]["dh2"] >= 4
    assert steps["bg_cal"]["mode"] == "model"
    assert abs(steps["bg_cal"]["cal"] - want) <= 4, steps["bg_cal"]
    assert steps["dac"]["mode"] == "model"
    assert steps["dac"]["density_256"] == 64
    assert steps["dac"]["auto_latch"] == 0xABCD
    assert steps["debug"]["mode"] == "model"
    assert steps["debug"]["step_pcs"] == [1, 2]
    assert steps["debug"]["bp_pc"] == 3 and (steps["debug"]["bp_hits"] & 1) == 1
    assert steps["pin19"]["mode"] == "model"
    assert steps["pin19"]["xor_ok"] and steps["pin19"]["and_ok"]
    #health baseline kept
    base = steps["health"]["baseline"]
    assert abs(base["cal"] - cal) <= 2, (base["cal"], cal)
    assert base["fault"] == 0 and base["seu"] >= 0
    #serialisers work
    js = to_json(rep)
    assert '"ring"' in js and '"health"' in js and '"interleave"' in js
    md = to_markdown(rep)
    assert "| step | result |" in md and "| ring | pass |" in md and "| debug | pass |" in md
    print(md)


def test_bringup_register_only_separation():
    #register-only backend passes hardware checks and honestly tags mode=reg
    host = RegOnlyHost()
    rep = run(host, ncodes=120, nburst=2)
    steps = rep["steps"]
    assert steps["proto"]["result"] == "skip"
    for k in ("id", "spi", "ring", "tdc", "dtc", "skew",
              "interleave", "bg_cal", "dac", "debug", "pin19", "v34"):
        assert steps[k]["result"] == "pass", (k, steps[k])
    for k in ("interleave", "bg_cal", "dac", "debug", "pin19"):
        assert steps[k]["mode"] == "reg", (k, steps[k])
