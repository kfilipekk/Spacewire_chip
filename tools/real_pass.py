#a real satellite pass through the zero adc radio. fetches a satnogs
#observation, its audio and the frames satnogs decoded, squares the audio
#with the comparator of tools/realistic_rf.py and runs the edges through
#afsk_demod and ax25_rx on the model, then checks each frame's fcs with
#host/ax25.py and against satnogs.
#
#the default is observation 15573334, the iss (norad 25544) aprs downlink
#on 437.825 mhz, 1200 baud afsk on fm, from station 5078 (dm43, phoenix)
#on 2026-12-02 16:31:24 to 16:37:01 utc, 30 degrees up at best:
#
#  https://network.satnogs.org/observations/15573334/
#  https://network.satnogs.org/api/observations/15573334/?format=json
#
#the api gives the tle used, "payload" (the audio, 48 khz mono ogg vorbis
#out of gr-satnogs' fm demodulator) and "demoddata" (each frame satnogs
#decoded, without its fcs). ffmpeg turns the ogg into 32 bit floats:
#
#  ffmpeg -i satnogs_15573334_2026-12-02T16-31-24.ogg -f f32le -ac 1 -ar 48000 a.f32
#
#any other afsk observation works the same (--obs). the model takes about
#20 s a second of audio at 200 clocks a bit, so by default it runs only
#where a noise squelch on the audio opens, as a receiver's squelch would,
#half a second either side. --full runs the whole pass, which takes hours.
#a bit is BIT clocks here; on the chip it is 50000, which the test suite
#shows decodes the same (tools/test_ax25.py)
#
#  python3 tools/real_pass.py [--obs 15573334] [--cache ~/.cache/tt-pemu]
#
#--carrier takes a cw beacon instead, by default observation 15573410,
#cute-1 (norad 27844) on 436.836 mhz from pe0sat-21 (the netherlands),
#2026-12-02 16:54:34 to 17:03:27 utc, 86 degrees up:
#
#  https://network.satnogs.org/observations/15573410/
#
#a satnogs station takes the tle's doppler out as it records, so the tone
#in the audio moves only by the real doppler less the tle's. freq_count
#counts the comparator's edges of it in gates every 5 s, the audio run
#1000 times fast into the model (a 600 hz tone is 100 clocks a cycle, and
#a tap is far under the noise), against the phase slope of the same audio
#and the tle's doppler from sgp4 (pip install sgp4)

import argparse
import json
import os
import subprocess
import sys
import urllib.request

import numpy as np

sys.path.insert(0, os.path.dirname(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
import ax25  # noqa: E402
from realistic_rf import AUDIO, BAUD, FS_AUDIO, audio_edges, bandpass, comparator, count_gate, to_wave  # noqa: E402
from test_ax25 import BIT, SPLIT, receive  # noqa: E402

API = "https://network.satnogs.org/api/observations/%d/?format=json"
OBS = 15573334
SQ_BLOCK = 0.02     #s, the squelch's block
SQ_OPEN = 6.0       #db of in band over out of band power that opens it
PAD = 0.5


def get(url, path):
    if not os.path.exists(path):
        req = urllib.request.Request(url, headers={"User-Agent": "tt-pemu real_pass"})
        with urllib.request.urlopen(req, timeout=120) as r, open(path + ".part", "wb") as f:
            f.write(r.read())
        os.rename(path + ".part", path)
    return path


def fetch(obs, cache):
    d = os.path.join(os.path.expanduser(cache), str(obs))
    os.makedirs(d, exist_ok=True)
    meta = json.load(open(get(API % obs, os.path.join(d, "obs.json"))))
    ogg = get(meta["payload"], os.path.join(d, os.path.basename(meta["payload"])))
    frames = []
    for i, dd in enumerate(sorted(meta["demoddata"], key=lambda x: x["payload_demod"])):
        frames.append(open(get(dd["payload_demod"], os.path.join(d, "demod%d" % i)), "rb").read())
    raw = os.path.join(d, "audio.f32")
    if not os.path.exists(raw):
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", ogg, "-f", "f32le",
                        "-ac", "1", "-ar", str(int(FS_AUDIO)), raw], check=True)
    return meta, np.fromfile(raw, dtype=np.float32).astype(float), frames


def squelch(a, fs=FS_AUDIO):
    #(start, end) in s where the tones' band beats the hiss above it, as
    #fm quieting opens a noise squelch, PAD either side and merged
    n = int(SQ_BLOCK * fs)
    f = np.fft.rfftfreq(n, 1 / fs)
    inb, outb = (f > 1000) & (f < 2500), (f > 4000) & (f < 8000)
    open_ = []
    for k in range(len(a) // n):
        s = np.abs(np.fft.rfft(a[k * n:(k + 1) * n] * np.hanning(n))) ** 2
        open_.append(10 * np.log10(s[inb].sum() / s[outb].sum()) > SQ_OPEN)
    wins = []
    for k, o in enumerate(open_):
        if not o:
            continue
        t0, t1 = max(0.0, k * SQ_BLOCK - PAD), min(len(a) / fs, (k + 1) * SQ_BLOCK + PAD)
        if wins and t0 <= wins[-1][1]:
            wins[-1][1] = t1
        else:
            wins.append([t0, t1])
    return [tuple(w) for w in wins]


def decode(a, t0, t1, fs=FS_AUDIO, bit=BIT):
    #the audio from t0 to t1 s through the comparator and both programs
    seg = a[int(t0 * fs):int(t1 * fs)]
    edges, init = audio_edges(seg, fs, AUDIO)
    w = to_wave(edges, init, BAUD * bit, 20.37)
    return receive(w, 20.37 + len(seg) / fs * BAUD * bit, bit=bit, split=SPLIT), len(edges)


CW_OBS = 15573410
CW_BW = 200.0       #hz of audio filter round the tone, the doppler is out
CW_EVERY = 5.0      #s between gates
CW_CYCLES = 50
CW_SCALE = 60e3     #clocks a second of audio, 1000 times fast
CW_STRONG = 30.0    #db-hz, 7 db in the filter


def tle_doppler(meta, ts):
    #doppler in hz at s after the start, from the observation's tle at the
    #station: sgp4 in teme, the station turned by gmst, range rate
    import datetime
    from sgp4.api import Satrec
    sat = Satrec.twoline2rv(meta["tle1"], meta["tle2"])
    lat, lon = np.radians(meta["station_lat"]), np.radians(meta["station_lng"])
    a, fl = 6378.137, 1 / 298.257223563
    e2 = fl * (2 - fl)
    n = a / np.sqrt(1 - e2 * np.sin(lat) ** 2)
    h = meta["station_alt"] / 1000
    st = np.array([(n + h) * np.cos(lat) * np.cos(lon), (n + h) * np.cos(lat) * np.sin(lon),
                   (n * (1 - e2) + h) * np.sin(lat)])
    t0 = datetime.datetime.fromisoformat(meta["start"].replace("Z", "+00:00")).timestamp()
    out = []
    for t in ts:
        jd = (t0 + t) / 86400 + 2440587.5
        _, r, v = sat.sgp4(np.floor(jd), jd - np.floor(jd))
        tc = (jd - 2451545.0) / 36525
        g = np.radians((67310.54841 + (876600 * 3600 + 8640184.812866) * tc
                        + 0.093104 * tc * tc) % 86400 / 240)
        rs = np.array([st[0] * np.cos(g) - st[1] * np.sin(g), st[0] * np.sin(g) + st[1] * np.cos(g), st[2]])
        vs = np.cross([0, 0, 7.292115e-5], rs)
        rho = np.array(r) - rs
        rate = np.dot(rho, np.array(v) - vs) / np.linalg.norm(rho)
        out.append(-meta["observation_frequency"] * rate / 299792.458)
    return out


def phase_slope(x, fs, t0, t1):
    #the tone's frequency from its analytic signal's phase, least squares
    spec = np.fft.fft(x)
    spec[len(x) // 2 + 1:] = 0
    spec[1:len(x) // 2] *= 2
    ph = np.unwrap(np.angle(np.fft.ifft(spec)))
    t = np.arange(len(x)) / fs
    m = (t >= t0) & (t <= t1)
    return np.polyfit(t[m], ph[m], 1)[0] / (2 * np.pi)


def cn0(a, t, tone, fs=FS_AUDIO):
    #db-hz from a second of audio round t: the tone's power over the noise
    #density 100 to 600 hz from it, both through a hann window
    seg = a[int((t - 0.5) * fs):int((t + 0.5) * fs)]
    p = np.abs(np.fft.rfft(seg * np.hanning(len(seg)))) ** 2
    f = np.fft.rfftfreq(len(seg), 1 / fs)
    near = np.abs(f - tone) < 15
    floor = np.median(p[(np.abs(f - tone) > 100) & (np.abs(f - tone) < 600)])
    return 10 * np.log10(max(1e-3, (p[near].sum() - floor * near.sum()) / floor / 1.5))


def carrier(a, meta, fs=FS_AUDIO):
    s = np.abs(np.fft.rfft(a[:int(60 * fs)]))
    f = np.fft.rfftfreq(int(60 * fs), 1 / fs)
    s[f < 200] = 0
    tone = f[np.argmax(s)]
    print("tone near %.0f hz, a %.0f hz filter, %d cycle gates every %g s"
          % (tone, CW_BW, CW_CYCLES, CW_EVERY))
    rows = []
    for t in np.arange(2.0, len(a) / fs - 2.0, CW_EVERY):
        lo, hi = int((t - 0.5) * fs), int((t + 1.0) * fs)
        x = bandpass(a[lo:hi], fs, tone - CW_BW / 2, tone + CW_BW / 2)[int(0.5 * fs):]
        edges, init = comparator(x, fs, 0.1 * np.sqrt(2 * np.mean(x * x)))
        ups = [te for te, lvl in edges if lvl]
        if len(ups) <= CW_CYCLES:
            continue
        chip = count_gate(edges, init, CW_CYCLES, scale=CW_SCALE)
        rows.append((t, np.nan if chip is None else chip,
                     phase_slope(x, fs, ups[0], ups[CW_CYCLES]), cn0(a, t + 0.1, tone)))
    t, chip, ref, c = (np.array(v) for v in zip(*rows))
    pred = np.array(tle_doppler(meta, t))
    strong = c >= CW_STRONG
    off = np.nanmedian(chip[strong])
    print("   t s   c/n0 db-hz   tle doppler   chip less tone   chip less phase slope")
    for k in range(len(t)):
        print("%6.0f %8.1f %13.1f hz %11.2f hz %14.2f hz" % (t[k], c[k], pred[k], chip[k] - off, chip[k] - ref[k]))
    d = chip - ref
    for name, m in (("all", np.ones(len(t), bool)), ("c/n0 >= %g db-hz" % CW_STRONG, strong)):
        print("%s: %d gates, chip less phase slope %.2f hz rms, %d within 2 hz"
              % (name, m.sum(), np.sqrt(np.nanmean(d[m] ** 2)), (np.abs(d[m]) < 2).sum()))
    res = chip[strong] - off
    rate = np.max(np.abs(np.diff(pred) / np.diff(t)))
    print("tle doppler %+.0f to %+.0f hz, at most %.0f hz/s; real less tle where strong"
          " %+.1f to %+.1f hz, %.2f hz rms: the tle's timing to %.2f s"
          % (pred.max(), pred.min(), rate, np.nanmin(res), np.nanmax(res),
             np.sqrt(np.nanmean(res ** 2)), np.nanmax(np.abs(res)) / rate))
    return rows, pred


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--obs", type=int, default=OBS)
    ap.add_argument("--cache", default="~/.cache/tt-pemu")
    ap.add_argument("--full", action="store_true")
    ap.add_argument("--bit", type=int, default=BIT)
    ap.add_argument("--carrier", action="store_true")
    o = ap.parse_args()
    if o.carrier and o.obs == OBS:
        o.obs = CW_OBS
    meta, a, ref = fetch(o.obs, o.cache)
    print("obs %d norad %d %s %s %.3f mhz, max el %.1f, %.1f s of audio"
          % (o.obs, meta["norad_cat_id"], meta["station_name"], meta["start"],
             meta["observation_frequency"] / 1e6, meta["max_altitude"], len(a) / FS_AUDIO))
    print(meta["tle1"])
    print(meta["tle2"])
    if o.carrier:
        return carrier(a, meta)
    wins = [(0.0, len(a) / FS_AUDIO)] if o.full else squelch(a)
    print("%d windows, %.1f s" % (len(wins), sum(t1 - t0 for t0, t1 in wins)))
    want = {f + bytes([ax25.fcs(f) & 0xFF, ax25.fcs(f) >> 8]) for f in ref}
    good, bad = [], 0
    for t0, t1 in wins:
        frames, ne = decode(a, t0, t1, bit=o.bit)
        for fr, crc in frames:
            p = ax25.parse(fr)
            ok = crc and p is not None
            bad += not ok
            if ok:
                good.append(fr)
                print("%7.2f s %s" % (t0 + PAD, ax25.tnc2(p)))
    print("chip: %d frames with a good fcs, %d different; satnogs: %d different, all"
          " found: %s; %d runs of noise between flags failed the fcs"
          % (len(good), len(set(good)), len(want), want <= set(good), bad))
    return good, want


if __name__ == "__main__":
    main()
