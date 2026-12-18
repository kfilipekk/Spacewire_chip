# Overview: a time-native protocol processor

This is the short version, for a first read. Every number here comes from a
script or report in the repo, and the longer documents behind each section
are linked from it.

## Abstract

The chip runs serial protocols as software on three small deterministic I/O
engines, like the RP2040's PIO, and adds one thing those engines do not
have: time finer than the clock as a value a program reads and writes. Every
input edge can be stamped to about 140 ps on one of three self calibrating
delay line TDCs, an output edge can be placed between clocks by a DTC, and
deadlines sit on a 48 bit timebase. The three engines can also run one
program in lockstep with their pins voted at the pads. It is 8x4 Tiny
Tapeout tiles on IHP SG13CMOS5L at 60 MHz. 48 programs cover UART, SPI, I2C,
CAN, low speed USB, MIL-STD-1553B, SpaceWire and a radio receiver with no
ADC; none of them is hardware.

## What is new

1. **Time as an operand.** A stamp is 24.8 fixed point clocks (65 ps a
   unit) and the deadline register `T` has the same format, so a program
   subtracts, compares and waits on sub-clock times with the instructions it
   already has. The TDC result reaches the engine four clocks after the
   edge. Nearby designs (TI HRCAP, NXP FlexIO, RP2350 PIO) have either fine
   time or programmability, not both on one engine
   ([related work](architecture.md#related-work), [benchmarks](benchmarks.md)).
2. **Standard cell metrology that calibrates itself.** The delay lines,
   DTC and Vernier trims are kept standard cells, characterised on the routed
   layout by OpenSTA on SPEF and by transistor level PSP 103.6 simulation of
   the extracted RC. A ring oscillator on chip measures taps a clock in the
   field, and a test pulse into all three channels gives their skew
   ([the time unit](architecture.md#the-time-unit)).
3. **Fault tolerance as a mode.** One configuration bit turns three
   independent engines into a voted lockstep set with a sticky fault
   register, an upset count and a one-frame resync. A gate level fault
   injection campaign on the post-CTS netlist measures what reaches the pads
   ([fault tolerance](architecture.md#fault-tolerance),
   [radiation analysis](rha_fmeca.md)).
4. **A model that is the specification.** `tools/iss.py` is cycle exact.
   The RTL is checked against it on every clock of every test, the engine
   is proved equivalent to a second statement of the ISA by k-induction, and
   the same model runs the [browser playground](../web/) and real recorded
   satellite passes.

![block diagram](architecture.svg)

## Flexibility

A protocol is a program of at most 32 words, or 64 on a paired engine. The
48 programs in `programs/` have a median of 19 words. What makes them short
is a few shared pieces, not protocol hardware: an NCO per engine with an
optional phase and rate loop to follow a sender, a line code unit (CRC of
any width and polynomial, NRZI, differential pairs, bit stuffing), and the
stamp unit. CAN, low speed USB and SpaceWire use the same line code unit
with different settings ([how a protocol becomes a program](architecture.md#how-a-protocol-becomes-a-program)).

The assembler proves cycle budgets: `.expect_cycles`, `.max_loop` and
`.loop_cycles` state how many clocks a path or loop takes, and the
assembler checks every path statically. 14 programs carry 34 such
assertions.

The playground (`web/`) has a Manchester encoder that is not one of the
chip's programs: eight instructions, written for it, decoded by its setup.

## Time

| Function | Number | Source |
| --- | --- | --- |
| TDC tap, routed v3.1, fast / typical / slow | 92.3 to 94.3 / 138.3 to 142.1 / 221.3 to 227.2 ps | `tools/tdc_taps.py` on `eng22e` SDF |
| TDC linearity | DNL -0.21 to +1.09 LSB, abs INL up to 2.50 LSB, 0 out of order taps | same |
| DTC unit (stage 7), routed v3.1, fast / typical / slow | 85.9 / 123.9 / 193.4 ps, under 0.07% rise/fall asymmetry in PEX | `scripts/sta_tdc_audit.sh`, `scripts/pex_sim.py` |
| Vernier trim on channel 2 and `uo[3]` (v3.2) | 48.9 / 72.6 / 116.2 ps a unit, about half a tap | same, on `eng23c` |
| Stamp to engine | 4 clocks | `docs/isa.md` |

The programs that lean on this are the time ones: a GPS disciplined
oscillator loop that runs with no host traffic once locked, a PPS placed
through the DTC, PN code ranging and sub-clock optical PPM
([space applications](space.md)). Most of those are checked on the model;
the GPSDO loop and the DTC fraction also run in RTL lockstep.

## Checking

| Level | What | Count |
| --- | --- | --- |
| Formal | engine against a second ISA statement (k-induction), FIFOs, TMR vote and fault, write lock, debugger, SPI CRC and watchdog | 86 assertions; the v3.2 ones mutation checked (5 of 5 caught) |
| Assembler | static cycle bounds on program paths | 34 assertions in 14 programs |
| RTL lockstep | RTL compared with the model on every clock, protocol programs plus random programs | 70 cocotb tests, 32 random seeds a push in CI |
| Model | protocols against independent device models and decoders, recorded SatNOGS audio | 261 pytest tests plus 25 against sigrok, in CI |
| Gate level | post-route netlist, functional and with SDF delays | 5 + 1 tests on `eng23c` |
| Layout | OpenSTA on SPEF at three corners, PSP 103.6 on extracted RC, PDNSim IR drop | `docs/verification.md` |
| Faults | single event upsets and transients in the gate netlist, TMR against one engine | 7,200 runs each on v3.1 (`eng22`) and v3.2 (`eng23c`) |

On v3.2, TMR mode cut upsets reaching the pads from 2.94% of runs on one
engine to 0.47%, and 0 of 2,093 faults in the engines got through. What
still gets through is almost all unflagged: host writes lost in the single
copy SPI port, and pulses in the voter gates. That rate has not changed
since v2, and the SPI CRC-8 does not catch it; a voted host port or a count
of completed frames the host can read back would
([verification](verification.md#faults-in-the-gate-netlist)).

## Silicon, before silicon

The current candidate layout is `eng23c` (v3.2), with `eng22e` (v3.1) as
the fallback. Physical signoff on `eng23c`: 0 DRC, 0 LVS, 0 antenna, Tiny Tapeout
precheck passed, 0 hold violations at all three corners, 60 MHz met at the typical and fast corners; at 1.08 V and 125 C it closes at 47.1 MHz. 63.4% of the
core is used, 16.6 mW idle and 26.1 mW in TMR at the typical corner, worst
IR drop 0.63 mV ([physical design](architecture.md#physical-design)).

## Limits

No silicon exists yet. Most of the radio, ranging and optical results run
on the model only, not the RTL or the chip, and say so in the
[claims table](../README.md#claims-and-evidence). The slow corner misses 60
MHz. The FIFOs are 2 deep, only `uo[2]` has the DTC, and the SPI port, clock
and reset are single points of failure in TMR mode. The chip makes no
radiation hardness claim: there is no public beam data for this process
([radiation](architecture.md#radiation)).
