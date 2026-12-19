# pemu: submission write-up

pemu is a time-native spacecraft bus and metrology coprocessor. Three small
engines run serial protocols as software, and they do three things at once
that no programmable I/O part we found does ([benchmarks.md](benchmarks.md)):

- **speak the mission buses**, as programs: SpaceWire with RMAP and time
  codes, a MIL-STD-1553B remote terminal, CAN with CSP, I2C at both ends,
  SPI and UART, and protocols nobody chose (six drawn at random, all pass);
- **see their physical layer to about 140 ps while they speak**: three self
  calibrating TDCs and a DTC are operands of the instruction set, so a
  program measures the bus it is driving;
- **not hide their own faults**: one bit turns the engines into a voted
  lockstep set, and a gate level fault campaign reports what still gets
  through, and from where.

It is a bus and timing instrument for spacecraft, not a radiation hard
flight processor: no beam data exists for this process yet.

This write-up follows the judging criteria in order. Every number is copied
from a document or test in this repo, and the source is given next to it.
No silicon exists yet; each result says whether it comes from the RTL, the
cycle exact model, the gate netlist or recorded data.

## Four results

| Result | How it is checked |
| --- | --- |
| **Time codes to tens of picoseconds.** SpaceWire time codes leave exactly 6 clocks after a deadline and are stamped on arrival: two chips agree to 37 ps rms per code (72 ps worst) over 1 to 100 ns cables, where stock time codes wander 7.5 to 15.7 bit periods | model with two chips, programs in RTL lockstep; one hop, no LVDS transceivers ([space.md](space.md#time-codes-on-a-deadline)) |
| **A bus doctor with no extra parts.** The I2C bus capacitance from its rise time on the TDC: 20 to 400 pF within 1 pF or 1% with one reference capacitor, a 5 pF fingertip step seen, a jammed bus freed by the UM10204 clear and logged | model with an RC bus, RTL lockstep ([space.md](space.md#an-i2c-bus-doctor)) |
| **Faults it cannot hide.** In TMR mode 0 of 2,093 faults injected into the engines reached a pin, and upsets reaching a pin fall from 2.94% on one engine to 0.47%; what remains, mostly host writes lost in the single copy SPI port, is unflagged, and v3.3 adds a write count the host checks to see it | 7,200 runs on the routed gate netlist ([verification.md](verification.md#faults-in-the-gate-netlist)) |
| **Protocols nobody chose.** Six protocols drawn by a drand beacon from a list sealed before the draw: 6 of 6 pass on the model, a stock sigrok decoder and the RTL | [heldout/results.md](../heldout/results.md) |

On v3.3, the submitted layout, the write count shows every one of the
four TMR upsets that reached a pin, so with the count checked no TMR upset
went unflagged in 1,022 runs (0.00%, 0.00 to 0.37); pulses in the pad voter
and host port logic still do (4.3).

The chip: 8x4 Tiny Tapeout tiles on IHP SG13CMOS5L at 60 MHz, three engines
of 32 instruction words (64 when two pair), 48 protocol programs written
before the held-out trial and 7 more for it, none of them protocol
hardware. v3.3 is v3.2 with one register added: a count of the write words
the host SPI port took, read at 0x8007 ([isa.md](isa.md)).

Further reading: [overview.md](overview.md) (a few pages), the claims table in
[README.md](../README.md#claims-and-evidence), [isa.md](isa.md),
[architecture.md](architecture.md), [verification.md](verification.md),
[space.md](space.md), [flight_recorder.md](flight_recorder.md),
[rha_fmeca.md](rha_fmeca.md), [benchmarks.md](benchmarks.md).

## 1. Flexibility

### 1.1 How a protocol becomes a program

An engine is a PIO style processor: 32 instruction words of program, two 32
bit shift registers with counts, two scratch registers, a 2 deep FIFO each
way to the host, and every instruction takes 1 + delay clocks
([architecture.md](architecture.md#the-engine)). With `pair` set, an engine
runs words 32 to 63 from the next engine's bank, so a long program gets 64
words and the lender stays stopped ([isa.md](isa.md#engines-and-memory)).
Because only a wait, a blocking push or pull, or an IRQ wait holds the PC, a
run is the same clock for clock every time.

What makes programs short is four pieces every engine has, none of them
tied to a protocol ([overview.md](overview.md)):

- an NCO with an optional phase and rate loop, so a receiver follows a
  sender's edges. P = 2 and I = 8 lock to a sender 3% off at 20 clocks a
  bit ([architecture.md](architecture.md#the-engine)).
- a line code unit in the shift path: a CRC of any width up to 32 and any
  polynomial, NRZI, a differential pair and bit stuffing.
- a stamp unit that times an edge on any pin to the clock, or on a TDC
  channel to 1/256 of a clock (65 ps at 60 MHz).
- a deadline register `T` in the same 24.8 fixed point format as a stamp,
  so a program subtracts, compares and waits on sub-clock times with the
  instructions it already has ([isa.md](isa.md#time)).

CAN, low speed USB and SpaceWire use the same line code unit with different
settings. This is the inner loop of `programs/can_tx.pasm` (30 words). The
line code unit puts each bit on the pin, into the CRC-15 and into the run
count, and sets `F` when a stuff bit is due
([architecture.md](architecture.md#how-a-protocol-becomes-a-program)):

```
bit:
    pull ifempty
    wait tick
    out pins, 1
    jmp f, stuff
next:
    jmp x--, bit
```

The same unit with NRZI, a differential pair, stuffing after six ones and a
CRC-16 polynomial is what `usb_ls_tx.pasm` uses. The 55 programs (48 written
before the held-out trial, 7 for it) have a median of 20 words
([overview.md](overview.md)).

The assembler checks timing statically. `.expect_cycles`, `.max_loop` and
`.loop_cycles` state how many clocks a path or a loop takes, and
`tools/pasm.py` checks every path; 14 programs carry 34 such assertions
([overview.md](overview.md), [isa.md](isa.md#assembler-directives)).
Protocol layers above the wire run on the host: RMAP, CSP over CAN, the
SpaceWire credit, AX.25 frames and the flight recorder (`host/rmap.py`,
`host/csp.py`, `host/spw_link.py`, `host/ax25.py`,
`host/flight_recorder.py`).

### 1.2 Writing one yourself: the playground

`web/` is a browser playground. A visitor edits a program and the Python
that drives it, runs it on `tools/iss.py` (the model the RTL is checked
against, clock for clock) and sees the pins ([README.md](../README.md#try-it-in-a-browser)).
It ships with SpaceWire, MIL-STD-1553B, CAN, UART, SPI, I2C in both roles,
TDC time stamps and a Manchester encoder that is not one of the chip's
programs, written for the playground in eight instructions
(`web/examples/manchester.pasm`):

```
.wrap_target
    pull block
    set x, 7
bit:
    out y, 1
    wait tick
    mov pins, ~y            ; first half, not the bit
    wait tick
    mov pins, y             ; second half, the bit
    jmp x--, bit
.wrap
```

The `playground` workflow builds it on every push and publishes it to
GitHub Pages; to run it locally, `python3 web/build.py` and serve `_site/`
over HTTP. `tools/test_playground.py` runs every example in CI.

### 1.3 Six protocols nobody chose

Picking the test protocols ourselves would prove little, so six were drawn
at random from a list fixed before the randomness existed
([heldout/README.md](../heldout/README.md)). Other entries in this
competition ran the same kind of trial before this one (MarcosAsh, Nuntius,
escapement and Chronium), so the method is not offered as a contribution;
it is here as evidence for the first criterion.

- `heldout/candidates.txt` lists 24 protocols this repo had no program for
  when it was committed, each with the independent checker it is judged by,
  a sigrok decoder where one exists. Its sha256 is
  `73f4c88452d7eebb145dd45582617fe93b0722c94ef2288ed2b673a514480bd1`.
- The draw is drand quicknet round 34939012, published at
  2026-12-18T19:00:00Z, after that commit was pushed.
- `tools/heldout.py` checks the list's hash, fetches the round from two
  relays and picks six without replacement, each pick `sha256(randomness ||
  i)` modulo what is left. Anyone can run it and get the same six
  ([heldout/draw.md](../heldout/draw.md)).
- Each result is reported whatever it is, with what the program does not
  do.

All six drawn protocols have a sigrok decoder, so each is judged by a
decoder written by someone else, and each sigrok check has a broken case
(a flipped bit in the trace or a changed program word) that sigrok must
then read differently ([heldout/results.md](../heldout/results.md)).

| Drawn | Program: words, engines | sigrok decoder read | Model | RTL lockstep | What it does not do |
| --- | --- | --- | --- | --- | --- |
| PS/2 device | `ps2_device`: 64, a pair | `ps2`: 1c a5 00 ff, parity ok | 11 pass, 10 to 16.7 kHz, host inhibit and a mid frame abort with the byte resent | pass, 56,000 clocks | no host to device commands; one extra idle clock after each byte |
| I2S transmit | `i2s_tx`: 27, one | `i2s`: every sample at 48, 192 and 312.5 kHz frames | 5 pass | 2 pass, live SPI streaming | 16 bit stereo only; controller only |
| Miller transmit | `miller_tx`: 30, one | `miller`: every bit string, 1 to 64 bits | 5 pass, up to 3.75 Mbaud | 2 pass | transmit only; standard Miller, not ISO 14443 modified Miller |
| HDMI CEC | `cec`: 38, a pair | `cec`: `14:36`, header and data acked | 3 pass, a follower that acks and one that does not | pass, 9,360 clocks | initiator only, the follower is a model; no arbitration or retries; run on a slowed model clock |
| DCF77 transmit | `dcf77_tx`: 23, one | `dcf77`: a whole minute, all fields and parities | pass, on a clock scaled to 1 ms, plus the 60 MHz NCO setting checked | pass, 4 scaled seconds | the trace is scaled, not 60 MHz real time |
| USB low speed device | `usb_ls_dev_rx` 31 + `usb_ls_dev_tx` 57, all three | `usb_packet`: SETUP, DATA0, ACK, IN, DATA1, ACK, status stage | 11 pass; turnaround 127 clocks (3.17 bit times) | 2 pass, host over the real SPI port | the host builds every reply; no CRC check inside the turnaround; one descriptor, no full enumeration |

Summary: 6 of 6 pass on the model, on a stock sigrok decoder and in RTL
lockstep. None was run on the gate netlist (the tests skip at gate level)
and none on silicon. Four fit one 32 word bank; PS/2 and CEC need a pair;
the USB device uses all three engines, with the host building its replies
and the chip timing them and sending NAK when none is queued. Each
`heldout/results_<protocol>.md` gives the test commands, rates and limits
in full.

The hardware did not change for the trial: `git diff d7ba907 9e64ca4 --
src/ info.yaml`, from the draw commit to the results commit, is empty.
v3.3 was made after the results; its source differs from the trial's only
in the write count register, the revision number (0x0330) and one
capability bit (`src/vhdl/pemu_core.vhdl`, `src/vhdl/pemu_pkg.vhdl`).

## 2. Protocols demonstrated

Evidence levels, from the [claims table](../README.md#claims-and-evidence)
and [verification.md](verification.md): **LOCKSTEP**, the RTL against the
cycle exact model on every clock (`make test`); **sigrok**, the model's pin
trace decoded by stock `sigrok-cli` 0.7.2 decoders with a broken control
case for each family, 25 cases in CI ([verification.md](verification.md#against-sigroks-decoders));
**MODEL**, the cycle exact model only; **REAL-DATA**, recorded SatNOGS
satellite audio through a comparator model and the chip model.

| Group | Protocols (programs) | Evidence | A result |
| --- | --- | --- | --- |
| Core serial | UART tx and rx (`uart_tx`, `uart_rx`) | LOCKSTEP, sigrok | sigrok reads the bytes, rx from a 2% fast sender |
| | SPI controller and target, mode 0 (`spi_ctrl`, `spi_target`) | LOCKSTEP, sigrok | target at sck 6 clocks low, 5 MHz |
| | I2C controller and target (`i2c`, `i2c_target`, 64 words paired) | LOCKSTEP, sigrok | sigrok decodes engine to engine: write, read, repeated start, NACK |
| | 1-Wire, WS2812, NEC IR (`onewire`, `ws2812`, `nec_rx`) | LOCKSTEP, sigrok | 1-Wire reset, presence, Skip ROM, a read byte |
| | Low speed USB tx and rx (`usb_ls_tx`, `usb_ls_rx`) | LOCKSTEP, sigrok (tx) | NRZI, stuffing and CRC-16 in the line code unit; sigrok checks the CRC-16 itself |
| Held out (drawn) | PS/2 device, I2S tx, Miller tx, HDMI CEC initiator, DCF77 tx, USB low speed device (1.3) | LOCKSTEP, sigrok | 6 of 6 pass; USB device turnaround 127 clocks, inside 2 to 7.5 bit times |
| Flight avionics | CAN tx and rx (`can_tx`, `can_rx`) | LOCKSTEP, sigrok | 1 Mbit/s; CRC-15 pinned to the reveng check value 0x059E |
| | CSP 1 and 2 over CAN (`host/csp.py`) | MODEL | against libcsp v2.0 field layouts and a separate CAN node; 40 bytes and a CRC32 in 6 frames each way, far node 0.4% slow |
| | MIL-STD-1553B words (`m1553_tx`, `m1553_rx`) | LOCKSTEP | both syncs, parity, a sender 1.5% slow to 1% fast |
| | 1553B remote terminal, no host in the loop (`m1553_rt`, 60 words paired) | LOCKSTEP, MODEL | status 5.26 to 5.46 us after the command's parity, inside the 4 to 12 us window |
| | SpaceWire characters (`spw_tx`, `spw_rx`), skew meter (`ds_skew`) | LOCKSTEP | rx at 4 clocks a bit (15 Mbit/s); a 1.3 ns strobe delay found to a tap |
| | SpaceWire link layer, ECSS-E-ST-50-12C clause 8 (`spw_link`, `spw_ltx`) | LOCKSTEP, MODEL | reaches Run against an independent link end; disconnect seen 783 to 933 ns after the last edge |
| | RMAP, ECSS-E-ST-50-52C (`host/rmap.py`) | MODEL | annex A CRC table and commands and replies byte for byte; 32 byte verified write in 82 us over the link |
| | SpaceWire time codes on a deadline (`spw_tc`, `spw_tx_yield`, `spw_tc_stamp`) | LOCKSTEP, MODEL | the code leaves 6 clocks after its deadline on the RTL and the model |
| | SpaceWire link margin and skew schmoo (`host/spw_margin.py`, `spw_tx_at`) | MODEL | 500, 1300 and 2600 ps of skew read back within a tap; schmoo finds a receiver's setup and hold window to within 58 ps |
| | I2C bus doctor (`i2c_doctor`) | LOCKSTEP, MODEL | bus capacitance 20 to 400 pF within 1 pF or 1% on the model; a jammed bus cleared in 4 clocks on the RTL |
| | Flight recorder (`host/flight_recorder.py`) | MODEL | the measurements above as CCSDS 133.0-B-2 space packets, housekeeping and time stamped events |
| Time | GPS PPS stamp, PPS out through the DTC (`pps_stamp`, `pps_out`) | LOCKSTEP (`pps_stamp`, DTC codes), MODEL | slave PPS 27, 77, 49 ps rms against the master at fast, typical, slow (MODEL) |
| | Fractional-N clock (`frac_clock`) | LOCKSTEP, MODEL | RTL edges within 2 ps of the model's; 59 ps rms against 4.8 ns on the clock grid |
| | Autonomous VCXO GPSDO (`auto_gpsdo`, 30 words) | LOCKSTEP, MODEL | -22 to -31 ppb mean frequency error from +20 ppm open loop, zero host traffic in lock |
| | Sub-ns PLL (`subns_pll`) | MODEL | 60.0, 77.7, 91.9 ps rms at fast, typical, slow |
| | Two way time transfer, cable meter (`tt_ping`, `tt_echo`) | LOCKSTEP (`tt_ping` cable meter), MODEL | offset and delay within 75 ps single shot over 5 to 105 ns paths |
| Zero-ADC radio | Doppler counter, interferometer phase (`freq_count`, `aoa_phase`) | LOCKSTEP, MODEL, REAL-DATA | CUTE-1 Doppler residual within 3.6 Hz from a SatNOGS recording |
| | Bell 202 AFSK and AX.25 (`afsk_demod`, `ax25_rx`) | LOCKSTEP, REAL-DATA | ISS APRS: 7 of 7 bursts decode with a good FCS |
| | BPSK, optical PPM, PN ranging, 1-bit correlator (`bpsk_rx`, `optical_ppm`, `pn_range`, `correlator`) | MODEL | PN ranging 0.44 cm two way rms at 1 ns jitter |
| Other | Muon coincidence ToT (`muon_tot`, `muon_tot_short`) | LOCKSTEP, MODEL | 40 of 40 dark counts rejected |
| | TMR thruster pulse driver (`thruster_pwm`), ring oscillator TRNG (`host/trng.py`) | MODEL | 113.8 ps rms pulse width over 50 to 500 ns |

Numbers in the last column are from the [README claims table](../README.md#claims-and-evidence),
the [programs tables](../README.md#programs), [space.md](space.md),
[flight_recorder.md](flight_recorder.md) and
[heldout/results.md](../heldout/results.md). The RTL test names behind
LOCKSTEP are in `test/test_lockstep.py`, `test/test_spwtime.py`,
`test/test_i2cdoc.py`, `test/test_v31.py`, `test/test_v32.py` and
`test/test_heldout_*.py`.

Against the brief: UART, SPI and I2C run in both roles where the bus has
two, and low speed USB runs as host packets and as a device answering a
host, with the line coding and CRC done by the chip. There is no 10 Mbit
Ethernet program. The three engines run concurrently:
`one_pass_three_engines` runs a PPS stamp, a Doppler counter and an
interferometer together on the RTL, with the host draining all three FIFOs
over SPI ([space.md](space.md#one-pass-all-at-once)). sigrok has no decoder
for MIL-STD-1553B, SpaceWire, AX.25 over AFSK, BPSK, optical PPM or PN
ranging; those are checked only by decoders and link ends in the repo
(`tools/spw_ref.py`, `tools/can_ref.py`, a 1553 encoder and decoder), which
share no code with the programs ([verification.md](verification.md#against-sigroks-decoders)).

## 3. What the architecture makes possible

Nearby designs have fine time or programmability, not both on one engine.
RP2350 PIO times pins to one system clock, 6.67 ns at 150 MHz; TI's HRCAP
captures to 300 ps but is a fixed function timer
([benchmarks.md](benchmarks.md#against-other-parts)). Each idea here is
established; the combination is what is new.

### 3.1 Contributions

What we claim, worded to what a prior art search found and did not find.
"Not found" means searched for and not found, not that it does not exist.

1. **Sub-clock SpaceWire time codes.** Standard codes sent a fixed 6 clocks
   after a programmed deadline and stamped on arrival below the clock
   period: 37 ps rms two way offset on the model (one symmetric hop) against
   7.5 to 15.7 bit periods for link layer codes. SpW-TDP's published floor
   is one local clock period. This is precision: we claim precision only
   until the transceiver asymmetry is calibrated, and make no accuracy
   claim before then.
2. **Sub-clock time as an instruction operand plus run time switchable
   three way lockstep, on the same programmable I/O engines, voted at the
   pads.** Not found in PIO, PRU, FlexIO, N2HET, xcore, GR716B or HMR.
3. **A gate level SEU result with its residual reported.** 0 of 2,093
   engine faults reach a pin in lockstep mode (v3.2); the remaining 0.47%
   (0.20 to 1.11%) is unflagged and in the single copy host port, and CRC-8
   does not close it. On v3.3 the write count shows the dropped writes, not
   the writes that land at the wrong address (4.3).
4. **In situ I2C bus capacitance on the bus pins with a 140 ps TDC and no
   comparators.** Within 1 pF or 1% over 20 to 400 pF with one reference
   capacitor (model); I4C, the closest work, needs two comparators and
   resolves 40 ns.
5. **In flight SpaceWire physical layer margin from the flight
   interface.** D/S skew within a tap and the far end's disconnect
   threshold, today work for ground test equipment.

Not claimed: the held-out trial (1.3); the two way exchange and the CCSDS
CUC and CDS formatting behind result 1, which are standard; and CAN sender
fingerprinting by propagation time, which is published, so there is no
program for it.

### 3.2 Results that follow from it

| What | Number | Compared with | Evidence | Source |
| --- | --- | --- | --- | --- |
| A sub-nanosecond PLL as a 29 word program on engine 0, no host traffic in the loop | 77.7 ps rms about the mean at the typical corner (60.0 fast, 91.9 slow) | 4,884 ps rms, the clock grid, with the DTC's auto code off | MODEL | [space.md](space.md#an-on-chip-sub-nanosecond-pll) |
| SpaceWire time codes sent on a deadline instead of after the current character | code leaves 6 clocks after its deadline; two way offset 37 ps rms (72 ps worst), 84 ps rms with 100 ps rms on every edge | stock codes through the link layer wander 7.5 and 15.7 bit periods (idle, packet queued) | LOCKSTEP (6 clocks), MODEL (offset) | [space.md](space.md#time-codes-on-a-deadline) |
| Fault tolerance as a mode on the same engines | 0 of 2,093 engine faults reached the pads; upsets reaching a pin 0.47% | 2.94% on one engine, same netlist and workload | GL-SEU, 7,200 runs | [verification.md](verification.md#faults-in-the-gate-netlist) |
| I2C bus capacitance from rise times on the TDC, no comparators | 20 to 400 pF within 1 pF or 1% with a reference capacitor; a fingertip, +5 pF on 100 pF, reads 5.07 pF | the pull-up alone with the threshold guessed at 0.5 VDD: +15.3% off when it is 0.55 | MODEL; bus clear and stretch on the RTL | [space.md](space.md#an-i2c-bus-doctor) |

**Time as an operand.** A TDC stamp reaches the engine four clocks after
the edge ([isa.md](isa.md#time)). Each channel is a 192 tap delay line of
two `buf_1` cells a tap, characterised on the routed layout by OpenSTA on
SPEF and by PSP 103.6 transistor simulation of the extracted RC, and
calibrated on chip by a ring oscillator that counts taps a clock in the
field ([architecture.md](architecture.md#the-time-unit)). The DTC on
`uo[2]` is 8 bits of four inverter units, 21.93, 31.65 and 49.42 ns full
span at fast, typical and slow in OpenSTA, with at most 0.07% rise and
fall asymmetry in PEX ([README.md](../README.md#claims-and-evidence)).
With its auto code on, an edge after `wait time` lands at the deadline's
fraction of a clock. That is what lets the PLL above, the GPSDO and the
time code master run as programs.

**Time codes on a deadline.** In the SpaceWire standard a time code waits
for the character going out to finish, so each hop adds up to a character
of jitter. Here `spw_tx_yield` checks a tick pin once a word, the data
engine stops at its next word boundary, and `spw_tc` on another engine
spreads one NULL over the time left so the code's ESC goes out a fixed 6
clocks after its deadline. The far end stamps the code's first edge on a
TDC. Two way offsets over 20 cables of 1 to 100 ns at random phases, single
codes, no averaging, are the 37 ps rms above ([space.md](space.md#time-codes-on-a-deadline)).
The wire is a delay and gaussian jitter on the model, with no LVDS
transceivers, so the number is the spread over a symmetric path. Two way
transfer cancels the path only when both directions match, and real LVDS
drivers and receivers do not; until that asymmetry is measured and
calibrated on boards, 37 ps is a precision figure only.

**Bus instruments from the same programs.** The engines that speak a bus
also measure it. `i2c_doctor` (32 words) holds an I2C line low, lets go and
stamps the pad crossing its threshold, so the bus capacitance comes from
the rise; it also runs the UM10204 bus clear and logs lockups, stretches,
NACKs and capacitance steps on the 48 bit timebase
([space.md](space.md#an-i2c-bus-doctor)). `host/spw_margin.py` returns a
SpaceWire link's skew, disconnect threshold and rate as one telemetry
record: 500, 1300 and 2600 ps of injected skew come back as 486, 1275 and
2620 ps, and the reference link end's disconnect reads 883 ns, inside the
standard's 727 ns to 1 us ([space.md](space.md#link-margin-in-flight)).
`host/flight_recorder.py` packs these readings, the TMR upset count, SPI
CRC rejects and the watchdog into CCSDS 133.0-B-2 space packets: a 22 byte
housekeeping record and 9 byte events with severity and chip time
([flight_recorder.md](flight_recorder.md)). The 1553B remote terminal
answers without the host, and the GPSDO runs with zero host traffic in
lock.

**What it is not.** There is no public beam data for SG13CMOS5L, and the
chip makes no radiation hardness claim ([architecture.md](architecture.md#radiation)).
Flight SpaceWire and 1553 parts such as GR712RC are radiation hard by cell
library with fixed IP cores ([benchmarks.md](benchmarks.md)). pemu is a
programmable bus and timing instrument and a candidate for a low Earth orbit
demonstration, and [rha_fmeca.md](rha_fmeca.md) sets out what a beam test
would have to show.

## 4. Design and verification approach

### 4.1 One reference

Everything is checked against `tools/iss.py`, a cycle exact Python model of
everything a program can see: the engines, the pins and their synchroniser,
the FIFOs, the line code unit, the NCO loop and the time unit's delay
lines ([verification.md](verification.md)). The engine RTL is a line for
line copy of it, one process for the next state and one to register it.
The work then splits in two: show the model is right against the outside
world, and show the RTL can never quietly disagree with the model.

- **Model against the outside world.** Programs run against device models
  and link ends that share no code with them, against standards' test
  vectors (CRC-16/USB, CRC-5/USB, CRC-15/CAN check values, RMAP annex A,
  libcsp v2.0 layouts), against sigrok's decoders, and against recorded
  satellite audio.
- **RTL against the model, every clock.** `test/lockstep.py` loads the RTL
  over its SPI port as a host would and compares every engine's whole state
  record, the synchronised pins, the pin outputs and directions and the
  IRQ flags on every clock. A mismatch stops the test at the clock and
  register where it happened. TDC stamps are compared exactly too, because
  the model knows the simulated delay line's taps.
- **Random programs.** `test/test_random.py` fills every bank with random
  legal words, random configurations and random input waveforms and runs
  them in lockstep, 32 new seeds a push in CI. It found a 6 bit shift count
  wrapping at 32 + 32, the NCO and stamp unit running before an engine was
  started, and a paired engine's bank read racing the engine below it.
- **Formal.** SymbiYosys proves properties written into the RTL by
  k-induction. `formal/engine_eq.sby` holds the engine to a second
  statement of the ISA written from the model, not the RTL, from any state
  at all. A proof is trusted only once it fails on a deliberate bug, and
  the Makefile fails any proof whose model ends up with no assertions.

### 4.2 Counts

Counts are for v3.3 where it has its own run, otherwise for v3.2 and
marked.

| Level | What | Count | Source |
| --- | --- | --- | --- |
| Formal | engine against a second ISA statement, FIFOs, TMR vote and fault, write lock, debugger, SPI CRC, watchdog, write count | v3.3: 88 assertions (`engine` 8, `engine_eq` 40, `host` 3, `top` 37); each property broken on purpose, the v3.2 ones 5 of 5 caught and the two new write count properties mutation checked | [verification.md](verification.md#v32-additions), `make formal` |
| Assembler | static cycle bounds on program paths | 34 assertions in 14 programs | [overview.md](overview.md) |
| RTL lockstep | RTL compared with the model every clock, protocol programs plus random programs | 70 cocotb tests, 32 random seeds a push; 9 more for the held-out protocols | [README.md](../README.md#claims-and-evidence), [heldout/results.md](../heldout/results.md) |
| Model | protocols against independent device models, decoders and recorded audio | 261 pytest tests plus 25 against sigrok, in CI | [verification.md](verification.md#running-it) |
| Outside decoder | sigrok-cli 0.7.2 on the model's pin trace, with a broken control per family | 25 cases in CI, plus the six held-out decoders; no program disagreed on content | [verification.md](verification.md#against-sigroks-decoders) |
| Gate level | routed v3.3 netlist (`eng24`), functional and with SDF delays | 7 pass, the 65 RTL only tests skipped; SDF 1/1 | `eng24` build archive (gate level and SDF logs) |
| Layout | OpenSTA on SPEF at three corners, PSP 103.6 on extracted RC, PDNSim IR drop (v3.1 and v3.2 layouts) | TDC line 0.9 to 1.7% between PEX and OpenSTA; worst IR drop 0.63 mV (v3.2) | [verification.md](verification.md#post-layout-rc-pex-ngspice--psp-1036) |
| Faults | single upsets and 300 ps transients in the post-CTS gate netlist | 7,200 runs each on v3.1 (`eng22`), v3.2 (`eng23c`) and v3.3 (`eng24`); every control clean | [verification.md](verification.md#faults-in-the-gate-netlist) |
| Equivalence | RTL against the routed netlist | (pending: RTL-to-netlist equivalence numbers) | |
| Precheck | Tiny Tapeout precheck on the v3.3 GDS | passed, 0 errors | `eng24` build archive (precheck log) |

### 4.3 The fault campaign

`tools/seu_campaign.py` injects into the post-CTS gate netlist, with
behavioural cell models checked against the PDK's. One fault a run, on a
cell picked uniformly at random, at a random time while `uart_tx` sends
four bytes, two pushed over SPI while it runs: a bit flip (`seu`), a 300 ps
pulse (`set`) or a pulse across a clock edge (`set_edge`). Each run is
compared with an undisturbed one on every output for 760 clocks. A run is
unflagged when an output is wrong, the TMR fault flag never rose and the
host port still answers. v3.2 (`eng23c`, 55,205 cells, 7,200 runs, 74
controls), Wilson 95% intervals
([verification.md](verification.md#faults-in-the-gate-netlist)):

| Mode | Fault | Runs | Wrong | Unflagged |
| --- | --- | --- | --- | --- |
| TMR | seu | 1054 | 0.47% (0.20 to 1.11) | 0.47% (0.20 to 1.11) |
| one engine | seu | 1088 | 2.94% (2.09 to 4.12) | 2.94% (2.09 to 4.12) |
| TMR | set | 814 | 0.00% (0.00 to 0.47) | 0.00% (0.00 to 0.47) |
| one engine | set | 942 | 0.32% (0.11 to 0.93) | 0.32% (0.11 to 0.93) |
| TMR | set_edge | 2059 | 0.34% (0.16 to 0.70) | 0.29% (0.13 to 0.63) |
| one engine | set_edge | 1169 | 1.63% (1.04 to 2.52) | 1.63% (1.04 to 2.52) |

![every fault injected in TMR mode at its cell's place on the die; red ones reached a pin](seu_map_tmr.svg)

Every fault injected in TMR mode, at its cell's place on the routed die
(`tools/plot_seu_map.py`). The engines are spread over the whole die,
unfenced, and none of the red dots, the faults that reached a pin, is in
one.

What escapes. TMR masks and flags faults where there are three copies. It
neither masks nor flags the single copy logic, and almost every TMR failure
left is unflagged. In v3.2 the 12 TMR failures are the host SPI port 8 (7
lost writes, 1 wrong data), voter gates 3 and the reset tree 1. The
unflagged TMR upset rate did not move between v2, v3.1 and v3.2 within the
intervals (0.55%, 0.50%, 0.47%). A paired run of 592 faults in the host
port alone, with the SPI CRC-8 off and then on, gave 7.09% and 7.60%
unflagged: CRC turns corrupted contents into flagged errors but cannot see
a frame that ends early or late
([verification.md](verification.md#faults-in-the-gate-netlist)).

**v3.3: the write count.** The host port counts every write word it takes
(0x8007, `write_checked` in `host/pemu.py`), so a host that reads it before
and after a batch sees a write that went missing. The same campaign on the
v3.3 netlist (`eng24`, 55,323 cells, 7,200 runs, 78 controls clean), with
the testbench host reading the count after every run
([verification.md](verification.md#faults-in-the-gate-netlist)):

| Mode | Fault | Runs | Wrong | Unflagged | Unflagged with the count checked |
| --- | --- | --- | --- | --- | --- |
| TMR | seu | 1022 | 0.39% (0.15 to 1.00) | 0.39% (0.15 to 1.00) | 0.00% (0.00 to 0.37) |
| TMR | set | 814 | 0.37% (0.13 to 1.08) | 0.12% (0.02 to 0.69) | 0.12% (0.02 to 0.69) |
| TMR | set_edge | 2028 | 0.49% (0.27 to 0.91) | 0.35% (0.17 to 0.71) | 0.25% (0.11 to 0.58) |
| one engine | seu | 1150 | 4.78% (3.69 to 6.17) | 4.70% (3.62 to 6.08) | 4.70% (3.62 to 6.08) |

All four TMR upsets that reached a pin were dropped host writes, and the
count shows each of them. The 0.12% (`set`) and 0.25% (`set_edge`) it
leaves hidden are six pulses, not upsets: three in the pad voter, two in
host port logic and one in logic the engines share. Engines in TMR mode: 0
of 2,025 faults reached a pin. The paired host port runs (592 faults, TMR)
say where the count stops: of 34 unflagged failures it shows 8, the
dropped writes, and misses 26, writes that land and are counted but at the
wrong address (upsets in the address register and pulses in the logic in
front of it). Those need the address register itself voted, which v3.3
does not do.

Not modelled: cell delays (so no electrical masking of pulses), sampling by
area rather than by cell, multiple bit upsets, other workloads, total dose
and latch-up ([rha_fmeca.md](rha_fmeca.md#2-architectural-vulnerability)).

### 4.4 Reproducing it

Commands run from the repo root after `. scripts/env.sh`
([README.md](../README.md#getting-started)):

| What | Command |
| --- | --- |
| model, assembler and program tests | `make model` |
| RTL lockstep, random, fault and feature tests | `make test`; `RANDOM_SEEDS=200 make test` for more seeds, `RANDOM_ONLY=<seed> make test` to replay one |
| every proof | `make formal` |
| sigrok as the outside decoder | `python3 -m pytest -q tools/test_sigrok.py` |
| the held-out draw and its tests | `python3 tools/heldout.py`; commands per protocol in `heldout/results_<protocol>.md` |
| gate level and SDF on a harden | `make gl`, `make sdf TAG=<build>` |
| fault campaign tables and map | `python3 tools/seu_campaign.py report`, `python3 tools/avf.py`, `python3 tools/plot_seu_map.py` |
| signoff check of a build | `python3 scripts/signoff.py <build dir>` |
| the flow that built the submitted layout | `./scripts/harden.sh <tag>` with `PEMU_SIZEUP_ROUNDS` set to 1, about 8.5 hours on 16 cores ([gds/README.md](../gds/README.md)) |

### 4.5 Limits

- No silicon exists. Most radio, ranging, optical and PLL results run on
  the model only and say so in the claims table.
- The held-out programs ran on the model, sigrok and the RTL, not on the
  gate netlist or silicon; CEC and DCF77 ran on scaled clocks.
- The RTL simulations model 180 ps TDC taps; the routed layout measures
  138.3 to 142.1 ps typical. Silicon mismatch and on-die INL are unknown
  ([benchmarks.md](benchmarks.md)).
- The time code result has no LVDS transceivers, one hop and 10 Mbit/s; it
  is precision, not accuracy, until transceiver asymmetry is calibrated.
- Setup closes 60 MHz at the typical and fast corners only. At 1.08 V and
  125 C the v3.3 layout closes at 46.96 MHz (-4.6285 ns).
- A bank is 32 words, 64 paired, and programs reload each time the design
  is selected. The FIFOs are 2 deep. Only `uo[2]` has the DTC.
- In TMR mode the SPI port, clock, reset and pad voter are single points.
  The v3.3 write count shows dropped host writes; writes landing at a wrong
  address and pulses in the pad voter stay unflagged (4.3).
- SpaceWire runs at 10 Mbit/s with credit counted by the host; RMAP and CSP
  are host software; the 1553B terminal takes mode codes as subaddresses
  and does not do RT to RT ([space.md](space.md)).
- Power is vectorless OpenSTA, not from activity. Pad delays are not
  simulated.
- No FPGA or board run of the design is reported. `fpga/` is a port, and
  one engine is about 15k LUTs ([architecture.md](architecture.md#limits-and-trade-offs)).
- No radiation claim: no beam data exists for this process.

## 5. Use of area

The design fills the 8x4 tile, 1724 x 711 um, with 55,323 cells in the
routed v3.3 layout (`eng24`) at 63.41% utilisation
([verification.md](verification.md#faults-in-the-gate-netlist), `eng24`
build archive). A cmos5l tile routes signals on metal2 to metal4 only, with
metal3 the one horizontal layer, and v3.1 found a routing knee near 62.5%;
v3.2 and v3.3 are past it and still route clean, with the slow corner as
the cost ([architecture.md](architecture.md#physical-design)).

Where the cells go (v3.1 `eng22`, shares of 54,487 cells,
[rha_fmeca.md](rha_fmeca.md#2-architectural-vulnerability)):

| Region | Share of cells |
| --- | --- |
| three engines, their program and configuration latches and FIFOs | 46.5% |
| shared logic | 21.3% |
| time unit: three TDCs, DTC, ring oscillator, calibration | 18.7% |
| pad voter | 4.4% |
| reset tree | 3.0% |
| host SPI port | 2.8% |
| clock tree | 1.9% |
| everything else (pin copies, DAC, debugger, synchroniser, IRQs) | under 1% each |

Choices that bought area back, from [architecture.md](architecture.md#physical-design):

- program memory in latches, a reset latch and a clock gate a word: about
  66k um2 back against flops, and the memory comes up cleared. The IHP SRAM
  macro needed too many flow patches.
- configuration in latches, only the bits a field uses (146 an engine):
  about 20k um2 back.
- three engines, not four: four did not route.
- synthesis mapped for area; the default delay mapping roughly doubled the
  design with buffers.
- v3.2 added the Vernier trims, FIFO join, SPI CRC-8, a watchdog and
  revision registers and still came out smaller than v3.1 in Yosys, 595.0k
  against 612.1k um2, after the join was rewritten as one shared write bus.
  v3.3 adds an 8 bit counter: 55,323 cells routed against 55,205 in v3.2.

What the measurement and redundancy features cost: the DTC 5.5k um2 over a
host only DTC, and the triplicated pin registers 8.7k um2, 1.6% of the
Yosys estimate ([architecture.md](architecture.md#fault-tolerance)).
Program latch fetch parity, about 3.1k um2, was rejected on the campaign's
data: latch upsets already reached the pads 0 of 318 times in TMR mode
([rha_fmeca.md](rha_fmeca.md#2-architectural-vulnerability)).

The trade is deliberate: area went into three engines and the time unit
rather than program memory, so banks are 32 words. The held-out trial in
1.3 tested whether that was enough: four of the six drawn protocols fit one
bank, two needed a pair and the USB device all three engines.

Signoff on v3.3 (`eng24`): 0 Magic DRC, 0 Netgen LVS, 0 routing DRC, 0/0
antenna, Tiny Tapeout precheck passed with 0 errors, 0 hold violations at
all three corners, setup met at 60 MHz at the fast and typical corners, and
46.96 MHz at the slow corner (1.08 V, 125 C, -4.6285 ns)
(`eng24` build archive, [verification.md](verification.md)). Power, from
v3.2 (`eng23c`), is 16.6 mW idle, 19.9 mW one engine and 26.1 mW in TMR at
the typical corner, vectorless ([README.md](../README.md#claims-and-evidence)).
The stock GitHub harden ran past the 6 hour limit, so the layout is built
locally and submitted through Tiny Tapeout's custom GDS action
([gds/README.md](../gds/README.md)).

## 6. AI use

How AI tools were used in this project is in [ai-usage.md](ai-usage.md).

Video: (pending: video link).
