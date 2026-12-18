#pin traces from the model out as vcd, read back by sigrok-cli's decoders

import json
import os
import shutil
import subprocess

#the chip's 60 mhz exactly, iss.PERIOD_PS rounds it to 16666 ps
CLOCK_PS = 1e12 / 60e6
UNITS = {"ps": 1, "ns": 1000, "us": 10 ** 6}


def have_sigrok():
    return shutil.which("sigrok-cli") is not None


def trace_to_vcd(trace, pins, path, clock_ps=CLOCK_PS, unit="ns"):
    #a trace word a clock, each change at its exact time rounded to the unit,
    #which sigrok takes as its sample period. pins maps a vcd signal name,
    #which sigrok takes as the channel name, to a pin index
    scale = UNITS[unit]
    names = list(pins)
    ids = {nm: chr(33 + i) for i, nm in enumerate(names)}
    lines = [f"$timescale 1 {unit} $end", "$scope module chip $end"]
    lines += [f"$var wire 1 {ids[nm]} {nm} $end" for nm in names]
    lines += ["$upscope $end", "$enddefinitions $end"]
    last = None
    for n, word in enumerate(trace):
        now = {nm: (word >> pins[nm]) & 1 for nm in names}
        ch = [nm for nm in names if last is None or now[nm] != last[nm]]
        if ch:
            lines.append(f"#{round(n * clock_ps / scale)}")
            lines += [f"{now[nm]}{ids[nm]}" for nm in ch]
        last = now
    lines.append(f"#{round(len(trace) * clock_ps / scale)}")
    with open(path, "w") as f:
        f.write("\n".join(lines) + "\n")
    return path


def spec(decoder, **opts):
    #one -P stage, decoder:key=value:...
    return ":".join([decoder] + [f"{k}={v}" for k, v in opts.items()])


def decode(vcd, stages, show):
    #stages: -P specs, stacked in order. show: the -A argument, for example
    #"uart=rx-data". gives (row, text, start, end) for each annotation, by
    #start time, the times in seconds
    if isinstance(stages, str):
        stages = [stages]
    cmd = ["sigrok-cli", "-I", "vcd", "-i", vcd, "-P", ",".join(stages), "-A", show,
           "--protocol-decoder-jsontrace"]
    #sigrok embeds its own python, keep a bundled interpreter's home out of it
    env = {k: v for k, v in os.environ.items()
           if k not in ("PYTHONHOME", "PYTHONPATH", "PYTHONEXECUTABLE")}
    r = subprocess.run(cmd, capture_output=True, text=True, timeout=300, env=env)
    if r.returncode:
        raise RuntimeError(r.stderr.strip() or f"sigrok-cli exit {r.returncode}")
    ann, open_ = [], {}
    #no annotations at all prints nothing, not an empty list
    for e in json.loads(r.stdout)["traceEvents"] if r.stdout.strip() else []:
        key = (e["pid"], e["tid"], e["name"])
        if e["ph"] == "B":
            open_.setdefault(key, []).append(len(ann))
            ann.append([e["tid"], e["name"], e["ts"] * 1e-6, None])
        else:
            ann[open_[key].pop(0)][3] = e["ts"] * 1e-6
    ann.sort(key=lambda a: a[2])
    return [tuple(a) for a in ann]


def texts(vcd, stages, show):
    return [a[1] for a in decode(vcd, stages, show)]


def clock_at(t, clock_ps=CLOCK_PS):
    return round(t * 1e12 / clock_ps)


def flip(trace, pin, n0, n1):
    #a copy of the trace with one pin inverted over clocks n0 to n1
    out = list(trace)
    for n in range(max(0, n0), min(len(out), n1)):
        out[n] ^= 1 << pin
    return out

