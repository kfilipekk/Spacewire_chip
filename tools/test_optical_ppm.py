#autonomous sub-clock deep-space optical ppm (ccsds 142.0-b style) on the
#model: engine 0 drives uo[2] through the dtc with auto on, placing pulses at
#sub-clock slots (1 to 4 ns, well under the 16.67 ns clock period), and a
#second engine stamps and demodulates them on tdc channel 1

import os
import random
import sys

sys.path.insert(0, os.path.dirname(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
from dtc_cal import auto, measure  # noqa: E402
from iss import DTC_UNIT, INV_PS, PERIOD_PS, SRC_DTC, Chip, dtc_ps  # noqa: E402
from pasm import assemble  # noqa: E402
from test_dtc_cal import Host  # noqa: E402

HERE = os.path.dirname(__file__)
PROGS = os.path.join(HERE, "..", "programs")
TX_SRC = open(os.path.join(PROGS, "optical_ppm.pasm")).read()
RX_SRC = open(os.path.join(PROGS, "optical_ppm_rx.pasm")).read()

TX_PIN = 4          #uo[2], through the dtc
RX_PIN = 0          #ui[4] on a second chip
LAT = 4             #clocks from deadline t to edge on uo[2]
UNIT_PS = DTC_UNIT * INV_PS
FRAME_CLKS = 20     #333.3 ns a symbol, 3.0 msym/s (12 mbit/s 16-ppm, 6 mbit/s 4-ppm)
CORNERS = {"fast": (92, 23), "typ": (139, 35), "slow": (221, 55)}


def pack_symbols(syms, bits):
    #pack bits-bit symbols lsb first into 32-bit words
    per = 32 // bits
    mask = (1 << bits) - 1
    words = []
    for i in range(0, len(syms), per):
        w = 0
        for j, s in enumerate(syms[i:i + per]):
            w |= (s & mask) << (j * bits)
        words.append(w)
    return words


def setup_tx(chip, bits, shift, pw=2, auto_on=True):
    h = Host(chip)
    cal = measure(h.read, h.write)
    units = cal.units()
    if auto_on:
        auto(h.write, units)
    else:
        chip.host_write(0x802F, 0)
        chip.step()
    #leave pin 4 low and let calibration hits drain from the tdc pipeline
    chip.host_write(0x8010, 0)
    chip.run(16)
    prog = assemble(TX_SRC, defines={"BITS": bits, "SHIFT": shift, "PW": pw})
    chip.load(0, prog.words)
    cfg = prog.config()
    per = 32 // bits
    cfg.update(set_base=TX_PIN, in_right=False, out_right=True, pull_thresh=per * bits)
    chip.config(0, **cfg)
    return units


def setup_rx(chip, eng, bits, shift, tdc_src):
    chip.tdc_pin[1] = tdc_src
    prog = assemble(RX_SRC, defines={
        "SHIFT": shift,
        "HALF": 1 << (shift - 1),
        "TOT": shift + bits,
        "PAD": 32 - bits,
    })
    chip.load(eng, prog.words)
    cfg = prog.config()
    cfg.update(in_right=True)
    chip.config(eng, **cfg)


class OpticalChannel:
    #free-space or fiber channel from src's uo[2] (dtc edges) to dst's rx pin:
    #fixed propagation delay, clock phase skew, crystal ppm offset and rms jitter
    def __init__(self, src, dst, delay_ps=0.0, skew_clk=0.0, jitter_ps=0.0, ppm=0.0, seed=1):
        self.src, self.dst = src, dst
        self.delay_ps = delay_ps
        self.skew_clk = skew_clk
        self.jitter_ps = jitter_ps
        self.ppm = ppm
        self.rng = random.Random(seed)
        self.sent = len(src.dtc_edges)
        self.src_t0 = src.n * PERIOD_PS
        self.dst_t0 = dst.n * PERIOD_PS

    def update(self):
        for ps, lvl, _ in self.src.dtc_edges[self.sent:]:
            dt = (ps - self.src_t0) * (1.0 + self.ppm * 1e-6)
            j = self.rng.gauss(0.0, self.jitter_ps) if self.jitter_ps else 0.0
            t = round(self.dst_t0 + dt - self.skew_clk * PERIOD_PS + self.delay_ps + j)
            self.dst.wave.edge(RX_PIN, (t + 0.5) / PERIOD_PS, lvl)
        self.sent = len(self.src.dtc_edges)


def rms(xs):
    return (sum(x * x for x in xs) / len(xs)) ** 0.5


def jitter(xs):
    #rms about the mean, the edges' spread
    m = sum(xs) / len(xs)
    return rms([x - m for x in xs])


def run_link(syms, bits, shift, frame_clks=FRAME_CLKS, pw=2, auto_on=True,
             loopback=False, delay_ps=234_567.0, skew_clk=0.37, jitter_ps=0.0,
             ppm=0.0, seed=1, corner=None, preamble=0, tx_tb0=0, rx_tb0=123456):
    #run tx and rx over internal loopback or a two-chip optical channel.
    #returns (recovered_payload, placement_errs_ps, min_edge_gap_ps, pulse_widths_ps)
    tx = Chip()
    tx.tb0 = tx_tb0
    if corner:
        tap, inv = CORNERS[corner]
        tx.tap_ps, tx.inv_ps, tx.cal = tap, inv, PERIOD_PS // tap
    setup_tx(tx, bits, shift, pw=pw, auto_on=auto_on)

    if loopback:
        rx, rx_eng, chan = tx, 1, None
        setup_rx(rx, rx_eng, bits, shift, SRC_DTC)
    else:
        rx = Chip()
        rx.tb0 = rx_tb0
        if corner:
            tap, inv = CORNERS[corner]
            rx.tap_ps, rx.inv_ps, rx.cal = tap, inv, PERIOD_PS // tap
        rx_eng = 1
        setup_rx(rx, rx_eng, bits, shift, RX_PIN)
        chan = OpticalChannel(tx, rx, delay_ps=delay_ps, skew_clk=skew_clk,
                              jitter_ps=jitter_ps, ppm=ppm, seed=seed)

    #optional training symbols (slot 0) before payload so rx averages sync jitter
    all_syms = [0] * preamble + list(syms)
    words = pack_symbols(all_syms, bits)
    frame_24_8 = round(frame_clks * 256)

    tx.push_tx(0, frame_24_8)
    tx.push_tx(0, words[0])
    widx = 1
    rx.push_tx(rx_eng, frame_24_8)

    edge_start = len(tx.dtc_edges)
    tx.start(0)
    rx.start(rx_eng)

    #record each rising edge's exact deadline t (still held in eng 0's t while
    #the 3-clock pulse is active)
    ts = []
    got = []
    #step until all symbols arrive, plus margin for propagation delay and tdc latency
    extra = int(delay_ps / PERIOD_PS) + 60 if chan else 40
    total_clks = int((len(all_syms) + 2) * frame_clks) + extra
    for _ in range(total_clks):
        if widx < len(words) and len(tx.eng[0].tx) < tx.FIFO:
            tx.push_tx(0, words[widx])
            widx += 1
        prev_edges = len(tx.dtc_edges)
        tx.step()
        for _, lvl, _ in tx.dtc_edges[prev_edges:]:
            if lvl == 1:
                ts.append(tx.eng[0].t)
        if chan:
            chan.update()
            rx.step()
        v = rx.pop_rx(rx_eng)
        if v is not None:
            got.append(v)

    edges = tx.dtc_edges[edge_start:]
    rises = [ps for ps, lvl, _ in edges if lvl == 1]
    falls = [ps for ps, lvl, _ in edges if lvl == 0]
    #keep sync + len(all_syms) pulses (stop if an extra partial word ran)
    n_pulses = 1 + len(all_syms)
    rises, falls = rises[:n_pulses], falls[:n_pulses]
    ts = ts[:n_pulses]

    #placement error of each data pulse against its exact 24.8 deadline,
    #handling a 24-bit timebase wrap during the run
    lead = dtc_ps(0, tx.inv_ps)
    errs = []
    for ps, t in zip(rises[1:], ts[1:]):
        clk = ((t >> 8) - tx.tb0) & 0xFFFFFF
        want = (clk + (t & 0xFF) / 256 + LAT) * PERIOD_PS + lead
        errs.append(ps - want)
    widths = [f - r for r, f in zip(rises, falls)]
    all_ps = [ps for ps, _, _ in edges[:2 * n_pulses]]
    min_gap = min(b - a for a, b in zip(all_ps, all_ps[1:]))
    return got[preamble:preamble + len(syms)], errs, min_gap, widths


def ser(tx_syms, rx_syms):
    assert len(tx_syms) == len(rx_syms), (len(tx_syms), len(rx_syms))
    errs = sum(a != b for a, b in zip(tx_syms, rx_syms))
    return errs, errs / len(tx_syms)


def test_program_sizes():
    tx = assemble(TX_SRC)
    rx = assemble(RX_SRC)
    print(f"optical_ppm: {len(tx.words)} words, optical_ppm_rx: {len(rx.words)} words")
    assert len(tx.words) <= 32
    assert len(rx.words) <= 32


def test_internal_loopback_16ppm():
    #single chip: engine 0 tx (16-ppm, 2.08 ns slots, 12 mbit/s) looped back
    #inside the chip to engine 1 rx via tdc ch1 (pin 29)
    rng = random.Random(42)
    syms = [rng.randrange(16) for _ in range(128)]
    got, errs, min_gap, widths = run_link(syms, bits=4, shift=5, loopback=True)
    n_err, rate = ser(syms, got)
    slot_ns = (1 << 5) / 256 * PERIOD_PS / 1000
    sym_msps = 1e6 / (FRAME_CLKS * PERIOD_PS)
    mbps = sym_msps * 4
    print(f"loopback 16-ppm: slot {slot_ns:.3f} ns, {sym_msps:.2f} msym/s ({mbps:.1f} mbit/s), "
          f"placement {rms(errs):.1f} ps rms / {max(map(abs, errs)):.1f} ps worst, "
          f"ser {n_err}/{len(syms)}")
    assert n_err == 0
    assert rms(errs) < UNIT_PS / 2
    assert max(map(abs, errs)) < 1.5 * UNIT_PS
    #constant 3-clock pulse width and >=2-clock edge spacing rule for dtc_auto
    assert all(w == 3 * PERIOD_PS for w in widths)
    assert min_gap >= 2 * PERIOD_PS


def test_two_chip_channel_16ppm_and_4ppm():
    #two independent chips across a 234.6 ns optical channel with random clock
    #phase skew: compare 16-ppm (2.08 ns slots, 12 mbit/s), 4-ppm (4.17 ns
    #slots, 6 mbit/s), and 16-ppm ultra-fine (1.04 ns slots, all 16 slots in
    #one 16.67 ns clock) across clean, realistic and heavy timing jitter
    rng = random.Random(7)
    syms16 = [rng.randrange(16) for _ in range(256)]
    syms4 = [rng.randrange(4) for _ in range(256)]

    #16-ppm, 2.083 ns slots (1/8 clock), 12.0 mbit/s
    for j_ps in (0.0, 200.0, 300.0, 500.0, 800.0):
        got, errs, _, _ = run_link(syms16, bits=4, shift=5, jitter_ps=j_ps, seed=101, preamble=8)
        n_err, rate = ser(syms16, got)
        print(f"16-ppm (2.08 ns, 12 mbit/s) jitter {j_ps:5.0f} ps: "
              f"tx {rms(errs):.1f}/{max(map(abs, errs)):.1f} ps, ser {n_err}/{len(syms16)} ({rate:.3f})")
        if j_ps <= 200.0:
            assert n_err == 0
        if j_ps == 800.0:
            assert n_err > 10

    #4-ppm, 4.167 ns slots (1/4 clock, all 4 slots in 1 clock), 6.0 mbit/s
    for j_ps in (0.0, 200.0, 500.0, 1200.0):
        got, errs, _, _ = run_link(syms4, bits=2, shift=6, jitter_ps=j_ps, seed=202, preamble=16)
        n_err, rate = ser(syms4, got)
        print(f" 4-ppm (4.17 ns,  6 mbit/s) jitter {j_ps:5.0f} ps: "
              f"tx {rms(errs):.1f}/{max(map(abs, errs)):.1f} ps, ser {n_err}/{len(syms4)} ({rate:.3f})")
        if j_ps <= 500.0:
            assert n_err == 0
        if j_ps == 1200.0:
            assert n_err > 10

    #16-ppm ultra-fine, 1.042 ns slots (1/16 clock, all 16 slots in 1 clock), 12.0 mbit/s
    syms16_short = syms16[:128]
    for j_ps in (0.0, 100.0, 400.0):
        got, errs, _, _ = run_link(syms16_short, bits=4, shift=4, jitter_ps=j_ps, seed=303, preamble=8)
        n_err, rate = ser(syms16_short, got)
        print(f"16-ppm (1.04 ns, 12 mbit/s) jitter {j_ps:5.0f} ps: "
              f"tx {rms(errs):.1f}/{max(map(abs, errs)):.1f} ps, ser {n_err}/{len(syms16_short)} ({rate:.3f})")
        if j_ps <= 100.0:
            assert n_err == 0
        if j_ps == 400.0:
            assert n_err > 10


def test_dtc_auto_on_vs_off():
    #with dtc_auto off, sub-clock slots collapse onto the 16.67 ns clock grid
    #and cannot be separated at the receiver
    rng = random.Random(19)
    for name, bits, shift in (("4-ppm (4.17 ns)", 2, 6), ("16-ppm (2.08 ns)", 4, 5)):
        syms = [rng.randrange(1 << bits) for _ in range(128)]
        got_on, errs_on, _, _ = run_link(syms, bits=bits, shift=shift, auto_on=True)
        got_off, errs_off, _, _ = run_link(syms, bits=bits, shift=shift, auto_on=False)
        n_on, r_on = ser(syms, got_on)
        n_off, r_off = ser(syms, got_off)
        print(f"{name}: auto ON {jitter(errs_on):.0f} ps spread ({rms(errs_on):.0f} ps rms) "
              f"ser {n_on}/{len(syms)} ({r_on:.3f}) | "
              f"auto OFF {jitter(errs_off):.0f} ps spread ser {n_off}/{len(syms)} ({r_off:.3f})")
        assert n_on == 0
        assert rms(errs_on) < UNIT_PS / 2
        assert jitter(errs_off) > 3000.0
        assert r_off > 0.4


def test_crystal_offset_tracking():
    #100 ppm crystal offset across 256 symbols (85.3 us) drifts 8.53 ns (>4
    #slots of 2.08 ns): rx's on-chip 65 ps early-late loop tracks it out
    rng = random.Random(99)
    syms = [rng.randrange(16) for _ in range(256)]
    for ppm in (-100.0, 100.0):
        got, _, _, _ = run_link(syms, bits=4, shift=5, jitter_ps=150.0, ppm=ppm, seed=55, preamble=8)
        n_err, rate = ser(syms, got)
        print(f"16-ppm ppm {ppm:+.0f}, jitter 150 ps: ser {n_err}/{len(syms)} ({rate:.3f})")
        assert n_err == 0


def test_wrap_and_fractional_frame():
    #cross the 24-bit timebase wrap mid-packet on both tx and rx while using a
    #non-integer frame period (20.37 clocks) so tx sweeps arbitrary fractions
    rng = random.Random(314)
    syms = [rng.randrange(16) for _ in range(128)]
    got, errs, min_gap, widths = run_link(
        syms, bits=4, shift=5, frame_clks=20.37, jitter_ps=150.0,
        seed=88, tx_tb0=0xFFFA00, rx_tb0=0xFFFC00,
    )
    n_err, rate = ser(syms, got)
    print(f"wrap + frac frame (20.37 clks): tx {rms(errs):.1f} ps rms / "
          f"{max(map(abs, errs)):.1f} ps worst, ser {n_err}/{len(syms)}")
    assert n_err == 0
    assert rms(errs) < UNIT_PS / 2
    assert max(map(abs, errs)) < 1.5 * UNIT_PS
    assert all(w == 3 * PERIOD_PS for w in widths)
    assert min_gap >= 2 * PERIOD_PS


def test_three_corners():
    #fast, typ and slow silicon corners, recalibrating dtc_cal at each
    rng = random.Random(123)
    syms = [rng.randrange(16) for _ in range(128)]
    for name in CORNERS:
        got, errs, _, _ = run_link(syms, bits=4, shift=5, jitter_ps=150.0, corner=name, seed=77, preamble=8)
        n_err, rate = ser(syms, got)
        unit = DTC_UNIT * CORNERS[name][1]
        print(f"corner {name:4s} (unit {unit:3d} ps): tx {rms(errs):.1f} ps rms / "
              f"{max(map(abs, errs)):.1f} ps worst, ser {n_err}/{len(syms)}")
        assert n_err == 0
        assert max(map(abs, errs)) < 1.5 * unit
