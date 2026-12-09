# Verification

The chip is checked against one reference, `tools/iss.py`, a cycle exact
Python model of everything a program can see: the engines, the pins and
their synchroniser, the FIFOs, the line code unit, the NCO loop and the
time unit's delay lines. Everything else is about making sure the RTL and
that model can never quietly disagree, and that the model itself is right.

## The model against the outside world

`tools/test_*.py` (pytest, most under a second, the ones over a whole link a few seconds) run the protocol programs in
`programs/` on the model against device models: a UART receiver and a 2%
fast sender, SPI in both directions, an I2C register device that ACKs,
NACKs and clocks out reads, a 1-Wire device with presence pulses, WS2812
timing, a CAN bus between two engines, NEC IR frames, and low speed USB
packets checked by a separate decoder (SYNC, PID, CRC-16, stuff bits, SE0)
and looped back into the USB receive program. MIL-STD-1553B words, Manchester
coded in software, go through a decoder of their own (both syncs, every half
bit to a clock, odd parity, words back to back within a message), and the
receive program takes generated words with both syncs, a parity error and a
sender 0.5% fast or slow, and words looped back from the transmit program.
SpaceWire characters come from an encoder of their own (data and strobe
from reset, odd parity across characters) and a separate decoder; the
receive program takes NULLs, data, EOP, EEP, time codes and parity errors
at 30 down to 4 clocks a bit, with strobe 2 clocks late or every edge
jittered, the transmit program's output at 6 and 5 clocks a bit decodes
with every bit a clock exact length, NULLs of its own filling a pause in
the host's words, and loops back into the receiver, and the skew meter
finds a 1.3 ns strobe delay to a tap.
Above the links, RMAP is checked against the CRC table and the commands and
replies printed in its standard, CSP against libcsp v2.0's field layouts
and the CRC-32C check value, and both run over the chip's programs against
link ends of their own: `tools/spw_ref.py` for SpaceWire and
`tools/can_ref.py`, a CAN node with its own bit timing, for CAN
(`docs/space.md`).
The line code unit is checked against the published check values of
CRC-16/USB, CRC-5/USB and CRC-15/CAN, and against a reference NRZI and bit
stuffing encoder. The NCO loop has to recover 256 bits of NRZ data from a
sender 3% fast, and to settle within 0.3% of the sender's rate, while the
same loop without its integral path is shown to slip.

## RTL against the model, every clock

`test/lockstep.py` runs the RTL (the GHDL output that is hardened, in
Icarus) and the model side by side. The RTL is loaded over its SPI port as a
real host would load it, the model directly, and the engines start on the
same clock through the enable register. Each clock it compares:

- every engine's whole state record: PC, X, Y, ISR, OSR and their counts,
  deadline, timeout, flag, delay, IRQ wait, NCO phase and learned rate,
  stamp unit, CRC, stuffing count and line level
- the pins the engines see after the synchroniser
- the pin outputs and directions, and the IRQ flags

A mismatch stops the test at the clock and register where it happened.
Outside signals are one waveform of transitions at fractional clock times
that drives both.

The time unit is modelled down to the picosecond: the model knows the
simulated delay line has 180 ps taps, works out how many taps an edge got
through before each clock, and applies the same calibration arithmetic, so
TDC stamps are compared exactly too, down to an edge a whole number of taps
before a clock, where the model takes the tap as passed, as the simulator
does.

## Random programs

`test/test_random.py` writes random words into every bank (every word
is a legal instruction), random configurations including pairing, the line
code unit and the loop, random FIFO contents and random waveforms on the
inputs, and runs them in lockstep. CI runs 32 seeds a push with a new base
seed each run, and the log names every seed so a failure replays. It has
found real bugs: a 6 bit shift count wrapping at 32 + 32, the NCO and stamp
unit running before an engine was started, and a paired engine's bank read
racing the engine below it.

## Formal

The properties live in the RTL as PSL comments, which synthesis ignores,
and SymbiYosys proves them with the GHDL plugin by k-induction:

| Where | Property |
| --- | --- |
| engine | FIFO levels never pass the depth |
| engine | ISR and OSR shift counts never pass 32 |
| engine | a stopped engine drives no pin, direction or IRQ |
| engine | a stopped engine's PC holds |
| engine | a delay holds the PC and counts down by exactly one a clock |
| engine | a timeout count is 0 or below the timeout |
| host SPI | letting go of CS drops a frame part way, nothing is written after |
| top | an open drain pin only ever pulls low |
| top | no pin is driven that the host left as an input |
| top | TMR: when two engines' registered pin writes and their pin register copies agree, the pins that reach a pad take their value whatever the third does (one property for each pair) |
| top | TMR: when the engines disagree on a voted pin, the fault is set, and the engine that differs from both others is named (one for any, one per engine) |
| top | any two pin register copies that agree on the voted bits are what the pads and the loop back get, whatever the third holds, in either mode (one property for each pair) |
| top | TMR: a pin register copy off the vote names its engine (one per copy) |
| top | with TMR off, three pin register copies that are equal stay equal |
| top | no program or configuration latch write enable rises with the lock shut or an engine running |

`formal/engine_eq.sby` checks the engine against a second statement of the
ISA, `formal/engine_spec.vhdl`, written from the model and not from the RTL.
The engine starts from any state at all, with any word in flight and any
inputs, and one clock has to give the state, pins, IRQs and fetch address
the spec gives. The one assumption is the timeout invariant above. It fails
on a borrow inverted, a shift one short and a timeout one clock late.

A proof is only trusted once it fails on a deliberate bug: each one was
broken on purpose and the proof failed: a FIFO filled one past its depth,
a shift count let past 32, an engine running while stopped, a stopped
engine's PC creeping on, a delay counting down by two, a timeout count
stepping by two, open drain ignored,
a pin driven without its direction set, and deselect not resetting a
frame. For the TMR and lock properties: the vote replaced by engine 2's
pins fails the pair properties, the direction bits left out of the fault
fails the fault properties, and the configuration latches written without
the lock fails the lock property. The
Makefile also fails any proof whose model ends up with no assertions, since
a checker that silently drops out still "passes".

## Fault tolerance

`tools/test_tmr.py` runs TMR mode on the model: MIL-STD-1553B transmit on
three engines gives the same pins clock for clock as on one; an OSR bit
flipped in one engine part way through a UART byte changes the bytes on a
single engine, but in TMR mode the pins match an undisturbed run, the fault
names that engine (each of the three in turn) and the count goes to one; a
resync clears the fault and the next bytes go out with none; a resync
straight after an upset, while the pins on their way still disagree, counts
nothing more; an engine already named is not counted again, and the count
stops at 0xffff.

`test/test_fault.py` does the same on the RTL in lockstep with the model, which
now models TMR mode, restarts, and pushes, pops and enables made while it
runs, and compares the fault and count every clock:

- MIL-STD-1553B in TMR mode, pins equal to one engine of the model alone
- a single event upset: engine 1's OSR flipped in the RTL (the state flop
  written through cocotb) and in the model on the same clock, part way
  through a UART byte. The pins carry the right bytes, the fault reads
  engine 1, the count 1 and uo[1] is high; a resync over SPI clears it and
  two more bytes, pushed in one frame, go out with no fault. The restart
  lands 325 clocks after the resync frame starts, with sck at clk / 8
- the write lock: shut from reset, shut when another write comes between
  0xa5 and 0x5a, open after both, shut again by an engine running and not
  reopened by stopping it, judged by the latch write enables and by reading
  the program back
- a FIFO streamed both ways in one frame each through an engine that echoes
  words, with the word a frame fetches ahead at its end not popped, and a
  held address read and written several times

## Faults in the gate netlist

Injecting into flops of the RTL only finds what the vote was built to
catch. `tools/seu_campaign.py` injects into the eng20 netlist after clock
tree synthesis and the resizer (52,251 cells: 3,279 flops, 1,974 latches,
129 clock gates, the clock tree and every buffer the flow added), with
behavioural models of the cells checked against the PDK's on every input.
One fault a run, on a cell picked uniformly at random, at a random time in
the first 680 clocks of `uart_tx` sending four bytes, two of them pushed
over SPI while it runs: a bit flip in a flop or latch (seu), a 300 ps
pulse on a cell's output at any time (set) or across a rising clock edge
(set_edge). Each run is compared with an undisturbed one on every output
for 760 clocks. In TMR mode all three engines run and uo[1] going high is
the flag; plain mode is engine 0 alone with TMR off. 7216 runs, 72 of them
controls with nothing injected, all clean. Rates with 95% intervals:

| mode | fault | runs | pins wrong | unflagged wrong | hang |
| --- | --- | --- | --- | --- | --- |
| TMR | seu | 1467 | 0.55% (0.28-1.07) | 0.41% (0.19-0.89) | 0.14% |
| plain | seu | 959 | 5.32% (4.07-6.92) | 2.61% (1.77-3.82) | 2.71% |
| TMR | set | 1188 | 0.08% (0.01-0.48) | 0 | 0 |
| plain | set | 785 | 0.13% (0.02-0.72) | 0 | 0.13% |
| TMR | set_edge | 1771 | 0.79% (0.47-1.32) | 0.45% (0.23-0.89) | 0.34% |
| plain | set_edge | 974 | 1.54% (0.94-2.53) | 0.92% (0.49-1.75) | 0.62% |

Upsets in the engines themselves never reached the pins in TMR mode, 0 of
2596 across the three engines, where 40 of 246 in engine 0 did in plain
mode. Every TMR failure was in logic the engines share, the single points
the vote cannot cover: the pin and direction registers (six upsets, each a
wrong level and no flag), the host port (its address, strobes and read
path, mostly hangs), the reset tree, and three gates of the voter itself
on an edge. A flip of the TMR mode bit, found by hand, turns the vote off.

What it leaves out: no delays, so no electrical masking of pulses;
cells sampled uniformly, not by area; one workload; faults left latent at
the end of a run are not counted, and a flip in a flop never yet written
counts as masked. `docs/seu_gl.csv` has every run, and
`python3 tools/seu_campaign.py report` rebuilds the tables.
`tools/avf.py` splits them by region and element, and `docs/rha_fmeca.md`
takes them into a single points list, a rate budget and an FMECA.

## Bring-up

`host/bringup.py` runs one board bring-up in software: id and scratch,
spi rate, ring cal and recip, per channel tdc tables, dtc weights and
monotonicity, skew from the shared pulse, uart and tmr loopbacks, and a
health baseline saved into the report with `to_json` and `to_markdown`.
`tools/test_bringup.py` runs it on the model and checks every step passes.
On the model two steps are stand-ins: the scratch register is emulated by
the script, and the uart and tmr loopback drives the model's engines
directly, so on a board that step reports skipped until it is rewritten
over the host registers.

## Flow

The generated Verilog is rebuilt from the VHDL in CI and must match the
committed copy. The GDS action hardens every push with precheck. The SDC
marks the delay lines as false paths, and they and the ring oscillator are
kept from the resizer, so the cells simulated are the cells placed.

## Running it

```sh
python3 -m pytest -q tools      #model and programs
make test                       #rtl: unit, lockstep, random
RANDOM_SEEDS=200 make test      #more seeds
RANDOM_ONLY=1003 make test      #replay one
make formal
```
