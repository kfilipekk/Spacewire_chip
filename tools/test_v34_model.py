#v3.4 on the model: revision and the second capability word, the fault pin
#on uo[6], and the ring's count at 0x8008 with host/pemu.py's helpers

import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
import pemu  # noqa: E402
from iss import PERIOD_PS, RING_HALF_PS, Chip  # noqa: E402
from test_sdk import Model  # noqa: E402

WIN = 16384


def test_rev_cap_cap2():
    c = Chip()
    assert c.host_read(0x8002) == 0x0340
    assert c.host_read(0x8003) == 0x3FFF
    assert c.host_read(0x8009) == 0x001F
    assert c.host_read(0x8008) == 0


def test_fault_pin_off_is_pin8():
    #plain mode and tmr mode alike, uo[6] is pin 8 until fault_pin is set
    c = Chip()
    c.host_write(0x8010, 1 << 8)
    c.step()
    assert c.uo6() == 1
    c.host_write(0x8018, 1)
    c.step()
    c.upset_pin(1, "out", 12)
    c.step()
    assert c.fault == 0b010
    assert c.uo6() == 1 and c.host_irq() == 1
    c.host_write(0x8010, 0)
    c.step()
    assert c.uo6() == 0


def test_fault_pin_shows_the_fault_until_resync():
    c = Chip()
    c.host_write(0x8010, 1 << 8)
    c.host_write(0x8018, 3)
    c.step()
    assert c.host_read(0x8018) & 3 == 3
    assert c.uo6() == 0, "no fault yet, pin 8 is not on uo[6]"
    c.upset_pin(2, "dir", 11)
    c.step()
    assert c.fault == 0b100 and c.uo6() == 1
    c.run(20)
    assert c.uo6() == 1, "sticky"
    c.resync(0, False)
    c.restart(7, 0, True)
    c.step()
    assert c.fault == 0 and c.uo6() == 0
    #the safe state takes uo[6] low as it does the rest of uo[7:2]. the
    #clock after a restart does not name, so two
    c.upset_pin(0, "out", 4)
    c.run(2)
    assert c.uo6() == 1
    c.wdt_safe = True
    assert c.uo6() == 0


def edges(t0, t1, ring_ps):
    #the divider's edges between two sample times, from its period
    q = lambda t: 1 if (t - 1 - ring_ps) // (32 * RING_HALF_PS) < 1 else \
        1 - ((t - 1 - ring_ps) // (32 * RING_HALF_PS)) % 2
    n, last = 0, q(t0)
    t = t0
    while t < t1:
        t += PERIOD_PS
        v = q(t)
        n += v != last
        last = v
    return n


def test_ring_count_without_a_channel():
    c = Chip()
    c.run(5)
    assert not c._ring_on()
    c.host_write(0x802F, pemu.RING_RUN)
    c.step()
    assert c._ring_on() and c.tdc_pin[1] == 0 and c.ch0 == 0
    assert c.host_read(0x802F) == pemu.RING_RUN
    while c.cal_win != 1:
        c.step()
    c.run(WIN)
    #the window just closed: 16384 clocks of 31 ns ring periods, an edge
    #every 16 of them
    n = c.host_read(0x8008)
    want = WIN * PERIOD_PS / (32 * RING_HALF_PS)
    assert abs(n - want) <= 1, (n, want)
    #the sampled edges from the window's clocks, exactly
    end = c.n * PERIOD_PS
    assert n == edges(end - (WIN + 1) * PERIOD_PS, end - PERIOD_PS, c.ring_ps), n
    #held until the next window closes
    c.run(WIN // 2)
    assert c.host_read(0x8008) == n
    assert c.cal == 92, "the ring alone leaves cal as it was"


def test_ring_helpers_on_the_model():
    m = Model()
    p = pemu.Pemu(m.xfer, clock_hz=1e12 / PERIOD_PS)
    assert p.cap2() == 0x1F
    assert p.ring_count() == 0 and p.ring_period_ps() is None
    #the test pulse reads back on 15: turning the ring on does not flip it
    p.write(pemu.TIME_BASE + 15, [0x8000 | 5])
    assert m.chip.pulse == 1
    p.ring_run(True)
    assert m.chip.pulse == 1 and m.chip.dtc == 5 and m.chip.ring_run
    m.chip.run(3 * WIN)
    n = p.ring_count()
    assert n > 500
    ps = p.ring_period_ps(n)
    assert abs(ps - 2 * RING_HALF_PS) / (2 * RING_HALF_PS) < 0.003, ps
    p.ring_run(False)
    assert not m.chip.ring_run and m.chip.dtc == 5 and m.chip.pulse == 1


def test_fault_pin_helper_keeps_tmr():
    m = Model()
    p = pemu.Pemu(m.xfer)
    p.fault_pin(True)
    assert m.chip.fault_pin and not m.chip.tmr
    p.write(pemu.TMR, [1 | pemu.FAULT_PIN])
    p.fault_pin(False)
    assert m.chip.tmr and not m.chip.fault_pin
    p.fault_pin(True)
    assert p.tmr_status()["fault_pin"] == 1
    #program_tmr keeps the pin as the driver last set it
    p.program_tmr([0] * 32)
    assert m.chip.tmr and m.chip.fault_pin


def test_bist_fault_injector():
    #0x8018 bits 13:12 flip copy 0/1/2 pin 4 without glitching the voted pad,
    #name that copy on the next clock, and block a second injection until resync
    m = Model()
    p = pemu.Pemu(m.xfer)
    #ignored while tmr is off
    p.pins(out=1 << 4)
    p.inject_fault(0)
    m.chip.run(3)
    assert m.chip.fault == 0 and m.chip.seu == 0 and ((m.chip.out >> 4) & 1) == 1
    p.write(pemu.TMR, [1 | pemu.FAULT_PIN])
    m.chip.run(2)
    for k in range(3):
        seu0 = m.chip.seu
        p.inject_fault(k)
        #clock after write: copy k flipped, voted pad untouched
        assert ((m.chip.out >> 4) & 1) == 1
        assert ((m.chip.out_c[k] >> 4) & 1) == 0
        m.chip.run(2)
        assert m.chip.fault == (1 << k)
        assert m.chip.seu == seu0 + 1
        assert m.chip.uo6() == 1 and m.chip.host_irq() == 1
        assert ((m.chip.out >> 4) & 1) == 1
        #second injection before resync is blocked so two copies cannot flip
        other = (k + 1) % 3
        p.inject_fault(other)
        m.chip.run(2)
        assert m.chip.fault == (1 << k)
        assert m.chip.seu == seu0 + 1
        assert ((m.chip.out >> 4) & 1) == 1
        assert ((m.chip.out_c[other] >> 4) & 1) == 1
        p.resync(0, False)
        m.chip.run(3)
        assert m.chip.fault == 0 and m.chip.uo6() == 0
