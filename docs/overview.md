# Overview: a time-native spacecraft bus and metrology coprocessor

This is the short version, for a first read. Every number here comes from a
script or report in the repo, and the longer document behind each is
linked from it. No silicon exists yet; each number says whether it comes
from the cycle exact model, the RTL or the gate netlist.

## Abstract

pemu runs serial protocols as software on three small deterministic I/O
engines, like the RP2040's PIO, on 8x4 Tiny Tapeout tiles of IHP
SG13CMOS5L at 60 MHz. It adds what those engines do not have: time finer
than the clock as a value a program reads and writes. Every input edge can
be stamped to about 140 ps on one of three self calibrating delay line
TDCs, an output edge can be placed between clocks by a DTC, and deadlines
sit on a 48 bit timebase. One configuration bit runs the three engines as a
voted lockstep set. Together that makes a spacecraft bus and metrology
coprocessor: it speaks the mission buses, sees their physical layer to
about 140 ps while it speaks, and does not hide its own faults.

55 programs, median 20 words (48 written before the held out trial, 7 for it), cover UART, SPI, I2C, CAN, low speed USB,
MIL-STD-1553B, SpaceWire and a radio receiver with no ADC; six protocols
drawn at random from a sealed list run as 7 more. None of them is protocol
hardware. It is a bus and timing instrument for spacecraft, not a
radiation hard flight processor: no beam data exists for this process.

![block diagram](architecture.svg)

## Three claims

### It speaks the mission buses

A protocol is a program of at most 32 words, or 64 on a paired engine.
What makes them short is a few shared pieces, not protocol hardware: an NCO
per engine with an optional phase and rate loop to follow a sender, a line
code unit (CRC of any width and polynomial, NRZI, differential pairs, bit
stuffing) and the stamp unit. CAN, low speed USB and SpaceWire use the same
line code unit with different settings
([how a protocol becomes a program](architecture.md#how-a-protocol-becomes-a-program)).
The assembler checks cycle budgets statically: 14 programs carry 34
assertions on how many clocks a path or loop takes.

- SpaceWire: the clause 8 link layer reaches Run against an independent
  link end and sees a disconnect 783 to 933 ns after the last edge; RMAP
  matches annex A byte for byte, as host software
  ([space.md](space.md#spacewire)).
- MIL-STD-1553B: a remote terminal answers with no host in the loop, status
  5.26 to 5.46 us after the command's parity, inside the 4 to 12 us window
  ([space.md](space.md#a-remote-terminal-with-no-host-in-the-loop)).
- CAN at 1 Mbit/s, I2C as controller and target, SPI and UART run in RTL
  lockstep and are read by stock sigrok decoders; CSP 1 and 2 run over CAN
  on the host ([verification.md](verification.md#against-sigroks-decoders)).
- Six protocols drawn by a drand beacon from a list sealed before the
  draw: 6 of 6 pass on the model, a stock sigrok decoder and the RTL, with
  `src/` unchanged between draw and results
  ([heldout/results.md](../heldout/results.md)).

### It sees its physical layer to about 140 ps while it speaks

A stamp is 24.8 fixed point clocks (65 ps a unit) and the deadline register
`T` has the same format, so a program subtracts, compares and waits on
sub-clock times with the instructions it already has. The TDC result
reaches the engine four clocks after the edge. The delay lines, DTC and
Vernier trims are standard cells, characterised on the routed layout by
OpenSTA on SPEF and PSP 103.6 simulation of the extracted RC, and a ring
oscillator measures taps a clock in the field
([the time unit](architecture.md#the-time-unit)).

| Function | Number | Source |
| --- | --- | --- |
| TDC tap, routed v3.1, fast / typical / slow | 92.3 to 94.3 / 138.3 to 142.1 / 221.3 to 227.2 ps | `tools/tdc_taps.py` on `eng22e` SDF |
| TDC linearity | DNL -0.21 to +1.09 LSB, abs INL up to 2.50 LSB, 0 out of order taps | same |
| DTC unit (stage 7), routed v3.1, fast / typical / slow | 85.9 / 123.9 / 193.4 ps, under 0.07% rise/fall asymmetry in PEX | `scripts/sta_tdc_audit.sh`, `scripts/pex_sim.py` |
| Vernier trim on channel 2 and `uo[3]` (v3.2) | 48.9 / 72.6 / 116.2 ps a unit, about half a tap | same, on `eng23c` |

What the engines measure while they run the bus
([space.md](space.md), [flight_recorder.md](flight_recorder.md)):

- **SpaceWire time codes on a deadline**: the code leaves exactly 6 clocks
  after its deadline (RTL and model), and two chips agree to 37 ps rms per
  code, 72 ps worst, over 1 to 100 ns cables (model), where stock codes
  wander 7.5 to 15.7 bit periods. One hop, no LVDS transceivers: this is
  precision until transceiver asymmetry is calibrated.
- **I2C bus doctor**: the bus capacitance from the rise time on the TDC, 20
  to 400 pF within 1 pF or 1% with one reference capacitor (model); a 5 pF
  fingertip on 100 pF reads 5.07 pF; with the pull-up alone and the
  threshold guessed at 0.5 VDD it is 15.3% off when the threshold is 0.55.
  On the RTL a jammed bus is found and cleared in 4 clocks by the UM10204
  bus clear.
- **SpaceWire link margin**: data to strobe skew of 500, 1300 and 2600 ps
  reads back as 486, 1275 and 2620 ps, and the far end's disconnect
  threshold as 883 ns, inside the standard's 727 ns to 1 us (model).
- **Flight recorder**: `host/flight_recorder.py` packs these readings, the
  TMR upset count, SPI CRC rejects and the watchdog into CCSDS 133.0-B-2
  space packets, a 22 byte housekeeping record and 9 byte time stamped
  events (host software).

### It does not hide its own faults

One configuration bit turns three independent engines into a voted
lockstep set, pins voted at the pads, with a sticky fault register, an
upset count and a one frame resync. A gate level campaign injects upsets
and 300 ps pulses into the post-CTS netlist and reports what reaches a pin
([verification.md](verification.md#faults-in-the-gate-netlist)).

- v3.2, 7,200 runs: 0 of 2,093 faults in the engines reached a pin, and
  upsets reaching a pin fell from 2.94% on one engine to 0.47% in TMR mode.
  What got through was almost all unflagged, mostly host writes lost in the
  single copy SPI port, and the SPI CRC-8 does not catch it.
- v3.3 adds a count of the host's write words at 0x8007. On its netlist,
  7,200 runs: all 4 TMR upsets that reached a pin were dropped writes and
  the count shows each, so unflagged TMR upsets with the count checked are
  0.00% (0.00 to 0.37). Six pulses stay hidden (three in the pad voter, two
  in host port logic, one in shared logic), and in 592 faults in the host
  port the count misses 26 of 34 unflagged failures, writes that land at
  the wrong address.

## Four results

| Result | How it is checked |
| --- | --- |
| **Time codes to tens of picoseconds.** SpaceWire time codes leave exactly 6 clocks after a deadline and are stamped on arrival: two chips agree to 37 ps rms per code (72 ps worst) over 1 to 100 ns cables, where stock time codes wander 7.5 to 15.7 bit periods | model with two chips, programs in RTL lockstep; one hop, no LVDS transceivers ([space.md](space.md#time-codes-on-a-deadline)) |
| **A bus doctor with no extra parts.** The I2C bus capacitance from its rise time on the TDC: 20 to 400 pF within 1 pF or 1% with one reference capacitor, a 5 pF fingertip step seen, a jammed bus freed by the UM10204 clear and logged | model with an RC bus, RTL lockstep ([space.md](space.md#an-i2c-bus-doctor)) |
| **Faults it cannot hide.** In TMR mode 0 of 2,093 faults injected into the engines reached a pin, and upsets reaching a pin fall from 2.94% on one engine to 0.47%; what remains, mostly host writes lost in the single copy SPI port, is unflagged, and v3.3 adds a write count the host checks to see it | 7,200 runs on the routed gate netlist ([verification.md](verification.md#faults-in-the-gate-netlist)) |
| **Protocols nobody chose.** Six protocols drawn by a drand beacon from a list sealed before the draw: 6 of 6 pass on the model, a stock sigrok decoder and the RTL | [heldout/results.md](../heldout/results.md) |

## Checking

Everything is checked against `tools/iss.py`, a cycle exact model; the RTL
is compared with it on every clock of every test
([verification.md](verification.md)).

| Level | What | Count |
| --- | --- | --- |
| Formal | engine against a second ISA statement (k-induction), FIFOs, TMR vote and fault, write lock, debugger, SPI CRC, watchdog, write count | 88 assertions on v3.3 (`engine` 8, `engine_eq` 40, `host` 3, `top` 37), each property broken on purpose to see it fail |
| Assembler | static cycle bounds on program paths | 34 assertions in 14 programs |
| RTL lockstep | RTL compared with the model on every clock, protocol programs plus random programs | 70 cocotb tests, 32 random seeds a push in CI |
| Model | protocols against independent device models and decoders, recorded SatNOGS audio | 261 pytest tests plus 25 against sigrok, in CI |
| Held out | six drawn protocols on the model, a stock sigrok decoder and RTL lockstep | 6 of 6 pass; none run at gate level or on silicon |
| Gate level | routed v3.3 netlist (`eng24`), functional and with SDF delays | 7 pass, 65 RTL only tests skipped; SDF 1/1 |
| Layout | OpenSTA on SPEF at three corners, PSP 103.6 on extracted RC, PDNSim IR drop | `docs/verification.md` |
| Faults | single event upsets and transients in the gate netlist, TMR against one engine | 7,200 runs each on v3.1 (`eng22`), v3.2 (`eng23c`) and v3.3 (`eng24`) |

## Silicon, before silicon

v3.3 (`eng24`) is the submitted layout (`gds/`): v3.2 with the write count added,
55,323 cells at 63.41% utilisation. Its signoff: 0 Magic DRC, 0 LVS, 0
routing DRC, 0/0 antenna, Tiny Tapeout precheck passed with 0 errors, 0
hold violations at all three corners, 60 MHz met at the fast and typical
corners, and 46.96 MHz at 1.08 V and 125 C (-4.6285 ns)
([verification.md](verification.md)). Power, measured on v3.2 (`eng23c`), is 16.6 mW idle and 26.1 mW in TMR at the typical corner,
vectorless, and the worst IR drop 0.63 mV
([physical design](architecture.md#physical-design)).

## Limits

No silicon exists yet. Most of the radio, ranging and optical results run
on the model only, not the RTL or the chip, and say so in the
[claims table](../README.md#claims-and-evidence). The time code result has
no LVDS transceivers and one hop, so it is precision, not accuracy. The
held-out programs were not run at gate level. The slow corner misses 60
MHz. The FIFOs are 2 deep, only `uo[2]` has the DTC, and the SPI port,
clock, reset and pad voter are single points in TMR mode; the write count
does not see a write that lands at the wrong address. The chip makes no
radiation hardness claim: there is no public beam data for this process
([radiation](architecture.md#radiation)).
