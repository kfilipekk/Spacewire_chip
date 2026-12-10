#v3.1 core rtl lockstep tests: sigma-delta vcxo dac, hardware debugger
#(single-step + 6-bit pc breakpoint), and pin 19 hardware coincidence mode

import os

import cocotb
from cocotb.triggers import ClockCycles, RisingEdge, Timer

from lockstep import ENG_BASE, T_PS, Waveform
from test_lockstep import prog, setup

GL = os.environ.get("GATES") == "yes"
DAC_VAL, DAC_CTRL, DBG_STEP = 0x801C, 0x801D, 0x801E


@cocotb.test(skip=GL)
async def dac_manual_duty_cycle_and_pin9_mux(dut):
    ls = await setup(dut)
    h = ls.h
    #dac disabled: uo[7] follows pin 9
    await ls.pins(out=1 << 9)
    await ClockCycles(dut.clk, 2)
    assert int(dut.uo_out.value) >> 7 & 1 == 1
    await ls.pins(out=0)
    await ClockCycles(dut.clk, 2)
    assert int(dut.uo_out.value) >> 7 & 1 == 0

    #dac enabled at 25% (0x4000) in lockstep, then 75% (0xc000)
    await ls.program(0, ".wrap_target\n nop\n.wrap")
    await ls.dac(0x4000, en=True, auto=False)
    assert await h.read(DAC_VAL, 2) == [0x4000, 1]
    seen = []

    def sample(n):
        seen.append(int(dut.uo_out.value) >> 7 & 1)

    await ls.run(512, at={n: (lambda n=n: sample(n)) for n in range(512)})
    assert sum(seen) == 128, sum(seen)

    #switch to 75% (0xc000) and verify exact duty cycle over 256 clocks
    await ls.dac(0xC000, en=True, auto=False)
    assert await h.read(DAC_VAL, 1) == [0xC000]
    ones = 0
    for _ in range(256):
        await RisingEdge(dut.clk)
        await Timer(1, unit="ps")
        ones += int(dut.uo_out.value) >> 7 & 1
    assert ones == 192, ones

    #disable dac: uo[7] returns to pin 9 and dac_acc/dac_out clear
    await ls.pins(out=1 << 9)
    await ls.dac(0xC000, en=False, auto=False)
    await ClockCycles(dut.clk, 3)
    assert int(dut.uo_out.value) >> 7 & 1 == 1
    assert int(ls.top.dac_acc.value) == 0 and int(ls.top.dac_out.value) == 0


@cocotb.test(skip=GL)
async def dac_auto_latches_engine0_y_on_irq7(dut):
    prog = """
    .wrap_target
        pull block
        out y, 32
        irq 7
    .wrap
    """
    ls = await setup(dut)
    await ls.program(0, prog)
    await ls.push(0, 0x1234A000)
    await ls.dac(0x0000, en=True, auto=True)
    assert await ls.h.read(DAC_CTRL, 1) == [0b11]
    ones = []

    await ls.run(300, at={n: (lambda: ones.append(int(dut.uo_out.value) >> 7 & 1))
                          for n in range(20, 276)})
    assert ls.chip.dac_val == 0xA000
    assert await ls.h.read(DAC_VAL, 1) == [0xA000]
    assert sum(ones) == 160, sum(ones)  #256 * 0xa000 / 0x10000 = 160


@cocotb.test(skip=GL)
async def debugger_single_step_one_clock(dut):
    prog = """
    .wrap_target
        set x, 1
        set x, 2
        set x, 3
        set y, 7
    .wrap
    """
    ls = await setup(dut)
    await ls.program(0, prog)
    snaps = []

    async def host():
        for _ in range(4):
            await ls.h.write(DBG_STEP, [1])
            await ClockCycles(dut.clk, 5)
            st = (await ls.h.read(ENG_BASE + 12, 1))[0]
            snaps.append((st >> 10, ls.chip.eng[0].x, ls.chip.eng[0].y))

    await ls.run(3500, host=host, start=False)
    assert snaps == [(1, 1, 0), (2, 2, 0), (3, 3, 0), (0, 3, 7)], snaps
    assert int(ls.top.enable.value) == 0


@cocotb.test(skip=GL)
async def debugger_breakpoint_halts_and_resumes(dut):
    prog = """
    .wrap_target
        set x, 10
        set x, 11
        set x, 12
        set x, 31
        set y, 5
    .wrap
    """
    ls = await setup(dut)
    await ls.program(0, prog)
    await ls.breakpoint(0, 3, True)
    assert await ls.h.read(ENG_BASE + 17, 1) == [3 | (1 << 8)]
    seen = {}

    async def host():
        while not (int(dut.uo_out.value) >> 1 & 1):
            await RisingEdge(dut.clk)
        seen["hit1_irq"] = int(dut.uo_out.value) >> 1 & 1
        seen["hit1_reg"] = (await ls.h.read(DBG_STEP, 1))[0]
        seen["hit1_bp"] = (await ls.h.read(ENG_BASE + 17, 1))[0]
        seen["hit1_pc_x"] = (ls.chip.eng[0].pc, ls.chip.eng[0].x)
        #single-step across the armed breakpoint
        await ls.h.write(DBG_STEP, [1])
        await ClockCycles(dut.clk, 10)
        seen["after_step"] = (ls.chip.eng[0].pc, ls.chip.eng[0].x,
                              (await ls.h.read(DBG_STEP, 1))[0],
                              int(dut.uo_out.value) >> 1 & 1)
        #resume with breakpoint still armed: wraps around and halts at pc=3 again
        await ls.h.write(0x8016, [1])
        while not (int(dut.uo_out.value) >> 1 & 1):
            await RisingEdge(dut.clk)
        seen["hit2"] = (ls.chip.eng[0].pc, ls.chip.eng[0].x, ls.chip.eng[0].y,
                        (await ls.h.read(DBG_STEP, 1))[0])

    await ls.run(3500, host=host)
    assert seen["hit1_irq"] == 1
    assert seen["hit1_reg"] == 1
    assert seen["hit1_bp"] == (3 | (1 << 8) | (1 << 9))
    assert seen["hit1_pc_x"] == (3, 12)
    assert seen["after_step"] == (4, 31, 0, 0)
    assert seen["hit2"] == (3, 12, 5, 1)


@cocotb.test(skip=GL)
async def pin19_coincidence_and_vs_xor(dut):
    combos = [(0, 0), (0, 1), (1, 0), (1, 1)]
    for mode_and in (False, True):
        w = Waveform()
        for i, (a, b) in enumerate(combos):
            w.edge(0, 4.3 + 8 * i, a)
            w.edge(1, 4.3 + 8 * i, b)
        ls = await setup(dut, w)
        await ls.program(0, ".wrap_target\n nop\n.wrap")
        await ls.xor(0, 1, mode_and=mode_and)
        want_reg = 0 | (1 << 8) | (int(mode_and) << 15)
        assert await ls.h.read(0x8017, 1) == [want_reg]
        got = {}

        def capture(i):
            got[i] = (int(ls.top.pad.value) >> 19) & 1

        await ls.run(48, at={4 + 8 * i + 2: (lambda i=i: capture(i)) for i in range(4)})
        for i, (a, b) in enumerate(combos):
            want = (a & b) if mode_and else (a ^ b)
            assert got[i] == want, (mode_and, (a, b), got[i], want)


@cocotb.test(skip=GL)
async def auto_gpsdo_rtl_lockstep(dut):
    #autonomous single-chip gpsdo (programs/auto_gpsdo.pasm) on engine 0 with
    #dac_en=1, dac_auto=1, dtc_auto=1 and zero host spi traffic after start.
    #fractional nominal period sweeps dtc_auto codes across cycles while a
    #slight pps period offset drives autonomous irq 7 dac_val updates
    from test_dtc_cal import UNITS

    tx = 4
    cycles = 8
    n_nom_24_8 = (200 << 8) + 17         #200 + 17/256 clocks nominal period
    pps_period = 200.0 + 21.0 / 256.0    #+4/256 clocks/cycle offset (> 1 tap)
    t0_pps = 30.15
    w = Waveform()
    for k in range(cycles + 1):
        t = t0_pps + k * pps_period
        w.edge(18, t, 1)
        w.edge(18, t + 5.0, 0)

    ls = await setup(dut, w)
    await ls.tdc(3, 3)  #keep ch1/ch2 quiet; ch0 stamps pps on ui[3]
    await ls.tdc_cal(92)
    await ls.dtc(auto=True, cal=UNITS, ch0=0)
    await ls.dac(0x8000, en=True, auto=True)
    await ls.program(0, prog("auto_gpsdo"), set_base=tx, in_right=False)
    await ls.push(0, n_nom_24_8)
    await ls.push(0, 0x8000)

    dtc_edges = []

    async def watch_dtc():
        while True:
            await ls.top.dtc_q.value_change
            dtc_edges.append((cocotb.utils.get_sim_time("ps"),
                              int(ls.top.dtc_q.value)))

    await ClockCycles(dut.clk, 2)
    watcher = cocotb.start_soon(watch_dtc())

    dac_seq = [0x8000]
    dsel_seen = set()
    spi_busy = []
    uo7_tail = []
    total = int(t0_pps + cycles * pps_period) + 280

    def sample(n):
        #after the initial enable write finishes, zero spi traffic allowed
        if n >= 40:
            if int(ls.top.we.value) or not ((int(dut.ui_in.value) >> 2) & 1):
                spi_busy.append(n)
        dv = ls.chip.dac_val
        if dv != dac_seq[-1]:
            dac_seq.append(dv)
        dsel_seen.add(ls.chip.dsel)
        assert ((int(dut.uo_out.value) >> 2) & 1) == int(ls.top.dtc_q.value)
        if n >= total - 256:
            uo7_tail.append(int(dut.uo_out.value) >> 7 & 1)

    await ls.run(total, at={n: (lambda n=n: sample(n)) for n in range(total)})
    watcher.cancel()

    #zero host spi traffic throughout acquisition and tracking
    assert not spi_busy, spi_busy[:8]
    #autonomous pi loop updates dac_val via irq 7 on every cycle
    assert len(dac_seq) == cycles + 1, dac_seq
    assert all(b < a for a, b in zip(dac_seq, dac_seq[1:])), dac_seq
    assert await ls.h.read(DAC_VAL, 1) == [ls.chip.dac_val]
    #sigma-delta bitstream duty cycle tracks the lowered dac_val
    want_ones = round(256 * ls.chip.dac_val / 65536)
    assert abs(sum(uo7_tail) - want_ones) <= 2, (sum(uo7_tail), want_ones)

    #uo[2] dtc edges (fractional time and level) match model to <= 2 ps
    end_ps = cocotb.utils.get_sim_time("ps") - ls.t0
    model_edges = [(ps, lvl, code) for ps, lvl, code in ls.chip.dtc_edges if ps < end_ps]
    rtl_edges = [(ps - ls.t0, lvl) for ps, lvl in dtc_edges]
    assert len(model_edges) == 2 * (cycles + 1) and len(rtl_edges) == len(model_edges), (
        len(rtl_edges), len(model_edges))
    for (rps, rlvl), (mps, mlvl, _) in zip(rtl_edges, model_edges):
        assert rlvl == mlvl and abs(rps - mps) <= 2, ((rps, rlvl), (mps, mlvl))
    assert len(dsel_seen) >= cycles - 1, dsel_seen
    dut._log.info(f"auto_gpsdo: {cycles} cycles ({total} clks), dac 0x8000->0x{ls.chip.dac_val:04x}, "
                  f"{len(rtl_edges)} dtc edges, {len(dsel_seen)} dsel codes, 0 spi ops")


@cocotb.test(skip=GL)
async def muon_tot_rtl_lockstep(dut):
    #cosmic-ray muon telescope (programs/muon_tot.pasm) across all 3 engines
    #with pin 19 hardware and (0x8017 bit 15) and ch1+ch2 half-tap interleaving
    #(0x802f bit 11): 100% dark-count rejection, varied tot and sub-clock tof,
    #exact clock-for-clock rtl vs model lockstep
    from host import FLIP
    from iss import M32
    from pasm import assemble
    from tdc_cal import code_of, combine_interleaved
    from test_lockstep import rx_all

    det_a, det_b = 0, 18
    tap_ps = 180.0
    clk_hz = 1e12 / T_PS
    cal_exact = T_PS / tap_ps
    w = Waveform()

    #isolated single-detector dark counts: must produce zero fifo words
    darks = [
        (det_a, 20.31, 3.2),
        (det_b, 50.67, 4.1),
        (det_a, 80.19, 2.8),
        (det_b, 110.83, 5.0),
    ]
    for pin, tr, dur in darks:
        w.edge(pin, tr, 1)
        w.edge(pin, tr + dur, 0)

    #dual-detector coincidences spaced for 3-engine flip spi drain, with
    #mid-stream dark counts before #2 and #3 to verify stale-stamp flushing
    cases = [
        #(t_a_clk, tof_ps, tot_a_ps, tot_b_ps)
        (180.23, +1450.0, 48200.0, 63500.0),
        (2660.58, -2850.0, 74100.0, 52300.0),
        (5140.41, +620.0, 96400.0, 81700.0),
        (7620.77, -4320.0, 41600.0, 108500.0),
    ]
    mid_darks = [(det_a, 2600.25, 3.1), (det_b, 5080.33, 3.5)]
    for pin, tr, dur in mid_darks:
        w.edge(pin, tr, 1)
        w.edge(pin, tr + dur, 0)

    truth = []
    for t_a, tof_ps, tot_a_ps, tot_b_ps in cases:
        t_b = t_a + tof_ps / T_PS
        t_af = t_a + tot_a_ps / T_PS
        t_bf = t_b + tot_b_ps / T_PS
        w.edge(det_a, t_a, 1)
        w.edge(det_a, t_af, 0)
        w.edge(det_b, t_b, 1)
        w.edge(det_b, t_bf, 0)
        ta_r, ta_f = int(t_a * T_PS), int(t_af * T_PS)
        tb_r, tb_f = int(t_b * T_PS), int(t_bf * T_PS)
        truth.append(dict(tot_a=ta_f - ta_r, tot_b=tb_f - tb_r, tof=tb_r - ta_r))

    ls = await setup(dut, w)
    await ls.tdc(det_a, 3)
    await ls.tdc_cal(92)
    await ls.xor(det_a, det_b, mode_and=True)
    assert await ls.h.read(0x8017, 1) == [det_a | (det_b << 8) | (1 << 15)]
    await ls.dtc(ch0=0, interleave=True)
    assert ((await ls.h.read(0x802F, 1))[0] >> 11) & 1 == 1

    src = prog("muon_tot")
    for e, ch in ((0, 32), (1, 33), (2, 34)):
        await ls.program(e, assemble(src, defines={"CH": ch}))

    tu = ls.top.u_time
    rtl_codes = {1: [], 2: []}
    dark_check = {}
    got = {0: [], 1: [], 2: []}

    def on_clk(n):
        hv = int(tu.hit_v.value)
        cd = int(tu.code.value)
        rv = int(tu.rise_v.value)
        if hv & 0b010:
            rtl_codes[1].append(((rv >> 1) & 1, (cd >> 8) & 0xFF))
        if hv & 0b100:
            rtl_codes[2].append(((rv >> 2) & 1, cd & 0xFF))
        if n == 150:
            dark_check["irq"] = int(dut.uo_out.value) >> 1 & 1
            dark_check["rx"] = [len(ls.chip.eng[e].rx) for e in range(3)]

    async def host():
        #drain the first 3 coincidences via streaming flip reads while running
        for _ in range(len(cases) - 1):
            while not (int(dut.uo_out.value) >> 1 & 1):
                await RisingEdge(dut.clk)
            await ClockCycles(dut.clk, 20)
            want = [list(ls.chip.eng[e].rx) for e in range(3)]
            for e in range(3):
                assert len(want[e]) == 2, (e, want[e])
                words = await ls.h.read(ENG_BASE + 0x20 * e + 10, 4, FLIP)
                pair = [words[0] | (words[1] << 16), words[2] | (words[3] << 16)]
                assert pair == want[e], (e, pair, want[e])
                got[e].extend(pair)

    total = 7700
    await ls.run(total, host=host,
                 at={n: (lambda n=n: on_clk(n)) for n in range(total)})
    #drain the final coincidence from the fifos and verify rtl == model
    for e in range(3):
        got[e].extend(await rx_all(ls, e))

    #100% dark-count rejection before coincidences begin
    assert dark_check == {"irq": 0, "rx": [0, 0, 0]}, dark_check

    #all 3 engines captured 2 words (t_rise, tot) per coincidence
    for e in range(3):
        assert len(got[e]) == 2 * len(cases), (e, len(got[e]))

    #every ch1 and ch2 raw tdc code (rising and falling) matches model identically
    mod_c1 = [(lvl, cd) for _, hs in sorted(ls.chip.tdc_hits.items()) for k, lvl, _, cd in hs if k == 1]
    mod_c2 = [(lvl, cd) for _, hs in sorted(ls.chip.tdc_hits.items()) for k, lvl, _, cd in hs if k == 2]
    assert rtl_codes[1] == mod_c1 and rtl_codes[2] == mod_c2
    assert set(c1 - c2 for (_, c1), (_, c2) in zip(mod_c1, mod_c2)) <= {0, 1}

    #decode interleaved tot and sub-clock tof against injected truth
    recip = ls.chip.recip

    def dec_single(s):
        f = (-s) & 0xFF
        sn = ((s + f) & M32) >> 8
        c = code_of(f, recip)
        return sn, c, sn * T_PS - (c + 0.5) * tap_ps

    def dec_inter(s1, s2):
        sn1, c1, _ = dec_single(s1)
        _, c2, _ = dec_single(s2)
        return sn1 * T_PS - combine_interleaved(c1, c2, cal_exact, clock_hz=clk_hz)

    ev = [[(got[e][2 * i], got[e][2 * i + 1]) for i in range(len(cases))] for e in range(3)]
    max_tot_err = 0.0
    max_tof_err = 0.0
    for (s0, tot0), (s1, tot1), (s2, tot2), tr in zip(ev[0], ev[1], ev[2], truth):
        _, _, tb_r = dec_single(s0)
        _, _, tb_f = dec_single((s0 + tot0) & M32)
        ta_r = dec_inter(s1, s2)
        ta_f = dec_inter((s1 + tot1) & M32, (s2 + tot2) & M32)
        tot_a_err = abs((ta_f - ta_r) - tr["tot_a"])
        tot_b_err = abs((tb_f - tb_r) - tr["tot_b"])
        tof_est = tb_r - ta_r
        tof_err = abs(tof_est - tr["tof"])
        assert tot_a_err < tap_ps, (tot_a_err, tr)
        assert tot_b_err < 2 * tap_ps, (tot_b_err, tr)
        assert tof_err < 2 * tap_ps, (tof_err, tr)
        assert (tof_est > 0) == (tr["tof"] > 0), (tof_est, tr["tof"])
        max_tot_err = max(max_tot_err, tot_a_err)
        max_tof_err = max(max_tof_err, tof_err)

    dut._log.info(f"muon_tot: {len(darks) + len(mid_darks)} darks rejected, {len(cases)} coincidences "
                  f"({total} clks), max inter tot err {max_tot_err:.0f} ps, tof err {max_tof_err:.0f} ps")
