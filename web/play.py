#the playground's side of the model: assemble what is in the editor, run the
#setup against tools/iss.py, the cycle exact model the rtl is checked
#against clock for clock, and hand back the pins as edges. the setups use
#the device models and decoders of tools/test_programs.py, and any program
#they load by the editor's .program name gets the editor's text instead

import contextlib
import io
import os
import sys
import traceback

HERE = os.path.dirname(os.path.abspath(__file__))
for top in (HERE, os.path.join(HERE, "..")):
    if os.path.isdir(os.path.join(top, "tools")):
        sys.path[:0] = [os.path.join(top, "tools"), os.path.join(top, "isa")]
        break

import isa  # noqa: E402
import pasm  # noqa: E402
import test_programs as tp  # noqa: E402
from iss import PERIOD_PS  # noqa: E402

MAX_CLOCKS = 200000
_program = tp.program


def pad_name(p):
    if p in range(0, 4):
        return f"ui[{p + 4}]"
    if p in isa.OUT_ONLY:
        return f"uo[{p - 2}]"
    if p in isa.BIDIR:
        return f"uio[{p - 10}]"
    return {isa.PPS: "ui[3]", isa.XOR: "pin 19"}.get(p, f"pin {p}")


def examples():
    from examples import EXAMPLES
    return [{"key": k, **v, "asm": open(prog_path(v["program"])).read()}
            for k, v in EXAMPLES.items()]


def prog_path(name):
    for d in (os.path.join(HERE, "programs"), os.path.join(HERE, "..", "programs")):
        p = os.path.join(d, name + ".pasm")
        if os.path.exists(p):
            return p
    return os.path.join(HERE, "examples", name + ".pasm")


def edges(trace, pin):
    lv = [(w >> pin) & 1 for w in trace]
    return lv[0] if lv else 0, [[n, lv[n]] for n in range(1, len(lv)) if lv[n] != lv[n - 1]]


def run(asm, setup):
    try:
        prog = pasm.assemble(asm)
    except pasm.AsmError as e:
        return {"ok": False, "stage": "assemble", "msg": str(e)}
    name = prog.name or "editor"

    def program(n):
        if n in (name, "editor"):
            return pasm.assemble(asm)
        return pasm.assemble(open(prog_path(n)).read())
    tp.program = program
    ns = {k: getattr(tp, k) for k in dir(tp) if not k.startswith(("_", "test_"))}
    ns.update(PROGRAM=name, prog=prog, isa=isa, pad_name=pad_name, PERIOD_PS=PERIOD_PS)
    out = io.StringIO()
    try:
        with contextlib.redirect_stdout(out):
            exec(compile(setup, "setup", "exec"), ns)
    except Exception as e:
        tb = [f for f in traceback.extract_tb(e.__traceback__) if f.filename == "setup"]
        src = setup.splitlines()
        where = "".join(f"line {f.lineno}: {src[f.lineno - 1].strip()}\n" for f in tb[-1:])
        return {"ok": False, "stage": "setup", "msg": where + f"{type(e).__name__}: {e}",
                "printed": out.getvalue()}
    finally:
        tp.program = _program
    chip = ns.get("chip")
    if chip is None:
        return {"ok": False, "stage": "setup", "msg": "the setup has to leave the model in `chip`"}
    show = ns.get("show") or {}
    sig = []
    for label, pin in show.items():
        init, ed = edges(chip.trace, pin)
        sig.append({"name": label, "pin": pin, "pad": pad_name(pin), "init": init, "edges": ed})
    return {"ok": True, "name": name, "words": [f"{w:04x}" for w in prog.words],
            "config": {k: v for k, v in prog.config().items()},
            "timing": pasm.format_timing(prog) if prog.timing else "",
            "clocks": len(chip.trace), "period_ps": PERIOD_PS, "signals": sig,
            "printed": out.getvalue()}
