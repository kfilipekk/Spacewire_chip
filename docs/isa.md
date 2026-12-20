# Instruction set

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
about 140 ps at the typical corner (93 ps fast, 224 ps slow in the routed v3.1
layout; 180 ps in the behavioural RTL model) and still a clock long at the fast
corner: an edge is caught the clock after it arrives, a majority vote over
neighbouring taps irons out bubbles, and the length of the run of taps at
the new level, scaled by the taps in a clock, is how far before the sample
the edge came. The stamp reaches the engines four clocks after the edge.
Every other pin is stamped to the whole clock.

Calibration: pin 31 on channel 1 is a ring oscillator, running only while
a channel picks it (channel 2 by 31 too, channel 0 at 0x802f). Its edges land anywhere in a clock, so the longest count it
makes over a window of 16384 clocks is the taps a clock, and the chip keeps
2^16 over that for scaling. The host runs it now and then, or writes the
number itself.

Ring count (v3.4): the ring's own rate, without a channel. With 0x802f
bit 13 set the ring runs on its own, and 0x8008 holds the edges of its
divided output, rising and falling, over the last window of 16384 clocks,
taken through a two flop synchroniser. An edge is 16 ring periods, so the
ring's period is 16384 clocks over 16 times the count (`ring_period_ps` in
`host/pemu.py`), a reading every 273 us at 60 MHz for heat, dose and
ageing that leaves channel 0 on the PPS. The count is good while each half
of the divided output lasts over a clock.

Taps are uneven, so the host can also calibrate per tap (`host/tdc_cal.py`):
ring codes fall in each code as often as its tap is wide, the running share
is the code's time, and a stamp's fraction gives its code back exactly. On
the routed two-buffer v3.1 layout (`eng22e`), `tools/tdc_taps.py` finds mean
taps of 92.3 to 94.3 ps fast, 138.3 to 142.1 ps typical and 221.3 to 227.2 ps
slow, with DNL -0.21 to +1.09 LSB and |INL| up to 2.50 LSB across all three
channels (and 0 out-of-order taps in OpenSTA); per-tap calibration brings the
residual error down to about 15 ps in simulation.

The stamp unit an engine reads is picked with `SET STSEL`: pins at whole
clock resolution, or one of the TDC channels as 32, 33 and 34. `SET EDGE` picks rising,
falling or both.

Edges out: pin 4 (uo[2]) goes through a DTC, 0 to 255 units of four
inverters, 85.9, 123.9 and 193.4 ps a unit in OpenSTA (85.5, 128.5 and
203.2 ps in PSP 103.6 RC PEX) at fast, typical and slow with under 0.07%
rise/fall asymmetry (`docs/architecture.md`). Its code is taken on the clock pin 4 changes:
the host's, or with auto on, for an edge engine 0 makes, T's fraction in
units, `(T[7:0] * dtc_cal + 128) >> 8` with a fraction of 0 as a whole clock
(`dtc_cal` units), so an edge after `wait time` lands at T's fraction of a
clock to within a unit (`programs/frac_clock.pasm`). `host/dtc_cal.py`
measures the stage weights through a loop back into channel 1 and the
units a clock from them.

Time unit registers, 16 bit words:

| Address | What |
| --- | --- |
| 0x8020 + 4k | channel k: +0 stamp low (holds high), +1 stamp high, +2 code 7:0 and rise 8, +3 hits |
| 0x802c | taps a clock, `cal`; the ring on channel 1 overwrites it every window |
| 0x802d | channel 1 input 4:0, channel 2 input 12:8: a pin, or 29 the DTC's output, 30 the test pulse, 31 the ring |
| 0x802e | reads 2^16 / cal; writes set `dtc_cal`, the DTC's units a clock for auto, 7:0 (93 from reset), which does not read back |
| 0x802f | DTC code 7:0; channel 0 input 9:8: 0 the PPS, 1 the ring, 2 the test pulse; auto 10; `tdc_interleave` 11 (routes channel 1 through `half_tap` into channel 2); `bg_cal` 12 (channel 2 ring updates `cal` when channel 1 is not on the ring); `ring_run` 13 (v3.4, the ring runs for the count at 0x8008 with no channel on it); writing bit 15 set flips the test pulse, which reads back on 15 |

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

## Assembler directives

`tools/pasm.py` supports `.program`, `.side_set`, `.define`, `.wrap_target` and
`.wrap` as in PIO, plus optional static cycle-timing checks that emit no words
and fail assembly if violated:

- `.expect_cycles <start> <end> <min> [max]`: checks exact min and max clocks
  over all acyclic control-flow paths leaving `<start>` (inclusive) until first
  reaching `<end>` (exclusive, or wrapping back to `<start>` when both labels
  match). With one bound, both min and max must equal it. Any inner cycle
  between the two labels is rejected.
- `.max_loop <label> <max>` and `.loop_cycles <label> <min> [max]`: check one
  iteration of the natural loop headed at `<label>` (including `.wrap` to
  `.wrap_target` edges at 0 extra clocks), rejecting nested unbounded cycles.

Every non-stalling instruction counts `1 + delay` clocks, matching
`tools/iss.py`. Blocking instructions (`wait`, `push/pull block`) count their
non-stall minimum of `1 + delay` clocks (`2 + delay` for `irq wait`), and
`tools/pasm.py --wcet` (or `--timing`) prints each check with its wait count.

## Engines and memory

- An engine's NCO and stamp unit run only while it is enabled, so starting
  it from the host gives the same state every time.
- With `pair` set, an engine runs pc 32 to 63 from the next engine's bank
  (engine 2's next is engine 0).
  Each bank has one read port, so the engine lending its bank has to stay
  stopped while its partner runs in the upper half.
- A pin an engine sees was sampled one clock before, after two flops of
  synchroniser. A pin's sample shows what was driven over the clock before.

## Host registers

16 bit words over SPI (`docs/architecture.md` has the frame and its address
modes). Engine registers sit at 0x8100 + 0x20 * e.

| Address | Register |
| --- | --- |
| 0x0000-0x00ff | program memory, bank b at 64 * b, 32 words each |
| 0x8000 | id, 0xc10c |
| 0x8001 | scratch |
| 0x8002 | silicon revision, read only, 0x0340 (v3.4) |
| 0x8003 | capability, read only: 15:12 engine count, 11:0 feature bits (auto DTC, ch2 Vernier, background cal, uo[3] trim, FIFO join, DAC, debugger, pin 19 AND, TMR pins, SPI CRC-8, watchdog, write count); 0x3fff on the Tiny Tapeout build |
| 0x8007 | write count, read only: 7:0 the host write words the SPI port took, wrapping. A frame cut short or turned away by the CRC never counts, so a host that reads it before and after a batch (`write_checked` in `host/pemu.py`) sees a write that went missing |
| 0x8008 | ring count, read only (v3.4): 13:0 the ring's divided output edges, both ways, over the last 16384 clock window; 0 while it is off. 0x802f bit 13 runs the ring for it alone |
| 0x8009 | capability 2, read only (v3.4): 0 SPI frame state TMR, 1 control flop TMR, 2 fault pin, 3 ring count, 4 TMR BIST fault injector; 0x001f |
| 0x8004 | SPI write CRC-8. Write: 0 `crc_en`, 1 clears `crc_err` and the count. Read: 0 `crc_en`, 1 `crc_err` (sticky, raises uo[1]), 15:8 count of rejected frames, saturating |
| 0x8005 | watchdog reload, 7:0. Write sets the reload value and the count; read gives the count |
| 0x8006 | watchdog control. 0 enable, 1 mode (0 safe state, 1 TMR resync), 2 auto kick on any bus access, 5:4 prescaler (/16, /1024, /65536, /4194304 clocks a count), 15 kick (write only). Read: 8 `wdt_fired` (write 1 clears), 9 `wdt_safe` |
| 0x8010, 0x8011 | pin out, pins 15:0 and 17:16 |
| 0x8012, 0x8013 | pin directions |
| 0x8014, 0x8015 | open drain |
| 0x8016 | engine enables, one bit each |
| 0x8017 | pin 19 coincidence: pin 4:0 xor pin 12:8 when bit 15 is 0, pin 4:0 and pin 12:8 when bit 15 is 1 |
| 0x8018 | TMR. Write: 0 TMR mode, 1 `fault_pin` (v3.4), 13:12 `fault_inj` (v3.4, write only: 1/2/3 flips pin 4 of copy 0/1/2 for live voter BIST while TMR stays on and no fault is active). Read: 0 TMR mode, 1 `fault_pin`, 6:4 engines named off the vote since the last resync, by their pins or their copy of the pin registers, 8 write lock open. With `fault_pin` set, uo[6] is high while TMR mode is on and an engine is named, and low otherwise, in place of pin 8; it is 0 from reset, so uo[6] is pin 8 unless the host asks |
| 0x8019 | resync, write only: all three engines restart on one clock at PC 13:8 with empty FIFOs and the fault cleared; bit 0 runs them, 0 leaves them stopped |
| 0x801a | upset count, read only: clocks on which an engine was newly named off the vote, 16 bits, stops at 0xffff, cleared by reset |
| 0x801b | write lock, write only: 0xa5 then 0x5a on two consecutive bus writes opens it; it shuts when any engine is enabled |
| 0x801c | sigma-delta VCXO DAC value, 15:0 (updated by host write or autonomously from engine 0 `Y[15:0]` on `irq set 7` when `dac_auto` is set) |
| 0x801d | DAC control: bit 0 `dac_en` (muxes 1-bit sigma-delta output onto uo[7] / pin 9), bit 1 `dac_auto` |
| 0x801e | hardware debugger single-step: write bit k to advance stopped engine k by 1 clock; reads 2:0 `bp_hit` |
| 0x801f | trim: 3:0 channel 2 Vernier phase trim, reset 1; 7:4 `uo[3]` skew trim, reset 0. One unit is two inverters |
| 0x8020-0x802f | time unit |
| e + 0 | control: 0 enable, 1 restart, 13:8 start PC; reads 15:10 PC and 0 enable |
| e + 1 to e + 7 | configuration: bases and counts, side set, flags, wrap, thresholds, NCO increment. e + 3 also holds 9 `fjoin_tx` and 10 `fjoin_rx` |
| e + 8, e + 9 | TX lo, hi; writing hi pushes |
| e + 10, e + 11 | RX lo, hi; reading lo holds hi, and pops once the host clocks the first bit of lo |
| e + 12 | status: TX level 2:0, RX level 6:4, F 8, PC 15:10 |
| e + 13 to e + 16 | CRC polynomial, line code, NCO loop |
| e + 17 | breakpoint: 5:0 `bp_pc`, 8 `bp_en` (halts engine on exact PC match and raises uo[1]), reads 9 `bp_hit` |

FIFO join (v3.2): with `fjoin_tx` set and `fjoin_rx` clear the engine's TX FIFO
is four deep and its RX FIFO is gone (reads as empty, `wait rxnf` never
passes); with `fjoin_rx` set and `fjoin_tx` clear it is the other way round.
Both set, or both clear, is two and two as before. The joined FIFO reuses the
other direction's storage, no flops are added.

Watchdog safe state (v3.2): on expiry in mode 0 all engines stop, the `uio`
pads go high impedance, `uo[7:2]` go low and `wdt_safe` is set until a kick.
In mode 1 all three engines resync together at PC 0 and run. With SPI CRC-8
on, every write frame carries a CRC-8 (polynomial 0x07, initial 0) after each
16 bit word, computed over the three header bytes and the first word for the
first word and over each word alone after that; a frame that fails is dropped
whole and counted.

Program memory and configuration (e + 1 to 7, 13 to 16) are latches and
only take writes with the lock open and every engine stopped. In TMR mode
a write to any engine's registers reaches all three, and reading RX lo pops
all three. A restart lands a clock after its write, with the PC that write
set.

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
