#physical ring-oscillator entropy source tests (host/trng.py):
#1) models realistic thermal phase jitter (20 ps/cycle gaussian random walk)
#on the 31-stage cmos ring oscillator to verify healthy raw code lsbs pass
#all nist sp 800-90b / 800-22 style online health checks on ch1 and ch2
#2) verifies sha-256, von neumann and xor-folding conditioners and csp nonce
#generation (host/csp.py)
#3) honestly verifies that the stock deterministic (jitter-free) ring in
#tools/iss.py and a stuck/stalled ring both fail online health checks cleanly

import bisect
import os
import random
import sys

import pytest

sys.path.insert(0, os.path.dirname(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
import csp  # noqa: E402
import trng  # noqa: E402
from iss import PERIOD_PS, RING_HALF_PS, SRC_RING, Chip  # noqa: E402


class JitterChip(Chip):
    #iss.Chip with explicit thermal ring-oscillator phase jitter (gaussian
    #cycle-to-cycle period jitter accumulated over 16 ring cycles per divider
    #edge), or stuck/stalled fault injection for health-check negative tests
    def __init__(self, jitter_ps_per_cycle=15.0, seed=1, stuck_code=None, stalled=False):
        super().__init__()
        self.jitter_ps_per_cycle = jitter_ps_per_cycle
        self.stuck_code = stuck_code
        self.stalled = stalled
        self._rng = random.Random(seed)
        self._ring_edges = []      #list of edge_ps
        self._ring_t = None

    def _extend_ring(self, limit_ps):
        #each divider edge spans 16 full ring cycles (32 half-periods = 496 ns);
        #accumulated gaussian jitter per divider edge is sqrt(16) * sigma_cycle
        if self._ring_t is None:
            self._ring_t = float(self.ring_ps)
        step_ps = 32 * RING_HALF_PS
        sigma_edge = 4.0 * self.jitter_ps_per_cycle
        while self._ring_t <= limit_ps:
            dt = step_ps + (self._rng.gauss(0.0, sigma_edge) if sigma_edge else 0.0)
            self._ring_t += max(1000.0, dt)
            self._ring_edges.append(int(round(self._ring_t)))

    def _src(self, pin, now_ps):
        if pin == SRC_RING:
            if self.ring_ps is None or self.stalled:
                return 1, None
            if self.stuck_code is not None:
                #synthetic edge fixed at stuck_code taps before every sample
                #toggling level every 20 clocks so hits advance with constant code
                m = max(1, (now_ps - self.ring_ps) // (20 * PERIOD_PS))
                return 1 - (m % 2), now_ps - self.stuck_code * self.tap_ps
            if self.jitter_ps_per_cycle > 0.0:
                target = now_ps - self.tap_ps
                self._extend_ring(target)
                i = bisect.bisect_right(self._ring_edges, target)
                if i < 1:
                    return 1, None
                return 1 - (i % 2), self._ring_edges[i - 1]
        return super()._src(pin, now_ps)


class SpiHost:
    #host spi adapter advancing the model by realistic spi read/write clocks
    #(240 clocks ~= 4.0 us for a 2-word spi transaction at 15 mhz sck)
    def __init__(self, chip, gap=240):
        self.chip = chip
        self.gap = gap

    def write(self, addr, words):
        for i, w in enumerate(words):
            self.chip.host_write(addr + i, w)
            self.chip.step()
        self.chip.run(32)

    def read(self, addr, n):
        self.chip.run(self.gap)
        return [self.chip.host_read(addr + i) for i in range(n)]


def bytes_to_bits(bs):
    return [(b >> i) & 1 for b in bs for i in range(7, -1, -1)]


def test_healthy_thermal_ring_ch1_and_ch2():
    #20 ps/cycle thermal period jitter on the 31-stage ring (~185 ps rms over
    #a 160-clock / 2.67 us spi read, >1 full tdc tap) decorrelates raw lsbs
    for ch in (1, 2):
        chip = JitterChip(jitter_ps_per_cycle=20.0, seed=10 + ch)
        #pre-set non-zero pins on both channels to verify clean restoration
        chip.host_write(trng.SEL_REG, 2 | (3 << 8))
        chip.step()
        host = SpiHost(chip, gap=160)

        bits = trng.collect_raw_bits(host, 512, ch=ch)
        rep = trng.health_check(bits)
        print(f"thermal ring ch{ch} (20 ps/cyc, n={len(bits)}): ok={rep['ok']}, "
              f"mono p={rep['monobit']['p']:.3f} (ones={rep['monobit']['ones']}), "
              f"runs p={rep['runs']['p']:.3f}, ac r1={rep['autocorr']['r1']:+.4f} "
              f"(p={rep['autocorr']['p']:.3f}), rct max={rep['rct']['max_run']}, "
              f"apt max={rep['apt']['max_count']}")
        assert rep["ok"] is True
        #ring must be powered off (original channel pins restored)
        assert chip.host_read(trng.SEL_REG) == (2 | (3 << 8))


def test_conditioners_sha256_vn_xor():
    #test sha-256, von neumann whitening and 4x xor folding conditioners
    chip = JitterChip(jitter_ps_per_cycle=20.0, seed=42)
    host = SpiHost(chip, gap=160)

    for cond in ("sha256", "vn", "xor"):
        b1 = trng.random_bytes(host, 16, ch=1, conditioner=cond, check=True)
        b2 = trng.random_bytes(host, 16, ch=1, conditioner=cond, check=True)
        assert len(b1) == 16 and len(b2) == 16
        assert b1 != b2
        rep = trng.health_check(bytes_to_bits(b1 + b2))
        print(f"conditioner {cond:6s}: 32 bytes ok={rep['ok']}, "
              f"mono p={rep['monobit']['p']:.3f}, runs p={rep['runs']['p']:.3f}, "
              f"ac r1={rep['autocorr']['r1']:+.4f}")
        assert rep["ok"] is True


def test_deterministic_ring_fails_health_check():
    #honesty test: unmodified deterministic iss.Chip (0 ps jitter) has a
    #regular beat between the 496 ns ring divider and 60 mhz clock, so raw
    #code lsbs have strong serial correlation and fail health checks cleanly
    chip = Chip()
    host = SpiHost(chip, gap=32)
    bits = trng.collect_raw_bits(host, 512, ch=1)
    rep = trng.health_check(bits)
    print(f"deterministic ring (0 ps jitter, n={len(bits)}): ok={rep['ok']}, "
          f"runs p={rep['runs']['p']:.2e}, ac r1={rep['autocorr']['r1']:+.4f} "
          f"(z={rep['autocorr']['z']:.1f}), rct max={rep['rct']['max_run']}")
    assert rep["ok"] is False
    assert not rep["runs"]["ok"] or not rep["autocorr"]["ok"]

    with pytest.raises(trng.TrngHealthError) as exc:
        trng.random_bytes(host, 16, ch=1, check=True)
    assert exc.value.report["ok"] is False


def test_stuck_and_stalled_ring_fail_health_check():
    #fault 1: ring oscillator stuck at constant tdc code -> fails rct & monobit
    stuck = JitterChip(stuck_code=45)
    host_stuck = SpiHost(stuck, gap=32)
    with pytest.raises(trng.TrngHealthError) as exc1:
        trng.random_bytes(host_stuck, 16, ch=1, check=True)
    rep1 = exc1.value.report
    print(f"stuck code ring: ok={rep1['ok']}, rct max={rep1['rct']['max_run']}, "
          f"mono ok={rep1['monobit']['ok']}")
    assert rep1["ok"] is False
    assert rep1["rct"]["ok"] is False
    assert rep1["monobit"]["ok"] is False

    #fault 2: dead/stalled ring oscillator (zero edges) -> raises TrngHealthError
    dead = JitterChip(stalled=True)
    host_dead = SpiHost(dead, gap=32)
    with pytest.raises(trng.TrngHealthError) as exc2:
        trng.random_bytes(host_dead, 16, ch=1, check=True, max_polls=64)
    print(f"stalled ring: {exc2.value}")
    assert exc2.value.report["ok"] is False
    assert exc2.value.report["reason"] == "ring_stalled"


def test_csp_nonce_integration():
    #use trng.csp_nonce to seed unique 8-byte nonces for csp v2 telecommands
    chip = JitterChip(jitter_ps_per_cycle=20.0, seed=99)
    host = SpiHost(chip, gap=160)

    n1 = trng.csp_nonce(host, 8, ch=1)
    n2 = trng.csp_nonce(host, 8, ch=2)
    assert len(n1) == 8 and len(n2) == 8 and n1 != n2

    #frame an authenticated-nonce csp 2 command over cfp 2 and verify receipt
    cmd = csp.add_crc(csp.Packet(src=1, dst=5, dport=10, sport=20,
                                 data=n1 + b"TC_ARM"))
    node = csp.Node(addr=5, version=2)
    for cid, frame in csp.cfp2_frames(cmd, sender=1, sc=0):
        node.take(cid, frame)
    assert len(node.got) == 1
    assert node.got[0].data == n1 + b"TC_ARM"
    print(f"csp nonces: n1={n1.hex()}, n2={n2.hex()}, rx_ok={node.got[0].data[:8] == n1}")
