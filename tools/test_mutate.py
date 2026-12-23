#unit tests for tools/mutate.py site finding and mutation application
import os
import sys

import pytest

HERE = os.path.dirname(os.path.abspath(__file__))
if HERE not in sys.path:
    sys.path.insert(0, HERE)

import mutate


def ops_on(vhdl):
    sites = mutate.find_sites_in_text(vhdl, "t.vhdl")
    return [(s.line, s.op, s.orig, s.mut) for s in sites]


def test_comments_and_psl_ignored():
    src = (
        "--a and b = '0' + 1 < 2 not x\n"
        "--psl assert always a = '1' and b <= 3;\n"
        "    --indented comment: a or b /= '1'\n"
        "    x <= a; --inline: b and c = '0' + 1\n"
    )
    assert ops_on(src) == []


def test_and_or_word_boundaries():
    src = (
        "x_and <= word or order;\n"
        "y <= (a and b) xor (c xnor d) nand (e nor f);\n"
        "z <= (or enable);\n"
    )
    sites = [s for s in mutate.find_sites_in_text(src, "t.vhdl") if s.op == "and_or"]
    assert [(s.line, s.orig, s.mut) for s in sites] == [
        (1, "or", "and"),
        (2, "and", "or"),
        (3, "or", "and"),
    ]


def test_eq_neq_excludes_other_operators():
    src = (
        "constant K : integer := 1;\n"
        "when 0 => a <= b;\n"
        "if a = b and c /= d and e >= f and g <= h then\n"
        "    v := '1';\n"
        "end if;\n"
    )
    sites = [s for s in mutate.find_sites_in_text(src, "t.vhdl") if s.op == "eq_neq"]
    assert [(s.line, s.orig, s.mut) for s in sites] == [
        (3, "=", "/="),
        (3, "/=", "="),
    ]


def test_add_sub_arithmetic_vs_ranges_and_unary():
    src = (
        "signal s : std_logic_vector(TAPS - 1 downto 0);\n"
        "type arr is array (0 to N - 1) of unsigned(7 downto 0);\n"
        "for i in 0 to N - 2 loop\n"
        "    slot <= resize(addr(4 downto 0) - 1, 4);\n"
        "    x := a + b - c;\n"
        "    return -1;\n"
        "end loop;\n"
    )
    sites = [s for s in mutate.find_sites_in_text(src, "t.vhdl") if s.op == "add_sub"]
    assert [(s.line, s.orig, s.mut) for s in sites] == [
        (4, "-", "+"),
        (5, "+", "-"),
        (5, "-", "+"),
    ]


def test_bit_flip_and_strings():
    src = (
        "a <= '0';\n"
        "b <= '1';\n"
        "c <= \"01\" & x\"00\";\n"
        "d <= unsigned'(x & y);\n"
    )
    sites = [s for s in mutate.find_sites_in_text(src, "t.vhdl") if s.op == "bit_flip"]
    assert [(s.line, s.orig, s.mut) for s in sites] == [
        (1, "'0'", "'1'"),
        (2, "'1'", "'0'"),
    ]


def test_lt_le_distinguishes_signal_assignment():
    src = (
        "type arr is array (natural range <>) of unsigned(5 downto 0);\n"
        "e1 <= '0'; e2 <= '0';\n"
        "mask(i) <= '1' when i <= to_integer(cal) + 1 else '0';\n"
        "ok <= '1' when a = '1' and ((x >= 1 and x <= 7)\n"
        "           or (x >= 13 and x <= 16)) else '0';\n"
        "if a < 12 then\n"
        "    when 1 => r <= hold;\n"
        "else\n"
        "    r <= hold;\n"
        "end if;\n"
        "flag := a <= b;\n"
    )
    sites = [s for s in mutate.find_sites_in_text(src, "t.vhdl") if s.op == "lt_le"]
    assert [(s.line, s.orig, s.mut) for s in sites] == [
        (3, "<=", "<"),
        (4, "<=", "<"),
        (5, "<=", "<"),
        (6, "<", "<="),
        (11, "<=", "<"),
    ]


def test_drop_not():
    src = (
        "notify <= not ok;\n"
        "if not (a and b) then\n"
        "    x <= not y;\n"
        "end if;\n"
    )
    sites = [s for s in mutate.find_sites_in_text(src, "t.vhdl") if s.op == "drop_not"]
    assert len(sites) == 3
    assert mutate.apply_site(src, sites[0]).splitlines()[0] == "notify <= ok;"
    assert mutate.apply_site(src, sites[1]).splitlines()[1] == "if (a and b) then"
    assert mutate.apply_site(src, sites[2]).splitlines()[2] == "    x <= y;"


def test_apply_site_single_span_and_errors():
    src = "if a = '0' and b = '0' then\n    c <= '1';\nend if;\n"
    sites = mutate.find_sites_in_text(src, "t.vhdl")
    flips = [s for s in sites if s.op == "bit_flip"]
    assert len(flips) == 3
    m0 = mutate.apply_site(src, flips[0])
    m1 = mutate.apply_site(src, flips[1])
    assert m0 == "if a = '1' and b = '0' then\n    c <= '1';\nend if;\n"
    assert m1 == "if a = '0' and b = '1' then\n    c <= '1';\nend if;\n"

    bad = mutate.Site("m9999", "t.vhdl", 1, 0, 2, "and_or", "xx", "yy")
    with pytest.raises(ValueError):
        mutate.apply_site(src, bad)
    oob = mutate.Site("m9999", "t.vhdl", 99, 0, 1, "and_or", "a", "b")
    with pytest.raises(ValueError):
        mutate.apply_site(src, oob)


def test_real_vhdl_sites_deterministic_and_clean():
    s1 = mutate.find_sites()
    s2 = mutate.find_sites()
    assert s1 == s2
    assert len(s1) > 500
    assert len({s.id for s in s1}) == len(s1)
    assert {s.file for s in s1} == set(mutate.FILES)
    assert {s.op for s in s1} == set(mutate.OPS)

    cache = {f: open(os.path.join(mutate.ROOT, f), encoding="utf-8").read() for f in mutate.FILES}
    for s in s1:
        text = cache[s.file]
        ln = text.splitlines()[s.line - 1]
        assert not ln.lstrip().startswith("--")
        code, _ = mutate.code_spans(ln)
        assert s.end <= len(code)
        mut = mutate.apply_site(text, s)
        assert mut != text


def test_wilson_bounds():
    assert mutate.wilson(0, 0) == (0.0, 1.0)
    lo, hi = mutate.wilson(0, 10)
    assert lo == 0.0 and 0.2 < hi < 0.35
    lo, hi = mutate.wilson(10, 10)
    assert 0.65 < lo < 0.8 and hi == 1.0
    lo, hi = mutate.wilson(50, 100)
    assert 0.39 < lo < 0.41 and 0.59 < hi < 0.61


def test_report_counts_timeout_separately(tmp_path, capsys):
    p = tmp_path / "m.csv"
    p.write_text(
        "site,file,line,op,result,seconds\n"
        "m0001,src/vhdl/engine.vhdl,1,bit_flip,killed,10.0\n"
        "m0002,src/vhdl/engine.vhdl,2,bit_flip,timeout,900.0\n"
        "m0003,src/vhdl/engine.vhdl,3,bit_flip,survived,20.0\n"
        "m0004,src/vhdl/engine.vhdl,4,and_or,not_compiled,0.2\n",
        encoding="utf-8",
    )
    mutate.cmd_report(type("A", (), {"csv": str(p)})())
    out = capsys.readouterr().out
    assert "3 compiled, 1 not compiled, 1 timeout" in out
    assert "score: 1/3" in out
