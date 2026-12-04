#a front end in front of the zero adc radio, so the programs see what a real
#comparator puts out and not clean edges with jitter on them. everything is
#complex baseband at a sample rate fs, carrier power 1:
#
#  thermal noise   white, two sided density n0, set from an snr in db in a
#                  stated bandwidth: snr = 1 / (n0 * bw), so c/n0 in db-hz
#                  is snr + 10 log10(bw) whatever the filters after
#  fading          flat, rayleigh or rician with k in db, a jakes spectrum
#                  fd wide, mean power 1
#  filters         butterworth magnitude, zero phase: an if bandpass bw wide
#                  as a lowpass of the baseband, and an audio bandpass
#  comparator      a schmitt trigger, high above +hyst and low below -hyst.
#                  noise moves the true edges and, once it is big enough,
#                  adds crossings of its own or eats a cycle
#
#two paths use it. afsk: bell 202 fm modulated, noise in the receiver's if,
#a discriminator, the audio bandpass and the comparator onto afsk_demod and
#ax25_rx (tools/test_ax25.py). carrier: a beacon on the 1 mhz if, noise in
#the if filter, the comparator onto freq_count. the afsk path runs scaled to
#BIT clocks a bit as test_ax25 does, the carrier path at the real 60 mhz

import bisect
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(__file__))
from iss import Chip, Waveform  # noqa: E402
from isa import PINS  # noqa: E402
from test_ax25 import BIT, ISS, MARK, SPACE, SPLIT, hdlc_bits, nrzi, receive  # noqa: E402
from test_programs import load  # noqa: E402

CLOCK = 60e6
BAUD = 1200.0
FS_AUDIO = 48000.0    #a sound card, and what satnogs records
DEV = 3000.0          #fm deviation of the tones, hz
IF_FM = 15000.0       #the fm receiver's if, hz
AUDIO = (900.0, 2500.0)
F_IF = 1e6
IF_CW = 10000.0       #the beacon's if: +-3.5 khz of doppler and margin


class Wave(Waveform):
    #a Waveform whose word() only looks at pins that move
    def word(self, t):
        v = self.init & ((1 << PINS) - 1)
        for p, lst in self.tr.items():
            i = bisect.bisect_right(lst, (t, 2))
            lvl = lst[i - 1][1] if i else (self.init >> p) & 1
            v = (v & ~(1 << p)) | (lvl << p)
        return v


def n0_for(snr_db, bw):
    return 1.0 / (10 ** (snr_db / 10) * bw)


def noise(n, fs, n0, rng):
    #complex white noise of two sided density n0 at fs
    s = np.sqrt(n0 * fs / 2)
    return s * (rng.standard_normal(n) + 1j * rng.standard_normal(n))


def lowpass(x, fs, bw, order=4):
    #an if bandpass bw wide round the carrier, on the baseband
    f = np.fft.fftfreq(len(x), 1 / fs)
    return np.fft.ifft(np.fft.fft(x) / np.sqrt(1 + (2 * f / bw) ** (2 * order)))


def bandpass(x, fs, lo, hi, order=4):
    #a real audio bandpass, the lowpass shape moved to sqrt(lo hi)
    f = np.fft.rfftfreq(len(x), 1 / fs)
    f[0] = 1e-9
    u = (f * f - lo * hi) / (f * (hi - lo))
    return np.fft.irfft(np.fft.rfft(x) / np.sqrt(1 + u ** (2 * order)), len(x))


def fading(t, fd, k_db=None, rng=None):
    #a complex gain at times t (s), mean power 1. rayleigh with k_db None,
    #else rician with that much more power in line of sight than scatter
    rng = rng or np.random.default_rng()
    fs = 16 * fd
    span = t[-1] - t[0]
    n = max(4096, int(span * fs) + 2)
    f = np.fft.fftfreq(n, 1 / fs)
    psd = np.where(np.abs(f) < fd, 1 / np.sqrt(np.maximum(1 - (f / fd) ** 2, 1e-2)), 0.0)
    g = np.fft.ifft(np.fft.fft(rng.standard_normal(n) + 1j * rng.standard_normal(n)) * np.sqrt(psd))
    g /= np.sqrt(np.mean(np.abs(g) ** 2))
    #a window of a long record, so a short span still fades
    tt = t[0] - rng.uniform(0, max(0.0, (n - 1) / fs - span)) + np.arange(n) / fs
    g = np.interp(t, tt, g.real) + 1j * np.interp(t, tt, g.imag)
    if k_db is None:
        return g
    k = 10 ** (k_db / 10)
    return np.sqrt(k / (k + 1)) + np.sqrt(1 / (k + 1)) * g


def comparator(x, fs, hyst, t0=0.0):
    #schmitt trigger edges as (time s, level), linear between samples
    up = np.flatnonzero((x[:-1] <= hyst) & (x[1:] > hyst))
    dn = np.flatnonzero((x[:-1] >= -hyst) & (x[1:] < -hyst))
    idx = np.concatenate([up, dn])
    lv = np.concatenate([np.ones(len(up), int), np.zeros(len(dn), int)])
    o = np.argsort(idx, kind="stable")
    level = int(x[0] > 0)
    out = []
    for i, lvl in zip(idx[o].tolist(), lv[o].tolist()):
        if lvl == level:
            continue
        th = hyst if lvl else -hyst
        a, b = x[i], x[i + 1]
        out.append((t0 + (i + (th - a) / (b - a)) / fs, lvl))
        level = lvl
    return out, int(x[0] > 0)


def to_wave(edges, init, scale, t0, pin=0):
    #edges in seconds onto a pin, scale clocks a second from t0 clocks
    w = Wave(init << pin)
    w.tr[pin] = [(t0 + t * scale, lvl) for t, lvl in edges]
    return w


#bell 202 through an fm receiver

def afsk_audio(tones, fs=FS_AUDIO, baud=BAUD, lead=0.05):
    #continuous phase tones, mark 1200 and space 2200, lead s of mark first
    n = int((len(tones) / baud + 2 * lead) * fs)
    k = np.clip(((np.arange(n) / fs - lead) * baud).astype(int), 0, len(tones) - 1)
    f = np.where(np.asarray(tones)[k] == 1, MARK, SPACE)
    return np.sin(2 * np.pi * np.cumsum(f) / fs)


def fm_channel(audio, snr_db, fs=FS_AUDIO, dev=DEV, bw=IF_FM, fd=None, k_db=None,
               rng=None):
    #fm the audio, fade it, add noise at snr_db in bw, filter to bw and
    #take the discriminator: audio out in hz of deviation
    rng = rng or np.random.default_rng()
    z = np.exp(2j * np.pi * dev * np.cumsum(audio) / fs)
    if fd:
        z = z * fading(np.arange(len(z)) / fs, fd, k_db, rng)
    z = lowpass(z + noise(len(z), fs, n0_for(snr_db, bw), rng), fs, bw)
    d = np.angle(z[1:] * np.conj(z[:-1])) * fs / (2 * np.pi)
    return np.concatenate([[0.0], d])


def audio_edges(audio, fs=FS_AUDIO, band=AUDIO, hyst=0.1):
    #the audio bandpass and a comparator with hyst of its rms
    a = bandpass(audio, fs, *band)
    return comparator(a, fs, hyst * np.sqrt(np.mean(a * a)))


def afsk_frame(snr_db, seed, frame=ISS, bit=BIT, **kw):
    #one frame through the fm receiver onto the chip. True if it decodes
    rng = np.random.default_rng(seed)
    audio = afsk_audio(nrzi(hdlc_bits([frame])))
    edges, init = audio_edges(fm_channel(audio, snr_db, rng=rng, **kw))
    w = to_wave(edges, init, BAUD * bit, 20.37)
    got = receive(w, 20.37 + len(audio) / FS_AUDIO * BAUD * bit, bit=bit,
                  split=SPLIT)
    return (frame, True) in got


#a beacon on the 1 mhz if

def if_edges(snr_db, doppler, cycles, seed, bw=IF_CW, hyst=0.1, fd=None, k_db=None,
             per=64):
    #the if, sampled per samples a cycle, from noise in bw and a carrier
    #f_if + doppler of amplitude 1 through the comparator. starts at a
    #random phase so gates do not share a sampling grid
    rng = np.random.default_rng(seed)
    f = F_IF + doppler
    fs = per * F_IF
    n = int((cycles + 40) / f * fs)
    t = np.arange(n) / fs
    #the carrier is narrow, so the filter is its gain at the doppler: a
    #record a ms long is no period of it, and filtering it whole would
    #smear it round the ends
    z = np.exp(2j * np.pi * (doppler * t + rng.uniform())) / np.sqrt(1 + (2 * doppler / bw) ** 8)
    if fd:
        z = z * fading(t, fd, k_db, rng)
    z = z + lowpass(noise(n, fs, n0_for(snr_db, bw), rng), fs, bw)
    s = np.real(z * np.exp(2j * np.pi * F_IF * t))
    #a carrier of power 1 is a sine of amplitude sqrt 2
    return comparator(s, fs, hyst * np.sqrt(2))


def count_gate(edges, init, cycles, pin=0, scale=CLOCK, prog="freq_count"):
    #freq_count over cycles on channel 1, the frequency in hz, None if the
    #gate never closed. scale is clocks a second of the edges
    t0 = 10.0
    w = to_wave(edges, init, scale, t0, pin)
    chip = Chip(w)
    chip.tdc_pin[1] = pin
    chip.cal = 92
    load(chip, 0, prog, in_base=pin)
    chip.push_tx(0, cycles - 1)
    got = []
    end = t0 + edges[-1][0] * scale if edges else 0
    while len(got) < 2 and chip.n < end:
        chip.step()
        v = chip.pop_rx(0)
        if v is not None:
            got.append(v)
    if len(got) < 2:
        return None
    return cycles / (((got[1] - got[0]) & 0xFFFFFFFF) / 256) * scale


def if_gate(snr_db, doppler, cycles=1000, seed=0, prog="freq_count", **kw):
    #prog picks freq_count or freq_count_hold, the holdoff variant
    edges, init = if_edges(snr_db, doppler, cycles, seed, **kw)
    f = count_gate(edges, init, cycles, prog=prog)
    return None if f is None else f - F_IF
