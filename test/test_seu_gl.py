#the gate level single event campaign's experiments, run by
#tools/seu_campaign.py on the netlist with test/seu_cells.v: the jobs in
#$SEU_JOBS, a row each into $SEU_OUT. every experiment starts from power up
#(tb.scrub and reset), loads uart_tx into one engine or into all three in
#tmr mode, and sends four bytes, two pushed before the start and two by the
#host while it runs. one upset or transient lands at a random time in the
#first INJECT clocks and the pins are compared every clock with an
#undisturbed run of the same mode

import json
import os
import sys

import cocotb
from cocotb.clock import Clock
from cocotb.handle import Immediate
from cocotb.triggers import ClockCycles, FallingEdge, Timer

from bus import Pins
from host import FLIP, Host

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "tools"))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
from pasm import assemble  # noqa: E402
from pemu import DEFAULTS, ENG_BASE, cfg_regs  # noqa: E402
from test_iss import uart_decode  # noqa: E402

T_PS = 16666
TX, BIT = 4, 16           #pin 4 is uo[2]
TEXT = b"SEU!"
WINDOW = int(os.environ.get("SEU_WINDOW", "760"))  #clocks watched, the last stop bit ends at 702 (crc frames: 900)
INJECT = 680              #faults land in the first this many
SET_PS = int(os.environ.get("SEU_SET_PS", "300"))
ID = 0xC10C
CRC = os.environ.get("SEU_CRC") == "1"   #every write after the first carries a crc-8


async def power_up(dut):
    dut.scrub.value = 1
    await Timer(1, unit="ps")
    dut.scrub.value = 0
    dut.ena.value = 1
    dut.uio_in.value = 0
    pins = Pins(dut.ui_in)
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1
    #writes with sck at clk / 4
    return Host(dut, pins, half=2)


async def load(h, mode):
    with open(os.path.join(os.path.dirname(__file__), "..", "programs", "uart_tx.pasm")) as f:
        prog = assemble(f.read())
    c = dict(DEFAULTS)
    c.update(prog.config())
    c.update(out_base=TX, side_base=TX, nco_inc=(1 << 32) // BIT)
    if CRC:
        await h.write(0x8004, [1])
        h.crc_en = True
    await h.unlock()
    if mode == "tmr":
        await h.write(0x8018, [1])
    for b in range(3 if mode == "tmr" else 1):
        await h.write(64 * b, prog.words)
    #in tmr mode the configuration and pushes reach all three
    regs = cfg_regs(c)
    await h.write(ENG_BASE + 1, [regs[k] for k in range(1, 8)])
    await h.write(ENG_BASE + 13, [regs[k] for k in range(13, 17)])
    await h.write(0x8012, [1 << TX, 0])
    await h.write(ENG_BASE + 8, [TEXT[0], 0, TEXT[1], 0], FLIP)
    await h.write(0x8016, [0b111 if mode == "tmr" else 0b001])


async def pushes(dut, h):
    await h.write(ENG_BASE + 8, [TEXT[2], 0])
    await ClockCycles(dut.clk, 60)
    await h.write(ENG_BASE + 8, [TEXT[3], 0])


async def inject(dut, job):
    top = dut.user_project
    await Timer(job["clock"] * T_PS + job["ps"], unit="ps")
    cell = top[job["cell"]]
    if job["kind"] == "seu":
        q = cell["q"]
        v = q.value
        if v.is_resolvable:
            q.value = Immediate(1 - int(v))
            return f"{int(v)}>{1 - int(v)}"
        return "x"
    f = cell["flip"]
    f.value = Immediate(1)
    await Timer(SET_PS, unit="ps")
    f.value = Immediate(0)
    return "pulse"


class Snapshot:
    #every state element (tb.save into slot tb.slot) and the inputs at a
    #falling edge. putting them back at a falling edge puts the netlist where
    #it was, so the slow load over spi is done once a mode
    def __init__(self, dut, slot):
        self.dut, self.slot = dut, slot
        dut.slot.value = Immediate(slot)
        dut.save.value = Immediate(1)
        dut.save.value = 0
        self.io = [dut.ui_in.value, dut.uio_in.value, dut.rst_n.value, dut.ena.value]

    async def restore(self):
        dut = self.dut
        await FallingEdge(dut.clk)
        dut.slot.value = Immediate(self.slot)
        dut.load.value = Immediate(1)
        for s, v in zip((dut.ui_in, dut.uio_in, dut.rst_n, dut.ena), self.io):
            s.value = Immediate(v)
        await Timer(1, unit="ps")
        dut.load.value = 0
        h = Host(dut, Pins(dut.ui_in, int(self.io[0])), half=2)
        h.crc_en = CRC
        return h


async def window(dut, h, job=None):
    #from a falling edge: the host's pushes, the fault, the pins every clock,
    #then the id read back to see the host port still answers
    host = cocotb.start_soon(pushes(dut, h))
    hit = cocotb.start_soon(inject(dut, job)) if job and job["kind"] != "none" else None
    trace = []
    for _ in range(WINDOW):
        await FallingEdge(dut.clk)
        trace.append((str(dut.uo_out.value), str(dut.uio_out.value), str(dut.uio_oe.value)))
    await host
    did = await hit if hit else ""
    await ClockCycles(dut.clk, 4)
    h.h = 4  #reads need sck at clk / 8
    ident = (await h.read(0x8000, 1))[0]
    #v3.3: the host port's count of write words, which a lost write leaves short
    wc = (await h.read(0x8007, 1))[0]
    return trace, ident, did, wc


def tx_bytes(trace):
    #the frames on uo[2], an unknown level read as idle
    lv = [int(u[5]) if u[5] in "01" else 1 for u, _, _ in trace]
    try:
        return uart_decode([v << TX for v in lv], TX, BIT)
    except AssertionError:
        return b"?"


def pins(trace):
    #every output but miso and uo[1], which flags faults in tmr mode
    return [(u[:6], o, e) for u, o, e in trace]


def classify(mode, gold, trace, ident):
    #the flag is uo[1], which in tmr mode goes up and stays up when an
    #engine is outvoted. on one engine it means rx data, and nothing flags
    ok = pins(trace) == gold
    alive = ident == ID
    flag = mode == "tmr" and any(u[6] != "0" for u, _, _ in trace)
    got = tx_bytes(trace)
    first = next((i for i, (a, b) in enumerate(zip(pins(trace), gold)) if a != b), -1)
    if ok:
        out = "corrected" if flag else "masked"
    elif not alive:
        out = "hang"
    elif len(got) < len(TEXT):
        out = "detected_wrong" if flag else "lost"     #fewer bytes decode
    else:
        out = "detected_wrong" if flag else "sdc"
    return dict(outcome=out, pins_ok=int(ok), flag=int(flag), alive=int(alive),
                bytes=got.hex(), first_bad=first)


@cocotb.test()
async def campaign(dut):
    with open(os.environ["SEU_JOBS"]) as f:
        jobs = json.load(f)
    cocotb.start_soon(Clock(dut.clk, T_PS, unit="ps").start())
    gold, snap, gold_wc = {}, {}, {}
    for slot, mode in enumerate(sorted({j["mode"] for j in jobs})):
        h = await power_up(dut)
        await load(h, mode)
        await FallingEdge(dut.clk)
        snap[mode] = Snapshot(dut, slot)
        trace, ident, _, wc = await window(dut, h)
        assert tx_bytes(trace) == TEXT and ident == ID, (tx_bytes(trace), hex(ident))
        assert all(u[6] == "0" for u, _, _ in trace)
        gold[mode] = pins(trace)
        gold_wc[mode] = wc
        #the same again from the snapshot, or the snapshot is not whole
        trace, ident, _, wc = await window(dut, await snap[mode].restore())
        assert pins(trace) == gold[mode] and ident == ID and wc == gold_wc[mode], mode
    with open(os.environ["SEU_OUT"], "a") as out:
        for job in jobs:
            out.write(json.dumps({"start": job["id"]}) + "\n")
            out.flush()
            trace, ident, did, wc = await window(dut, await snap[job["mode"]].restore(), job)
            row = dict(job, did=did, wcnt_ok=int(wc == gold_wc[job["mode"]]),
                       **classify(job["mode"], gold[job["mode"]], trace, ident))
            out.write(json.dumps(row) + "\n")
            out.flush()
