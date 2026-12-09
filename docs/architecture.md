# Architecture

The chip is three small processors, called engines, that run serial
protocols as programs, a time unit that stamps pin edges to a fraction of a
clock, and an SPI port through which a host loads the programs and moves
data. No protocol is built in. UART, SPI, I2C, CAN, low speed USB,
MIL-STD-1553B and SpaceWire are all programs in `programs/`, and a new
protocol is a new program. It is written in VHDL-2008 for IHP sg13cmos5l,
8x4 Tiny Tapeout tiles, at 60 MHz.

![block diagram](architecture.svg)

The host bus runs along the top. The engines write pins through a merge on
the right and read them through a synchroniser. The time unit sees the pins
before the synchroniser and hands stamps up to the engines.

## The engine

An engine is a line for line copy of the cycle exact model `tools/iss.py`:
one process works out the whole next state and one registers it. The
instruction set is in `docs/isa.md`.

**Fetch and execute.** The engine reads program memory at the next PC, the
one it has just worked out, into a flop (`ir`). So when a clock starts the
instruction is already in a flop, and the execute path starts there and not
at the latches and their read muxes. Decode, shifts, the adder, the PC and
the pin writes all happen in that one clock. A jump costs nothing extra.

**Determinism.** Every instruction takes 1 + delay clocks. Only a wait, a
blocking push or pull, or an IRQ wait holds the PC, and `TO` can bound it.
The host starts engines on one clock (0x8016), and an engine's NCO and
stamp unit run only while it is enabled. So a run is the same, clock for
clock, every time, which lets `test/lockstep.py` check every clock.

| Part | What it holds |
| --- | --- |
| `X`, `Y` | 32 bit scratch, counters and measurements |
| `ISR`, `OSR` | 32 bit shift registers with counts and push and pull thresholds |
| `T` | a deadline, compared against the timebase |
| `TO` | a 20 bit timeout, up to 17 ms at 60 MHz |
| `F` | one flag: timeouts, borrows, a full RX FIFO, stuffing, `SET F` |
| TX, RX | FIFOs to and from the host, 2 deep, 32 bit |

**Adders.** `MOV` add and subtract, the NCO and the deadline compare use a
32 bit Kogge-Stone adder (`ks_add` in `pemu_pkg.vhdl`), five levels of carry
instead of a 32 stage ripple. A subtract's borrow sets `F`.

**Side set.** The 4 bit `d` field is split per engine between side set (up
to 3 pins, optionally enabled) and delay, as on the RP2040's PIO.

**Pins and IRQs.** An instruction writes pins or directions at most once. It
sends a mask and a value to the top, which merges the engines in order, so
engine 2 wins a pin over 1 and 0, and then applies the host's own write.
Eight IRQ flags are shared by all three engines.

**Pairing.** With `pair` set, an engine runs PC 32 to 63 from the next
engine's bank, which has one read port, so the lender stays stopped. CAN
receive and USB transmit run paired.

**NCO and loop.** Each engine has a 32 bit phase accumulator. A carry out
is a tick, and `WAIT TICK` paces bits. With the loop on, every edge the
stamp unit picks on its pin is compared with half way between ticks. The
error, shifted down by P, comes off the phase, and with I set, shifted down
by I, off the rate. P = 2 and I = 8 lock to a sender 3% off at 20 clocks a
bit, so a long frame needs no start bits to resync on.

**Line code unit.** It sits in the shift path and acts on `OUT PINS, 1` and
`IN PINS, 1` when the host turns it on for that direction. It keeps a CRC of
any width up to 32, MSB or LSB first, with the polynomial set by the host.
It can put NRZI between the data and the wire, and drive a differential pair
(a pin and the next one, inverted). It counts equal bits, or ones, and sets
`F` when a stuff bit is due, which the program answers with `STUFF`.

**Stamp unit.** `SET STSEL` picks pin 0 to 31, stamped to the whole clock,
or TDC channel 0, 1 or 2 as 32, 33 and 34. `SET EDGE` picks rising, falling
or both. The first matching edge is held until the program reads it, and
`WAIT` can wait for it. A stamp is 24.8 fixed point clocks, so one unit is
65 ps at 60 MHz.

## The time unit

The timebase `TB` is a 48 bit count of clocks. Stamps use its low 24 bits
and 8 bits of fraction, and wrap after 0.28 s.

| Channel | Input |
| --- | --- |
| 0 | pin 18, the PPS input on ui[3], or the ring or the test pulse (0x802f) |
| 1 | any pin the host picks at 0x802d, or 29 the DTC's output, 30 the test pulse, 31 the ring oscillator |
| 2 | the same as channel 1 |

**Delay line.** Each channel has a 192 tap delay line (`src/tdc_line.v`)
sampled into 192 flops every clock. A tap is two `buf_1` cells, about
180 ps at the typical corner. One buffer is under 90 ps lightly loaded, and
192 of those fall short of a clock at the fast corner, so an edge could run
off the end. The cells carry `keep`, the resizer is told not to touch them,
and the SDC makes them a false path, so the cells simulated are the cells
placed.

**From taps to a stamp, in four clocks** (`tdc_chan` in `src/vhdl/tdc.vhdl`):

| Clock | Step |
| --- | --- |
| 1 | an edge is tap 0 changing. Taps at the new level are marked, taps past a clock's worth masked off, and a majority of each tap and its neighbours irons out single bubbles. The end of the run is found one hot, and each bit of the count is an OR of the ends that have it, a shallower tree than the binary search it replaced |
| 2 | a register, to keep the latency where the model has it |
| 3 | the count times 2^16 / cal, in 1/256 of a clock, saturating at 255 |
| 4 | stamp = TB - 3 clocks - fraction, with a hit strobe to the engines and to a hit counter |

**Calibration.** The ring oscillator (`src/ring.v`) is a NAND and 30
inverters with a 5 stage ripple divider, free running against the clock and
on only while a channel picks it. Its edges land anywhere in a clock,
so the longest count it makes over a window of 16384 clocks is the number of
taps in a clock, `cal`. A restoring divider, one quotient bit a clock, keeps
2^16 / cal for the scaling. Until the host runs the ring, `cal` is 92, the
typical corner. The host can also write it. Only channel 1's ring counts
set `cal`; on channels 0 and 2 the ring gives codes for per tap tables.

**Per tap calibration.** Taps are uneven. `host/tdc_cal.py` collects ring
codes, which fall in each code as often as its tap is wide, and builds a
table of each code's time, one for rising and one for falling edges. The
chip's scaling keeps every code apart, so the host gets the code back from
the stamp exactly and looks it up. On the simulated tap delays of an
earlier one buffer layout, this took the error from about 250 ps at worst
down to about 15 ps (`docs/isa.md`).

**Test pulse.** A host write to 0x802f with bit 15 set flips one flop, so
one edge, a flop's delay after a clock edge, reaches every channel that
picks it. The three codes of the same edge give the skew between the
channels; `skew` in `host/dtc_cal.py` takes it from the raw codes, which
reach past where the stamps saturate near a whole clock.

**Health and dose.** The die's delays move together with total dose, heat
and ageing, so they make a dose monitor with no new hardware.
`host/health.py` snapshots the ring's taps a clock and period, the mean tap
of each of the three lines, the DTC's weights and full code delay, and the
upsets and fault bits. Against a baseline it gives each change, their mean
as one drift and their spread, since one line alone moving is a fault.
Dose is drift over k, drift per krad, which each chip must measure in a
beam or Co-60 run: there is no default, and `docs/space.md` has the plan.

**Supervision.** `host/supervisor.py` runs one `tick` at a time: on a fault
it scrubs the named bank under the write lock and resyncs, repeats mark a
hard fault and fall back to plain mode, latch scrub rewrites silent upsets,
calibration keeps the last good TDC and DTC tables and splits common drift
from one channel alone, and `telemetry` reports mode, faults and drift.

### Edges out: the DTC

Pin 4 leaves on uo[2] through a digital to time converter, `src/dtc.v`:
four inverters of lead, then eight stages, stage k being 2^k units of four
`inv_1`, each passed through or bypassed by a `mux2_1`. Every stage is an
even number of inverters, so rising and falling edges go through the same
cells and see the same delay, which the buffer taps of the TDC lines do
not. Every path goes through all eight muxes, so they only add a fixed
delay. As with the delay lines, the cells carry `keep`, the resizer leaves
them alone and the SDC makes every path through the muxes a false path. The
one exception is the first lead inverter: pin 4's net reaches all three
engines, and the resizer has to be free to buffer it in front of the
DTC.

| Corner | Inverter | Unit | 255 units | Units a clock |
| --- | --- | --- | --- | --- |
| fast | about 23 ps | 92 ps | 23.5 ns | 181 |
| typical | about 34 ps | 136 ps | 35 ns | 123 |
| slow | about 52 ps | 208 ps | 53 ns | 80 |

The inverter figures are from the routed v2 DTC (a six inverter unit
measured 129 to 157 ps fast, 185 to 237 typical, 289 to 383 slow), so the
unit spreads about 15% either way of the table. Four inverters is the
least even unit; eight stages of it cover a clock (16.7 ns) at the fast
corner with 40% to spare, 30% at the fastest unit measured, with a step a
third finer than the six inverter, seven stage DTC before it. So any
delay within a clock can be set at every corner, and a whole clock fits in
the 8 bit code.

The 8 bit code is written to 0x802f bits 7:0. It is a shadow: a second
register (`dsel` in `pemu_top.vhdl`) takes it only on the clock pin 4
changes, so a write never moves the code while an edge is in the line, as
long as edges are further apart than their delay. The lead lets the select
settle before the edge reaches the first mux.

**Edges at a deadline's fraction.** With auto (0x802f bit 10) set, an edge
engine 0 makes on pin 4 takes its code from engine 0's deadline instead:
`(T[7:0] * dtc_cal + 128) >> 8`, with `dtc_cal` the DTC's units a clock
that the host writes to 0x802e (`host/dtc_cal.py` measures it). The
product is taken every clock from T as the instruction writing the pin
sees it, into a flop next to the engine's output register, so it is ready
the clock that register reaches the shared pin and the multiply has a
clock of its own. `wait time` passes on the first clock at or past T, a
clock later for a T with a fraction than for a whole one, so a fraction of
0 takes `dtc_cal` units, a whole clock, and every edge lands the same time
after its T: 4 clocks and the lead after it for a pin write right after
`wait time` (`programs/frac_clock.pasm`). Edges other engines or the host
make keep the host's code, as do all edges with auto off. In TMR mode the
three engines move the pin together and engine 0's T sets the code.

The error is the code's rounding, half a unit, and `dtc_cal`'s rounding to
whole units, up to half a unit more at a fraction near a whole clock: in
the sims, a fractional N clock with a half period of 7.3 clocks has 59 ps
rms jitter about its mean and 190 ps worst (a 180 ps unit, `dtc_cal` from
the weights), against 4.8 ns rms, a clock over root 12, with auto off.
With an exact `dtc_cal` every fraction of 256 lands within a unit, in the
model and in lockstep on the RTL. Engine 0's pin 4 edges need to be at
least two clocks apart with auto, since a code near a clock leaves the
edge in the last stage when the next one takes its code.

Channels 1 and 2 can take the DTC's output as pin 29, so it loops back
inside the chip. `host/dtc_cal.py` measures it through channel 1: nine
bursts of edges from the host, code 0 and each single bit, give the eight
stage weights (each difference to code 0, unwrapped to the clock nearest
twice the weight below). From those it picks the code nearest a wanted
delay, and `units()` is a clock over code 255's mean unit, the units a
clock for auto. The edges leave at a fixed phase to the clock, so each
weight is good to about a tap.

It costs 5.5k um2 more than the six inverter, host only DTC, from `make
area` (yosys, typical library, 563.2k to 568.7k um2 for the chip): 1024
inverters and 8 muxes in the place of 766 and 7, and the auto path, about
4.4k um2 synthesised alone, of which the 8 by 8 multiply and its rounding
are 3.2k and `dtc_cal`, the auto bit, the code's flop and the pick the
rest. An earlier version took the code from the fraction of the deadline
of whichever engine moved the pin, with a multiply that dropped partial
products under 2^5 (2.6k um2 with the pick); it went to save area and came
back for engine 0 alone.

In the simulations (`test/cells.v`) an inverter is 45 ps and a mux has no
delay, so a unit is 180 ps, the same as a TDC tap, code 0 is 180 ps of
lead, and the units a clock are 93. `tools/iss.py` puts each uo[2] edge
that far after its clock and models the auto code clock for clock; the
lockstep runs compare `dsel` with it every clock. The lockstep tests send
every code 0 to 255 into channel 1, 0, 85 and 170 from the host and the
rest from auto at 255 units a clock, and check each code's delay over code
0's to within a tap; run `frac_clock` with auto through all 256 fractions,
uo[2]'s edges in the RTL within 2 ps of the model's and each within a unit
of its deadline; fire the test pulse into all three channels; and run the
ring on channels 0 and 2.

## Pins and host

| Engine pins | Pad | Use |
| --- | --- | --- |
| 0-3 | ui[7:4] | in |
| 4-9 | uo[7:2] | out |
| 10-17 | uio[7:0] | in or out per pin, and open drain per pin |
| 18 | ui[3] | in, the PPS, and TDC channel 0 |
| 19 | none | pin a xor pin b, picked at 0x8017 |
| 20-31 | none | read as 0; as TDC channel inputs 29 is the DTC's output, 30 the test pulse and 31 the ring |

An open drain pin only ever pulls low. Its output enable is on only while it
drives a 0, and `formal/top.sby` proves that, and that no pin is driven
whose direction the host left as an input.

Pin 19 is for SpaceWire: data xor strobe changes once a bit, so
`spw_rx.pasm` takes a bit on each change, with no NCO, down to 4 clocks a bit.

The host's SPI is ui[0] sck, ui[1] mosi, ui[2] cs_n and uo[0] miso, and
uo[1] is high while an RX FIFO holds data, or in TMR mode while an engine
is named in the fault register. The target (`host_spi.vhdl`) is mode 0, MSB
first, and samples sck on the chip clock. A frame is a command byte, the
address high and low, then 16 bit words. A read has one dummy byte after
the address so the first word can be fetched. Letting go of cs_n drops a
frame part way, which `formal/host.sby` proves.

| Command bit | Meaning |
| --- | --- |
| 7 | read |
| 6 | hold: every word goes to, or comes from, the same address |
| 5 | flip: the address alternates between an even address and the next, lo and hi of a 32 bit register |
| neither | the address counts up after each word |

Flip streams a FIFO: `cmd 0x20, addr 0x8108, lo, hi, lo, hi, ...` pushes
any number of 32 bit words to engine 0 in one frame, and a read with
`0xa0` at 0x810a takes them out the same way. A read fetches each word
before the host clocks it, so the frame always fetches one word past the
last one it shifts out. Reading RX lo therefore only peeks: the pop happens
when the host clocks the first bit of that word, so the word fetched ahead
at the end of a frame is never lost. Inside, a fetch takes three clocks: a
read of an engine's registers is taken next to each engine on the first and
picked between them on the second, as a program word is read through its
bank's port, and `host_spi` takes it on the third, long before even a clk / 4
sck needs it. Hold is for writing one register
several times, as the write lock wants.

How fast sck can go follows from the synchroniser: sck, mosi and cs_n each
pass two flops, and an edge is the change between two samples. Each sck
level has to be seen by at least one clock, so a level must last more than
a clock (16.7 ns), and with some margin writes run at clk / 4, 15 MHz. A
read is slower: miso changes on the clock after the third sample that sees
sck fall, up to 3 clocks (50 ns) after the fall, plus the output pad, and
the host samples it on the next rising edge. With an even duty cycle that
is clk / 8, 7.5 MHz. In simulation, with no pad delay at all, reads at
clk / 6 already come back a bit late, and writes pass even at clk / 2, a
clock a level, which on silicon would have no margin at all.

Streamed, a 32 bit FIFO word costs 32 sck periods once the 24 bit header is
sent: 2.13 us at 15 MHz writing, 15 Mbit/s, and 4.27 us at 7.5 MHz reading,
7.5 Mbit/s. A SpaceWire link at 10 Mbit/s carries at most 8 Mbit/s of data
(10 bits a character), so the host keeps a sender fed, but a receiver at the
full rate would outrun the reads: the link's credit, 8 characters an FCT,
is what holds the far end back to what the host can take.

| Address | What |
| --- | --- |
| 0x0000-0x00ff | program memory, bank b at 64 * b |
| 0x8000, 0x8001 | id (0xc10c), scratch |
| 0x8010-0x8015 | pin out, pin directions, open drain, low and high words |
| 0x8016 | engine enables, one bit each, so engines start on one clock |
| 0x8017 | the two pins xored into pin 19 |
| 0x8018-0x801b | TMR mode and fault, resync, upset count, write lock (below) |
| 0x8020-0x802f | time unit: stamp, code and hit count a channel, pin picks, cal, 2^16 / cal (writes set the DTC's units a clock), the DTC code, auto and channel 0's input |
| 0x8100 + 0x20 * e | engine e: control and PC, configuration, NCO, TX and RX, status, CRC polynomial, line code, loop |

The full map is in the header of `src/vhdl/pemu_top.vhdl`.

## Fault tolerance

These are additions for a second chip, aimed at spacecraft I/O where a
single event upset can flip a flop. All three engines are identical, so
they can run one program in step and be voted.

**TMR mode.** Bit 0 of 0x8018 turns it on. The host loads the same program
into all three banks and the same configuration, and starts them on one
clock (`Pemu.program_tmr` in `host/pemu.py`). In TMR mode a write to any
engine's registers reaches all three: configuration, control, TX pushes and
restarts. Reading RX lo pops all three, and the word comes from the engine
addressed.

**The vote.** Each engine's pin writes already go through a register of
their own (`omq`, `ovq`, `dmq`, `dvq`). The pin output, direction and open
drain registers are kept three times, copies 0, 1 and 2 (`out_c`, `dir_c`,
`od_c`), and the pads are driven from their bitwise 2 of 3 majority. For
each engine k the top works out what copy k would become if engine k alone
wrote it, `(copy and not mask) or (value and mask)`. In TMR mode copy k
takes that on the pins that reach a pad, outputs on pins 4 to 17 and
directions on pins 10 to 17, so an engine that goes wrong only puts its own
copy wrong; the rest keep the merge of all three engines, since nothing
outside sees them. Voting the effective pin and not the mask and value
apart means an engine that writes a pin to the level it already has agrees
with one that leaves it alone. The host's own pin writes reach all three
copies after the engines, as they come after the merge. With TMR mode off
each copy takes the same merge of all engines and the same host writes, so
the three stay equal (proved, below) and the pads are what the one shared
register gave before: every plain mode test passes unchanged.

The copies of those 30 bits a copy (outputs 4 to 17, directions and open
drain 10 to 17) are 90 kept flops in a Verilog leaf, `src/pin_copies.v`.
In plain mode nothing tells the copies apart, and yosys merged the open
drain copies back into one register when they were plain VHDL flops; kept
cells cannot be merged. The voter is one level of majority gates on each
of those 30 bits, between the copies and the pads: uo[7:3], uio_out and
uio_oe take the voted bits through the same open drain gating as before.
Everything inside that reads the pins reads the voted value too: the loop
back of pins 4 to 9 into the input synchroniser, the readback at 0x8010 to
0x8013, and pin 4 into the DTC and its change detect, where the majority
gate adds a fixed delay to the DTC's lead. Pin bits that reach no pad
(outputs 0 to 3, directions 0 to 9) are kept in copy 0 only. A flip in one
copy is outvoted in plain mode as well, since the other two still hold the
merge; nothing is named there, and the copy stays wrong until an engine or
the host writes that pin, or a resync.

**Fault and count.** An engine whose effective pin differs from the vote on
any voted output or direction bit, or whose copy of the pin registers
differs from the voted value on any voted output, direction or open drain
bit, is named in a sticky 3 bit fault field
(0x8018 bits 6:4). A clock on which an engine is newly named adds one to a
16 bit count at 0x801a, which stops at 0xffff; one upset that keeps an
engine off the vote for many clocks counts once. With TMR mode on, a named
engine also raises uo[1]. That pin already means "the host has something to
do", the fault stays until a resync, so a level the host polls or takes as
an interrupt cannot be missed, and one read of 0x8018 tells a fault from RX
data. With TMR mode off uo[1] is as before.

**Resync.** A write to 0x8019 restarts all three engines on the same clock
at the PC in bits 13:8, empties their FIFOs, clears the fault, and with bit
0 set runs them. On the restart clock the three pin register copies are
rewritten from their vote, so they are equal again and the pads do not
move. The restart lands a clock after the write strobe, with the
start PC that write set (this also fixes the per engine restart, which used
the PC of the write before). The clock of the restart and the one after
still compare pins the engines set before it, so neither names or counts
anything. Every flop of an engine's state comes back equal; an upset in a
program or configuration latch does not, the fault comes back, and the host
rewrites them (scrubbing) under the write lock. A resync is one 5 byte
frame, 40 sck periods plus about 5 clocks from cs_n falling to the restart:
325 clocks (5.4 us) measured with sck at clk / 8, about 165 clocks (2.8 us)
with writes at clk / 4. An engine part way through a frame stops there; the
host picks its moment.

There is no automatic resync. Being back at a PC (the wrap target, say)
does not mean an engine is idle: the restart clears the NCO phase, the loop
and X and Y, so on most protocols an automatic restart would put a glitch
on the wire. When to resync is the host's call, which knows the protocol.

**What is still single.** The vote masks one engine and one pin register
copy. What all three share is not voted:

- the pad voter itself, one majority gate level a voted bit. A pulse there
  shows on the pad while it lasts; no copy takes the voted value back except
  on a restart, so it is not held, but the loop back of pins 4 to 9 and the
  DTC's change detect can sample it on a clock edge
- the logic into the copies is per copy, but each engine's pin registers
  and the host's write data fan out to all three
- the clock, the reset and its synchroniser, the host SPI port and the host
  registers (enables, TMR bit, fault, count)
- the input synchroniser, the timebase and the time unit, which all three
  engines read: an upset there reaches all three alike and is not seen
- the eight IRQ flags, set and cleared by any engine
- RX words, which come from the engine addressed, not a vote
- pins that never reach a pad (outputs 0 to 3, directions 0 to 9)

**Write lock.** Program and configuration latches only take writes while
the lock is open and every engine is stopped. Writing 0xa5 then 0x5a to
0x801b on two consecutive bus writes opens it (any other write between
them starts over), and it shuts on the clock any engine is enabled; it does
not reopen when they stop. The latch write enables are gated by the lock
and by every enable being 0. So a glitched or misaddressed SPI frame
cannot change a program while it runs, and the SDC's claim that the latch
outputs only change with their engines stopped, which is why they are
false paths, holds in hardware. Loaders unlock first; scrubbing stops the
engines, unlocks, rewrites, and resyncs. Bit 8 of 0x8018 reads the lock.

**Area.** The pin register copies add 60 flops (3279 to 3339) and 8.7k
um2 in the yosys estimate, 563.2k to 571.9k (1.6%): 2.9k of flops, the
rest the merge logic of each copy, the restart realign and the fault
compare. v2's TMR before them was 6.9k um2 more in the yosys estimate
(`make area`). By module, 5.6k is in the top: 29 flops (1.4k um2 for the count, fault, restarts,
lock, mode and RX read tracking), the vote and fault on 22 pin bits, the
broadcast decode and the new reads. 0.6k is the address modes in the SPI
target. The rest is abc mapping each engine a little differently for a
change of six gates (the FIFO counts cleared on a resync).

## Physical design

The die is 1724 x 711 um. The standard cells take about 655k um2, about 47k
cells, which is about 54% of the core. Synthesis maps for area (`AREA 0`):
the default delay mapping roughly doubled the design with buffers.

| Choice | Why |
| --- | --- |
| three engines, not four | four did not route. A cmos5l tile routes signals on metal2 to metal4 only, and metal3 is the only horizontal layer, so the tile only routes about half full |
| program memory in latches | a reset latch and a clock gate a word in place of a flop and its hold mux. About 66k um2 back, and the memory comes up cleared. The IHP SRAM macro needed too many flow patches |
| configuration in latches | 11 words an engine, only the bits a field uses (146 an engine), some resetting to 1 for the defaults. About 20k um2 back |
| asynchronous reset behind a synchroniser | every cmos5l flop has a reset pin, and a flop without a reset needs a tie cell |
| two buffers a tap | one is about 90 ps placed, and 192 of them fall short of a clock at the fast corner |
| Kogge-Stone adders, fetch at the next PC | the slow corner did not close at 60 MHz |

A program write is registered, then the word's clock gate opens its
latches for the high half of the next clock while the data sits still. The
latch outputs only change while the host writes, with the engines that read
them stopped, so the SDC makes them false paths. Their inputs are timed.

Timing at 60 MHz (16.67 ns). Setup signs off at the typical and fast
corners (`SETUP_VIOLATION_CORNERS` in `src/config.json`); hold must be met
at all three. At the slow corner the chip runs slower:

| Corner | Setup at 60 MHz |
| --- | --- |
| typical, 1.2 V, 25 C | met |
| fast, 1.32 V, -40 C | met |
| slow, 1.08 V, 125 C | not met: -1.05 ns in the last v1 harden, so about 56 MHz |

The longest path was once an instruction read from the latches, decoded and
through the 32 bit adder to a pin in one clock (-9.4 ns slow, about 38 MHz).
Fetching at the next PC took the latch read off it, and the prefix adders
shortened the rest. What was left came from routing: detailed routing
detours long nets that global routing never saw, around metal3, the only
horizontal layer, and leaves drive 1 cells on them, and nothing in the
classic flow repairs timing after it. So the plugin in
`librelane_plugin_pemu` adds a step after detailed routing that extracts
parasitics, upsizes cells on failing setup paths at the slow corner, reroutes
and repairs antennas, twice (`PEMU_SIZEUP_ROUNDS`). On v1 it took the slow
corner from -5.06 to -1.05 ns. The remaining paths were the host's read
multiplexer, an engine's pin value into the shared pins and the
instruction fetch; the read multiplexer now has a clock of its own.

**Engine fences.** The vote masks one engine, so a particle strike must not
upset two. At 130 nm the charge from one strike collects within about 2 um,
and placed freely the three engines interleave, cell beside cell. With
`PEMU_FENCES` set to 1 in `src/config.json`, as it is, the plugin
in `librelane_plugin_pemu` adds three steps to the flow through
`meta.substituting_steps`. Before global placement it works out which block
each cell belongs to, the same way as `tools/plot_floorplan.py`
(`tools/blocks.py`), and puts each engine's own cells, its logic and FIFOs,
in an exclusive region: OpenROAD's global placer places a region's cells
inside it and keeps every other cell out. Each region is a full height
column sized to the design's own utilisation, about 310 x 703 um, with
engine 0 at the left edge, engine 1 in the middle and engine 2 at the right
edge, and the shared logic (program memory, configuration latches, time
unit, host port, vote) in the two spaces of about 400 um between them.
Columns because metal3 is the only horizontal layer: a tall column keeps an
engine's own wiring on the two vertical layers, where full width bands put
it on metal3. Packing the columns together with 20 um gaps was worse still,
since it pushes the shared logic away from the engines on both sides. After
global placement the regions are dropped, as the resizer's new buffers
belong to none and detailed placement would push them out; the cells stay
where the fences put them. A last step before fill measures it. On the v1
netlist (build eng18): 7.4k cells, 95k um2 and 523 flops an engine, every
fenced cell of one engine more than 395 um from another engine's, wire
length up 31% after detailed placement and the placer's congestion estimate
1.35 against 1.16 unfenced. Fencing the configuration latches with their
engines (`PEMU_FENCE_CFG`, on) cost less wire, up 27%. Timing and routing with
fences are not yet known from a full harden. What it does not cover: the
vote, the clock tree, reset and the host port are single whatever the
placement; the three pin register copies sit with the shared logic,
unfenced, so one strike could flip the same bit in two of them; buffers the resizer adds later on nets into an
engine are not fenced, and a few dozen sit within 5 um of another engine's
cells; the configuration latches are fenced only while `PEMU_FENCE_CFG` is set; the
three program banks sit side by side, so one strike could flip the same bit
of two banks. And distance makes a double upset from one strike unlikely; it
is not measured or proven.

## How a protocol becomes a program

`programs/can_tx.pasm` sends a CAN frame in 30 instructions. The engine is
set up with the bus pin as its out, set and in pin, MSB first out, an NCO
increment of 2^32 over the clocks a bit, and the line code unit on for
output, MSB first, with the CRC-15 polynomial (0x4599 shifted to the top)
and a stuff bit after 5 equal bits. The host pushes the number of bits, less
one, from start of frame to the end of the data, then those bits in 32 bit
words.

```
bit:
    pull ifempty
    wait tick
    out pins, 1
    jmp f, stuff
next:
    jmp x--, bit
```

Each `wait tick` holds for the NCO, so every bit starts on a tick. `out
pins, 1` passes through the line code unit, which puts the bit on the pin,
into the CRC and into the run count. After five equal bits it sets `F`, and
`jmp f, stuff` goes to `wait tick`, `stuff`, `jmp next`, which sends the
opposite bit on the next tick.

When the data runs out, `lc read` copies the CRC into `X`, `mov osr, x`
puts it in the shift register and `set x, 14` sends its 15 bits through the
same loop, stuffed like the data. Then `set pins, 1` sends the recessive
delimiter. At the start of the ACK slot `sync half` sets the NCO phase to
half way, so the next tick falls in the middle of the slot, and `in pins, 1`
with `push` tells the host whether anyone acknowledged. The receiver,
`can_rx.pasm`, runs on a paired engine with the NCO loop on, so it follows
the sender's edges through the frame.

None of this is CAN hardware. The same unit with NRZI, a differential pair,
stuffing after six ones and a CRC-16 polynomial is what `usb_ls_tx.pasm`
uses for low speed USB.

## Related work

`docs/benchmarks.md` compares this chip with RP2350 PIO, TI PRU-ICSS, XMOS
xcore, NXP FlexIO, TI C2000 HRPWM and HRCAP, the ETH Zurich lockstep cores
and fixed SpaceWire and 1553 parts, with a source for every figure.

The nearest commercial design is TI HRPWM/HRCAP, which offers 150 ps launch
and 300 ps capture with background calibration. Those are fixed-function timers
attached to a DSP, not an instruction set that runs arbitrary line codes.
ETH lockstep work protects compute cores, not timed I/O. What this chip adds
is sub-clock time as something a protocol program reads directly, on the
same engines that run SpaceWire, MIL-STD-1553B and the radio. The
programmable I/O engine, deterministic timing, delay-line TDCs and lockstep
are each established ideas, and the contribution is putting them together.

## Radiation

The chip is built on the IHP open SG13CMOS5L kit, for which there is no
public heavy-ion or total-dose beam data. IHP radiation results are for its
separate space process SG13RH, which this design does not use, so they must
not be quoted for this chip. The chip therefore makes no radiation-hardness
claim, and is at most a candidate for a low Earth orbit CubeSat
demonstration, behind a board-level latch-up current-limiting switch.
Published LEO dose estimates put the 5-year dose behind 3 mm of aluminium at
roughly 2 to 5 krad(Si) at 450 km and 51.6 degrees, and 8 to 18 krad(Si) at
600 km sun-synchronous. ECSS-E-ST-10-12C only lets a part be treated as
latch-up immune with beam data showing a threshold of at least 60 MeV
cm2/mg, and design rules alone are not enough. Program and configuration are
held in latches, which a glitch on a write line could overwrite, so the host
can read back and rewrite them (scrubbing), and the engines are identical,
and the second chip adds a voted mode (Fault tolerance, above), which masks
an upset in one engine but makes no hardness claim either.

## Limits and trade offs

- A bank is 32 instructions, 64 with a pair, and the programs reload each
  time the design is selected.
- The FIFOs are 2 deep. At 10 Mbit/s a SpaceWire link's NULLs need two words
  taken every 0.8 us, and a word the host has no room for is dropped.
- Only uo[2] has the DTC. The other outputs move on clock edges, 16.7 ns
  apart, while inputs are stamped to about 180 ps, and uo[2] trails them by
  the DTC's lead and muxes even at code 0.
- SpaceWire transmit reaches the 10 Mbit/s a link starts at (6 clocks a bit)
  because the host encodes the characters and parity, and the engine only
  shifts out data and strobe.
- There is an I2C controller but no I2C target program.
- Each engine has one stamp source at a time, so a two signal measurement
  reads its stamps in turn.
- The FPGA build (`fpga/`) needs a board bigger than a Tang Nano 9K. One
  engine is about 15k LUTs, with flops in place of the latches and LUTs for
  the delay lines.
