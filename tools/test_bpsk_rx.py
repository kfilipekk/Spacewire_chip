#zero-adc 1200 bps bpsk/dbpsk cubesat telemetry receiver (funcube / so-131
#style) on the model: a hard-limiter comparator squares a 12-48 khz if carrier
#into tdc channel 1, and programs/bpsk_rx.pasm computes inter-edge period
#deltas, signed phase residuals against T_nom, and on-chip 180-degree phase
#reversal detection flags with zero adc

import cmath
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(__file__))
from iss import PERIOD_PS, Chip, Waveform  # noqa: E402
from pasm import assemble  # noqa: E402

HERE = os.path.dirname(__file__)
PROGS = os.path.join(HERE, "..", "programs")
RX_SRC = open(os.path.join(PROGS, "bpsk_rx.pasm")).read()

IF_PIN = 0          #ui[4], comparator output into tdc ch1
FLIP_PIN = 4        #uo[2], on-chip phase reversal indicator pin
SYNC_WORD = 0xEB90  #16-bit ccsds/funcube-style frame sync


def crc16_ccitt(data):
    #crc-16/ccitt-false (0x1021, init 0xffff)
    crc = 0xFFFF
    for b in data:
        crc ^= b << 8
        for _ in range(8):
            crc = ((crc << 1) ^ 0x1021) & 0xFFFF if (crc & 0x8000) else (crc << 1) & 0xFFFF
    return crc


def bytes_to_bits(bs):
    out = []
    for b in bs:
        for i in range(7, -1, -1):
            out.append((b >> i) & 1)
    return out


def bits_to_bytes(bits):
    out = bytearray()
    for i in range(0, len(bits) - 7, 8):
        v = 0
        for b in bits[i:i + 8]:
            v = (v << 1) | b
        out.append(v)
    return bytes(out)


def build_frame(payload_bytes, preamble_bits=12, postamble_bits=4):
    #preamble (constant carrier) + 16-bit sync + payload + 16-bit crc + postamble
    crc = crc16_ccitt(payload_bytes)
    hdr = bytes([(SYNC_WORD >> 8) & 0xFF, SYNC_WORD & 0xFF])
    tail = bytes([(crc >> 8) & 0xFF, crc & 0xFF])
    body_bits = bytes_to_bits(hdr + payload_bytes + tail)
    return [0] * preamble_bits + body_bits + [0] * postamble_bits, body_bits


def dbpsk_encode(bits, init=0):
    #differential bpsk: bit=1 flips carrier phase by 180 deg, bit=0 holds phase
    state = init
    out = []
    for b in bits:
        state ^= b
        out.append(state)
    return out


def bpsk_waveform(tx_bits, carrier_clks=50.0, cycles_per_bit=10, cfo_ppm=0.0,
                  jitter_frac=0.0, t0=25.37, seed=1):
    #synthesize hard-limiter comparator square wave for a dbpsk if carrier.
    #rising zero-crossings sit at (k + 0.5*phase) * T_actual inside each bit
    #interval, perturbed by gaussian zero-crossing jitter
    rng = random.Random(seed)
    states = dbpsk_encode(tx_bits)
    t_act = carrier_clks / (1.0 + cfo_ppm * 1e-6)
    t_bit = cycles_per_bit * carrier_clks
    jit_clks = jitter_frac * carrier_clks
    min_gap = max(7.0, 0.18 * carrier_clks)

    rises = []
    for n, ph in enumerate(states):
        b0 = t0 + n * t_bit
        b1 = b0 + t_bit
        #find integer k such that b0 <= t0 + (k + 0.5*ph) * t_act < b1
        k0 = math.ceil((b0 - t0) / t_act - 0.5 * ph - 1e-12)
        k1 = math.floor((b1 - t0) / t_act - 0.5 * ph - 1e-12)
        for k in range(k0, k1 + 1):
            te = t0 + (k + 0.5 * ph) * t_act
            if b0 <= te < b1:
                if jit_clks:
                    te += rng.gauss(0.0, jit_clks)
                if not rises or te - rises[-1] >= min_gap:
                    rises.append(te)

    #convert rising edges into a 50%-duty comparator waveform on IF_PIN
    w = Waveform()
    for i, tr in enumerate(rises):
        nxt = rises[i + 1] if i + 1 < len(rises) else tr + t_act
        tf = tr + 0.5 * (nxt - tr)
        w.edge(IF_PIN, tr, 1)
        w.edge(IF_PIN, tf, 0)
    end_clk = int(rises[-1] + 2 * carrier_clks) + 40
    return w, end_clk


def run_bpsk_rx(wave, end_clk, carrier_clks=50.0):
    #run programs/bpsk_rx.pasm on engine 0 with tdc channel 1
    chip = Chip(wave)
    chip.tdc_pin[1] = IF_PIN
    prog = assemble(RX_SRC)
    chip.load(0, prog.words)
    cfg = prog.config()
    cfg.update(in_right=True, set_base=FLIP_PIN)
    chip.config(0, **cfg)

    t_nom_24_8 = round(carrier_clks * 256)
    chip.push_tx(0, t_nom_24_8)
    chip.start(0)

    words = []
    flip_pin_high = 0
    for _ in range(end_clk):
        chip.step()
        v = chip.pop_rx(0)
        if v is not None:
            words.append(v)
            if (chip.out >> FLIP_PIN) & 1:
                flip_pin_high += 1
    return words, t_nom_24_8, flip_pin_high


def unpack_residuals(words, t_nom_24_8):
    #unpack (flag, signed residual r in clocks, reconstructed edge times in clocks)
    flags = []
    res_clks = []
    times = [0.0]
    t_nom = t_nom_24_8 / 256.0
    for w in words:
        flag = (w >> 31) & 1
        r = (w & 0x7FFFFFFF) - ((w & 0x40000000) << 1)
        r_clk = r / 256.0
        flags.append(flag)
        res_clks.append(r_clk)
        times.append(times[-1] + t_nom + r_clk)
    return flags, res_clks, times[1:]


def demod_from_onchip_flags(flags, times, bit_clks, n_bits):
    #decode dbpsk directly from the engine's on-chip phase-reversal flag bits:
    #each flag=1 marks a 180-deg transition near a bit boundary
    flip_ts = [t for f, t in zip(flags, times) if f]
    if not flip_ts:
        return [0] * n_bits
    #estimate bit-boundary phase modulo bit_clks using circular mean of flip times
    z = sum(cmath.exp(2j * math.pi * (t % bit_clks) / bit_clks) for t in flip_ts)
    b_phase = (cmath.phase(z) / (2.0 * math.pi) * bit_clks) % bit_clks
    #snap each flip time to its bit index
    bits = [0] * n_bits
    for tf in flip_ts:
        idx = round((tf - b_phase) / bit_clks)
        if 0 <= idx < n_bits:
            bits[idx] ^= 1
    return bits


def demod_coherent_dbpsk(res_clks, times, carrier_clks, cycles_per_bit):
    #blind cfo-compensated multi-cycle coherent dbpsk demodulator from
    #bpsk_rx's on-chip phase residuals (no adc):
    #1) coarse carrier period from median of normal-cycle deltas dt_k
    #2) blind fine carrier frequency via 2x phase squaring peak
    #argmax_f |sum exp(j * 4 * pi * t_k * f)| (180-deg flips vanish at 2x)
    #3) non-data-aided bit-boundary search maximizing sum |Z_n|^2
    #4) differential phasor product Re(Z_n * conj(Z_{n-1})) < 0 -> bit 1
    t_nom = carrier_clks
    t_bit = cycles_per_bit * carrier_clks

    dts = [times[i] - times[i - 1] for i in range(1, len(times))]
    norm_dts = sorted(dt for dt in dts if 0.75 * t_nom < dt < 1.25 * t_nom)
    t_est = norm_dts[len(norm_dts) // 2] if norm_dts else t_nom
    f_est = 1.0 / t_est

    #2x-squared blind carrier frequency search around f_est
    span_t = max(t_nom, times[-1] - times[0])
    #step every 0.15 cycles across the whole frame to guarantee hitting main lobe
    half_bw = max(0.004 * f_est, 2.0 / span_t)
    df_step = 0.15 / span_t
    n_steps = max(21, int(2 * half_bw / df_step))

    def score_2x(f, pts):
        s = 0j
        c = 4.0 * math.pi * f
        for t in pts:
            s += cmath.exp(1j * (c * t))
        return abs(s)

    #subsample coarse grid when frames have thousands of cycles
    stride = max(1, len(times) // 400)
    coarse_pts = times[::stride]
    best_f = f_est
    best_s = -1.0
    for i in range(n_steps + 1):
        f = f_est - half_bw + (2.0 * half_bw * i) / n_steps
        sc = score_2x(f, coarse_pts)
        if sc > best_s:
            best_s = sc
            best_f = f

    #local golden-section refinement on all edges around best_f
    lo, hi = best_f - df_step, best_f + df_step
    gr = (5.0 ** 0.5 - 1.0) / 2.0
    for _ in range(16):
        m1 = hi - gr * (hi - lo)
        m2 = lo + gr * (hi - lo)
        if score_2x(m1, times) > score_2x(m2, times):
            hi = m2
        else:
            lo = m1
    f_act = 0.5 * (lo + hi)

    #exact derotated carrier phasors: +1 for phase 0, -1 for phase pi
    c2 = 2.0 * math.pi * f_act
    phasors = [cmath.exp(1j * (c2 * t)) for t in times]

    #nda bit-boundary timing recovery over 16 phase candidates
    t_end = times[-1]
    best_off = 0.0
    best_energy = -1.0
    n_grid = 16
    for g in range(n_grid):
        off = g * t_bit / n_grid
        n_b = int((t_end - off) / t_bit)
        bins = [0j] * max(1, n_b)
        for t, z in zip(times, phasors):
            idx = int((t - off) / t_bit)
            if 0 <= idx < n_b:
                bins[idx] += z
        energy = sum(abs(b) ** 2 for b in bins)
        if energy > best_energy:
            best_energy = energy
            best_off = off

    #integrate phasors per bit and make differential decisions
    n_b = int(math.ceil((t_end - best_off) / t_bit))
    bins = [0j] * n_b
    for t, z in zip(times, phasors):
        idx = int((t - best_off) / t_bit)
        if 0 <= idx < n_b:
            bins[idx] += z

    bits = [0]
    for n in range(1, n_b):
        prod = bins[n] * bins[n - 1].conjugate()
        bits.append(1 if prod.real < 0.0 else 0)
    return bits, (f_act * t_nom - 1.0) * 1e6


def find_sync_and_extract(rx_bits, payload_bits_len):
    #locate 16-bit SYNC_WORD with minimum hamming distance and return payload+crc bits
    sync_bits = bytes_to_bits(bytes([(SYNC_WORD >> 8) & 0xFF, SYNC_WORD & 0xFF]))
    need = 16 + payload_bits_len + 16
    best_i = 0
    best_hd = 999
    for i in range(max(1, len(rx_bits) - need + 1)):
        hd = sum(a != b for a, b in zip(rx_bits[i:i + 16], sync_bits))
        if hd < best_hd:
            best_hd = hd
            best_i = i
    return rx_bits[best_i:best_i + need], best_hd


def test_program_size_and_wcet():
    prog = assemble(RX_SRC)
    print(f"bpsk_rx: {len(prog.words)} words, config {prog.config()}")
    assert len(prog.words) <= 32
    assert len(prog.timing) == 1


def test_clean_dbpsk_on_chip_flip_detector():
    #128-bit cubesat telemetry payload (16 bytes) + sync + crc-16 at 12 khz if
    #(10 cycles/bit) decoded directly from bpsk_rx's on-chip phase-reversal flag
    payload = b"FUNCUBE-1 TLM042"
    assert len(payload) == 16
    tx_bits, body_bits = build_frame(payload, preamble_bits=12)
    carrier_clks, cycles = 50.0, 10
    w, end_clk = bpsk_waveform(tx_bits, carrier_clks=carrier_clks, cycles_per_bit=cycles)
    words, t_nom_24_8, flip_pin_high = run_bpsk_rx(w, end_clk, carrier_clks=carrier_clks)
    flags, res_clks, times = unpack_residuals(words, t_nom_24_8)

    n_flips_expected = sum(tx_bits)
    n_flips_chip = sum(flags)
    print(f"on-chip flip detector: {n_flips_chip} flips detected (expected {n_flips_expected}), "
          f"uo[2] high count {flip_pin_high}")
    assert n_flips_chip == n_flips_expected
    assert flip_pin_high > 0

    rx_bits = demod_from_onchip_flags(flags, times, carrier_clks * cycles, len(tx_bits))
    got, hd = find_sync_and_extract(rx_bits, len(payload) * 8)
    errs = sum(a != b for a, b in zip(got, body_bits))
    dec_bytes = bits_to_bytes(got[16:16 + len(payload) * 8])
    dec_crc = int.from_bytes(bits_to_bytes(got[-16:]), "big")
    print(f"on-chip flag decode: sync_hd={hd}, bit_errs={errs}/{len(body_bits)}, "
          f"payload={dec_bytes!r}, crc_ok={dec_crc == crc16_ccitt(dec_bytes)}")
    assert hd == 0
    assert errs == 0
    assert dec_bytes == payload
    assert dec_crc == crc16_ccitt(dec_bytes)


def test_cfo_and_if_carriers():
    #test coherent multi-cycle demodulation across 12 khz (10 cyc/bit) and
    #48 khz (40 cyc/bit) if ratios with carrier frequency offsets up to +-1%
    payload12 = b"SO-131 BPSK 1200"  #128-bit payload
    payload48 = b"SO131TLM"          #64-bit payload

    for label, carrier_clks, cycles, payload, cfos in (
        ("12 khz if (10 cyc/bit)", 30.0, 10, payload12, (-10000.0, -5000.0, 0.0, 5000.0, 10000.0)),
        ("48 khz if (40 cyc/bit)", 28.0, 40, payload48, (-10000.0, 0.0, 10000.0)),
    ):
        tx_bits, body_bits = build_frame(payload, preamble_bits=10)
        for cfo_ppm in cfos:
            w, end_clk = bpsk_waveform(tx_bits, carrier_clks=carrier_clks,
                                       cycles_per_bit=cycles, cfo_ppm=cfo_ppm,
                                       jitter_frac=0.03, seed=42)
            words, t_nom_24_8, _ = run_bpsk_rx(w, end_clk, carrier_clks=carrier_clks)
            _, res_clks, times = unpack_residuals(words, t_nom_24_8)
            rx_bits, est_cfo = demod_coherent_dbpsk(res_clks, times, carrier_clks, cycles)
            got, hd = find_sync_and_extract(rx_bits, len(payload) * 8)
            errs = sum(a != b for a, b in zip(got, body_bits))
            dec_bytes = bits_to_bytes(got[16:16 + len(payload) * 8])
            print(f"{label}, cfo {cfo_ppm:+7.0f} ppm (est {est_cfo:+7.1f}): "
                  f"sync_hd={hd}, errs={errs}/{len(body_bits)}")
            assert hd == 0
            assert errs == 0
            assert dec_bytes == payload


def test_ber_vs_zero_crossing_jitter():
    #sweep zero-crossing rms jitter from 0% to 26% of carrier period across
    #telemetry payloads for 12 khz if (10 cyc/bit) and 48 khz if (40 cyc/bit)
    rng = random.Random(7)
    frames12 = [bytes(rng.randrange(256) for _ in range(8)) for _ in range(2)]
    frames48 = [bytes(rng.randrange(256) for _ in range(8))]

    for label, carrier_clks, cycles, frames, jfs, zero_limit in (
        ("12 khz if (10 cyc/bit)", 30.0, 10, frames12, (0.00, 0.05, 0.10, 0.14, 0.18, 0.24), 0.10),
        ("48 khz if (40 cyc/bit)", 28.0, 40, frames48, (0.00, 0.08, 0.14, 0.20, 0.26), 0.14),
    ):
        ber_curve = []
        for jf in jfs:
            tot_errs = 0
            tot_bits = 0
            for fi, payload in enumerate(frames):
                tx_bits, body_bits = build_frame(payload, preamble_bits=10)
                w, end_clk = bpsk_waveform(tx_bits, carrier_clks=carrier_clks,
                                           cycles_per_bit=cycles, cfo_ppm=2000.0,
                                           jitter_frac=jf, seed=100 + fi * 17 + int(jf * 1000))
                words, t_nom_24_8, _ = run_bpsk_rx(w, end_clk, carrier_clks=carrier_clks)
                _, res_clks, times = unpack_residuals(words, t_nom_24_8)
                rx_bits, _ = demod_coherent_dbpsk(res_clks, times, carrier_clks, cycles)
                got, _ = find_sync_and_extract(rx_bits, len(payload) * 8)
                tot_errs += sum(a != b for a, b in zip(got, body_bits))
                tot_bits += len(body_bits)
            ber = tot_errs / tot_bits
            ber_curve.append((jf, tot_errs, tot_bits, ber))
            print(f"{label} jitter {jf * 100:4.1f}% T_c: "
                  f"errs {tot_errs:3d}/{tot_bits} (ber {ber:.4f})")
            if jf <= zero_limit:
                assert tot_errs == 0
        #verify degradation at heavy jitter
        assert ber_curve[-1][3] > 0.05


def test_real_60mhz_48khz_if_1200bps():
    #exact unscaled 60 mhz clock: 48 khz if (T_nom = 1250 clocks), 1200 bps
    #(40 cycles/bit = 50000 clocks/bit), 4-bit sync + 8-bit telemetry byte
    short_payload = b"A"
    mini_sync = [1, 0, 1, 1]
    mini_body = mini_sync + bytes_to_bits(short_payload)
    mini_tx = [0, 0] + mini_body + [0]
    carrier_clks = 1250.0  #48.000 khz at 60.000 mhz
    cycles = 40            #1200.0 bps exactly
    w, end_clk = bpsk_waveform(mini_tx, carrier_clks=carrier_clks, cycles_per_bit=cycles,
                               cfo_ppm=500.0, jitter_frac=0.04, seed=9)
    words, t_nom_24_8, _ = run_bpsk_rx(w, end_clk, carrier_clks=carrier_clks)
    _, res_clks, times = unpack_residuals(words, t_nom_24_8)
    rx_bits, est_cfo = demod_coherent_dbpsk(res_clks, times, carrier_clks, cycles)

    best_i, best_hd = 0, 99
    for i in range(max(1, len(rx_bits) - len(mini_body) + 1)):
        hd = sum(a != b for a, b in zip(rx_bits[i:i + 4], mini_sync))
        if hd < best_hd:
            best_hd, best_i = hd, i
    got = rx_bits[best_i:best_i + len(mini_body)]
    errs = sum(a != b for a, b in zip(got, mini_body))
    print(f"real 60 mhz / 48 khz if / 1200 bps ({end_clk} clocks, {len(words)} edges): "
          f"est_cfo={est_cfo:+.1f} ppm, sync_hd={best_hd}, errs={errs}/{len(mini_body)}, "
          f"byte={bits_to_bytes(got[4:])!r}")
    assert best_hd == 0
    assert errs == 0
    assert bits_to_bytes(got[4:]) == short_payload
