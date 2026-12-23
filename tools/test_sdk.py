#the c sdk (sdk/) against host/pemu.py and host/dtc_cal.py. sdk/test/sdk_test.c
#is built with gcc and talks spi over a pipe: each piece of a frame it
#clocks comes here, a device in python answers it byte by byte, and the
#same device class answers host/pemu.py. the frames both send for the same
#calls must be the same bytes, and what they make of the answers the same

import os
import random
import subprocess
import sys

import pytest

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "..")
SDK = os.path.join(ROOT, "sdk")
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(ROOT, "host"))
import dtc_cal  # noqa: E402
import pemu  # noqa: E402
import rmap  # noqa: E402
import tdc_cal  # noqa: E402
from iss import DTC_UNIT, INV_PS, TAP_PS, Chip  # noqa: E402
from pasm import assemble  # noqa: E402
from test_dtc_cal import GAP  # noqa: E402
from test_rmap import A4, DATA1, DATA2  # noqa: E402

CFLAGS = ["-std=c99", "-Wall", "-Wextra", "-Werror", "-pedantic"]
FS = 1000  #fs a ps


@pytest.fixture(scope="module")
def build(tmp_path_factory):
    #the test program at the default chunk and at 5 bytes, so frames go out
    #in many pieces
    d = tmp_path_factory.mktemp("sdk")
    out = {}
    for chunk in (64, 5):
        exe = str(d / ("sdk_test_%d" % chunk))
        subprocess.run(["gcc"] + CFLAGS + ["-DPEMU_CHUNK=%d" % chunk, "-I", SDK,
                        os.path.join(SDK, "pemu.c"), os.path.join(SDK, "test", "sdk_test.c"),
                        "-o", exe], check=True)
        out[chunk] = exe
    return out


class Spi:
    #the chip's spi target as a byte stream: command, address, a dummy byte
    #on a read, then words, the address counting up, held or flipping
    def __init__(self):
        self.f = []
        self.crc_en = False

    def at(self, k):
        cmd, addr = self.f[0], (self.f[1] << 8) | self.f[2]
        if cmd & pemu.HOLD:
            return addr
        if cmd & pemu.FLIP:
            return addr ^ (k & 1)
        return addr + k

    def clock(self, b):
        f = self.f
        f.append(b)
        i = len(f) - 1
        if i < 3:
            return 0
        if f[0] & 0x80:
            if i == 3:
                self.read_start()
                return 0
            if (i - 4) % 2 == 0:
                self.cur = self.get(self.at((i - 4) // 2))
                return self.cur >> 8
            return self.cur & 0xFF
        if self.crc_en:
            off = i - 3
            if off % 3 == 2:
                k = off // 3
                want = pemu.crc8(f[:5] if k == 0 else f[i - 2:i])
                assert b == want, "spi crc mismatch: got %02x want %02x" % (b, want)
                self.put(self.at(k), (f[i - 2] << 8) | f[i - 1])
            return 0
        if (i - 3) % 2:
            self.put(self.at((i - 3) // 2), (f[i - 1] << 8) | b)
        return 0

    def end(self):
        if self.f and not self.f[0] & 0x80:
            self.write_end()
        self.f = []

    def read_start(self):
        pass

    def write_end(self):
        pass

    def xfer(self, frame):
        #host/pemu.py's transport: a whole frame, cs low for the call
        got = bytes(self.clock(b) for b in frame)
        self.end()
        self.frames.append(bytes(frame))
        return got


class Fake(Spi):
    #registers that keep what is written, a status with words waiting, an rx
    #fifo and hit counters that always move, codes that change
    def __init__(self):
        super().__init__()
        self.mem = {0x8000: 0xC10C, 0x8002: 0x0340, 0x8003: 0x3FFF,
                    0x8008: 1234, 0x8009: 0x001F}
        self.n = 0
        self.wr_cnt = 0
        self.frames = []

    def put(self, addr, w):
        self.mem[addr] = w
        self.wr_cnt = (self.wr_cnt + 1) & 0xFF
        if addr == pemu.SPI_CFG:
            self.crc_en = bool(w & 1)

    def get(self, addr):
        self.n += 1
        if addr == pemu.WR_CNT:
            return self.wr_cnt
        e, r = divmod(addr - pemu.ENG_BASE, 0x20)
        if 0 <= e < 3 and r == 12:
            return (2 << 4) | (1 << 8) | (5 << 10) | 1
        if 0 <= e < 3 and r in (10, 11):
            return (self.n * 0x9E37) & 0xFFFF
        if pemu.TIME_BASE <= addr < pemu.TIME_BASE + 12:
            if addr % 4 == 3:
                return self.n
            if addr % 4 == 2:
                return ((self.n * 37) & 0xFF) | ((self.n & 1) << 8)
        return self.mem.get(addr, (addr * 0x3B1) & 0xFFFF)


class Model(Spi):
    #tools/iss.py's chip behind the frames, as test_dtc_cal drives it: a
    #clock a word written, then a gap, and a gap before a read
    def __init__(self):
        super().__init__()
        self.chip = Chip()
        self.frames = []

    def put(self, addr, w):
        self.chip.host_write(addr, w)
        self.chip.step()

    def write_end(self):
        self.chip.run(GAP)

    def read_start(self):
        self.chip.run(GAP)

    def get(self, addr):
        return self.chip.host_read(addr)


def run_c(exe, args, dev=None, stdin=""):
    #the c side: frames joined from their pieces, and its "r" lines
    proc = subprocess.Popen([exe] + args, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                            text=True)
    frames, res, cur = [], {}, b""
    if stdin:
        proc.stdin.write(stdin)
        proc.stdin.close()
    for line in proc.stdout:
        tag, rest = line.split(" ", 1)
        if tag == "x":
            end, hexs = rest.split()
            piece = bytes.fromhex(hexs)
            cur += piece
            proc.stdin.write(bytes(dev.clock(b) for b in piece).hex() + "\n")
            proc.stdin.flush()
            if end == "1":
                dev.end()
                frames.append(cur)
                cur = b""
        else:
            name, *vals = rest.split()
            assert name != "err", line
            res.setdefault(name, []).append([int(v) for v in vals])
    assert proc.wait() == 0
    assert cur == b"", "a frame left open"
    return frames, res


def program_words():
    with open(os.path.join(ROOT, "programs", "uart_tx.pasm")) as f:
        return assemble(f.read()).words


CFG = dict(in_base=3, out_base=4, out_count=2, set_base=5, set_count=3, side_base=6, side_n=1,
           side_opt=True, jmp_pin=7, wrap_top=11, wrap_bottom=2, in_right=False, out_right=True,
           push_thresh=8, pull_thresh=16, fjoin_tx=True, fjoin_rx=False,
           nco_inc=pemu.nco_inc(60_000_000, 115200),
           lc_poly=0x4599 << 17, lc_msb=True, lc_out=True, lc_in=True, lc_nrzi=True,
           lc_diff=True, lc_ones=True, lc_stuff=5, pll_on=True, pll_p=2, pll_i=8)


def seq(p, words):
    #sdk_test.c's seq(), the calls of host/pemu.py in the same order
    r = {}
    r["id"] = [[p.id()]]
    r["rev"] = [[p.rev(), p.cap(), p.cap2()]]
    p.unlock()
    p.program(0, words, **CFG)
    n = len(words)
    p.program(2, [words[i % n] for i in range(min(n + 32, 64))], pair=True)
    p.start(1)
    v = [(0x01000193 * (i + 1)) & 0xFFFFFFFF for i in range(40)]
    p.push(0, *v[:2])
    p.push(0, *v)
    w = p.pop(0)
    assert w is not None
    r["pop"] = [[1, w]]
    r["pop_all"] = [p.pop_all(0)]
    p.restart(0, 3)
    st = p.status(1)
    r["status"] = [[st["tx"], st["rx"], st["f"], st["pc"]]]
    p.stop(7)
    p.write(pemu.TMR, [1])
    p.fault_pin(True)
    p.program_tmr(words, pc=2)
    p.inject_fault(1)
    t = p.tmr_status()
    r["tmr"] = [[t["fault"], t["seu"], t["open"], t["fault_pin"]]]
    r["seu"] = [p.read(pemu.SEU, 1)]
    p.resync(5, run=False)
    p.fault_pin(False)
    p.write(pemu.TMR, [0])
    p.pins(0x3FFF0, 0x3FC00, 0x30000)
    r["taps"] = [[p.calibrate(lambda: None, 2, 3)]]
    s, rise, hits = p.last_stamp(2)
    r["stamp"] = [[round(s * 256), rise, hits]]
    rise, fall = p.ring_codes(6, 2, 3)
    r["rise"], r["fall"] = [rise], [fall]
    p.write(dtc_cal.DTC, [77 & 255])
    p.write(dtc_cal.DTC, [200 & 255])
    dtc_cal.auto(p.write, 123, 1)
    p.pin19(5, 6, False)
    p.pin19(10, 17, True)
    p.dac_set(0x8000)
    p.dac_ctrl(True, False)
    p.dac_ctrl(True, True)
    p.dac_ctrl(False, False)
    p.breakpoint(0, 12, True)
    p.breakpoint(2, 63, False)
    p.step(0x5)
    r["bp_hits"] = [[p.bp_hits()]]
    p.write(dtc_cal.DTC, [0x852A])
    tdc_cal.interleave(p, True)
    tdc_cal.interleave(p, False)
    p.write(dtc_cal.DTC, [0x8D2A])
    tdc_cal.background_cal(p, True)
    tdc_cal.background_cal(p, False)
    p.set_trim(5, 9)
    r["trim"] = [list(p.get_trim())]
    p.wdt_config(42, True, False, True, 2)
    p.wdt_kick()
    wdt = p.wdt_status()
    r["wdt"] = [[wdt["cnt"], wdt["en"], wdt["mode"], wdt["auto"],
                 wdt["presc"], wdt["fired"], wdt["safe"]]]
    p.wdt_config(0, False, False, False, 0)
    p.write(dtc_cal.DTC, [0x852A])
    p.ring_run(True)
    r["ring_cnt"] = [[p.ring_count()]]
    p.ring_run(False)
    chk = [0x1234, 0x5678, 0x9ABC]
    p.write_checked(0x8001, chk, pemu.HOLD)
    r["wr_cnt"] = [[p.write_count()]]
    p.spi_crc(True, clear=True)
    p.write_checked(0x8001, chk, pemu.HOLD)
    cs = p.spi_crc_status()
    r["spi_crc"] = [[cs["en"], cs["err"], cs["cnt"]]]
    p.spi_crc(False, clear=False)
    return r


@pytest.mark.parametrize("chunk", [64, 5])
def test_sequence_byte_for_byte(build, chunk):
    words = program_words()
    dev = Fake()
    want = seq(pemu.Pemu(dev.xfer), words)
    frames, got = run_c(build[chunk], ["seq"] + ["%04x" % w for w in words], Fake())
    assert len(frames) == len(dev.frames)
    for i, (c, py) in enumerate(zip(frames, dev.frames)):
        assert c == py, "frame %d: c %s, python %s" % (i, c.hex(), py.hex())
    assert got == want
    #the stream had a long push, a paired load and both fifo modes in it
    assert any(f[0] == pemu.FLIP and len(f) == 3 + 160 for f in frames)
    assert any(f[0] == 0x80 | pemu.FLIP for f in frames)


def test_dtc_on_the_model(build):
    #the stage weights and the skew through the cycle model: the same frames
    #as dtc_cal.py, the same numbers to a femtosecond or two
    py = Model()
    p = pemu.Pemu(py.xfer)
    cal = dtc_cal.measure(p.read, p.write)
    sk = dtc_cal.skew(p.read, p.write)
    frames, got = run_c(build[64], ["dtc"], Model())
    assert frames == py.frames
    assert abs(got["base"][0][0] - cal.base * FS) <= 2
    for c, w in zip(got["w"][0], cal.w):
        assert abs(c - w * FS) <= 2, (c, w)
    assert got["units"][0][0] == cal.units()
    for c, s in zip(got["skew"][0], sk):
        assert abs(c - s * FS) <= 2
    #and right: each stage within a tap of the model's
    for k, c in enumerate(got["w"][0]):
        assert abs(c - DTC_UNIT * INV_PS * (1 << k) * FS) < TAP_PS * FS


@pytest.mark.parametrize("clock", [60_000_000, 120_000_000, 25_000_000])
def test_dtc_math(build, clock, monkeypatch):
    #fixed bursts, wrapped around the clock and past it, through dtc_cal's
    #own measure with its bursts replaced, and through the fixed point
    rng = random.Random(clock)
    period = round(1e15 / clock)
    base = rng.randrange(period)
    unit = 225 * FS
    bursts = {}
    for code in [0] + [1 << k for k in range(8)]:
        d = base + code * unit + rng.randrange(-30 * FS, 30 * FS)
        bursts[code] = [(d + rng.randrange(-90 * FS, 90 * FS)) % period for _ in range(8)]
    monkeypatch.setattr(dtc_cal, "burst", lambda read, write, code, n, ps, clock_hz:
                        [x / FS for x in bursts[code]])
    cal = dtc_cal.measure(None, lambda a, w: None, clock_hz=clock)
    wants = [rng.randrange(0, 255 * unit) for _ in range(40)] + [0, 1000 * FS, 16666 * FS]
    text = "%d\n" % clock + "".join("8 " + " ".join(map(str, bursts[c])) + "\n"
                                     for c in [0] + [1 << k for k in range(8)])
    text += " ".join(map(str, wants)) + "\n"
    _, got = run_c(build[64], ["math"], stdin=text)
    assert abs(got["base"][0][0] - cal.base * FS) <= 2
    for c, w in zip(got["w"][0], cal.w):
        assert abs(c - w * FS) <= 2, (c, w)
    assert got["best"][0] == [cal.best(w / FS) for w in wants]
    assert got["units"][0][0] == cal.units()
    #a stage past a clock comes back unwrapped
    if 64 * unit > period:
        assert got["w"][0][6] > period


def test_rmap_crc(build):
    #annex a: the table, the test patterns, and every prefix of every packet
    #of a.4 against rmap.crc8
    blobs = [bytes([i]) for i in range(256)] + [DATA1, DATA2, DATA1 + b"\x56"]
    for built, _, reply in A4:
        blobs += [built[:k] for k in range(1, len(built) + 1)]
        blobs += [reply[:k] for k in range(1, len(reply) + 1)]
    _, got = run_c(build[64], ["crc"] + [b.hex() for b in blobs])
    crc = [r[0] for r in got["crc"]]
    assert crc == [rmap.crc8(b) for b in blobs]
    assert crc[:8] == [0x00, 0x91, 0xE3, 0x72, 0x07, 0x96, 0xE4, 0x75]
    assert crc[248:256] == [0xBA, 0x2B, 0x59, 0xC8, 0xBD, 0x2C, 0x5E, 0xCF]
    assert crc[256:259] == [0x56, 0xB4, 0]


def test_nco_and_1553_words(build):
    _, got = run_c(build[64], ["words"])
    for rate, inc in got["nco"]:
        assert inc == pemu.nco_inc(60_000_000, rate)
    for i, (rt, st, data, define) in enumerate(got["m1553"]):
        assert st == pemu.m1553_status(rt, 0x5A5 ^ rt, 5 + rt % 15)
        assert data == pemu.m1553_data((0x9E37 * rt) & 0xFFFF)
        assert define == pemu.m1553_rt_define(rt)["RT"]
    assert len(got["m1553"]) == 32


def test_header_is_generated():
    subprocess.run([sys.executable, os.path.join(HERE, "gen_sdk.py"), "--check"], check=True)


def test_strict_c99(tmp_path):
    obj = str(tmp_path / "pemu.o")
    subprocess.run(["gcc"] + CFLAGS + ["-Wconversion", "-Wshadow", "-I", SDK, "-c",
                    os.path.join(SDK, "pemu.c"), "-o", obj], check=True)
