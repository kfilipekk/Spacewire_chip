#bring-up on the model: every step passes and numbers are sane
import os
import sys
sys.path.insert(0, os.path.dirname(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
from bringup import run, to_json, to_markdown
from iss import Chip, PERIOD_PS, TAP_PS


def test_bringup_passes():
    chip = Chip()
    rep = run(chip)
    steps = rep.get("steps", {})
    for k in ("id", "spi", "ring", "tdc", "dtc", "skew", "proto", "health"):
        assert k in steps, (k, sorted(steps))
        assert steps[k].get("result") == "pass", (k, steps[k])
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
    #health baseline kept
    base = steps["health"]["baseline"]
    assert base["cal"] == cal, (base["cal"], cal)
    assert base["fault"] == 0 and base["seu"] >= 0
    #serialisers work
    js = to_json(rep)
    assert '"ring"' in js and '"health"' in js
    md = to_markdown(rep)
    assert "| step | result |" in md and "| ring | pass |" in md
    print(md)
