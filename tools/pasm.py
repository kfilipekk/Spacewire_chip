#assembler, pio style. one program per file:
#
#   .program uart_tx
#   .side_set 1
#   .wrap_target
#       pull block      side 1 [3]
#       set x, 7        side 0
#   bit:
#       out pins, 1     [2]
#       jmp x--, bit
#   .wrap
#
#comments start with ; and numbers can be 0x.., 0b.., a .define name or a
#label, its address

import argparse
import os
import re
import sys

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "isa"))
import isa  # noqa: E402

WAIT_EVENTS = {n: i for i, n in enumerate(isa.WAIT_EVENT)}


class AsmError(Exception):
    pass


class Program:
    def __init__(self):
        self.name = None
        self.words = []
        self.side_n = 0
        self.side_opt = False
        self.wrap_target = None
        self.wrap = None
        self.labels = {}
        self.defines = {}

    def config(self):
        #what the host writes into the engine next to the program
        top = (len(self.words) - 1) if self.wrap is None else self.wrap
        return {"side_n": self.side_n, "side_opt": self.side_opt,
                "wrap_top": top, "wrap_bottom": self.wrap_target or 0}


def _num(tok, prog, line):
    tok = tok.strip()
    if tok in prog.defines:
        return prog.defines[tok]
    if tok in prog.labels:
        return prog.labels[tok]
    try:
        return int(tok, 0)
    except ValueError:
        raise AsmError(f"line {line}: not a number: {tok!r}")


def _split_args(s):
    return [a.strip() for a in s.split(",")] if s.strip() else []


def _encode(mn, args, prog, line):
    a = args
    n = lambda t: _num(t, prog, line)

    def pick(table, name):
        if name not in table:
            raise AsmError(f"line {line}: {mn}: {name!r} is not one of {table}")
        return table.index(name)

    if mn == "nop":
        return isa.OP_MOV, (1 << 6) | 1  #mov y, y
    if mn == "jmp":
        cond, tgt = ("always", a[0]) if len(a) == 1 else (a[0], a[1])
        if tgt in prog.labels:
            addr = prog.labels[tgt]
        else:
            addr = n(tgt)
        return isa.OP_JMP, (pick(isa.JMP_COND, cond) << 6) | (addr & 63)
    if mn == "wait":
        words = " ".join(a).split()
        if len(words) == 1 and words[0] in WAIT_EVENTS:
            return isa.OP_WAIT, (1 << 8) | (3 << 6) | WAIT_EVENTS[words[0]]
        if len(words) != 3:
            raise AsmError(f"line {line}: wait <pol> <gpio|pin|irq> <n> or wait <event>")
        pol, src, idx = n(words[0]), pick(isa.WAIT_SRC, words[1]), n(words[2])
        return isa.OP_WAIT, ((pol & 1) << 8) | (src << 6) | (idx & 63)
    if mn in ("in", "out"):
        table = isa.IN_SRC if mn == "in" else isa.OUT_DST
        cnt = n(a[1])
        if not 1 <= cnt <= 32:
            raise AsmError(f"line {line}: bit count {cnt} not in 1..32")
        op = isa.OP_IN if mn == "in" else isa.OP_OUT
        return op, (pick(table, a[0]) << 6) | (cnt & 31)
    if mn in ("push", "pull"):
        words = " ".join(a).split()
        sub = 0 if mn == "push" else 1
        cond = "iffull" if mn == "push" else "ifempty"
        block = "noblock" not in words
        return isa.OP_FIFO, (sub << 7) | ((cond in words) << 6) | (block << 5)
    if mn == "irq":
        words = " ".join(a).split()
        clear, wait = "clear" in words, "wait" in words
        idx = n(words[-1])
        return isa.OP_FIFO, (2 << 7) | (clear << 6) | (wait << 5) | (idx & 7)
    if mn in ("add", "sub"):
        mn, a = "mov", [a[0], f"{mn} {a[1]}"]
    if mn == "mov":
        dst, src = a[0], a[1].split()
        op = 0
        if len(src) == 2:
            op = pick(isa.MOV_OP, src[0])
            src = src[1]
        else:
            src = src[0]
            if src.startswith(("!", "~")):
                op, src = 1, src[1:]
        return isa.OP_MOV, (pick(isa.MOV_DST, dst) << 6) | (op << 4) | pick(isa.MOV_SRC, src)
    if mn == "set":
        return isa.OP_SET, (pick(isa.SET_DST, a[0]) << 6) | (n(a[1]) & 63)
    if mn in isa.EXT_SUB:
        flags = isa.EXT_FLAGS[mn]
        arg = 0
        for w in " ".join(a).split():
            pick(list(flags), w)
            arg |= flags[w]
        return isa.OP_EXT, (isa.EXT_SUB.index(mn) << 6) | arg
    if mn == "ext":
        return isa.OP_EXT, n(a[0]) & 511
    raise AsmError(f"line {line}: unknown instruction {mn!r}")


def assemble(text, defines=None):
    #defines given here win over the program's own, a host setting
    prog = Program()
    body = []
    #first pass: directives, labels, and where each instruction lands
    for lineno, raw in enumerate(text.splitlines(), 1):
        line = raw.split(";")[0].strip()
        if not line:
            continue
        m = re.match(r"^([A-Za-z_]\w*):\s*(.*)$", line)
        if m:
            prog.labels[m.group(1)] = len(body)
            line = m.group(2).strip()
            if not line:
                continue
        if line.startswith("."):
            d, _, rest = line.partition(" ")
            rest = rest.strip()
            if d == ".program":
                prog.name = rest
            elif d == ".side_set":
                parts = rest.split()
                prog.side_n = _num(parts[0], prog, lineno)
                prog.side_opt = "opt" in parts
                if not 0 <= prog.side_n + prog.side_opt <= 3:
                    raise AsmError(f"line {lineno}: side_set takes 0..3 bits, opt counts one")
            elif d == ".define":
                name, val = rest.split(None, 1)
                prog.defines[name] = _num(val, prog, lineno)
                if defines and name in defines:
                    prog.defines[name] = defines[name]
            elif d == ".wrap_target":
                prog.wrap_target = len(body)
            elif d == ".wrap":
                prog.wrap = len(body) - 1
            else:
                raise AsmError(f"line {lineno}: unknown directive {d}")
            continue
        body.append((lineno, line))

    if len(body) > 64:
        raise AsmError(f"{len(body)} instructions, an engine pair holds 64")

    #second pass: encode
    #with opt the side field has an enable bit on top of the value
    field = prog.side_n + prog.side_opt
    delay_bits = 4 - field
    for lineno, line in body:
        delay = 0
        m = re.search(r"\[\s*([^\]]+)\]\s*$", line)
        if m:
            delay = _num(m.group(1), prog, lineno)
            line = line[:m.start()].strip()
        side = None
        m = re.search(r"\bside\s+(\S+)\s*$", line)
        if m:
            side = _num(m.group(1), prog, lineno)
            line = line[:m.start()].strip()
        if delay >= (1 << delay_bits):
            raise AsmError(f"line {lineno}: delay {delay} needs more than {delay_bits} bits")
        if side is None:
            if prog.side_n and not prog.side_opt:
                raise AsmError(f"line {lineno}: side set is not optional here")
            side = 0
        elif side >= (1 << prog.side_n):
            raise AsmError(f"line {lineno}: side {side} does not fit {prog.side_n} bits")
        elif prog.side_opt:
            side |= 1 << prog.side_n
        mn, _, rest = line.partition(" ")
        op, arg = _encode(mn.lower(), _split_args(rest), prog, lineno)
        d = (side << delay_bits) | delay if field else delay
        prog.words.append(isa.word(op, d, arg))
    return prog


def main():
    ap = argparse.ArgumentParser(description="assemble a program for one engine")
    ap.add_argument("src")
    ap.add_argument("-o", "--out", help="hex file, one word a line")
    args = ap.parse_args()
    prog = assemble(open(args.src).read())
    lines = [f"{w:04x}" for w in prog.words]
    if args.out:
        open(args.out, "w").write("\n".join(lines) + "\n")
    else:
        print("\n".join(lines))
    print(f"{prog.name}: {len(prog.words)} words, {prog.config()}", file=sys.stderr)


if __name__ == "__main__":
    main()
