#runs the rtl and tools/iss.py side by side and compares them every clock.
#both get the same programs, configuration and outside waveform. the rtl is
#set up over spi like the real host would, the model directly, then the
#engines start on one clock through the enable register

import os
import sys

import cocotb
from cocotb.triggers import ClockCycles, Edge, First, RisingEdge, Timer, Event

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "tools"))
from iss import Chip, Waveform  # noqa: E402,F401
from pasm import assemble  # noqa: E402

T_PS = 16666
NPIN = 18
MASK = (1 << NPIN) - 1
ENG_BASE = 0x8100


def cfg_regs(c):
    #the host registers for one engine's configuration, as in pemu_top.vhdl
    b = lambda v: int(bool(v))
    return {
        1: c["in_base"] | (c["out_base"] << 5) | (c["out_count"] << 10),
        2: c["set_base"] | (c["set_count"] << 5) | (c["side_base"] << 8) | (c["side_n"] << 13),
        3: b(c["side_opt"]) | (b(c["in_right"]) << 1) | (b(c["out_right"]) << 2)
           | (b(c["pair"]) << 3) | (c["jmp_pin"] << 4),
        4: c["wrap_bottom"] | (c["wrap_top"] << 8),
        5: (c["push_thresh"] & 63) | ((c["pull_thresh"] & 63) << 8),
        6: c["nco_inc"] & 0xFFFF,
        7: c["nco_inc"] >> 16,
    }


class Lockstep:
    def __init__(self, dut, host, wave=None):
        self.dut, self.h = dut, host
        self.chip = Chip(wave or Waveform())
        self.wave = self.chip.wave
        self.ext = 0          #what the outside drives on every pin
        self.ext_changed = Event()
        self.used = 0
        self.top = dut.user_project

    async def program(self, e, src, **cfg):
        prog = assemble(src) if isinstance(src, str) else src
        self.chip.load(e, prog.words)
        c = prog.config()
        c.update(cfg)
        self.chip.config(e, **c)
        words = list(prog.words)
        for i, w in enumerate(words):
            a = i
            bank = (e + a // 32) % 4
            await self.h.write(64 * bank + (a % 32), [w])
        full = self.chip.eng[e].cfg
        for k, v in cfg_regs(full).items():
            await self.h.write(ENG_BASE + 0x20 * e + k, [v])
        self.used |= 1 << e
        return prog

    async def pins(self, out=0, dirs=0, od=0):
        self.chip.out, self.chip.dirs, self.chip.od = out, dirs, od
        await self.h.write(0x8010, [out & 0xFFFF, out >> 16, dirs & 0xFFFF,
                                    dirs >> 16, od & 0xFFFF, od >> 16])

    async def push(self, e, v):
        self.chip.push_tx(e, v)
        await self.h.write(ENG_BASE + 0x20 * e + 8, [v & 0xFFFF, v >> 16])

    def _drive_inputs(self):
        #ui[7:4] are pins 0-3, the host keeps ui[3:0]
        ui = (int(self.dut.ui_in.value) & 0x0F) | ((self.ext & 0xF) << 4)
        self.dut.ui_in.value = ui
        self.h.sck.pins.shadow = ui
        oe = int(self.top.uio_oe.value) if self.top.uio_oe.value.is_resolvable else 0
        out = int(self.top.uio_out.value) if self.top.uio_out.value.is_resolvable else 0
        ext = (self.ext >> 10) & 0xFF
        self.dut.uio_in.value = (out & oe) | (ext & ~oe & 0xFF)

    async def _pads(self):
        while True:
            self._drive_inputs()
            await First(Edge(self.top.uio_out), Edge(self.top.uio_oe), self.ext_changed.wait())
            self.ext_changed.clear()

    async def _wave(self, t0):
        events = sorted((t, p, l) for p, lst in self.wave.tr.items() for t, l in lst)
        for t, p, lvl in events:
            when = t0 + int(t * T_PS)
            now = cocotb.utils.get_sim_time("ps")
            if when > now:
                await Timer(when - now, unit="ps")
            self.ext = (self.ext & ~(1 << p)) | (lvl << p)
            self.ext_changed.set()

    def _rtl_pcs(self):
        #ghdl flattens an array with element 0 in the top bits
        v = int(self.top.pc_dbg.value)
        return [(v >> (6 * (3 - e))) & 63 for e in range(4)]

    async def run(self, clocks, check_pins=True):
        self.ext = self.wave.init
        cocotb.start_soon(self._pads())
        await ClockCycles(self.dut.clk, 3)
        #the write returns a few clocks after enable is set, so watch for it
        #from before. signals read right at an edge still hold the old
        #value, so every read waits a picosecond past it
        cocotb.start_soon(self.h.write(0x8016, [self.used]))
        while True:
            await RisingEdge(self.dut.clk)
            await Timer(1, unit="ps")
            if int(self.top.enable.value):
                break
        #enable is set for this clock: it is the model's clock 0
        chip = self.chip
        chip.tb0 = int(self.top.tb.value)
        for e in range(4):
            if self.used >> e & 1:
                chip.start(e)
        t0 = cocotb.utils.get_sim_time("ps")
        cocotb.start_soon(self._wave(t0))
        for n in range(clocks):
            chip.step()
            await RisingEdge(self.dut.clk)
            await Timer(1, unit="ps")
            pcs = self._rtl_pcs()
            want = [chip.eng[e].pc for e in range(4)]
            used = [e for e in range(4) if self.used >> e & 1]
            assert [pcs[e] for e in used] == [want[e] for e in used], \
                f"clock {n}: pc rtl {pcs} model {want}"
            if check_pins:
                out = int(self.top.pin_out.value) & MASK
                dirs = int(self.top.pin_dir.value) & MASK
                assert out == chip.out & MASK, f"clock {n}: out rtl {out:05x} model {chip.out & MASK:05x}"
                assert dirs == chip.dirs & MASK, f"clock {n}: dirs rtl {dirs:05x} model {chip.dirs & MASK:05x}"
            irq = int(self.top.irq.value)
            assert irq == chip.irq, f"clock {n}: irq rtl {irq:02x} model {chip.irq:02x}"
