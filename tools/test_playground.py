#the playground's examples (web/examples.py) on the model, as the browser
#runs them: each assembles, runs and decodes what it sent

import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "web"))
import play  # noqa: E402

WANT = {
    "manchester": "decoded: b'U\\xd5hi'",
    "spw": "received: [18, 52, 'eop', ('time', 42), 254, 'eep', 0, 128, 'eop']",
    "m1553": "data    0x1234 parity ok",
    "can": "transmitter saw the ack: True",
    "uart": "b'hello, orbit'",
    "spi": "engine got: ['0x3c', '0xa5', '0x81']",
    "i2c": "read back: ['0xde', '0xad']",
    "i2c_target": "target got: ['0x22', '0x33']",
}


def test_every_example_decodes():
    exs = play.examples()
    assert {e["key"] for e in exs} >= set(WANT) | {"pps"}
    for ex in exs:
        r = play.run(ex["asm"], ex["setup"])
        assert r["ok"], (ex["key"], r.get("msg"))
        assert r["signals"] and all(s["edges"] for s in r["signals"]), ex["key"]
        if ex["key"] in WANT:
            assert WANT[ex["key"]] in r["printed"], (ex["key"], r["printed"])


def test_pps_stamps_within_a_tap():
    ex = next(e for e in play.examples() if e["key"] == "pps")
    r = play.run(ex["asm"], ex["setup"])
    errs = [int(line.split("error")[1].split()[0]) for line in r["printed"].splitlines()]
    assert len(errs) == 8 and max(abs(e) for e in errs) <= 180, errs


def test_errors_come_back_with_their_line():
    r = play.run(".program x\n    bogus 1\n", "chip = Chip()")
    assert not r["ok"] and r["stage"] == "assemble" and "line 2" in r["msg"]
    r = play.run(".program x\n    nop\n", "chip = Chip()\nx = 1 / 0")
    assert not r["ok"] and r["stage"] == "setup" and r["msg"].startswith("line 2: x = 1 / 0")


def test_the_editor_replaces_the_program_it_names():
    #a helper that loads spw_tx by name gets the editor's text: a broken
    #copy in the editor breaks the run
    ex = next(e for e in play.examples() if e["key"] == "spw")
    r = play.run(ex["asm"].replace("out pins, 1", "out null, 1"), ex["setup"])
    assert not r["ok"] or "received: [18, 52" not in r["printed"]
