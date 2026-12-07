#health on the model: all delays +3% reads +3% together, one line
#alone flags inconsistent, tmr upsets counted
import os
import sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
sys.path.insert(0, os.path.dirname(__file__))
from health import Health
import iss
from iss import Chip
from test_iss import load

UART = """
.program uart_tx
.side_set 1 opt
.wrap_target
    pull block side 1
    wait tick
    set x, 7 side 0
bit:
    wait tick
    out pins, 1
    jmp x--, bit
    wait tick
    nop side 1
    wait tick
.wrap
"""
TX, BIT = 10, 24  #not pin 4, the dtc has it


def snap0():
    #fresh chip and health, first snapshot is the baseline
    c = Chip()
    h = Health(c, ncodes=300, nburst=4)
    s = h.snapshot()
    return c, h, s


def test_all_delays_drift_together():
    #dose or heat slows every cell: taps, inverters and the ring alike
    c, h, s0 = snap0()
    r0 = iss.RING_HALF_PS
    try:
        c.tap_ps = int(round(c.tap_ps * 1.03))
        c.inv_ps = int(round(c.inv_ps * 1.03))
        iss.RING_HALF_PS = int(round(iss.RING_HALF_PS * 1.03))
        s1 = h.snapshot()
    finally:
        iss.RING_HALF_PS = r0
    d = h.drift(s1)
    print("drift %.3f spread %.3f ring %.3f taps %s dtc %.3f" % (
        d["drift"], d["spread"], d["d_ring"],
        ",".join("%.3f" % x for x in d["d_tap"]), d["d_dtc_full"]))
    #each near +3%
    assert abs(d["d_ring"] - 0.03) < 0.015, d
    for x in d["d_tap"]:
        assert abs(x - 0.03) < 0.015, d
    assert abs(d["d_dtc_full"] - 0.03) < 0.015, d
    assert abs(d["drift"] - 0.03) < 0.01, d
    assert d["consistent"]
    #dose needs k from a beam, none by default
    assert d["dose_krad"] is None
    h.k = 0.01
    d2 = h.drift(s1)
    assert abs(d2["dose_krad"] - d["drift"] / 0.01) < 0.01, d2
    #telemetry is one line
    line = h.telemetry(s1, d)
    assert isinstance(line, str) and line.startswith("HLTH"), line
    print(line)


def test_one_line_alone_is_a_fault():
    #one line 5% slow, the rest where they were. the model has one tap_ps
    #for all three lines, so the bad line's mean is moved by hand
    c, h, s0 = snap0()
    bad = dict(s0)
    bad["tap_ps"] = list(s0["tap_ps"])
    bad["tap_ps"][0] *= 1.05
    bad["time"] = s0["time"] + 1.0
    d = h.drift(bad)
    print("single spread %.3f drift %.3f" % (d["spread"], d["drift"]))
    assert not d["consistent"]
    assert d["spread"] > 0.02, d
    #the line alone is flagged, the other four say little changed
    assert abs(d["d_tap"][0] - 0.05) < 1e-9, d
    assert abs(d["d_ring"]) < 0.005 and abs(d["d_tap"][1]) < 0.005, d


def test_upsets_counted():
    #tmr vote names one engine once, health carries seu forward
    c = Chip()
    c.tmr = True
    for e in range(3):
        load(c, e, UART, out_base=TX, side_base=TX, nco_inc=(1 << 32) // BIT)
    c.dirs = 1 << TX
    h = Health(c, ncodes=200, nburst=2)
    s0 = h.snapshot()
    for ch in b"Ok":
        c.push_tx(0, ch)
    c.run(3 * BIT + 5)
    c.eng[1].osr ^= 1 << 4
    c.run(26 * BIT)
    assert c.fault == 2 and c.seu == 1, (c.fault, c.seu)
    s1 = h.snapshot()
    d = h.drift(s1)
    assert s1["fault"] == 2 and s1["seu"] == 1, s1
    assert d["seu_delta"] == 1, d
    assert d["seu_rate"] > 0, d
