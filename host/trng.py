#physical ring-oscillator entropy source using the chip's tdc ring (pin 31
#on channel 1 or 2). extracts raw tdc code lsbs (code & 1), runs nist sp
#800-90b / 800-22 style online health checks (monobit, runs, lag-1
#autocorrelation, repetition count and adaptive proportion), and conditions
#into random bytes via sha-256, von neumann whitening or xor folding.
#
#honesty note: on real silicon, thermal phase jitter in the 31-stage cmos
#ring accumulates across spi polling intervals and decorrelates code & 1;
#in the deterministic digital model (tools/iss.py) without injected phase
#jitter, the ring beats regularly against the 60 mhz clock and fails the
#runs and autocorrelation health checks as expected.

import hashlib
import math

TIME_BASE = 0x8020
SEL_REG = TIME_BASE + 13
CTRL_REG = TIME_BASE + 15
INTERLEAVE_BIT = 1 << 11
RING = 31


class TrngHealthError(RuntimeError):
    def __init__(self, msg, report):
        super().__init__(msg)
        self.report = report


def _rw(pemu):
    if hasattr(pemu, "read") and hasattr(pemu, "write"):
        return pemu.read, pemu.write

    def read(addr, n):
        return [pemu.host_read(addr + i) for i in range(n)]

    def write(addr, words):
        for i, v in enumerate(words):
            pemu.host_write(addr + i, v)

    return read, write


def collect_raw_codes(pemu, n, ch=1, max_polls=None):
    #enable the ring oscillator on tdc channel ch (1 or 2), sample n raw
    #8-bit tdc codes as hits advance, then restore channel selection so the
    #ring powers off immediately
    if ch not in (1, 2):
        raise ValueError("ring oscillator is available on tdc channel 1 or 2")
    read, write = _rw(pemu)
    prev_sel = read(SEL_REG, 1)[0]
    prev_ctrl = None
    if ch == 2:
        #clear interleave so ch2 sees its own mux (pin 31), masking bit 15
        #so the test pulse is never toggled
        ctrl = read(CTRL_REG, 1)[0] & 0x7FFF
        if ctrl & INTERLEAVE_BIT:
            prev_ctrl = ctrl
            write(CTRL_REG, [ctrl & ~INTERLEAVE_BIT])
        new_sel = (prev_sel & 0x001F) | (RING << 8)
    else:
        new_sel = (prev_sel & 0x1F00) | RING

    codes = []
    limit = max_polls if max_polls is not None else max(1000, n * 64)
    try:
        write(SEL_REG, [new_sel])
        last = read(TIME_BASE + 4 * ch + 3, 1)[0]
        polls = 0
        while len(codes) < n and polls < limit:
            cr, hits = read(TIME_BASE + 4 * ch + 2, 2)
            polls += 1
            if hits != last:
                codes.append(cr & 0xFF)
                last = hits
    finally:
        write(SEL_REG, [prev_sel])
        if prev_ctrl is not None:
            write(CTRL_REG, [prev_ctrl])
    return codes


def collect_raw_bits(pemu, n_bits, ch=1, max_polls=None):
    #extract raw ring-oscillator tdc code lsbs (code & 1)
    return [c & 1 for c in collect_raw_codes(pemu, n_bits, ch=ch, max_polls=max_polls)]


def von_neumann(bits):
    #classic debiasing extractor: 01 -> 0, 10 -> 1, discard 00 and 11
    out = []
    for i in range(0, len(bits) - 1, 2):
        a, b = bits[i], bits[i + 1]
        if a != b:
            out.append(a)
    return out


def xor_fold(bits, fold=4):
    #xor consecutive fold-bit blocks to compress residual bias
    if fold < 1:
        raise ValueError("fold must be >= 1")
    out = []
    for i in range(0, len(bits) - fold + 1, fold):
        v = 0
        for b in bits[i:i + fold]:
            v ^= b & 1
        out.append(v)
    return out


def bits_to_bytes(bits):
    out = bytearray()
    for i in range(0, len(bits) - 7, 8):
        v = 0
        for b in bits[i:i + 8]:
            v = (v << 1) | (b & 1)
        out.append(v)
    return bytes(out)


def sha256_condition(bits, n_bytes):
    #nist sp 800-90b style sha-256 conditioner in counter mode over raw bits
    if n_bytes <= 0:
        return b""
    raw = bits_to_bytes(bits)
    if not raw:
        raise ValueError("insufficient raw bits for sha-256 conditioning")
    out = bytearray()
    ctr = 0
    while len(out) < n_bytes:
        h = hashlib.sha256()
        h.update(ctr.to_bytes(4, "big"))
        h.update(raw)
        out.extend(h.digest())
        ctr += 1
    return bytes(out[:n_bytes])


def monobit_test(bits, alpha=0.001):
    #nist sp 800-22 section 2.1 frequency (monobit) test
    n = len(bits)
    if n < 32:
        return {"ok": False, "p": 0.0, "z": float("inf"), "ones": sum(bits), "n": n}
    ones = sum(bits)
    s = 2 * ones - n
    z = abs(s) / (n ** 0.5)
    p = math.erfc(z / (2.0 ** 0.5))
    return {"ok": p >= alpha, "p": p, "z": z, "ones": ones, "n": n}


def runs_test(bits, alpha=0.001):
    #nist sp 800-22 section 2.3 runs test
    n = len(bits)
    if n < 32:
        return {"ok": False, "p": 0.0, "z": float("inf"), "runs": 0}
    pi = sum(bits) / n
    if pi <= 0.0 or pi >= 1.0 or abs(pi - 0.5) >= 2.0 / (n ** 0.5):
        return {"ok": False, "p": 0.0, "z": float("inf"), "runs": 1, "pi": pi}
    v = 1 + sum(1 for i in range(1, n) if bits[i] != bits[i - 1])
    mu = 2.0 * n * pi * (1.0 - pi)
    sigma = 2.0 * (n ** 0.5) * pi * (1.0 - pi)
    z = abs(v - mu) / sigma
    p = math.erfc(z / (2.0 ** 0.5))
    return {"ok": p >= alpha, "p": p, "z": z, "runs": v, "expected": mu}


def autocorr_test(bits, alpha=0.001):
    #lag-1 autocorrelation test on +/-1 mapped bits
    n = len(bits)
    if n < 32:
        return {"ok": False, "p": 0.0, "z": float("inf"), "r1": 1.0}
    acc = 0
    for i in range(n - 1):
        acc += 1 if bits[i] == bits[i + 1] else -1
    r1 = acc / (n - 1)
    z = abs(r1) * ((n - 1) ** 0.5)
    p = math.erfc(z / (2.0 ** 0.5))
    return {"ok": p >= alpha, "p": p, "z": z, "r1": r1}


def repetition_count_test(bits, cutoff=20):
    #nist sp 800-90b section 4.4.1 repetition count test (rct)
    if not bits:
        return {"ok": False, "max_run": 0, "cutoff": cutoff}
    max_run = 1
    cur = 1
    for i in range(1, len(bits)):
        if bits[i] == bits[i - 1]:
            cur += 1
            if cur > max_run:
                max_run = cur
        else:
            cur = 1
    return {"ok": max_run < cutoff, "max_run": max_run, "cutoff": cutoff}


def adaptive_proportion_test(bits, window=512, cutoff=325):
    #nist sp 800-90b section 4.4.2 adaptive proportion test (apt)
    if len(bits) < 32:
        return {"ok": False, "max_count": 0, "cutoff": cutoff, "window": 0}
    w = min(len(bits), window)
    #scale cutoff linearly with binomial tail if window < 512
    c_lim = cutoff if w == 512 else int(math.ceil(0.5 * w + 4.9 * 0.5 * (w ** 0.5)))
    worst = 0
    for start in range(0, len(bits) - w + 1, w):
        seg = bits[start:start + w]
        sym = seg[0]
        cnt = sum(1 for b in seg if b == sym)
        if cnt > worst:
            worst = cnt
    return {"ok": worst < c_lim, "max_count": worst, "cutoff": c_lim, "window": w}


def health_check(bits, alpha=0.001, rct_cutoff=20):
    #run full online entropy health test suite; ok is True iff all checks pass
    mono = monobit_test(bits, alpha=alpha)
    runs = runs_test(bits, alpha=alpha)
    ac = autocorr_test(bits, alpha=alpha)
    rct = repetition_count_test(bits, cutoff=rct_cutoff)
    apt = adaptive_proportion_test(bits)
    ok = mono["ok"] and runs["ok"] and ac["ok"] and rct["ok"] and apt["ok"]
    return {"ok": ok, "n": len(bits), "monobit": mono, "runs": runs,
            "autocorr": ac, "rct": rct, "apt": apt}


def random_bytes(pemu, n, ch=1, conditioner="sha256", check=True,
                 oversample=4, min_health_bits=512, alpha=0.001,
                 rct_cutoff=20, max_polls=None):
    #generate n conditioned random bytes on demand from the tdc ring oscillator.
    #raises TrngHealthError if check=True and raw bits fail online health tests
    if n < 0:
        raise ValueError("n must be >= 0")
    if n == 0:
        return b""
    need_bits = n * 8
    if conditioner == "vn":
        #von neumann yields ~0.25 bits/raw bit; collect 6x + margin
        raw_n = max(need_bits * 6 + 64, min_health_bits if check else 0)
    elif conditioner == "xor":
        raw_n = max(need_bits * oversample, min_health_bits if check else 0)
    elif conditioner == "sha256":
        raw_n = max(need_bits * oversample, min_health_bits if check else 0)
    elif conditioner == "raw":
        raw_n = max(need_bits, min_health_bits if check else 0)
    else:
        raise ValueError("unknown conditioner: " + str(conditioner))

    raw = collect_raw_bits(pemu, raw_n, ch=ch, max_polls=max_polls)
    if len(raw) < raw_n:
        rep = {"ok": False, "reason": "ring_stalled", "collected": len(raw), "wanted": raw_n}
        if check:
            raise TrngHealthError("ring oscillator produced too few edges", rep)

    if check:
        rep = health_check(raw, alpha=alpha, rct_cutoff=rct_cutoff)
        if not rep["ok"]:
            failed = [k for k in ("monobit", "runs", "autocorr", "rct", "apt")
                      if not rep[k]["ok"]]
            raise TrngHealthError("trng health check failed: " + ", ".join(failed), rep)

    if conditioner == "sha256":
        return sha256_condition(raw, n)
    if conditioner == "vn":
        out = von_neumann(raw)
        while len(out) < need_bits:
            more = collect_raw_bits(pemu, max(256, (need_bits - len(out)) * 6),
                                    ch=ch, max_polls=max_polls)
            if not more:
                raise TrngHealthError("von neumann extractor starved", {"ok": False})
            out.extend(von_neumann(more))
        return bits_to_bytes(out[:need_bits])
    if conditioner == "xor":
        return bits_to_bytes(xor_fold(raw, fold=oversample)[:need_bits])
    return bits_to_bytes(raw[:need_bits])


def csp_nonce(pemu, n=8, **kw):
    #generate an n-byte nonce for csp (host/csp.py) or ccsds telecommands
    return random_bytes(pemu, n, **kw)
