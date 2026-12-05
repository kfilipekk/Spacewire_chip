#the model against small programs, judged from the pins

import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
from iss import Chip, Waveform  # noqa: E402
from pasm import assemble  # noqa: E402

TX = 4  #uo[2] in the pin index space


def load(chip, e, src, **cfg):
    prog = assemble(src)
    chip.load(e, prog.words)
    c = prog.config()
    c.update(cfg)
    chip.config(e, **c)
    chip.start(e)
    return prog


def uart_decode(trace, pin, bit):
    #bytes from a pin trace, sampling each bit in its middle
    out, n = [], 0
    level = [(v >> pin) & 1 for v in trace]
    while n < len(level) - 10 * bit:
        if n and level[n] == 0 and level[n - 1] == 1:
            mid = n + bit // 2
            b = sum(level[mid + bit * (i + 1)] << i for i in range(8))
            assert level[mid + 9 * bit] == 1, "framing"
            out.append(b)
            n = mid + 9 * bit
        n += 1
    return bytes(out)


UART_TX = """
.program uart_tx
.side_set 1 opt
.wrap_target
    pull block      side 1
    wait tick
    set x, 7        side 0
bit:
    wait tick
    out pins, 1
    jmp x--, bit
    wait tick
    nop             side 1
    wait tick
.wrap
"""


def test_uart_tx_on_nco_ticks():
    chip = Chip()
    bit = 40
    load(chip, 0, UART_TX, out_base=TX, side_base=TX, set_base=TX,
         nco_inc=(1 << 32) // bit)
    chip.dirs |= 1 << TX
    feed = list(b"Hi!")
    for _ in range(60 * bit):
        if feed and chip.push_tx(0, feed[0]):
            feed.pop(0)
        chip.step()
    assert uart_decode(chip.trace, TX, bit) == b"Hi!"


INTERVAL = """
.program interval
    set stsel, 33       ; tdc channel 1
    wait stamp
    mov x, stamp
    set stsel, 34       ; tdc channel 2
    wait stamp
    mov y, stamp
    sub y, x
    mov isr, y
    push
"""


def test_interval_between_two_channels():
    w = Waveform()
    w.edge(0, 100.3, 1)
    w.edge(1, 140.71, 1)
    chip = Chip(w)
    chip.tdc_pin = [18, 0, 1]
    load(chip, 0, INTERVAL)
    chip.run(300)
    got = chip.pop_rx(0)
    #to within a tap and a half, 180 ps of a 16.7 ns clock is 2.8 units
    assert abs(got / 256 - 40.41) < 4 / 256, got / 256


TIMEOUT = """
.program timeout
    set to, 50
    wait 1 gpio 3
    jmp f, gaveup
    set x, 1
    jmp done
gaveup:
    set x, 2
done:
    mov isr, x
    push
stop:
    jmp stop
"""


def test_wait_gives_up_and_flags():
    chip = Chip()
    load(chip, 0, TIMEOUT)
    chip.run(100)
    assert chip.pop_rx(0) == 2


def test_wait_succeeds_before_the_timeout():
    w = Waveform()
    w.edge(3, 20, 1)
    chip = Chip(w)
    load(chip, 0, TIMEOUT)
    chip.run(100)
    assert chip.pop_rx(0) == 1


def test_a_pair_runs_one_long_program():
    body = "\n".join(f"    set x, {i % 32}" for i in range(40))
    src = f".program long\n{body}\n    mov isr, x\n    push\nstop:\n    jmp stop\n"
    chip = Chip()
    load(chip, 0, src, pair=True)
    chip.run(80)
    assert chip.pop_rx(0) == 39 % 32


PING = """
.program ping
    irq wait 1
    set x, 7
    mov isr, x
    push
stop:
    jmp stop
"""

PONG = """
.program pong
    wait 1 irq 1
    set y, 9
    mov isr, y
    push
stop:
    jmp stop
"""


def test_irq_handshake_between_engines():
    chip = Chip()
    load(chip, 0, PING)
    load(chip, 1, PONG)
    chip.run(30)
    assert chip.pop_rx(1) == 9
    assert chip.pop_rx(0) == 7


def test_scheduled_edge_lands_on_the_clock():
    #raise a pin on an exact clock using the deadline register
    src = """
.program sched
    mov t, tb
    pull block
    mov x, osr
    add t, x
    wait time
    set pins, 1
stop:
    jmp stop
"""
    chip = Chip()
    load(chip, 0, src, set_base=TX)
    chip.dirs |= 1 << TX
    chip.push_tx(0, 500 << 8)
    chip.run(700)
    first = next(n for n, v in enumerate(chip.trace) if (v >> TX) & 1)
    #mov t, tb ran on clock 0, so the pin goes high a fixed latency after 500
    assert 502 <= first <= 505, first
