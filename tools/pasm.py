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


class TimingError(AsmError):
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
        self.timing = []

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


def _bound(tok, prog, line):
    #cycle bound from a .define or integer literal, non-negative
    tok = tok.strip()
    if tok in prog.defines:
        v = prog.defines[tok]
    else:
        try:
            v = int(tok, 0)
        except ValueError:
            raise AsmError(f"line {line}: not a cycle bound: {tok!r}")
    if v < 0:
        raise AsmError(f"line {line}: negative cycle bound: {v}")
    return v


def _cfg(prog, end_sentinel=None):
    #static control flow graph and non-stall cycle costs matching tools/iss.py:
    #every instruction takes 1 + delay clocks when not stalled, except irq wait
    #which sets the flag and stalls at least one clock before clearing (2 + delay)
    n = len(prog.words)
    cfg = prog.config()
    wt, wb = cfg["wrap_top"], cfg["wrap_bottom"]
    succ, cost, blocking = {}, {}, {}
    for i, w in enumerate(prog.words):
        op, d, arg = isa.split(w)
        _, _, delay = isa.side_delay(d, prog.side_n, prog.side_opt)
        c = 1 + delay
        blk = False
        if op == isa.OP_WAIT:
            blk = True
        elif op == isa.OP_FIFO:
            sub = arg >> 7
            if sub in (0, 1):
                blk = bool((arg >> 5) & 1)
            elif sub == 2:
                clear, wait = (arg >> 6) & 1, (arg >> 5) & 1
                if not clear and wait:
                    c = 2 + delay
                    blk = True
        cost[i] = c
        blocking[i] = blk
        if end_sentinel is not None and i == n - 1 and prog.wrap is None:
            ft = end_sentinel
        elif i == wt:
            ft = wb
        else:
            ft = (i + 1) % 64
        if op == isa.OP_JMP:
            cond, addr = arg >> 6, arg & 63
            raw = [addr] if cond == 0 else [addr, ft]
        elif (op == isa.OP_MOV and (arg >> 6) == 4) or (op == isa.OP_OUT and (arg >> 6) == 5):
            raw = []
        else:
            raw = [ft]
        seen = []
        for v in raw:
            if (0 <= v < n or v == end_sentinel) and v not in seen:
                seen.append(v)
        succ[i] = seen
    return succ, cost, blocking


def _doms(succ, entry):
    #dominators over nodes reachable from entry
    reach = set()
    q = [entry]
    while q:
        u = q.pop()
        if u in reach or u not in succ:
            continue
        reach.add(u)
        q.extend(succ[u])
    preds = {u: [] for u in reach}
    for u in reach:
        for v in succ[u]:
            if v in reach:
                preds[v].append(u)
    dom = {u: set(reach) for u in reach}
    dom[entry] = {entry}
    changed = True
    while changed:
        changed = False
        for u in reach:
            if u == entry:
                continue
            new = {u} | set.intersection(*(dom[p] for p in preds[u]))
            if new != dom[u]:
                dom[u] = new
                changed = True
    return dom, preds


def _find_cycle(nodes, edges):
    #one directed cycle inside nodes for error reporting
    state = {}  #0 visiting, 1 done
    parent = {}
    for root in sorted(nodes):
        if root in state:
            continue
        stack = [(root, iter(edges.get(root, ())))]
        state[root] = 0
        while stack:
            u, it = stack[-1]
            try:
                v = next(it)
            except StopIteration:
                state[u] = 1
                stack.pop()
                continue
            if v not in nodes:
                continue
            if state.get(v) == 0:
                cyc = [v, u]
                cur = u
                while cur != v:
                    cur = parent[cur]
                    cyc.append(cur)
                cyc.reverse()
                return cyc
            if v not in state:
                parent[v] = u
                state[v] = 0
                stack.append((v, iter(edges.get(v, ()))))
    return []


def _fmt_pc(pc, lbls):
    names = lbls.get(pc)
    return f"{pc} ({'/'.join(names)})" if names else str(pc)


def _dag_bounds(nodes, edges, cost, blocking, start, end, lbls, what, line):
    #exact min/max cycle and blocking counts on the active subgraph start -> end
    fwd = set()
    q = [start]
    while q:
        u = q.pop()
        if u in fwd or u not in nodes:
            continue
        fwd.add(u)
        q.extend(v for v in edges.get(u, ()) if v in nodes)
    if end not in fwd:
        raise TimingError(f"line {line}: no static path for {what}")
    rev = {u: [] for u in fwd}
    for u in fwd:
        for v in edges.get(u, ()):
            if v in fwd:
                rev[v].append(u)
    bwd = set()
    q = [end]
    while q:
        u = q.pop()
        if u in bwd:
            continue
        bwd.add(u)
        q.extend(rev[u])
    active = fwd & bwd

    indeg = {u: 0 for u in active}
    for u in active:
        for v in edges.get(u, ()):
            if v in active:
                indeg[v] += 1
    order = []
    ready = [u for u in active if indeg[u] == 0]
    while ready:
        u = ready.pop()
        order.append(u)
        for v in edges.get(u, ()):
            if v in active:
                indeg[v] -= 1
                if indeg[v] == 0:
                    ready.append(v)
    if len(order) < len(active):
        rem = active - set(order)
        cyc = _find_cycle(rem, edges)
        path = " -> ".join(_fmt_pc(p, lbls) for p in cyc)
        raise TimingError(f"line {line}: unbounded inner cycle in {what}: {path}")

    inf = 1 << 30
    mn = {u: inf for u in active}
    mx = {u: -1 for u in active}
    wmn = {u: inf for u in active}
    wmx = {u: -1 for u in active}
    mn[start] = mx[start] = 0
    wmn[start] = wmx[start] = 0
    for u in order:
        if u == end:
            continue
        c = cost[u]
        b = int(blocking[u])
        for v in edges.get(u, ()):
            if v not in active:
                continue
            if mn[u] + c < mn[v]:
                mn[v] = mn[u] + c
            if mx[u] + c > mx[v]:
                mx[v] = mx[u] + c
            if wmn[u] + b < wmn[v]:
                wmn[v] = wmn[u] + b
            if wmx[u] + b > wmx[v]:
                wmx[v] = wmx[u] + b
    return mn[end], mx[end], wmn[end], wmx[end]


def _labels_by_pc(prog):
    by_pc = {}
    for name, pc in prog.labels.items():
        by_pc.setdefault(pc, []).append(name)
    return by_pc


def check_path(prog, start_pc, end_pc, what="", line=0):
    #exact min/max non-stall cycles on all acyclic paths leaving start_pc
    #(inclusive) until first reaching end_pc (exclusive), without revisiting
    #start_pc or end_pc in between
    n = len(prog.words)
    if not 0 <= start_pc < n:
        raise TimingError(f"line {line}: start label has no instruction in {what}")
    if end_pc == n and prog.wrap is not None:
        raise TimingError(f"line {line}: end label past .wrap is unreachable in {what}")
    if not 0 <= end_pc <= n:
        raise TimingError(f"line {line}: end label out of range in {what}")
    sentinel = n if end_pc == n else None
    succ, cost, blocking = _cfg(prog, end_sentinel=sentinel)
    lbls = _labels_by_pc(prog)
    if start_pc == end_pc:
        end_node = -1
        nodes = set(range(n)) | {end_node}
        edges = {u: [end_node if v == start_pc else v for v in succ[u]] for u in range(n)}
        edges[end_node] = []
    else:
        end_node = end_pc
        nodes = set(range(n)) | ({n} if sentinel is not None else set())
        edges = {}
        for u in range(n):
            if u == end_node:
                edges[u] = []
            else:
                edges[u] = [v for v in succ[u] if v != start_pc]
        if sentinel is not None:
            edges[sentinel] = []
    return _dag_bounds(nodes, edges, cost, blocking, start_pc, end_node, lbls, what, line)


def check_loop(prog, head_pc, what="", line=0):
    #exact min/max non-stall cycles for one iteration of the natural loop
    #headed at head_pc (back-edges u -> head_pc where head_pc dominates u)
    n = len(prog.words)
    if not 0 <= head_pc < n:
        raise TimingError(f"line {line}: loop label has no instruction in {what}")
    succ, cost, blocking = _cfg(prog)
    lbls = _labels_by_pc(prog)
    dom, preds = _doms(succ, 0)
    if head_pc not in dom:
        dom, preds = _doms(succ, head_pc)
    back = [u for u in dom if head_pc in succ[u] and head_pc in dom[u]]
    if not back:
        raise TimingError(f"line {line}: {what} is not a loop header (no back-edge)")
    body = {head_pc}
    stack = list(back)
    while stack:
        u = stack.pop()
        if u not in body:
            body.add(u)
            stack.extend(preds[u])
    end_node = -1
    nodes = body | {end_node}
    edges = {u: [end_node if v == head_pc else v for v in succ[u] if v in body] for u in body}
    edges[end_node] = []
    return _dag_bounds(nodes, edges, cost, blocking, head_pc, end_node, lbls, what, line)


def _verify_timing(prog, specs):
    for lineno, kind, toks in specs:
        if kind == ".expect_cycles":
            if len(toks) not in (3, 4):
                raise AsmError(f"line {lineno}: .expect_cycles <start> <end> <min> [max]")
            s_lbl, e_lbl = toks[0], toks[1]
            for name in (s_lbl, e_lbl):
                if name not in prog.labels:
                    raise AsmError(f"line {lineno}: unknown label {name!r}")
            lo = _bound(toks[2], prog, lineno)
            hi = _bound(toks[3], prog, lineno) if len(toks) == 4 else lo
            if lo > hi:
                raise AsmError(f"line {lineno}: min cycles {lo} > max cycles {hi}")
            what = f"{s_lbl} -> {e_lbl}"
            mn, mx, wmn, wmx = check_path(prog, prog.labels[s_lbl], prog.labels[e_lbl], what, lineno)
            if mn < lo or mx > hi:
                got = f"{mn}" if mn == mx else f"{mn}..{mx}"
                exp = f"{lo}" if lo == hi else f"{lo}..{hi}"
                raise TimingError(f"line {lineno}: {what} takes {got} cycles, expected {exp}")
            prog.timing.append({
                "kind": kind, "line": lineno, "start": s_lbl, "end": e_lbl,
                "min": mn, "max": mx, "bound_min": lo, "bound_max": hi,
                "waits_min": wmn, "waits_max": wmx,
            })
        elif kind == ".max_loop":
            if len(toks) != 2:
                raise AsmError(f"line {lineno}: .max_loop <label> <max>")
            lbl = toks[0]
            if lbl not in prog.labels:
                raise AsmError(f"line {lineno}: unknown label {lbl!r}")
            hi = _bound(toks[1], prog, lineno)
            what = f"loop {lbl!r}"
            mn, mx, wmn, wmx = check_loop(prog, prog.labels[lbl], what, lineno)
            if mx > hi:
                raise TimingError(f"line {lineno}: {what} takes up to {mx} cycles (min {mn}), max {hi}")
            prog.timing.append({
                "kind": kind, "line": lineno, "start": lbl, "end": lbl,
                "min": mn, "max": mx, "bound_min": None, "bound_max": hi,
                "waits_min": wmn, "waits_max": wmx,
            })
        elif kind == ".loop_cycles":
            if len(toks) not in (2, 3):
                raise AsmError(f"line {lineno}: .loop_cycles <label> <min> [max]")
            lbl = toks[0]
            if lbl not in prog.labels:
                raise AsmError(f"line {lineno}: unknown label {lbl!r}")
            lo = _bound(toks[1], prog, lineno)
            hi = _bound(toks[2], prog, lineno) if len(toks) == 3 else lo
            if lo > hi:
                raise AsmError(f"line {lineno}: min cycles {lo} > max cycles {hi}")
            what = f"loop {lbl!r}"
            mn, mx, wmn, wmx = check_loop(prog, prog.labels[lbl], what, lineno)
            if mn < lo or mx > hi:
                got = f"{mn}" if mn == mx else f"{mn}..{mx}"
                exp = f"{lo}" if lo == hi else f"{lo}..{hi}"
                raise TimingError(f"line {lineno}: {what} takes {got} cycles, expected {exp}")
            prog.timing.append({
                "kind": kind, "line": lineno, "start": lbl, "end": lbl,
                "min": mn, "max": mx, "bound_min": lo, "bound_max": hi,
                "waits_min": wmn, "waits_max": wmx,
            })


def format_timing(prog):
    #concise static timing summary for --wcet / --timing
    name = prog.name or "<unnamed>"
    if not prog.timing:
        return f"{name}: no timing directives"
    out = [f"{name}: {len(prog.timing)} timing assertions passed"]
    for r in prog.timing:
        span = f"{r['min']}" if r["min"] == r["max"] else f"{r['min']}..{r['max']}"
        if r["waits_max"] == 0:
            note = "exact"
        elif r["waits_min"] == r["waits_max"]:
            w = r["waits_max"]
            note = f"non-stall, {w} wait" if w == 1 else f"non-stall, {w} waits"
        else:
            note = f"non-stall, {r['waits_min']}..{r['waits_max']} waits"
        if r["kind"] == ".max_loop":
            spec = f"max_loop {r['start']} <= {r['bound_max']}"
        elif r["kind"] == ".loop_cycles":
            b = f"{r['bound_min']}" if r["bound_min"] == r["bound_max"] else f"{r['bound_min']}..{r['bound_max']}"
            spec = f"loop_cycles {r['start']} in {b}"
        else:
            b = f"{r['bound_min']}" if r["bound_min"] == r["bound_max"] else f"{r['bound_min']}..{r['bound_max']}"
            spec = f"expect_cycles {r['start']} -> {r['end']} in {b}"
        out.append(f"  {spec}: {span} cycles ({note}) OK")
    return "\n".join(out)


def assemble(text, defines=None):
    #defines given here win over the program's own, a host setting
    prog = Program()
    body = []
    specs = []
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
            elif d in (".expect_cycles", ".max_loop", ".loop_cycles"):
                specs.append((lineno, d, rest.split()))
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
    if specs:
        _verify_timing(prog, specs)
    return prog


def main():
    ap = argparse.ArgumentParser(description="assemble a program for one engine")
    ap.add_argument("src")
    ap.add_argument("-o", "--out", help="hex file, one word a line")
    ap.add_argument("--wcet", "--timing", action="store_true",
                    help="print static cycle timing summary")
    args = ap.parse_args()
    try:
        prog = assemble(open(args.src).read())
    except AsmError as e:
        print(f"error: {e}", file=sys.stderr)
        sys.exit(1)
    lines = [f"{w:04x}" for w in prog.words]
    if args.out:
        open(args.out, "w").write("\n".join(lines) + "\n")
    else:
        print("\n".join(lines))
    print(f"{prog.name}: {len(prog.words)} words, {prog.config()}", file=sys.stderr)
    if args.wcet:
        print(format_timing(prog), file=sys.stderr)


if __name__ == "__main__":
    main()
