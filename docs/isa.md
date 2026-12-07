# Instruction set, v0

Three engines, each running its own 32 instruction program from latch memory,
or two engines sharing 64.
The model is the RP2040's PIO, so anyone who knows PIO can read a program,
with three things PIO does not have: time stamps on edges to a fraction of a
clock, arithmetic to turn stamps into measurements, and waits that are tied
to time instead of instruction counts.

## Time

`TB` is a 48 bit counter of clocks. A stamp is 32 bits of fixed point clock
cycles, 24 whole and 8 fraction, so at 60 MHz one unit is 65 ps and a stamp
wraps after 0.28 s.

Three TDC channels give the fraction. Channel 0 is wired to the PPS pin
(ui[3], which engines also see as input pin 18), channels 1 and 2 each take
any pin the host picks. Each is a 192 tap delay line, two buffers a tap,
about 140 ps typical, 92 ps fast, so still more than a clock long
at the fast corner: an edge is caught the clock after it arrives, a
majority vote over neighbouring taps irons out bubbles, and the length
of the run of taps at the new level, scaled by the taps in a clock,
is how far before the sample
the edge came. The stamp reaches the engines four clocks after the edge.
Every other pin is stamped to the whole clock.

Calibration: pin 31 on channel 1 is a ring oscillator, running only while
it is picked. Its edges land anywhere in a clock, so the longest count it
makes over a window of 16384 clocks is the taps a clock, and the chip keeps
2^16 over that for scaling. The host runs it now and then, or writes the
number itself.

Taps are uneven, so the host can also calibrate per tap (`host/tdc_cal.py`):
ring codes fall in each code as often as its tap is wide, the running share
is the code's time, and a stamp's fraction gives its code back exactly. On
the two buffer layout `tools/tdc_taps.py` finds taps of about 92 ps
fast, about 140 ps typical (STA mean 150, SDF 139) and 221 ps slow,
DNL -0.2 to +1.3 LSB and INL within 3.2 LSB, all taps in order at
every corner; per tap that comes down to 15 ps in simulation.

The stamp unit an engine reads is picked with `SET STSEL`: pins at whole
clock resolution, or one of the TDC channels as 32, 33 and 34. `SET EDGE` picks rising,
falling or both.

## Registers

| | |
| --- | --- |
| `X`, `Y` | 32 bit scratch, counters, measurements |
| `ISR`, `OSR` | 32 bit shift registers with shift counts, as in PIO |
| `T` | 32 bit deadline, compared against `TB` |
| `TO` | 20 bit timeout in clocks (17 ms at 60 MHz), 0 is off. A wait that runs out sets `F` and moves on |
| `F` | flag, set by timeouts, `MOV` subtract borrows, a `PUSH` that finds the RX FIFO full, the line code unit's stuffing count and `SET F` |
| TX / RX | 2 deep FIFOs to and from the host |

## Encoding

16 bits: `op[15:13] d[12:9] arg[8:0]`. `d` is side set and delay, split per
engine by configuration as in PIO. Every instruction takes 1 + delay clocks,
except a wait. Bit rates come from the NCO through `WAIT TICK`.

| op | name | arg |
| --- | --- | --- |
| 0 | `JMP cond, addr` | cond[8:6] addr[5:0]. cond: always, !X, X--, !Y, Y--, X!=Y, PIN, F |
| 1 | `WAIT pol, src, idx` | pol[8] src[7:6] idx[5:0]. src: gpio, pin (relative), irq, event. events: NCO tick, `TB >= T`, stamp ready, TX not empty, RX not full |
| 2 | `IN src, n` | src[8:6] n[4:0]. src: pins, X, Y, null, stamp, TB, ISR, OSR |
| 3 | `OUT dst, n` | dst[8:6] n[4:0]. dst: pins, X, Y, null, pindirs, PC, T, ISR |
| 4 | `PUSH / PULL / IRQ` | [8:7]: push (iffull, block), pull (ifempty, block), irq (clear, wait, idx) |
| 5 | `MOV dst, op src` | dst[8:6] op[5:4] src[2:0]. op: copy, invert, add, sub (borrow sets F). dst: pins, X, Y, T, PC, ISR, OSR, TO; add and sub onto pins add to 0. src: pins, X, Y, zero, stamp, TB, ISR, OSR |
| 6 | `SET dst, imm` | dst[8:6] imm[5:0]. dst: pins, X, Y, pindirs, TO, STSEL, EDGE, F |
| 7 | `EXT` | sub[8:6]: 0 `SYNC [half] [clear]`, 1 `STUFF [in]`, 2 `LC [load] [read] [reset]` |

## Engines and memory

- An engine's NCO and stamp unit run only while it is enabled, so starting
  it from the host gives the same state every time.
- With `pair` set, an engine runs pc 32 to 63 from the next engine's bank
  (engine 2's next is engine 0).
  Each bank has one read port, so the engine lending its bank has to stay
  stopped while its partner runs in the upper half.
- A pin an engine sees was sampled one clock before, after two flops of
  synchroniser. A pin's sample shows what was driven over the clock before.

## Line code unit

Each engine has one in its shift path. It acts on `OUT PINS, 1` and
`IN PINS, 1` when the host turns it on for that direction, and covers what
USB, CAN, HDLC and friends need on the wire:

- a CRC of any width up to 32. MSB first keeps the CRC at the top of the
  register with the polynomial shifted up to match, LSB first takes the
  reflected polynomial. `LC LOAD` sets it from X, `LC READ` copies it to X.
- NRZI between the data and the wire, and a differential pair (the pin and
  the one after it, inverted) for USB.
- a stuffing count: after N equal bits, or N ones, it sets `F`. The program
  answers `JMP F` with `STUFF`, which sends the opposite of the last bit, or
  on receive `STUFF IN`, which takes the next bit off the wire and leaves
  `F` set if it was not a stuff bit.

`LC RESET` puts the wire idle high and clears the count.

## NCO loop

The NCO can follow a data stream instead of being resynced on start bits.
On each edge picked on the stamp unit's pin, the phase error from half way
between ticks is taken off the phase, shifted down by P, and with I set
also off the rate, shifted down by I. P = 0 is a hard sync on every edge.
P = 2, I = 8 locks to a sender 3% off at 20 clocks a bit and settles within
0.1% of its rate. `SYNC CLEAR` forgets the learned rate.

## What the extras buy

- A scheduled transmit: `MOV T, add X` then `WAIT TIME` starts a frame on
  an exact clock, and on an exact UTC time once `TB` is mapped to PPS.
- A measurement: stamp an edge on SCL, stamp the next on SDA, `MOV X, sub Y`
  is the setup time in 65 ps units, `PUSH` sends it to the host, and
  `JMP F` can flag a violation straight away.
- Clock recovery: edges on the data pin nudge the engine's NCO, so it
  samples mid bit on a drifting or unknown baud rate.

## Open questions for v1

- whether two stamp sources per engine are needed for one instruction
  measurements of two signals, or the program reads them in turn
- whether 64 instructions from a pair are enough for a USB-LS layer
