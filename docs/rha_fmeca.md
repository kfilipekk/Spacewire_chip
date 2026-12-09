# Radiation hardness assurance and FMECA

This is a radiation hardness assurance (RHA) and failure modes, effects and
criticality analysis (FMECA) for the second pemu chip, laid out the way
ECSS-Q-ST-60-15C (radiation hardness assurance, EEE components) and
ECSS-Q-ST-30-02C (FMEA/FMECA) lay theirs out. It is not a compliant RHA
file: the parts of those standards that rest on radiation test data cannot
be done, because there is none. Every number below is either measured in
this repository, with the file it comes from, or marked as an assumption
with where it comes from.

## 1. Scope and status

**The item.** tt-pemu v2: three programmable protocol engines, a time unit
and an SPI host port on 8x4 Tiny Tapeout tiles in the IHP SG13CMOS5L open
PDK (130 nm bulk CMOS), at 60 MHz (`docs/architecture.md`). In TMR mode the
three engines run one program in step and the pins that reach a pad are
voted 2 of 3; an outvoted engine raises a sticky fault flag on uo[1], and
the host can resync the engines (0x8019) and rewrite program and
configuration under a two key write lock (0x801b).

**What was analysed.** The eng20 harden, its netlist after clock tree
synthesis and the resizer: 52,251 cells, of which 3,279 flops, 1,974
latches and 129 clock gates (`docs/verification.md`, "Faults in the gate
netlist"). Each engine has 633 flops, 658 latches (32 program words of 16
bits, 512 latches, plus 146 configuration bits) and 43 clock gates
(`tools/avf.py`, from the same netlist).

**v3.** The pin output, direction and open drain registers, the largest
single point found below, are kept three times in v3 and voted at the pads
(`docs/architecture.md`, The vote): 90 kept flops, 30 bits a copy. In TMR mode copy k follows engine k
alone, a copy off the vote names its engine and counts like an engine
upset, and a resync rewrites the three equal. Every number measured here is
from the v2 eng20 netlist, where those registers were single; the campaign
has to be rerun on a v3 netlist before any of it is quoted for v3. Entries
the change bears on say so.

**Status.**

- No silicon exists. The chip is aimed at a 2027 shuttle (`docs/space.md`).
- It is unqualified: no screening, no lot acceptance, no radiation test.
- There is no public heavy ion, proton or total dose data for SG13CMOS5L,
  or for SG13G2. IHP's published radiation results are for its separate
  SG13RH space process, which this chip does not use, and are not quoted
  here (`docs/architecture.md`, Radiation).
- A Tiny Tapeout die carries many projects behind a shared multiplexer,
  supply and pads. Latch-up and total dose behaviour are properties of
  that whole die, not of this tile alone.

**The evidence there is.** All of it is simulation or proof, none of it is
radiation:

| Evidence | What it shows | Where |
| --- | --- | --- |
| gate level fault injection, 7216 runs | which single upsets and 300 ps transients reach the outputs, in TMR and plain mode | `docs/seu_gl.csv`, `tools/seu_campaign.py`, `tools/avf.py` |
| RTL fault tests in lockstep with the model | an engine upset is outvoted, named, counted and cleared by resync; in v3 a pin register copy upset as well | `test/test_fault.py`, `tools/test_tmr.py` |
| formal proofs | the vote takes any two agreeing engines, the fault names the odd one, latch writes need the lock open and every engine stopped; in v3 two agreeing pin register copies are the pads, a copy off the vote is named, and with TMR off the copies stay equal | `docs/verification.md`, Formal |

**How the ECSS clauses are met, in spirit or not at all.**

| Standard and topic | Here | Missing, and what would close it |
| --- | --- | --- |
| ECSS-Q-ST-60-15C, mission radiation environment (through ECSS-E-ST-10-04C) | left as an input, two example orbits named | an environment run (SPENVIS or OMERE) for a real orbit and shielding |
| ECSS-Q-ST-60-15C, total dose sensitivity of the part | none | a Co-60 test to ESCC 22900, with the time unit's calibration as an in-situ monitor (section 6) |
| ECSS-Q-ST-60-15C, radiation design margin | cannot be formed, the part's failure level is unknown | the same dose test |
| ECSS-Q-ST-60-15C, single event sensitivity | none | heavy ion and proton tests to ESCC 25100, the plan in `docs/space.md` |
| ECSS-Q-ST-60-15C, single event rate prediction | parametric only (section 4) | the measured cross section against LET, folded with the orbit spectrum |
| ECSS-Q-ST-60-15C, single event criticality analysis | done at architecture level (sections 2, 3, 5) | the same analysis with measured rates |
| ECSS-E-ST-10-12C, latch-up | no immunity claim. The standard accepts a part as latch-up immune only on beam data showing no latch-up up to an LET of 60 MeV cm2/mg; design rules alone are not enough (`docs/architecture.md`) | a heavy ion latch-up test of the die |
| ECSS-Q-ST-30-02C, FMECA | section 5, severities assigned | probability numbers, which need the upset rates |

So the chip is treated throughout as latch-up susceptible, with unknown
upset cross section and unknown dose tolerance. What this document can
establish is the architecture: how much of what goes wrong reaches the
outputs, in which mode, through which parts, and what the host and the
board can do about it.

## 2. Architectural vulnerability

**Definitions.** The architectural vulnerability factor (AVF) of a class of
faults is the fraction of injected faults of that class that put a wrong
level on any output in the run, or hang the run, against an undisturbed
run. A wrong output is **silent** when the fault flag (uo[1], TMR mode
only) never rose, the host port still answered and the UART sent all its
bytes, so nothing on the chip tells the host. A **hang** is a run where the
host port stopped answering or bytes went missing. Intervals are Wilson 95%.

**The campaign** (`docs/verification.md`): one fault a run, on a cell
picked uniformly at random from the post-CTS netlist, at a random time in
the first 680 clocks of `uart_tx` sending four bytes, two of them pushed
over SPI while it runs. seu is a bit flip in a flop, latch or clock gate;
set is a 300 ps pulse on a cell's output at any time; set_edge is the same
pulse across a rising clock edge. Each run is compared on every output for
760 clocks. Plain mode is engine 0 alone with TMR off; engines 1 and 2 sit
stopped, as they would on a chip used that way. 72 controls with nothing
injected were all clean.

The tables are `python3 tools/avf.py`, which reads `docs/seu_gl.csv` and
labels every cell with `tools/seu_campaign.py`.

**By mode and fault kind:**

| mode | fault | runs | wrong (AVF) | silent | hang |
| --- | --- | --- | --- | --- | --- |
| TMR | seu | 1467 | 8: 0.55% (0.28-1.07) | 6: 0.41% (0.19-0.89) | 2 |
| plain | seu | 959 | 51: 5.32% (4.07-6.92) | 25: 2.61% (1.77-3.82) | 26 |
| TMR | set | 1188 | 1: 0.08% (0.01-0.48) | 0: 0% (0-0.32) | 0 |
| plain | set | 785 | 1: 0.13% (0.02-0.72) | 0: 0% (0-0.49) | 1 |
| TMR | set_edge | 1771 | 14: 0.79% (0.47-1.32) | 8: 0.45% (0.23-0.89) | 6 |
| plain | set_edge | 974 | 15: 1.54% (0.94-2.53) | 9: 0.92% (0.49-1.75) | 6 |

TMR cuts the upset AVF by about ten times (5.32% to 0.55%), and the silent
share by about six (2.61% to 0.41%). The one TMR set that reached the pins
was on the reset tree and raised the flag.

**Upsets by what was flipped:**

| mode | element | runs | wrong | silent |
| --- | --- | --- | --- | --- |
| TMR | flop | 892 | 8: 0.90% (0.46-1.76) | 6: 0.67% (0.31-1.46) |
| plain | flop | 557 | 27: 4.85% (3.35-6.96) | 12: 2.15% (1.24-3.73) |
| TMR | latch | 545 | 0: 0% (0-0.70) | 0 |
| plain | latch | 376 | 24: 6.38% (4.33-9.32) | 13: 3.46% (2.03-5.82) |
| TMR | clock gate | 30 | 0: 0% (0-11.35) | 0 |
| plain | clock gate | 26 | 0: 0% (0-12.87) | 0 |

The latches are the program and configuration of the three engines. In
plain mode only engine 0's third of them matters, so per latch of the
running engine the AVF is about three times the 6.38%. In TMR mode no latch
upset reached the pins, but 91 of 545 (16.7%) raised the flag and none of
them is cleared by a resync: a latch keeps its wrong bit until the host
rewrites it (section 3).

**By region.** Regions are as `tools/seu_campaign.py` labels them: a state
element by the register it is in, a gate by what it feeds. "engines" is the
three engines with their program and configuration latches; "shared" is
logic feeding more than one region (mostly the host bus decode and write
data that reach all three engines, and the host's read path); "pins" the shared pin, direction and open drain
registers; "voter" the gates between the engine pin registers and the pins
or pads; "tmr" the mode bit, fault, count and lock; "time" the time unit
with its delay lines; "insync" the input synchroniser; "clock" and "reset"
every gate in those trees. Shares are of the 52,050 cells with an output
and of the 5,382 state elements.

| region | cells | share | state | share | TMR seu wrong | plain seu wrong | TMR all kinds wrong | plain all kinds wrong |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| engines | 25397 | 48.8% | 4002 | 74.4% | 0/1131: 0% (0-0.34) | 40/731: 5.47% (4.04-7.37) | 0/2596: 0% (0-0.15) | 45/1584: 2.84% (2.13-3.78) |
| shared | 11981 | 23.0% | 33 | 0.6% | 0/6 | 0/2 | 0/685: 0% (0-0.56) | 7/413: 1.69% (0.82-3.46) |
| pins | 34 | 0.1% | 34 | 0.6% | 6/8: 75% (41-93) | 5/8: 62.5% (31-86) | 6/9 | 5/9 |
| voter | 565 | 1.1% | 0 | 0 | - | - | 3/27: 11.1% (3.9-28.1) | 1/21 |
| tmr | 93 | 0.2% | 18 | 0.3% | 0/2 | 1/3 | 0/12 | 1/6 |
| host | 1447 | 2.8% | 229 | 4.3% | 2/62: 3.2% (0.9-11.0) | 5/48: 10.4% (4.5-22.2) | 10/164: 6.1% (3.4-10.9) | 5/95: 5.3% (2.3-11.7) |
| reset | 1625 | 3.1% | 0 | 0 | - | - | 4/77: 5.2% (2.0-12.6) | 2/43 |
| clock | 1072 | 2.1% | 0 | 0 | - | - | 0/51: 0% (0-7.0) | 1/31 |
| time | 9657 | 18.6% | 994 | 18.5% | 0/239: 0% (0-1.58) | 0/155: 0% (0-2.42) | 0/780: 0% (0-0.49) | 0/501 |
| insync | 87 | 0.2% | 60 | 1.1% | 0/15 | 0/11 | 0/17 | 0/13 |
| irq | 84 | 0.2% | 8 | 0.1% | 0/4 | 0/1 | 0/8 | 0/2 |
| unloaded | 8 | 0 | 4 | 0.1% | - | - | - | - |

In plain mode, upsets in engine 0, the one running: 40 of 246 reached the
pins, 16.3% (12.2-21.4) (`docs/verification.md`).

**What the region table says.**

- Upsets in the engines never reached the pins in TMR mode, 0 of 2596 runs
  of any kind. The vote does what it was built for.
- Every TMR failure was in something the engines share: the pin and
  direction register (six upsets, all silent), the host port (address,
  strobes, read path, mostly hangs), the reset tree, and three voter gates
  under a pulse across a clock edge. `python3 tools/seu_campaign.py report`
  lists each run.
- The shared pin, direction and open drain registers are 34 flops, 0.6% of
  the state, and carry three quarters of the TMR upset AVF. v3 keeps them
  three times, voted at the pads (section 3), so this is a v2 figure, to be
  remeasured. Weighting each
  region's measured upset AVF by its share of the state gives 0.61% for TMR
  and 5.02% for plain, against the 0.55% and 5.32% measured over all runs,
  which is the check that the uniform sampling and the labels agree.
- The time unit is 18.5% of the state and showed nothing, because
  `uart_tx` does not use it. A protocol that reads stamps would see its
  upsets, in both modes, since all three engines read one time unit.

**What the campaign does not model.**

- No delays. Every cell is zero delay, so a pulse is never filtered by the
  gates it passes through (electrical masking) or by arriving outside a
  flop's window (only the set_edge class aims at the window). The set AVFs
  are per 300 ps pulse of fixed width, which is an assumption, not a
  measured transient width for this process.
- Uniform sampling by cell. A real strike rate goes with each cell's
  sensitive area and charge collection, which differ between a flop, a
  latch and a buffer; none of that is known for SG13CMOS5L.
- Single faults only. No multiple bit upsets from one strike, so nothing
  about the engine fences, or about the three program banks, which sit side
  by side so one strike could flip the same bit in two (`docs/architecture.md`).
- One workload, 760 clocks long. Faults still latent at the end count as
  masked, and so does a flip in a flop never written in the run. The AVF of
  another protocol, or of a long mission, will differ. Accumulation is
  handled as a model in section 4, not measured.
- No total dose, no latch-up, no supply or clock disturbance from outside.

## 3. Single points of failure

The vote masks one engine. The top event analysed is: **a voted pad
output (outputs 4 to 17, directions 10 to 17) is wrong in TMR mode**,
silently or not, or the link the chip runs stops.

```
wrong voted output or link lost (TMR mode)
 OR
 |- two or more engines out of step at once
 |    OR
 |    |- accumulated single upsets, before a scrub and resync      (section 4)
 |    |- one strike upsets two engines (multiple bit upset)        not modelled
 |    '- the same program or configuration bit flipped in two banks
 |- a shared element fails, one fault is enough
 |    OR
 |    |- pin, direction or open drain register flop     measured v2, voted in v3
 |    |- voter gate, pulse on a clock edge                         measured
 |    |- host port: address, strobes, read path                    measured
 |    |- reset tree or its synchroniser                            measured
 |    |- clock tree                                                not seen, no delays
 |    |- TMR mode bit flipped, the vote off                        found by hand
 |    '- input synchroniser, time unit, irq flags (all engines read one copy)
 '- outside the chip: supply, latch-up, loss of the SPI host
```

| Shared element | Size | Effect | Detection | Mitigation |
| --- | --- | --- | --- | --- |
| pin out register | v2: one copy; with direction and open drain 34 flops, of which 22 bits reach a pad voted. v3: three copies of the 30 bits that reach a pad | v2: wrong level on the pad until an engine writes that pin again. v3: one copy wrong is outvoted, in either mode | v2: none on chip, all three engines agree, so no flag; 6 of 6 TMR pin failures were silent. v3, TMR mode: the copy off the vote names its engine and counts (proved and tested) | **addressed in v3**: copy k follows engine k alone in TMR mode, and a resync rewrites the copies from their vote. Still open: two copies flipped in the same bit before an engine rewrites it or a resync, and in plain mode a flipped copy is not reported. Not yet remeasured on a v3 netlist |
| pin direction and open drain registers | in the 34 above; tripled with them in v3 | v2: a pin turned to an output or input, which can fight the bus or go quiet; persists. v3: outvoted | v2: none on chip; readback of 0x8012-0x8015 where the protocol keeps them static. v3: as pin out | v3 as pin out; host readback and rewrite stay in the scrub, since a copy nothing writes stays wrong until a resync; board level series resistors limit a fight on a shared line |
| voter gates | 565 cells in v2 | v2: a wrong bit into the pin register on one clock edge, then as above. v3: the voter sits between the copies and the pads, so a pulse is not stored: it shows on the pad while it lasts, and the loop back of pins 4 to 9 or the DTC's change detect can catch it on an edge | none, silent (3 of 3 in v2) | none on chip; only pulses that straddle a clock edge mattered (set_edge), which delays would filter further |
| host SPI port and host registers | 1447 cells, 229 flops | hang or a misaddressed access; 6.1% of TMR faults there reached the outputs, mostly hangs | the host's own check: read the id (0x8000, 0xc10c) and scratch (0x8001) back, CRC or count its FIFO words | the write lock: a misaddressed frame cannot change a program or configuration while engines run, by formal proof; on a hang the host resets the chip or power cycles it |
| reset tree and synchroniser | 1625 cells | part of the chip reset mid run; engines or pin state at reset values | partly: an engine reset alone is outvoted and flagged, the pin register reset is not | host reinitialises: id check, reload, TMR on, resync |
| clock tree | 1072 cells | an extra or missing edge on some flops | not on chip | no on chip protection; nothing seen in 82 runs, but with no delays the campaign cannot judge it. A clean board clock and supervisor |
| TMR mode bit (0x8018 bit 0) | 1 flop | the vote turns off: engine 0's pins alone; nothing visible until a second upset | readback of 0x8018 | host reads and rewrites it every scrub |
| engine enables (0x8016) | 3 flops | an engine stops or starts | in TMR, a stopped engine is outvoted and named | resync restores all three |
| input synchroniser, time unit, irq flags | 1062 flops | all three engines see the same wrong input or stamp, so the vote agrees on a wrong answer | none on chip | protocol level checks (CRC, parity) on received data; the host compares stamps against expectations |
| program latches | 512 an engine | one bank wrong: that engine diverges when the word runs; same bit in two banks: the vote follows the wrong program | single bank: flag when the word first runs; latent while the word is unused. Two banks: none. Host readback of 0x0000-0x00ff finds both | scrub: stop engines, unlock 0xa5 0x5a at 0x801b, rewrite, resync at 0x8019. Resync alone cannot fix a latch |
| configuration latches | 146 an engine | as program latches; fenced with their engine (`PEMU_FENCE_CFG`) | as above, readback of each engine's configuration words | as above |

A resync (0x8019) brings every flop of the three engines back into step in
one 5 byte frame, 325 clocks (5.4 us) with sck at clk / 8
(`docs/architecture.md`). In v3 it also rewrites the three pin register
copies from their vote. It does not touch latches or host registers, nor in
v2 the pin register. A scrub is the resync plus the readback and rewrite of
those. Both stop the protocol, so the host chooses when.

## 4. Mission reliability budget

This is a parametric model. The only measured inputs are the AVFs of
section 2 and the counts from the netlist; the upset rate is an input.

**Assumptions.**

| # | Assumption | Source |
| --- | --- | --- |
| A1 | upsets arrive at a rate lambda a bit a day, the same for every state element, independent in time | modelling choice; real rates differ by cell type and vary with the orbit, the South Atlantic Anomaly and solar activity |
| A2 | lambda for SG13CMOS5L is unknown. No published value for 130 nm bulk CMOS in these orbits is quoted, because none was found that could be cited for this process; the tables sweep it over 1e-9 to 1e-6 a bit a day as an illustrative range, not an estimate | none; to be replaced by beam data folded with the orbit (section 6) |
| A3 | the two orbits, 450 km at 51.6 degrees (ISS like) and 600 km sun synchronous, each have their own lambda, lambda_ISS and lambda_SSO. No ratio between them is assumed | environment run needed per ECSS-E-ST-10-04C |
| A4 | the AVF of `uart_tx` over 760 clocks stands for the mission's workload | `docs/seu_gl.csv`; one workload |
| A5 | N = 5382 state elements (3279 flops, 1974 latches, 129 clock gates), N_e = 1334 an engine | eng20 post-CTS netlist, `tools/avf.py` |
| A6 | f_d, the fraction of engine upsets that leave the engine out of step until repaired, lies between 0.15 and 1. 15.1% (13.2-17.3) of TMR engine upsets raised the flag inside the window, a lower bound since latent ones count as masked; 1 is the worst case | `docs/seu_gl.csv`, 171 of 1131 |
| A7 | the host scrubs and resyncs every T days, and a scrub fully repairs | host design choice |
| A8 | transients are left out of the totals: their rate per cell is as unknown as lambda and their width assumed | section 2 |

**Formulas.** Rates are output corrupting events a year, Y = 365.25 days.

Direct, one upset enough:

    R_plain = lambda * N * Y * A_plain        A_plain = 0.0532 (0.0407-0.0692)
    R_tmr,1 = lambda * N * Y * A_tmr          A_tmr   = 0.0055 (0.0028-0.0107)

and the same with the silent AVFs (0.0261 and 0.0041) for silent events.

Accumulated, TMR only: two engines out of step at once before the next
repair. Each engine goes out of step at r_e = lambda * N_e * f_d, so in an
interval T

    p = 1 - exp(-r_e * T)
    P_2of3(T) = 3 p^2 (1 - p) + p^3
    R_tmr,acc = P_2of3(T) * Y / T  ~  3 (lambda * N_e * f_d)^2 * T * Y   for r_e T << 1

This is an upper bound: two engines out of step need not drive the same
pin wrong at the same time, and the bitwise vote masks errors on different
pins. Then R_tmr = R_tmr,1 + R_tmr,acc.

**Direct term**, events a year, point value and the range from the AVF
interval (`python3 tools/avf.py --budget`):

| lambda (/bit/day) | upsets on the chip a year | plain, wrong | plain, silent | TMR, wrong | TMR, silent |
| --- | --- | --- | --- | --- | --- |
| 1e-9 | 0.002 | 1.0e-4 (0.8-1.4e-4) | 5.1e-5 (3.5-7.5e-5) | 1.1e-5 (0.54-2.1e-5) | 8e-6 (3.7-17e-6) |
| 1e-8 | 0.02 | 1.0e-3 (0.8-1.4e-3) | 5.1e-4 (3.5-7.5e-4) | 1.1e-4 (0.54-2.1e-4) | 8e-5 (3.7-17e-5) |
| 1e-7 | 0.2 | 0.010 (0.008-0.014) | 0.0051 (0.0035-0.0075) | 0.0011 (0.0005-0.0021) | 0.0008 (0.0004-0.0017) |
| 1e-6 | 2 | 0.10 (0.08-0.14) | 0.051 (0.035-0.075) | 0.011 (0.005-0.021) | 0.008 (0.004-0.017) |

Read lambda_ISS or lambda_SSO into the first column once it is known.

**Accumulated term**, TMR, worst case f_d = 1, events a year against the
repair interval T:

| lambda (/bit/day) | T = 1 h | T = 1 day | T = 30 days | never (T = 1 year) |
| --- | --- | --- | --- | --- |
| 1e-9 | 8.1e-11 | 1.9e-9 | 5.8e-8 | 7.1e-7 |
| 1e-8 | 8.1e-9 | 1.9e-7 | 5.8e-6 | 7.1e-5 |
| 1e-7 | 8.1e-7 | 1.9e-5 | 5.8e-4 | 0.0066 |
| 1e-6 | 8.1e-5 | 0.0019 | 0.055 | 0.33 |

With f_d = 0.15 every entry falls by about 0.15^2, some 44 times, while
r_e T stays small.

**What the budget says, whatever lambda turns out to be.**

- The chip is small: 5382 state elements. At any lambda the expected
  number of upsets a year is 5382 * 365 * lambda, about 2e6 lambda.
- TMR mode lowers the direct rate by the AVF ratio, about ten times for
  any wrong output and six times for silent ones, and what is left is
  almost all the shared pin register and the host port, which no repair
  interval touches. That is v2; v3 votes the pin registers, which leaves
  the host port, the reset tree and the voter, to be measured.
- The accumulated term grows linearly with T while r_e T is small. With a
  daily scrub it stays below the direct TMR term over the whole sweep, by
  nearly four decades at 1e-9 a bit a day and by less than one at 1e-6,
  since it goes with lambda squared; left unscrubbed for a year at 1e-6 it
  becomes the larger term (0.33 against 0.011). The scrub is what keeps
  TMR from decaying into one engine.
- A scrub stops the protocol for the readback, the rewrite and a 5.4 us
  resync, so T is a trade between availability and accumulated risk that
  the host makes per mission. Resyncing on the flag, which the host sees on
  uo[1], repairs flagged divergence quickly; only latent divergence waits
  for T.

## 5. FMECA

**Context assumed.** The chip runs one serial link (MIL-STD-1553B,
SpaceWire, UART or similar) of an uncrewed LEO CubeSat for a host computer
that can read and write it over SPI, drive its reset and switch its
supply. No safety function depends on it. Severity is for that context; a
mission where this link is the only command path would raise some entries.

**Severity categories**, ECSS-Q-ST-30-02C:

| Category | Meaning, in this context |
| --- | --- |
| 1 catastrophic | loss of life, launch site or vehicle; does not arise for this chip |
| 2 critical | loss of the mission, or of the spacecraft function the chip serves, without recovery |
| 3 major | major degradation: the link lost or corrupted until the host recovers it |
| 4 minor or negligible | minor degradation: a corrupted word or a short outage the link's own checks or a retry absorb |

Probability numbers, and so criticality numbers (severity number times
probability number in the standard), are not assigned: they need lambda
(section 4). The notes say which way each entry would go.

| ID | Failure mode | Cause | Local effect | System effect | Detection | Compensating provision | Severity TMR / plain | Criticality note |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| F1 | upset in engine state (flop) | SEU | one engine out of step | TMR: none, 0 of 1131 engine upsets reached a pin. Plain: 5.47% of engine upsets wrong, about half silent | TMR: flag on uo[1], engine named at 0x8018, count at 0x801a. Plain: none on chip | resync 0x8019 on the flag; periodic resync for latent ones | 4 / 3 | plain mode is the dominant contributor to the plain budget; TMR moves it to the accumulated term only |
| F2 | upset in program or configuration latch | SEU | one bank or configuration wrong, until rewritten | TMR: outvoted, 0 of 545 latch upsets wrong; persists. Plain: 6.38% wrong | TMR: flag when the word runs (16.7% in the window); host readback for the rest | scrub under the write lock: stop, unlock, rewrite, resync | 4 / 3 | persistence is what makes the scrub interval matter (section 4) |
| F3 | same bit in two program banks | one strike across adjacent banks (MBU), or two upsets before a scrub | vote follows the wrong program | wrong output, silent | host readback only | scrub interval; a future layout that separates the banks as the engines are | 3 / - | not modelled and not measured; the banks are not fenced |
| F4 | upset in shared pin, direction or open drain register | SEU | one pad wrong until rewritten | wrong level, silent; a direction flip can fight a shared bus | v2: none on chip; readback of static direction and open drain. v3: in TMR mode the copy's engine is named | v3: three copies voted at the pads, so one upset is masked in either mode; protocol checks (parity, CRC) at the far end; host rewrites; series resistors on shared lines | 3 / 3 in v2; 4 / 4 in v3 for a single upset | v2: 75% of upsets here reached a pad, most of the TMR residual. v3: needs two copies of one bit, not yet remeasured |
| F5 | pulse in a voter gate | SET on a clock edge | one wrong bit into the pin register | as F4 | none | none on chip; electrical masking not modelled, so 11% of edge pulses is an upper estimate | 3 / 3 | small area, 1.1% of cells |
| F6 | pulse or upset on the clock tree | SET | extra or lost edge in a group of flops | engines may be upset alike, defeating the vote, or a pin register bit flips | flag if engines differ; otherwise none | none on chip; a clean board clock | 3 / 3 | 0 of 51 TMR runs, but the zero delay simulation cannot judge clock pulses; open |
| F7 | pulse on the reset tree | SET | a group of flops reset mid run | engines reset alone are outvoted; pin and host state reset is not; 5.2% of faults there wrong, one flagged | partly the flag; id and configuration readback | host reinitialisation; external reset held clean | 3 / 3 | the one TMR set (not on an edge) that reached a pin was here |
| F8 | TMR mode bit flipped | SEU in 0x8018 bit 0 | vote off, engine 0 alone | none until a second upset in engine 0, then as plain mode | readback of 0x8018 | host rewrites it every scrub | 4 latent, then 3 | one flop; found by hand, not in the campaign sample |
| F9 | host port upset or hang | SEU or SET in the SPI target or host registers | frames lost or misaddressed; port stops answering | TMR: 6.1% of faults there wrong, mostly hangs; programs protected by the lock | id read 0x8000 fails; the host's own timeouts | host resets or power cycles the chip; the write lock stops a stray frame changing a running program (formal proof) | 3 / 3 | the hangs behave like a functional interrupt; recovery needs the host |
| F10 | single event latch-up | heavy ion or proton strike in a parasitic thyristor | high supply current, possible burn out | loss of the chip and possibly of the supply rail it shares | supply current monitor | current limiting load switch and power cycle (section 6); reload after power up | 2 without the switch, 3 with it | no data: ECSS-E-ST-10-12C does not allow an immunity claim without beam data, so it is treated as susceptible |
| F11 | total dose drift of the delay lines | TID shifting threshold voltages and leakage | tap delays and the DTC's stage delays change | stamps and the DTC's edge placement drift between calibrations | the calibration itself: `cal` (taps a clock, from the ring oscillator) and the DTC loop back measure the delays (`docs/architecture.md`) | recalibrate on a schedule; the stamp is scaled by 2^16 / cal, so a uniform drift cancels | 4 / 4 | the dose is unknown; nonuniform drift between taps is not tracked by one number |
| F12 | total dose, general | TID | leakage up, timing slower | at some dose, setup fails or the chip stops | supply current trend; the ring oscillator's rate as a monitor | margin unknown; the slow corner already does not meet 60 MHz (`docs/architecture.md`), so a lower clock buys margin | 3 / 3 | needs a dose test before any lifetime figure |
| F13 | loss of the SPI host | host reset, crash or its own upset | no pushes, pops, scrubs or resyncs | engines keep running their program; TX FIFOs drain; flags not served; accumulated risk grows with the outage, as T in section 4 | host watchdog | host restarts and reinitialises the chip from a known state; chip reset from a supervisor if the host stays down | 3 / 3 | the chip cannot recover itself by design: there is no automatic resync |

## 6. Board level protections and the beam test

**Latch-up.** The chip sits behind a current limiting load switch, for
example TI's TPS7H2201-SP, a radiation hardened load switch. Its role here
is to limit the supply current when a latch-up draws it, switch the supply
off, and tell the host, which then waits, switches it back on and reloads
the chip. Its limits would be set from the die's measured normal current
with margin; no performance figure is quoted here. On a Tiny Tapeout die
the switch protects the whole die, every project on it.

**Power cycling.** A power cycle clears everything: latches come up
cleared (`docs/architecture.md`, program memory in latches), flops reset.
The recovery after it is the normal load: id check at 0x8000, unlock,
program and configuration, TMR on at 0x8018, resync at 0x8019
(`Pemu.program_tmr` in `host/pemu.py`). It is also the last resort for a
hung host port (F9) and for anything the readback cannot explain.

**Host watchdog and scrubbing.** The host is part of the hardening:

- watch uo[1]; on a fault, read 0x8018 (which engine, the lock, the mode
  bit) and 0x801a (the count), log them, and resync at a point in the
  protocol where a restart is harmless
- on a schedule T: read the id; read back program memory and each engine's
  configuration and compare with its own copy; read back the TMR mode bit,
  enables and static direction and open drain settings; if anything
  differs, stop the engines, unlock, rewrite, resync
- time out every exchange with the chip; on a timeout, reset, then power
  cycle
- keep the chip's reset and supply under its own control, and its own
  watchdog over itself (F13)

**Replacing the assumptions with measurements.** The beam test in
`docs/space.md` runs a deterministic program on one die, first plain, then
TMR, with the host comparing the pins word by word, logging the fault field
and count, and reading the latches back after each run.

| Assumption here | Measured by |
| --- | --- |
| lambda (A2, A3) | upsets per bit per fluence in the plain run against LET (heavy ions) and energy (protons): a cross section curve, folded with each orbit's spectrum to give lambda_ISS and lambda_SSO |
| A_plain, A_tmr (section 2, A4) | errors in the plain run against residual errors in the TMR run on the same die and beam: the hardening ratio, the beam's answer to the AVF ratio of about ten |
| latch upset rate apart from flops | the readback after each run |
| f_d (A6) | the upset count at 0x801a against latch and pin readbacks |
| multiple bit upsets across banks or engines (F3) | readback of the three banks after each run; pairs of matching flips |
| clock and voter transients (F5, F6) | residual TMR errors with no latch or pin register explanation |
| latch-up (F10) | supply current logged through the load switch, at the highest LET available; an immunity claim under ECSS-E-ST-10-12C only if none is seen up to 60 MeV cm2/mg |
| delay line drift (F11) | `cal` and the DTC loop back read through a Co-60 exposure |

Until those runs exist, this chip makes no radiation hardness claim. What
it has is an architecture measured in simulation: the upset AVF cut about
ten times by the vote, the single points that remain named and sized, and
a host procedure that keeps the vote from decaying.
