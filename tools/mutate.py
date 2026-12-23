#mutation testing harness for the vhdl rtl against the cocotb suite.
#
#python3 tools/mutate.py list
#python3 tools/mutate.py run --n 12 --seed 1 --jobs 2 --tests test_lockstep
#python3 tools/mutate.py report
import argparse
import csv
import math
import os
import random
import re
import shutil
import signal
import subprocess
import sys
import time
import xml.etree.ElementTree as ET
from collections import Counter
from concurrent.futures import ThreadPoolExecutor, as_completed
from dataclasses import dataclass

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
FILES = [
    "src/vhdl/engine.vhdl",
    "src/vhdl/host_spi.vhdl",
    "src/vhdl/pemu_core.vhdl",
    "src/vhdl/tdc.vhdl",
]
OPS = ("and_or", "eq_neq", "add_sub", "bit_flip", "lt_le", "drop_not")
CSV_DEFAULT = os.path.join(ROOT, "test", "sim_build", "mutate.csv")
WORK_DEFAULT = os.path.join(ROOT, "test", "sim_build", "mutate_work")
CAPPED_DEFAULT = os.path.join(os.environ.get("TT_HOME", os.path.expanduser("~/Code/tt/ihp")),
                              "bin", "capped")
FIELDS = ["site", "file", "line", "op", "result", "seconds"]

#directories needed in a scratch copy to build vhdl and run cocotb tests
COPY_DIRS = ["scripts", "src", "test", "tools", "programs", "host", "heldout", "regs", "isa", "sdk"]
SKIP_NAMES = {"sim_build", "__pycache__", ".pytest_cache", "results.xml"}
SKIP_EXT = (".fst", ".vcd", ".hier", ".pyc")

#keywords that cannot end the left operand of a binary + or -
UNARY_PREV = {
    "return", "when", "then", "else", "elsif", "is", "to", "downto", "of",
    "in", "out", "inout", "and", "or", "xor", "xnor", "nand", "nor", "not",
    "mod", "rem", "case", "if", "while", "for", "loop", "with", "select",
}
COND_KW = re.compile(r"(?<![A-Za-z0-9_])(?:if|elsif|when|while|until|return|assert|and|or|xor|not)(?![A-Za-z0-9_])",
                     re.IGNORECASE)
ANCHOR_KW = re.compile(r"(?:=>|(?<![A-Za-z0-9_])(?:then|loop|begin)(?![A-Za-z0-9_]))", re.IGNORECASE)
ELSE_KW = re.compile(r"(?<![A-Za-z0-9_])else(?![A-Za-z0-9_])", re.IGNORECASE)


@dataclass(frozen=True)
class Site:
    id: str
    file: str
    line: int
    col: int
    end: int
    op: str
    orig: str
    mut: str


def code_spans(line):
    #return (code_before_comment, list of (start, end) outside string literals)
    spans = []
    in_str = False
    seg_start = 0
    i = 0
    n = len(line)
    while i < n:
        ch = line[i]
        if in_str:
            if ch == '"':
                if i + 1 < n and line[i + 1] == '"':
                    i += 2
                    continue
                in_str = False
                seg_start = i + 1
            i += 1
            continue
        if ch == '"':
            if i > seg_start:
                spans.append((seg_start, i))
            in_str = True
            i += 1
            continue
        if ch == "-" and i + 1 < n and line[i + 1] == "-":
            if i > seg_start:
                spans.append((seg_start, i))
            return line[:i], spans
        i += 1
    if not in_str and n > seg_start:
        spans.append((seg_start, n))
    return line, spans


def paren_depth(text):
    d = 0
    in_str = False
    i = 0
    n = len(text)
    while i < n:
        ch = text[i]
        if in_str:
            if ch == '"':
                if i + 1 < n and text[i + 1] == '"':
                    i += 2
                    continue
                in_str = False
        elif ch == '"':
            in_str = True
        elif ch == "(":
            d += 1
        elif ch == ")":
            d -= 1
        i += 1
    return d


def is_le_comparison(stmt_prefix):
    #distinguish relational <= from signal assignment <=
    if paren_depth(stmt_prefix) > 0:
        return True
    tail = stmt_prefix
    m = None
    for m in ANCHOR_KW.finditer(tail):
        pass
    if m:
        tail = tail[m.end():]
    #in if/else blocks without a prior <=, else starts a fresh assignment branch
    if "<=" not in tail:
        me = None
        for me in ELSE_KW.finditer(tail):
            pass
        if me:
            tail = tail[me.end():]
    if "<=" in tail or ":=" in tail:
        return True
    return bool(COND_KW.search(tail))


def is_arith_pm(code, pos):
    #check binary + or - in arithmetic, excluding downto/to range bounds and unary signs
    before = code[:pos]
    after = code[pos + 1:]
    bs = before.rstrip()
    as_ = after.lstrip()
    if not bs or not as_:
        return False
    if not re.search(r"[A-Za-z0-9_)'\"]$", bs):
        return False
    if not re.match(r"^[A-Za-z0-9_('\"]", as_):
        return False
    mw = re.search(r"([A-Za-z_][A-Za-z0-9_]*)$", bs)
    if mw and mw.group(1).lower() in UNARY_PREV:
        return False
    if re.match(r"[^()]*\bdownto\b", after, re.IGNORECASE):
        return False
    if re.search(r"\bdownto\b[^()]*$", before, re.IGNORECASE):
        return False
    if (re.search(r"\bto\b[^();]*$", before, re.IGNORECASE)
            and re.match(r"[^();]*(?:\bloop\b|\bgenerate\b|\))", after, re.IGNORECASE)):
        return False
    return True


def find_sites_in_text(text, file_label):
    #enumerate candidate mutation sites in one vhdl source string (id filled later)
    raw = []
    stmt = ""
    for lineno, line in enumerate(text.splitlines(), 1):
        code, spans = code_spans(line)
        if not code.strip():
            continue
        #track semicolon-delimited statement prefix at each column on this line
        line_stmt_base = stmt
        for s0, s1 in spans:
            seg = code[s0:s1]
            #and <-> or
            for m in re.finditer(r"(?<![A-Za-z0-9_])(and|or)(?![A-Za-z0-9_])", seg, re.IGNORECASE):
                orig = m.group(1)
                mut = "or" if orig.lower() == "and" else "and"
                raw.append((lineno, s0 + m.start(1), s0 + m.end(1), "and_or", orig, mut))
            #= <-> /=
            for m in re.finditer(r"/=|(?<![/<>:!])=(?![=>])", seg):
                orig = m.group(0)
                mut = "=" if orig == "/=" else "/="
                raw.append((lineno, s0 + m.start(), s0 + m.end(), "eq_neq", orig, mut))
            #+ <-> - in arithmetic
            for m in re.finditer(r"[+-]", seg):
                pos = s0 + m.start()
                if is_arith_pm(code, pos):
                    orig = m.group(0)
                    mut = "-" if orig == "+" else "+"
                    raw.append((lineno, pos, pos + 1, "add_sub", orig, mut))
            #'0' <-> '1'
            for m in re.finditer(r"'([01])'", seg):
                orig = m.group(0)
                mut = "'1'" if m.group(1) == "0" else "'0'"
                raw.append((lineno, s0 + m.start(), s0 + m.end(), "bit_flip", orig, mut))
            #< <-> <=
            for m in re.finditer(r"<=|(?<!<)<(?![=>])", seg):
                pos = s0 + m.start()
                orig = m.group(0)
                if orig == "<":
                    raw.append((lineno, pos, pos + 1, "lt_le", "<", "<="))
                else:
                    #prefix of current statement up to this <=
                    prefix = line_stmt_base + code[:pos]
                    if ";" in prefix:
                        prefix = prefix.rsplit(";", 1)[1]
                    if is_le_comparison(prefix):
                        raw.append((lineno, pos, pos + 2, "lt_le", "<=", "<"))
            #drop not
            for m in re.finditer(r"(?<![A-Za-z0-9_])not(?![A-Za-z0-9_])([ \t]*)", seg, re.IGNORECASE):
                raw.append((lineno, s0 + m.start(), s0 + m.end(), "drop_not", m.group(0), ""))
        #advance statement buffer across lines, resetting after any semicolon outside strings
        cur = stmt
        for s0, s1 in spans:
            part = code[s0:s1]
            if ";" in part:
                cur = part.rsplit(";", 1)[1]
            else:
                cur += part
        stmt = cur + "\n"
    raw.sort(key=lambda r: (r[0], r[1], OPS.index(r[3])))
    return [Site("", file_label, ln, c0, c1, op, orig, mut) for ln, c0, c1, op, orig, mut in raw]


def find_sites(root=ROOT, files=None):
    #deterministic list of all mutation sites across target vhdl files
    files = list(files) if files is not None else list(FILES)
    sites = []
    idx = 0
    for rel in files:
        path = os.path.join(root, rel)
        text = open(path, encoding="utf-8").read()
        for s in find_sites_in_text(text, rel):
            idx += 1
            sites.append(Site(f"m{idx:04d}", s.file, s.line, s.col, s.end, s.op, s.orig, s.mut))
    return sites


def apply_site(text, site):
    #apply one mutation site to source text and return mutated text
    lines = text.splitlines(keepends=True)
    if site.line < 1 or site.line > len(lines):
        raise ValueError(f"line {site.line} out of range for {site.file}")
    ln = lines[site.line - 1]
    actual = ln[site.col:site.end]
    if actual != site.orig:
        raise ValueError(f"{site.file}:{site.line}:{site.col} expected {site.orig!r}, got {actual!r}")
    lines[site.line - 1] = ln[:site.col] + site.mut + ln[site.end:]
    return "".join(lines)


def mutated_line(root, site):
    #return stripped original and mutated line text for reporting
    lines = open(os.path.join(root, site.file), encoding="utf-8").read().splitlines()
    ln = lines[site.line - 1]
    mut = ln[:site.col] + site.mut + ln[site.end:]
    return ln.strip(), mut.strip()


def wilson(k, n, z=1.96):
    #95% wilson score interval on k / n
    if not n:
        return 0.0, 1.0
    p = k / n
    d = 1.0 + z * z / n
    c = (p + z * z / (2.0 * n)) / d
    h = z * math.sqrt(p * (1.0 - p) / n + z * z / (4.0 * n * n)) / d
    return max(0.0, c - h), min(1.0, c + h)


def fmt_score(killed, compiled):
    if not compiled:
        return "-"
    lo, hi = wilson(killed, compiled)
    return f"{killed}/{compiled} ({100.0 * killed / compiled:.1f}%, 95% CI {100.0 * lo:.1f}-{100.0 * hi:.1f}%)"


def make_scratch(root, dst):
    #copy the subset of the repo needed for vhdl synth and cocotb runs
    os.makedirs(dst, exist_ok=True)

    def ignore(_src, names):
        out = set()
        for nm in names:
            if nm in SKIP_NAMES or nm.endswith(SKIP_EXT):
                out.add(nm)
        return out

    for d in COPY_DIRS:
        s = os.path.join(root, d)
        if os.path.isdir(s):
            shutil.copytree(s, os.path.join(dst, d), ignore=ignore)


def run_capped(cmd, cwd, env, timeout, capped_bin, mem_gb):
    #run a command in its own process group, optionally wrapped in capped
    full = [capped_bin, str(mem_gb)] + cmd if capped_bin and os.path.isfile(capped_bin) else cmd
    p = subprocess.Popen(
        full,
        cwd=cwd,
        env=env,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        start_new_session=True,
    )
    try:
        out, _ = p.communicate(timeout=timeout)
        return p.returncode, out.decode("utf-8", errors="replace"), False
    except subprocess.TimeoutExpired:
        try:
            os.killpg(p.pid, signal.SIGTERM)
        except ProcessLookupError:
            pass
        try:
            p.communicate(timeout=5)
        except subprocess.TimeoutExpired:
            try:
                os.killpg(p.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
            p.communicate()
        return -1, "", True


def tests_passed(results_xml):
    #verify cocotb ran at least one test and none failed or errored
    if not os.path.isfile(results_xml):
        return False
    try:
        tree = ET.parse(results_xml)
    except ET.ParseError:
        return False
    root = tree.getroot()
    cases = list(root.iter("testcase"))
    if not cases:
        return False
    if any(True for _ in root.iter("failure")) or any(True for _ in root.iter("error")):
        return False
    return True


def eval_site(site, work_base, tests, timeout, capped_bin, mem_gb, root=ROOT, tests2=None):
    #apply one mutant in a scratch copy, synth with ghdl, run cocotb tests
    t0 = time.monotonic()
    scratch = os.path.join(work_base, f"{site.id}_{os.getpid()}_{random.randrange(100000)}")
    tmp_sub = os.path.join(scratch, ".tmp")
    try:
        make_scratch(root, scratch)
        os.makedirs(tmp_sub, exist_ok=True)
        target = os.path.join(scratch, site.file)
        orig_text = open(target, encoding="utf-8").read()
        open(target, "w", encoding="utf-8").write(apply_site(orig_text, site))

        env = os.environ.copy()
        env["TMPDIR"] = tmp_sub

        rc, _out, timed_out = run_capped(
            ["./scripts/vhdl.sh"], scratch, env, min(timeout, 180), capped_bin, mem_gb
        )
        if timed_out or rc != 0:
            result = "not_compiled"
        else:
            stages = []
            for spec in (tests, tests2):
                if spec:
                    for part in spec.split(";"):
                        part = part.strip()
                        if part:
                            stages.append(part)
            result = "survived"
            for idx, mod_list in enumerate(stages):
                #compile the mutant once in stage 0, reuse sim_build in later stages
                bflag = "-B " if idx == 0 else ""
                sim_cmd = [
                    "bash", "-c",
                    f". scripts/env.sh >/dev/null && rm -f test/results.xml && "
                    f"make -C test {bflag}COCOTB_TEST_MODULES={mod_list} WAVES=0",
                ]
                rc, _out, timed_out = run_capped(sim_cmd, scratch, env, timeout, capped_bin, mem_gb)
                if timed_out:
                    result = "timeout"
                    break
                if rc != 0 or not tests_passed(os.path.join(scratch, "test", "results.xml")):
                    result = "killed"
                    break
    finally:
        shutil.rmtree(scratch, ignore_errors=True)
    dt = time.monotonic() - t0
    return {
        "site": site.id,
        "file": site.file,
        "line": site.line,
        "op": site.op,
        "result": result,
        "seconds": f"{dt:.2f}",
    }


def cmd_list(args):
    sites = find_sites(ROOT)
    if args.file:
        sites = [s for s in sites if s.file == args.file or os.path.basename(s.file) == args.file]
    if args.op:
        sites = [s for s in sites if s.op == args.op]
    for s in sites:
        print(f"{s.id}  {s.file}:{s.line}  {s.op:8s}  {s.orig!r} -> {s.mut!r}")
    by_file = Counter(s.file for s in sites)
    by_op = Counter(s.op for s in sites)
    print(f"\ntotal: {len(sites)} sites", file=sys.stderr)
    print("by file: " + ", ".join(f"{os.path.basename(f)}={by_file[f]}" for f in FILES if by_file[f]),
          file=sys.stderr)
    print("by op: " + ", ".join(f"{o}={by_op[o]}" for o in OPS if by_op[o]), file=sys.stderr)


def cmd_run(args):
    sites = find_sites(ROOT)
    if args.sites:
        want = [x.strip() for x in args.sites.split(",") if x.strip()]
        by_id = {s.id: s for s in sites}
        chosen = [by_id[i] for i in want]
    else:
        rng = random.Random(args.seed)
        n = len(sites) if args.n <= 0 or args.n >= len(sites) else args.n
        chosen = rng.sample(sites, n) if n < len(sites) else list(sites)
    os.makedirs(os.path.dirname(os.path.abspath(args.csv)), exist_ok=True)
    os.makedirs(args.work, exist_ok=True)

    done = 0
    counts = Counter()
    t0 = time.monotonic()
    with open(args.csv, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, FIELDS)
        w.writeheader()
        f.flush()
        with ThreadPoolExecutor(max_workers=args.jobs) as ex:
            futs = [
                ex.submit(eval_site, s, args.work, args.tests, args.timeout,
                          args.capped, args.mem, ROOT, args.tests2)
                for s in chosen
            ]
            for fut in as_completed(futs):
                row = fut.result()
                w.writerow(row)
                f.flush()
                done += 1
                counts[row["result"]] += 1
                print(
                    f"[{done}/{len(chosen)}] {row['site']} {row['file']}:{row['line']} "
                    f"{row['op']} -> {row['result']} ({row['seconds']}s)",
                    flush=True,
                )
    try:
        os.rmdir(args.work)
    except OSError:
        pass
    compiled = counts["killed"] + counts["survived"] + counts["timeout"]
    elapsed = time.monotonic() - t0
    print(
        f"\ndone in {elapsed:.1f}s: {fmt_score(counts['killed'], compiled)}, "
        f"timeout={counts['timeout']}, not_compiled={counts['not_compiled']}, csv={args.csv}",
        flush=True,
    )


def cmd_report(args):
    rows = list(csv.DictReader(open(args.csv, encoding="utf-8")))
    by_id = {s.id: s for s in find_sites(ROOT)}
    killed = sum(r["result"] == "killed" for r in rows)
    survived = sum(r["result"] == "survived" for r in rows)
    timed = sum(r["result"] == "timeout" for r in rows)
    not_comp = sum(r["result"] == "not_compiled" for r in rows)
    compiled = killed + survived + timed
    total_s = sum(float(r["seconds"]) for r in rows)

    print(f"mutants: {len(rows)} total, {compiled} compiled, {not_comp} not compiled, {timed} timeout")
    print(f"score: {fmt_score(killed, compiled)}")
    print(f"worker time: {total_s:.1f}s ({total_s / len(rows):.1f}s mean)" if rows else "worker time: 0.0s")

    print("\nby file\n")
    print("| file | compiled | killed | survived | not_compiled | score (95% CI) |")
    print("|---|---:|---:|---:|---:|---|")
    for fn in FILES:
        rs = [r for r in rows if r["file"] == fn]
        if not rs:
            continue
        k = sum(r["result"] == "killed" for r in rs)
        sv = sum(r["result"] == "survived" for r in rs)
        nc = sum(r["result"] == "not_compiled" for r in rs)
        print(f"| {fn} | {k + sv} | {k} | {sv} | {nc} | {fmt_score(k, k + sv)} |")

    print("\nby operator\n")
    print("| op | compiled | killed | survived | not_compiled | score (95% CI) |")
    print("|---|---:|---:|---:|---:|---|")
    for op in OPS:
        rs = [r for r in rows if r["op"] == op]
        if not rs:
            continue
        k = sum(r["result"] == "killed" for r in rs)
        sv = sum(r["result"] == "survived" for r in rs)
        nc = sum(r["result"] == "not_compiled" for r in rs)
        print(f"| {op} | {k + sv} | {k} | {sv} | {nc} | {fmt_score(k, k + sv)} |")

    surv = [r for r in rows if r["result"] == "survived"]
    print(f"\nsurviving mutants ({len(surv)})\n")
    if not surv:
        print("(none)")
        return
    for r in sorted(surv, key=lambda x: (x["file"], int(x["line"]), x["site"])):
        s = by_id.get(r["site"])
        print(f"- {r['site']} {r['file']}:{r['line']} ({r['op']})")
        if s and s.file == r["file"] and s.line == int(r["line"]):
            orig, mut = mutated_line(ROOT, s)
            print(f"  orig: {orig}")
            print(f"  mut : {mut}")


def main():
    ap = argparse.ArgumentParser(description="vhdl rtl mutation testing harness")
    sub = ap.add_subparsers(dest="cmd", required=True)

    p_list = sub.add_parser("list", help="enumerate mutation sites")
    p_list.add_argument("--file", default=None)
    p_list.add_argument("--op", choices=OPS, default=None)

    p_run = sub.add_parser("run", help="run sampled mutants against cocotb")
    p_run.add_argument("--n", type=int, default=12)
    p_run.add_argument("--seed", type=int, default=1)
    p_run.add_argument("--sites", default="",
                       help="optional comma-separated site ids to evaluate explicitly")
    p_run.add_argument("--jobs", type=int, default=2)
    p_run.add_argument("--tests", default="test_v34,test_v33,test_v32,test_v31,test_random")
    p_run.add_argument("--tests2", default="",
                       help="optional stage-2 cocotb modules run only on stage-1 survivors")
    p_run.add_argument("--csv", default=CSV_DEFAULT)
    p_run.add_argument("--timeout", type=int, default=1800)
    p_run.add_argument("--mem", type=int, default=4)
    p_run.add_argument("--capped", default=CAPPED_DEFAULT)
    p_run.add_argument("--work", default=WORK_DEFAULT)

    p_rep = sub.add_parser("report", help="summarize csv results")
    p_rep.add_argument("--csv", default=CSV_DEFAULT)

    args = ap.parse_args()
    if args.cmd == "list":
        cmd_list(args)
    elif args.cmd == "run":
        cmd_run(args)
    else:
        cmd_report(args)


if __name__ == "__main__":
    main()
