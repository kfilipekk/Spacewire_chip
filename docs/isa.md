# Instruction set, v0

Four engines, each running its own 64 instruction program from flop memory.
The model is the RP2040's PIO, so anyone who knows PIO can read a program,
with three things PIO does not have: time stamps on edges to a fraction of a
clock, arithmetic to turn stamps into measurements, and waits that are tied
to time instead of instruction counts.

## Time

`TB` is a 48 bit counter of clocks. A stamp is 32 bits of fixed point clock
cycles, 24 whole and 8 fraction, so at 60 MHz one unit is 65 ps and a stamp
wraps after 0.28 s.

Three TDC channels give the fraction. Channel 0 is wired to the PPS pin,
channels 1 and 2 each take any pin through a mux. Each one is a 192 tap
delay line that recalibrates against the clock all the time, so its taps
are scaled to 1/256 of a cycle in hardware before a program sees them. Every
other pin is stamped to the whole clock.

The stamp unit an engine reads is picked with `SET STSEL`: pins at whole
clock resolution, or one of the TDC channels. `SET EDGE` picks rising,
falling or both.

## Registers

| | |
| --- | --- |
| `X`, `Y` | 32 bit scratch, counters, measurements |
| `ISR`, `OSR` | 32 bit shift registers with shift counts, as in PIO |
| `T` | 32 bit deadline, compared against `TB` |
| `TO` | timeout in clocks, 0 is off. A wait that runs out sets `F` and moves on |
| `F` | flag, set by timeouts and by `MOV` subtract borrows |
| TX / RX | 4 deep FIFOs to and from the host |

## Encoding

16 bits: `op[15:13] d[12:9] arg[8:0]`. `d` is side set and delay, split per
engine by configuration as in PIO. Every instruction takes 1 + delay clocks,
or one NCO tick each when the engine runs from its NCO, except a wait.

| op | name | arg |
| --- | --- | --- |
| 0 | `JMP cond, addr` | cond[8:6] addr[5:0]. cond: always, !X, X--, !Y, Y--, X!=Y, PIN, F |
| 1 | `WAIT pol, src, idx` | pol[8] src[7:6] idx[5:0]. src: gpio, pin (relative), irq, event. events: NCO tick, `TB >= T`, stamp ready, TX not empty |
| 2 | `IN src, n` | src[8:6] n[4:0]. src: pins, X, Y, null, stamp, TB, ISR, OSR |
| 3 | `OUT dst, n` | dst[8:6] n[4:0]. dst: pins, X, Y, null, pindirs, PC, T, ISR |
| 4 | `PUSH / PULL / IRQ` | [8:7]: push (iffull, block), pull (ifempty, block), irq (clear, wait, idx) |
| 5 | `MOV dst, op src` | dst[8:6] op[5:4] src[2:0]. op: copy, invert, add, sub (borrow sets F). dst: pins, X, Y, T, PC, ISR, OSR, TO. src: pins, X, Y, zero, stamp, TB, ISR, OSR |
| 6 | `SET dst, imm` | dst[8:6] imm[5:0]. dst: pins, X, Y, pindirs, TO, STSEL, EDGE, NCO |
| 7 | `EXT` | sub[8:6]: NCO sync and resync, line code (later), reserved |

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
- the line code unit's commands under `EXT`
- whether 64 instructions per engine is enough for a USB-LS layer, or two
  engines should be able to share a bank
