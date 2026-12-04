#the front end fixture of tools/realistic_rf.py against what it claims, then
#the zero adc radio through it: an afsk frame through an fm receiver, and a
#beacon on the 1 mhz if through freq_count, both with thermal noise. the
#sweeps to where each breaks are tools/plot_snr.py; real audio is
#tools/real_pass.py, whose squelch and decode run here on a made up pass

import math
import os
import sys

import pytest

np = pytest.importorskip("numpy")
sys.path.insert(0, os.path.dirname(__file__))
import realistic_rf as rf  # noqa: E402
import real_pass  # noqa: E402
from test_ax25 import ISS, hdlc_bits, nrzi  # noqa: E402


def test_noise_is_the_snr_asked_in_its_bandwidth():
    rng = np.random.default_rng(1)
    fs, bw = 1e6, 10e3
    x = rf.noise(1 << 18, fs, rf.n0_for(20.0, bw), rng)
    assert abs(np.mean(np.abs(x) ** 2) / (rf.n0_for(20.0, bw) * fs) - 1) < 0.02
    #through the if filter: a fourth order butterworth passes 1.026 bw
    y = rf.lowpass(x, fs, bw)
    snr = 10 * math.log10(1 / np.mean(np.abs(y) ** 2))
    assert abs(snr - (20.0 - 10 * math.log10(1.026))) < 0.3, snr


def test_fading_is_rayleigh_or_rician():
    rng = np.random.default_rng(2)
    t = np.arange(200000) / 1000.0
    g = rf.fading(t, 5.0, rng=rng)
    p = np.abs(g) ** 2
    assert abs(np.mean(p) - 1) < 0.05
    #rayleigh: power below a tenth of the mean 1 - exp(-0.1) of the time
    assert abs(np.mean(p < 0.1) - (1 - math.exp(-0.1))) < 0.02
    #nothing faster than fd
    s = np.abs(np.fft.fft(g)) ** 2
    f = np.fft.fftfreq(len(g), 1e-3)
    assert s[np.abs(f) > 5.5].sum() < 0.01 * s.sum()
    #rician with 10 db of line of sight rarely fades that deep
    r = np.abs(rf.fading(t, 5.0, 10.0, rng)) ** 2
    assert abs(np.mean(r) - 1) < 0.05 and np.mean(r < 0.1) < 0.002


def test_comparator_hysteresis():
    #a clean sine: two edges a cycle, each asin(h) late
    fs, f = 1e6, 1000.0
    t = np.arange(20000) / fs
    x = np.sin(2 * np.pi * f * t)
    edges, init = rf.comparator(x, fs, 0.2)
    assert init == 0 and len(edges) == 40
    lag = math.asin(0.2) / (2 * math.pi * f)
    for k, (te, lvl) in enumerate(edges):
        assert lvl == (k + 1) % 2 and abs(te - (k / 2 / f + lag)) < 2e-8, (k, te)
    #noise near the crossings: without hysteresis it chatters, with it not
    rng = np.random.default_rng(3)
    y = np.sin(2 * np.pi * f * t - 1) + 0.05 * rng.standard_normal(len(x))
    assert len(rf.comparator(y, fs, 0.0)[0]) > 100
    assert len(rf.comparator(y, fs, 0.3)[0]) == 40


def test_if_noise_adds_and_eats_crossings():
    #at -3 db in the if the comparator's edges are no longer the carrier's
    #cycles, which is what breaks a counter: a slip is a cycle in the gate
    def slips(snr):
        return [sum(lvl for _, lvl in rf.if_edges(snr, 2700.0, 1000, k)[0]) - 1040
                for k in range(5)]
    assert slips(60.0) == [0] * 5
    assert sum(map(abs, slips(-3.0))) > 20


def test_afsk_through_an_fm_receiver():
    #a frame decodes well above the fm threshold and not well below it
    assert rf.afsk_frame(20.0, 1)
    assert not rf.afsk_frame(3.0, 1)


def test_doppler_gate_against_thermal_noise():
    #a 1 ms gate's error is the edge noise at each end: rms of the phase
    #1 / sqrt(2 snr) in the if, so sqrt 2 of it over 2 pi a gate. at 60 db
    #that is under the tap, 0.18 hz; at 30 db, 5 hz
    assert abs(rf.if_gate(60.0, 2700.0, seed=1) - 2700.0) < 0.5
    err = [rf.if_gate(30.0, -1800.0, seed=s) + 1800.0 for s in range(6)]
    rms = math.sqrt(sum(e * e for e in err) / len(err))
    want = math.sqrt(2) / math.sqrt(2 * 1000) / (2 * math.pi * 1e-3)
    assert want / 2 < rms < want * 2, (rms, want, err)


def test_freq_count_chatters_without_holdoff():
    #wide if at 15 db with small hyst: noise chatters right after an edge
    #and the counter takes an extra cycle, about 1000 hz in a 1 ms gate
    for seed in (2, 3):
        err = rf.if_gate(15.0, 0.0, cycles=1000, seed=seed, bw=10e6, hyst=0.01)
        assert err is not None and abs(err) > 500, (seed, err)


def test_freq_count_holdoff_ignores_chatter():
    #same tone with 30 clocks of holdoff: the extra edge falls inside and
    #the gate is back near thermal noise, tens of hz at 15 db
    for seed in (2, 3):
        err = rf.if_gate(15.0, 0.0, cycles=1000, seed=seed, bw=10e6, hyst=0.01,
                         prog="freq_count_hold")
        assert err is not None and abs(err) < 100, (seed, err)


def test_real_pass_squelch_and_decode_offline():
    #a pass's audio made up the way satnogs records it, hiss, then a frame
    #at 20 db in the fm if, then hiss; the squelch finds it and the chip
    #decodes it
    rng = np.random.default_rng(4)
    tones = rf.afsk_audio(nrzi(hdlc_bits([ISS])))
    hiss = [rf.fm_channel(np.zeros(int(1.3 * rf.FS_AUDIO)), -20.0, rng=rng) for _ in range(2)]
    burst = rf.fm_channel(tones, 20.0, rng=rng)
    a = np.concatenate([hiss[0], burst, hiss[1]]) / 3000.0
    wins = real_pass.squelch(a)
    assert len(wins) == 1
    t0, t1 = wins[0]
    assert t0 < 1.3 < 1.3 + len(burst) / rf.FS_AUDIO < t1
    frames, _ = real_pass.decode(a, t0, t1)
    assert (ISS, True) in frames
