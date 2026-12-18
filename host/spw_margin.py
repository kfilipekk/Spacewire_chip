#spacewire link margin checks on the model: incoming data to strobe skew
#from ds_skew, the far end's disconnect threshold with spw_link and spw_ltx,
#and the far end's bit rate from the edge spacing of its nulls

import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
TOOLS = os.path.join(HERE, "..", "tools")
if TOOLS not in sys.path:
    sys.path.insert(0, TOOLS)
if HERE not in sys.path:
    sys.path.insert(0, HERE)

from iss import Chip  # noqa: E402
from test_programs import SPW_MSG, ds_skew_fit, load, spw_wave  # noqa: E402
from test_spw_link import Bench  # noqa: E402

CLOCK_PS = 1e6 / 60.0
NS = 1e9 / 60e6
TAP_PS = 180.0
DISC_LO_NS = 727.0
DISC_HI_NS = 1000.0
RX_PINS = (0, 1)   #far end tx into our receive pins
TX_PINS = (4, 5)   #our transmitter onto the far end's receive pins


def measure_skew(wave, bit=6.0, cal=92):
    #ds_skew on the incoming data (pin 0) and strobe (pin 1) waveform
    chip = Chip(wave)
    chip.tdc_pin[1:] = [0, 1]
    chip.cal = cal
    load(chip, 0, "ds_skew")
    edges = [t for lst in wave.tr.values() for t, _ in lst]
    if not edges:
        raise ValueError("no edges in waveform")
    got = []
    for _ in range(int(max(edges)) + 20):
        chip.step()
        v = chip.pop_rx(0)
        if v is not None:
            got.append(v / 256)
    if len(got) < 4:
        raise ValueError("not enough ds_skew stamps")
    _period, fit = ds_skew_fit(got, bit)
    return fit * CLOCK_PS


def _run_gap(g):
    #stop engine 2 for g clocks, then let it run again. returns the far
    #end's reset and the number of clocks with no transmitter edge
    b = Bench()
    if not b.run(8000, b.both_run):
        raise RuntimeError("link did not come up")
    b.run(200)
    n0 = b.chip.n
    e = b.chip.eng[2]
    e.enabled = False
    e.live = False
    b.run(g)
    n1 = b.chip.n
    e.enabled = True
    e.live = True
    b.run(200)
    reset = any(st == "ErrorReset" for t, st in b.ref.log if t >= n0)
    tr = b.chip.trace
    mask = sum(1 << p for p in TX_PINS)
    last = next((n for n in range(n1 - 1, 0, -1)
                 if (tr[n] ^ tr[n - 1]) & mask), None)
    first = next((n for n in range(n1, len(tr))
                  if (tr[n] ^ tr[n - 1]) & mask), None)
    if last is None or first is None:
        raise RuntimeError("no transmitter edges around the gap")
    return reset, first - last


def measure_disconnect():
    #sweep a silent gap from 600 to 1100 ns a clock at a time and give the
    #shortest gap that takes the far end to errorreset, and whether it is
    #inside the ecss rule, 727 to 1000 ns
    lo = int(-(-600.0 // NS))
    hi = int(1100.0 // NS)
    #freeze clocks to edge gap offset from the stopped transmitter
    _reset, probe = _run_gap(10)
    off = probe - 10
    for target in range(lo, hi + 1):
        g = target - off
        if g < 1:
            continue
        reset, gap = _run_gap(g)
        if reset:
            ns = gap * NS
            inside = DISC_LO_NS <= ns <= DISC_HI_NS
            return {"disconnect_ns": ns, "disconnect_inside": inside,
                    "disconnect_status": "inside" if inside else "outside"}
    raise RuntimeError("no disconnect in the sweep")


def measure_rate(bit=6.0, settle=1500, clocks=2000):
    #the far end sends nulls in run. its edges on our receive pins are one
    #bit apart. the chip version uses the stamp unit on the same edges
    b = Bench(bit=bit)
    if not b.run(8000, b.both_run):
        raise RuntimeError("link did not come up")
    b.run(settle)
    tr = b.chip.trace
    n0 = len(tr)
    b.run(clocks)
    mask = sum(1 << p for p in RX_PINS)
    edges = [n for n in range(max(1, n0), len(tr))
             if (tr[n] ^ tr[n - 1]) & mask]
    if len(edges) < 8:
        raise RuntimeError("not enough far end edges")
    spacings = [b - a for a, b in zip(edges, edges[1:])]
    mean = sum(spacings) / len(spacings)
    return 60.0 / mean


def run(wave=None, skew_bit=6.0, rate_bit=6.0, cal=92):
    #one telemetry dict from the three in flight checks
    if wave is None:
        wave, _ = spw_wave(SPW_MSG, bit=skew_bit, skew=0.0)
    out = {"skew_ps": measure_skew(wave, bit=skew_bit, cal=cal)}
    out.update(measure_disconnect())
    out["rate_mbps"] = measure_rate(bit=rate_bit)
    return out


if __name__ == "__main__":
    print(run())
