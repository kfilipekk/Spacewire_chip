#the spacewire link margin checks in host/spw_margin.py on the model:
#incoming skew from ds_skew, the far end disconnect threshold from a silent
#gap in our transmitter, and the far end bit rate from its null edges

import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
import spw_ref  # noqa: E402
from iss import TAP_PS  # noqa: E402
from spw_margin import measure_disconnect, measure_rate, measure_skew, run  # noqa: E402
from test_programs import SPW_MSG, spw_wave  # noqa: E402

CLOCK_PS = 1e6 / 60.0


def test_spw_margin_skew_within_a_tap():
    #three injected data to strobe skews, each recovered within one tap
    bit = 6 * (1 + 100e-6)
    seen = []
    for skew_ps in (500.0, 1300.0, 2600.0):
        w, _ = spw_wave(SPW_MSG, bit=bit, skew=skew_ps / CLOCK_PS)
        got = measure_skew(w, bit=bit)
        seen.append((skew_ps, got))
        assert abs(got - skew_ps) < TAP_PS, (skew_ps, got)
    print(", ".join(f"{want:.0f} -> {got:.0f} ps" for want, got in seen))


def test_spw_margin_disconnect_threshold(monkeypatch):
    #spw_ref's default 51 clock timer is inside the ecss rule; 39 clocks,
    #650 ns, is not and the tool says outside
    d = measure_disconnect()
    print(f"default timer: {d['disconnect_ns']:.0f} ns, {d['disconnect_status']}")
    assert 727.0 <= d["disconnect_ns"] <= 1000.0, d
    assert d["disconnect_inside"] and d["disconnect_status"] == "inside", d
    monkeypatch.setattr(spw_ref, "DISC_CLK", 39)
    d = measure_disconnect()
    print(f"650 ns timer: {d['disconnect_ns']:.0f} ns, {d['disconnect_status']}")
    assert 600.0 <= d["disconnect_ns"] <= 750.0, d
    assert not d["disconnect_inside"] and d["disconnect_status"] == "outside", d


def test_spw_margin_rate_within_one_percent():
    #far end bit clocks: 6 gives 10 mbit/s, 12 gives 5 mbit/s
    seen = []
    for bit, want in ((6.0, 10.0), (12.0, 5.0)):
        got = measure_rate(bit=bit)
        seen.append((want, got))
        assert abs(got - want) / want < 0.01, (want, got)
    print(", ".join(f"{want:.0f} -> {got:.3f} mbit/s" for want, got in seen))


def test_spw_margin_telemetry_dict():
    w, _ = spw_wave(SPW_MSG, bit=6.0, skew=1300.0 / CLOCK_PS)
    t = run(wave=w)
    assert set(t) == {"skew_ps", "disconnect_ns", "disconnect_inside",
                      "disconnect_status", "rate_mbps"}, t
    assert abs(t["skew_ps"] - 1300.0) < TAP_PS, t
    assert t["disconnect_status"] == "inside", t
    assert abs(t["rate_mbps"] - 10.0) / 10.0 < 0.01, t
