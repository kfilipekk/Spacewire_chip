#random programs, configurations and input waveforms, rtl against the
#model every clock. any word is a legal instruction, the only thing kept
#out is a tdc stamp source, which the rtl does not have yet

import os
import random

import cocotb

from lockstep import NENG, Waveform
from test_lockstep import setup

GL = os.environ.get("GATES") == "yes"
SEEDS = int(os.environ.get("RANDOM_SEEDS", "8"))
BASE_SEED = int(os.environ.get("RANDOM_SEED", "1"))
INPUTS = list(range(0, 4)) + list(range(10, 18))


def random_word(rng):
    w = rng.randrange(1 << 16)
    op, arg = w >> 13, w & 0x1FF
    if op == 6 and (arg >> 6) == 5:
        w &= ~0x20       #set stsel: pins only, no tdc channel
    return w


def random_cfg(rng):
    side_n = rng.randrange(3)
    opt = bool(side_n) and rng.random() < 0.5 and side_n < 3
    n = rng.randrange(4, 33)
    return dict(in_base=rng.randrange(32), out_base=rng.randrange(32),
                out_count=rng.randrange(1, 33), set_base=rng.randrange(32),
                set_count=rng.randrange(1, 6), side_base=rng.randrange(32),
                side_n=side_n, side_opt=opt, jmp_pin=rng.randrange(32),
                in_right=rng.random() < 0.5, out_right=rng.random() < 0.5,
                wrap_top=rng.randrange(n), wrap_bottom=0,
                push_thresh=rng.randrange(1, 33), pull_thresh=rng.randrange(1, 33),
                nco_inc=rng.choice([0, rng.randrange(1 << 32)]),
                pair=rng.random() < 0.25,
                lc_poly=rng.randrange(1 << 32), lc_msb=rng.random() < 0.5,
                lc_out=rng.random() < 0.5, lc_in=rng.random() < 0.5,
                lc_nrzi=rng.random() < 0.5, lc_diff=rng.random() < 0.3,
                lc_ones=rng.random() < 0.5, lc_stuff=rng.randrange(8),
                pll_on=rng.random() < 0.5, pll_p=rng.randrange(16),
                pll_i=rng.randrange(16)), n


def random_wave(rng, clocks):
    w = Waveform(init=rng.randrange(1 << 18))
    for p in rng.sample(INPUTS, 5):
        t = rng.uniform(1, 20)
        lvl = (w.init >> p) & 1
        while t < clocks:
            lvl ^= 1
            w.edge(p, t + 0.37, lvl)
            t += rng.uniform(3, 60)
    return w


class Prog:
    def __init__(self, words, cfg):
        self.words = words
        self._cfg = cfg

    def config(self):
        return dict(side_n=self._cfg["side_n"], side_opt=self._cfg["side_opt"],
                    wrap_top=self._cfg["wrap_top"], wrap_bottom=0)


@cocotb.test(skip=GL)
async def random_programs(dut):
    clocks = 400
    only = os.environ.get("RANDOM_ONLY")
    seeds = [int(x) for x in only.split(",")] if only else [BASE_SEED * 1000 + k for k in range(SEEDS)]
    for k, seed in enumerate(seeds):
        rng = random.Random(seed)
        ls = await setup(dut, random_wave(rng, clocks)) if k == 0 else None
        if ls is None:
            #one clock and reset for the whole test, a fresh model each seed
            from lockstep import Lockstep
            from host import Host
            dut.rst_n.value = 0
            await cocotb.triggers.ClockCycles(dut.clk, 5)
            dut.rst_n.value = 1
            ls = Lockstep(dut, Host(dut, prev_host.sck.pins), random_wave(rng, clocks))
        prev_host = ls.h
        used = rng.sample(range(NENG), rng.randrange(1, NENG + 1))
        for b in set(range(NENG)) - set(used):
            await ls.bank(b, [random_word(rng) for _ in range(32)])
        for e in used:
            cfg, n = random_cfg(rng)
            #a whole bank, a random jump can land anywhere in it and the
            #rtl's flop memory is unknown until written
            words = [random_word(rng) for _ in range(32)]
            await ls.program(e, Prog(words, cfg), **cfg)
            for _ in range(rng.randrange(5)):
                await ls.push(e, rng.randrange(1 << 32))
        await ls.pins(out=rng.randrange(1 << 18), dirs=rng.randrange(1 << 18),
                      od=rng.randrange(1 << 18))
        dut._log.info(f"seed {seed}: engines {ls.used:04b}")
        await ls.run(clocks)
