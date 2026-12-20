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
sampled into 192 flops every clock. A tap is two `buf_1` cells: 138.3 to
142.1 ps typical (92.3 to 94.3 ps fast, 221.3 to 227.2 ps slow) in the routed
v3.1 layout (`eng22e`, `tools/tdc_taps.py`, DNL -0.21 to +1.09 LSB, |INL| up
to 2.50 LSB, 0 out-of-order taps in OpenSTA; 180 ps in the behavioural RTL
model). One buffer is under 90 ps lightly loaded, and 192 of those fall short
of a clock at the fast corner, so an edge could run off the end. The cells
carry `keep`, the resizer is told not to touch them, and the SDC makes them a
false path, so the cells simulated are the cells placed.

**Half-tap interleaving and background calibration.** Bit 11 of 0x802f
(`tdc_interleave`) routes channel 1's selected input into channel 2 through a
single kept `sg13cmos5l_buf_1` (`src/half_tap.v`), so both delay lines
capture the same edge with a static offset that `host/tdc_cal.py` measures via
the shared test pulse. In an unguided standard-cell route (`eng22e`), the
isolated `u_htap` cell adds 145/245/424 ps rise and 100/165/286 ps fall
(fast/typ/slow), while the total routed `ch2-ch1` launch skew including the
interleave mux and wire load is 698/1101/1758 ps rise (7.29/7.66/7.66 taps)
and 585/883/1459 ps fall (6.12/6.15/6.36 taps), confirmed within 0.4% by
PSP 103.6 RC PEX (`1105.6/873.8 ps` typ). The integer tap shift is subtracted
by `interleave_cal` while the fractional offset (0.66 tap rise at typ)
bisects channel 1's bins into 0.34/0.66 sub-bins. Bit 12 of 0x802f (`bg_cal`)
lets channel 2's ring oscillator (input 31) update `cal` and `2^16 / cal`
continuously in the background while channels 0 and 1 stay live with zero
downtime.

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

| Corner | OpenSTA unit (stage 7) | OpenSTA 255-unit span (rise / fall) | PSP 103.6 PEX span (rise / fall) | PEX r/f asymmetry |
| --- | --- | --- | --- | --- |
| fast (1.32 V, -40 C) | 85.9 ps | 21.93 / 21.91 ns | 21.79 / 21.80 ns | 0.03% |
| typical (1.20 V, 25 C) | 123.9 ps | 31.65 / 31.60 ns | 32.77 / 32.79 ns | 0.05% |
| slow (1.08 V, 125 C) | 193.4 ps | 49.42 / 49.37 ns | 51.81 / 51.85 ns | 0.07% |

Table figures are measured on the routed v3.1 layout (`eng22e` OpenSTA and
PSP 103.6 RC PEX). Stage unit weights spread about 10% across stages
0 to 7 due to local routing (for example 118.5 to 143.7 ps typical in
`eng22e`), which `host/dtc_cal.py` extracts per stage in nine bursts. Four
inverters is the least even unit; eight stages cover a 16.67 ns clock at the
fast corner with 30% to spare and keep rise/fall asymmetry under 0.1% across
all 1,024 inverters.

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
| 19 | none | pin a xor pin b (0x8017 bit 15 = 0), or pin a and pin b (bit 15 = 1) |
| 20-31 | none | read as 0; as TDC channel inputs 29 is the DTC's output, 30 the test pulse and 31 the ring |

An open drain pin only ever pulls low. Its output enable is on only while it
drives a 0, and `formal/top.sby` proves that, and that no pin is driven
whose direction the host left as an input.

Pin 19 serves two roles selected by 0x8017 bit 15: `A XOR B` (default) for
SpaceWire clock recovery (`spw_rx.pasm`, down to 4 clocks a bit) and 1-bit
radio-astronomy phase correlation (`correlator.pasm`), and `A AND B` for
picosecond hardware coincidence gating into TDC channels 1 and 2 (rejecting
single-detector dark counts in `muon_tot.pasm`).

**Sigma-delta VCXO DAC and hardware debugger.** A 60 MHz first-order 16-bit
sigma-delta modulator (`0x801c` value, `0x801d` bit 0 `dac_en`, bit 1
`dac_auto`) multiplexes onto `uo[7]` (pin 9) when enabled. With `dac_auto`
set, engine 0 updates `dac_val` directly from `Y[15:0]` whenever it pulses
`irq set 7`, closing a VCXO frequency loop with zero host SPI traffic
(`programs/auto_gpsdo.pasm`). For bring-up and debug, `0x801e` single-steps
stopped engines by exactly one clock and each engine's `+17` register holds a
6-bit PC breakpoint (`bp_pc`, `bp_en`) that halts the engine on exact PC match
and raises `uo[1]` (both proven by PSL k-induction in `formal/top.sby`).

**Core and SoC bus wrappers.** `src/vhdl/pemu_core.vhdl` is parameterized by
`ENGINES_N`, `PROG_DEPTH` and `FIFO_DEPTH` (defaulting to 3, 32 and 2 for Tiny
Tapeout) and exposes a plain internal register bus. `src/vhdl/pemu_top.vhdl`
wraps it with the Tiny Tapeout SPI target, while `ip/pemu_wb_top.vhdl`
(Wishbone B4) and `ip/pemu_axil_top.vhdl` (AXI4-Lite) wrap the same core for
SoC/FPGA integration (`make ip`). `tools/gen_sdk.py` emits both
`sdk/pemu_regs.h` and SystemRDL 2.0 `regs/pemu.rdl` from the VHDL register
maps.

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
| 0x8017 | pin 19 inputs 4:0 and 12:8, and mode bit 15 (0 xor, 1 and) |
| 0x8018-0x801b | TMR mode and fault, resync, upset count, write lock (below) |
| 0x801c-0x801e | 16-bit sigma-delta DAC value, DAC control (`dac_en`, `dac_auto`), debugger single-step / `bp_hit` |
| 0x8020-0x802f | time unit: stamp, code and hit count a channel, pin picks, cal, 2^16 / cal (writes set the DTC's units a clock), the DTC code, auto, `tdc_interleave`, `bg_cal` and channel 0's input |
| 0x8100 + 0x20 * e | engine e: control and PC, configuration, NCO, TX and RX, status, CRC polynomial, line code, loop, breakpoint (`+17`) |

The full map is in `regs/pemu.rdl` and the header of `src/vhdl/pemu_core.vhdl`.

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
- the clock, the reset and its synchroniser, the host SPI port's shift
  registers, strobes and CRC, and the host registers (enables, fault,
  count), apart from what v3.4 votes, below
- the input synchroniser, the timebase and the time unit, which all three
  engines read: an upset there reaches all three alike and is not seen
- the eight IRQ flags, set and cleared by any engine
- RX words, which come from the engine addressed, not a vote
- pins that never reach a pad (outputs 0 to 3, directions 0 to 9)

**Host port frame state and control flops (v3.4).** The gate level campaign
found the TMR escapes left in the single copy SPI port's frame state and in
three control flops. The port's bit count, read flag, address mode, word
address and read fetch pipeline (27 bits) and the core's `wdt_safe`, `tmr`,
`lk_open` and the new `fault_pin` (4 bits) are each three kept flops with
a 2 of 3 vote on their outputs, `tmr_copies` in `src/pin_copies.v`, kept
cells like the pin copies so yosys cannot merge them. The next state logic is one
copy and reads the vote, and all three copies take its value, so an upset
in one copy is outvoted on the clock it happens and written over on the
next. With all three equal the vote is the one flop it replaced, so every
plain mode and TMR test passes unchanged; `formal/tmr.sby` proves, from
any copies, that two agreeing copies are the value whatever the third
holds, that a clock later all three agree and that the vote is the last
value in. In `formal/top.sby` the copies start equal and stay so, which
is why the vote is proved on its own. The CRC register is
left single: an upset there fails a frame's check, which is turned away and
counted, not lost silently. With `fault_pin` (0x8018 bit 1) set, uo[6]
carries the sticky fault, high while TMR mode is on and an engine is
named, for a supervisor or a beam test logger that should not poll; one pin
keeps pins 6 and 7 for programs, and one read of 0x8018 names the engine.
Writing 1, 2 or 3 to `0x8018` bits 13:12 while TMR stays on and no fault is
active flips pin 4 in copy 0, 1 or 2 for live voter BIST without disturbing
the voted pad output, and further injections are blocked until a resync
clears `tmr_fault`.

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

The die is 1724 x 711 um (core area 1,208,173 um2). The final routed v3.1
layout (`eng22e`) contains 54,756 standard cells (3,420 flops, 1,974 latches,
129 clock gates; 115,093 total instances including fill, decap and antenna
diodes) at 62.24% core utilization (61.95% on the single-pass `eng22` base
build). Synthesis maps for area (`AREA 2`): the default delay mapping roughly
doubled the design with buffers.

![v3.1 routed floorplan](floorplan.svg)

| Choice | Why |
| --- | --- |
| three engines, not four | four did not route. A cmos5l tile routes signals on metal2 to metal4 only, and metal3 is the only horizontal layer, so the tile hits a routing knee around 62.5% utilization |
| program memory in latches | a reset latch and a clock gate a word in place of a flop and its hold mux. About 66k um2 back, and the memory comes up cleared. The IHP SRAM macro needed too many flow patches |
| configuration in latches | 11 words an engine, only the bits a field uses (146 an engine), some resetting to 1 for the defaults. About 20k um2 back |
| asynchronous reset behind a synchroniser | every cmos5l flop has a reset pin, and a flop without a reset needs a tie cell |
| two buffers a tap | one is about 90 ps placed, and 192 of them fall short of a clock at the fast corner |
| Kogge-Stone adders, fetch at the next PC | closes 60 MHz cleanly at typ and fast corners |
| `PL_TARGET_DENSITY_PCT: 64`, `GRT_ADJUSTMENT: 0.08` | eliminates OpenROAD's global-route NDR-disable congestion loops (0/0/0 GRT overflow, 62.05% Metal3, 21 min from synthesis to detailed routing) |
| `Pemu.FixCtsClockGates` (`+OpenROAD.CTS`) | works around a TritonCTS bug in OpenROAD 3.1.0.dev4 that dropped `.CLK` on 1 of the 129 latch clock gates (`wd[95].u_g`), restoring 129/129 connected clock gates |

A program write is registered, then the word's clock gate opens its
latches for the high half of the next clock while the data sits still. The
latch outputs only change while the host writes, with the engines that read
them stopped, so the SDC makes them false paths. Their inputs are timed.

Timing at 60 MHz (16.67 ns). Setup signs off at the typical and fast
corners (`SETUP_VIOLATION_CORNERS` in `src/config.json`); hold must be met
at all three (`0` hold violations across all corners). At the slow corner the
chip runs slower:

| Corner | Setup at 60 MHz (`eng22` single pass) | Setup at 60 MHz (`eng22e` 1-round sizeup) | Hold slack (`eng22e`) |
| --- | --- | --- | --- |
| fast, 1.32 V, -40 C | met (0.000 ns) | met (0.000 ns) | +0.106 ns (0 vio) |
| typical, 1.20 V, 25 C | met (0.000 ns) | met (0.000 ns) | +0.285 ns (0 vio) |
| slow, 1.08 V, 125 C | -7.363 ns (41.6 MHz) | -5.755 ns (44.6 MHz) | +0.603 ns (0 vio) |

Detailed routing detours long nets around Metal3 (the only horizontal layer)
and leaves drive-1 cells on them. The plugin in `librelane_plugin_pemu`
(`Pemu.PostRouteSizeup`, off by default in `src/config.json` with
`PEMU_SIZEUP_ROUNDS: 0` for stock CI, run locally as 1 round on `eng22e`)
extracts parasitics, upsizes failing slow-corner setup cells while loading
all three corners and running `repair_timing -hold -hold_margin 0.10`, runs a
fresh `global_route`, reroutes and repairs antennas. On `v3.1`, one round
(467 cells upsized, +0.2% area to 62.24% utilization) recovered +1.61 ns of
slow-corner setup with 0 DRC, 0 LVS, 0 antenna, 0 hold violations and 10/10
Tiny Tapeout precheck green. A second round (`eng22d`, pushing utilization to
62.62%) regressed slow setup due to Metal3 detours, establishing ~62.2% as the
practical density ceiling of this 8x4 SG13CMOS5L tile.

**Engine fences.** The vote masks one engine, so a particle strike must not
upset two. At 130 nm the charge from one strike collects within about 2 um,
and placed freely the three engines interleave, cell beside cell. The plugin
in `librelane_plugin_pemu` supports optional exclusive engine fence columns
(`PEMU_FENCES`, set to `0` by default in `src/config.json` to preserve
routability and timing at 62% utilization). When enabled, before global
placement it attributes each cell (`tools/blocks.py`) and places each engine's
own logic and FIFOs in a full-height column (~310 x 703 um, >395 um between
engines) with shared logic in the gaps between them; after global placement
the regions are released so resizer buffers can place legally. On the v1
netlist (`eng18`) this raised wire length 27 to 31% (congestion 1.35 vs 1.16
unfenced). On the denser v2/v3.1 layout, fencing pushes Metal3 past congestion
limits, so v3.1 ships unfenced (`PEMU_FENCES: 0`). What fencing would not
cover anyway: the pad voter, clock tree, reset, host SPI port and side-by-side
program banks remain single points (`docs/rha_fmeca.md`).

### v3.2 changes and the `eng23` results

v3.2 adds, over v3.1: a 4 bit Vernier trim in front of channel 2 (replaces the
single `half_tap` buffer), the same trim on `uo[3]`, FIFO join per engine, an
optional CRC-8 on SPI writes, an 8 bit host-kicked watchdog with a safe state,
and read-only revision and capability registers (`docs/isa.md`). It also
removes three timing artefacts without changing the cycle behaviour the model
checks: program reads come from the engine's instruction register instead of
the latch array, the breakpoint compare is registered a clock early, and
`u_time.cal` to the channel `code1` flops is a 2 cycle path in `src/pemu.sdc`
(`cal` changes once in 16384 clocks).

A first version with a 16 bit watchdog and a wider FIFO join mux grew the
synthesised area by 24.4k um2 over v3.1 and hit 63.3% utilisation after CTS
(`eng23`, stopped in global routing). Rewriting the join as one shared write
bus and cutting the watchdog to 8 bits brought Yosys area to 595.0k um2 against
612.1k um2 for v3.1 (`make area`), and utilisation after CTS to 62.2%.

Results on the compact version (`1c9d3ff`), both runs on the Tiny Tapeout
flow with `MAX_FANOUT_CONSTRAINT` left at the flow default (setting it to 24
in `eng23` did not reduce the fanout violations the resizer found, 1172
against 1059 in v3.1, so it was dropped):

| Build | What | Setup slow (125 C) | Setup fast, typ | Hold | Utilisation | DRC, LVS, antenna |
| --- | --- | --- | --- | --- | --- | --- |
| `eng23b` | single pass, 4h37m, 2h33m of it detailed routing | -5.940 ns, 365 endpoints (44.2 MHz) | 0, 0 | 0 violations | 62.53% | 0, 0, 0 |
| `eng23c` | `eng23b` plus 1 round of post-route sizeup, 3h52m | -4.549 ns, 275 endpoints (47.1 MHz) | 0, 0 | 0 violations | 63.39% | 0, 0, 0 |

Both close 60 MHz at the typical and fast corners, the same basis as v1 to v3.1
(`SETUP_VIOLATION_CORNERS`). The stock GitHub `gds` action ran 6h07m and was
stopped by the time limit, so a v3.2 submission is a custom GDS, as for v3.1.
Compared with `eng22e` (v3.1) the slow corner is 1.2 ns better and utilisation
about 1.1 points higher; the Metal3 knee found in v3.1 (about 62.5%) is passed
by `eng23c` and it still routed clean, with the slow corner as the cost.

Power on `eng23c` (OpenSTA, vectorless, 60 MHz) at the typical corner: 16.6 mW
idle, 19.9 mW one engine, 26.1 mW TMR; fast corner 20.7, 24.9, 32.6 mW; slow
corner 13.2, 15.8, 20.6 mW. A power grid analysis (OpenROAD PDNSim, global
activity 0.2, not a peak vector) gives a worst IR drop of 0.63 mV on VPWR and
0.62 mV on VGND, 0.05% of the supply.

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
  apart, while inputs are stamped to about 140 ps typical, and uo[2] trails them by
  the DTC's lead and muxes even at code 0.
- SpaceWire transmit reaches the 10 Mbit/s a link starts at (6 clocks a bit)
  because the host encodes the characters and parity, and the engine only
  shifts out data and strobe.
- The I2C target (`i2c_target`) takes a whole engine pair and does not
  stretch the clock, so the host queues the bytes a controller will read
  before it reads them.
- Each engine has one stamp source at a time, so a two signal measurement
  reads its stamps in turn.
- The FPGA build (`fpga/`) needs a board bigger than a Tang Nano 9K. One
  engine is about 15k LUTs, with flops in place of the latches and LUTs for
  the delay lines.
