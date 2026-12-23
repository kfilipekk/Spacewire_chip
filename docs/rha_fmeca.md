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

**The item.** tt-pemu v3.4 (`eng25b`): three programmable protocol engines,
a time unit (3 TDCs, half-tap interleave, 4-bit Vernier trims, 8-bit
auto-DTC, 14-bit ring counter), a 16-bit sigma-delta VCXO DAC, a hardware
debugger, an 8-bit watchdog, and a hardened SPI host port on 8x4 Tiny
Tapeout tiles in the IHP SG13CMOS5L open PDK (130 nm bulk CMOS), at 60 MHz
(`docs/architecture.md`). In TMR mode the three engines run one program in
step and the pins that reach a pad are voted 2 of 3; an outvoted engine
raises a sticky fault flag (on `uo[1]` and optionally `uo[6]` via
`0x8018[1]`), a 0-flop BIST strobe (`0x8018[13:12]`) tests the voter live
on silicon, and the host can resync the engines (0x8019) and rewrite program
and configuration under a two key write lock (0x801b).

**What was analysed.** Gate-level post-CTS campaigns under the same
methodology across v2 (`eng20`), v3.1 (`eng22`), v3.2 (`eng23c`), v3.3
(`eng24`), and v3.4 (`eng25b`):

- **v2 baseline (`eng20`, archived in git history):** 52,251 cells (3,279
  flops, 1,974 latches, 129 clock gates), 7,216 runs (72 controls). Pin
  output, direction and open drain registers were a single shared copy.
- **v3.1 (`eng22`):** 54,487 cells (3,420 flops, 1,974 latches, 129 clock
  gates), 7,200 runs (77 controls). Triplicated the 30 pad-facing pin,
  direction and open drain register bits in `src/pin_copies.v` (90 kept
  flops), eliminating the pin-register SPOF (6/8 to 0/14 TMR SEU).
- **v3.3 (`eng24`):** 55,323 cells, 7,200 runs (78 controls). Added the
  8-bit host write counter (`0x8007`) catching dropped writes, while paired
  host-port runs revealed 26 hidden misdirected writes from single-copy SPI
  address flops.
- **v3.4 (`eng25b`, `docs/seu_gl.csv` on this branch):** 56,196 std cells
  (55,366 labelled post-CTS cells: 3,579 flops, 1,980 latches, 129 clock
  gates; `N = 5,688` state elements, `N_e = 1,335` per engine), 7,200 runs
  (seed 2424, 78 controls clean) plus paired host-port runs (600 x 2, seed
  77). Triplicates all 27 host SPI frame/address flops (`host_spi.vhdl`)
  and 4 control flops (`tmr`, `lk_open`, `wdt_safe`, `fault_pin`) using
  `tmr_copies` (`src/pin_copies.v`).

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
| gate level fault injection, 7200 runs (v3.1) vs 7216 runs (v2) | which single upsets and 300 ps transients reach the outputs, in TMR and plain mode, and the v2 to v3.1 ablation of triplicated pin registers | `docs/seu_gl.csv`, `tools/seu_campaign.py`, `tools/avf.py` |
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
bytes, so nothing on the chip tells the host. A run the tables below (v3.1)
call a **hang** had fewer bytes decode; in every one the host port still
answered and in TMR mode the flag stayed low, so a host timeout does not
see it either. From 2026-12-17 these are called **lost**, and **unflagged**
is silent plus lost: everything wrong that nothing on the chip reports. No
run in v3.1 or v3.2 stopped the host port; 2 did in v2 (TMR `set_edge`).
Intervals are Wilson 95%.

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

**By mode and fault kind (v3.1 `eng22`, 7,200 runs, 77 controls all clean; v2 `eng20` baseline in the ablation table below):**

| mode | fault | runs | wrong (AVF) | silent | hang (lost) |
| --- | --- | --- | --- | --- | --- |
| TMR | seu | 995 | 5: 0.50% (0.21-1.17) | 1: 0.10% (0.02-0.57) | 4 |
| plain | seu | 1127 | 48: 4.26% (3.23-5.60) | 28: 2.48% (1.72-3.57) | 20 |
| TMR | set | 848 | 0: 0.00% (0.00-0.45) | 0: 0.00% (0.00-0.45) | 0 |
| plain | set | 880 | 1: 0.11% (0.02-0.64) | 1: 0.11% (0.02-0.64) | 0 |
| TMR | set_edge | 2105 | 8: 0.38% (0.19-0.75) | 2: 0.10% (0.03-0.35) | 5 |
| plain | set_edge | 1168 | 19: 1.63% (1.04-2.53) | 14: 1.20% (0.72-2.00) | 5 |

**v2 vs. v3.1 ablation (effect of triplicated `src/pin_copies.v` + pad voter):**

| metric | v2 (`eng20`, 7216 runs) | v3.1 (`eng22`, 7200 runs) | change |
| --- | --- | --- | --- |
| TMR seu wrong (AVF) | 8/1467 = 0.55% (0.28-1.07) | 5/995 = 0.50% (0.21-1.17) | -9% |
| TMR seu silent (wrong data only) | 6/1467 = 0.41% (0.19-0.89) | 1/995 = 0.10% (0.02-0.57) | 4.1x lower |
| TMR seu unflagged (silent plus lost) | 8/1467 = 0.55% (0.28-1.07) | 5/995 = 0.50% (0.21-1.17) | no change within the intervals |
| TMR set wrong | 1/1188 = 0.08% (0.01-0.48) | 0/848 = 0.00% (0.00-0.45) | 0 seen |
| TMR set_edge wrong | 14/1771 = 0.79% (0.47-1.32) | 8/2105 = 0.38% (0.19-0.75) | 2.1x lower |
| TMR set_edge silent (wrong data only) | 8/1771 = 0.45% (0.23-0.89) | 2/2105 = 0.10% (0.03-0.35) | 4.5x lower |
| TMR set_edge unflagged | 11/1771 = 0.62% (0.35-1.11) | 7/2105 = 0.33% (0.16-0.68) | 1.9x lower, intervals overlap |
| `pins` region TMR wrong (all kinds) | 6/9 (6/8 seu, all silent) | 0/18 (0/14 seu, 0/2 set, 0/2 set_edge) | SPOF eliminated |
| `engines` region TMR wrong (all kinds) | 0/2596 (0/1131 seu) | 0/2103 (0/716 seu) | 0% in both |

In v3.1, TMR cuts the overall upset AVF by 8.5x (4.26% to 0.50%), and the
unflagged upset rate by the same, since on one engine nothing is flagged.
Triplicating the pin registers removed the v2 pin-register SPOF completely
(6/8 to 0/14 TMR SEU, and 0/23 plain because the pad voter outvotes a
single copy flip even in plain mode). That took TMR wrong data from 0.41%
to 0.10%, but the unflagged TMR rate did not fall (0.55% to 0.50%): the
failures left are lost host writes from the single copy SPI port, which
the TMR flag does not cover. An earlier version of this page reported the
4.1x as a cut in silent upsets, counting wrong data only.

**v3.4 (`eng25b`, 7,200 runs, seed 2424, 78 controls all clean,
`docs/seu_gl.csv` on this branch).** Triplicating the 27 host SPI frame
flops and 4 control flops halves TMR upsets reaching a pin against v3.3
(`0.39%` -> `0.20%`) and cuts total TMR failures from 17/3,864 (`eng24`) to
12/3,860 (`eng25b`):

| mode | fault | runs | wrong | unflagged | silent | lost | unflagged with write count |
| --- | --- | --- | --- | --- | --- | --- | --- |
| TMR | seu | 1024 | 2: 0.20% (0.05-0.71) | 2: 0.20% (0.05-0.71) | 2 | 0 | 2: 0.20% (0.05-0.71) |
| plain | seu | 1146 | 51: 4.45% (3.40-5.80) | 51: 4.45% (3.40-5.80) | 18 | 33 | 48: 4.19% (3.17-5.51) |
| TMR | set | 810 | 2: 0.25% (0.07-0.90) | 1: 0.12% (0.02-0.70) | 1 | 0 | 1: 0.12% (0.02-0.70) |
| plain | set | 970 | 4: 0.41% (0.16-1.06) | 4: 0.41% (0.16-1.06) | 1 | 3 | 4: 0.41% (0.16-1.06) |
| TMR | set_edge | 2026 | 8: 0.39% (0.20-0.78) | 6: 0.30% (0.14-0.64) | 1 | 5 | 4: 0.20% (0.08-0.51) |
| plain | set_edge | 1146 | 22: 1.92% (1.27-2.89) | 22: 1.92% (1.27-2.89) | 14 | 8 | 22: 1.92% (1.27-2.89) |

In v3.4 (`eng25b`), TMR cuts the upset AVF by 22.3x (`4.45%` to `0.20%`).
Host SPI SEUs dropped to 0/50 in TMR mode (control flops 0/8, pin copies
0/24, latches 0/357, clock gates 0/25, inside engines 0/2,010). The only
two TMR upsets that reached a pin (`_74943_` = `tx_lo[33]`, `_74949_` =
`tx_lo[39]`) uncovered a pre-existing single-copy TX staging mux at
`src/vhdl/pemu_core.vhdl:445` (`tx_word` muxes `tx_lo(0)` before
broadcasting to all three TX FIFOs even though `tx_lo(0..2)` are all
written in TMR mode). In the paired host-port campaign (593 faults + 7
clean controls each, seed 77, 900-clock window), hidden failures after
`wr_cnt` fell from 26 (`eng24`) to 11 with CRC off and to 9 with CRC on
(0/593 flop SEUs, 9 combinational `set_edge` pulses on `addr_n`).
`python3 tools/avf.py` reproduces the full v3.4 element and region tables
from `docs/seu_gl.csv`.

**Upsets by what was flipped (v3.1 `eng22`):**

| mode | element | runs | wrong | silent |
| --- | --- | --- | --- | --- |
| TMR | flop (`dfrbpq`) | 647 | 5: 0.77% (0.33-1.80) | 1: 0.15% (0.03-0.87) |
| plain | flop (`dfrbpq`) | 705 | 19: 2.70% (1.73-4.17) | 8: 1.13% (0.58-2.22) |
| TMR | latch (`dlhrq`) | 318 | 0: 0.00% (0.00-1.19) | 0 |
| plain | latch (`dlhrq`) | 394 | 29: 7.36% (5.17-10.37) | 20: 5.08% (3.31-7.71) |
| TMR | clock gate (`lgcp`) | 30 | 0: 0.00% (0.00-11.35) | 0 |
| plain | clock gate (`lgcp`) | 28 | 0: 0.00% (0.00-12.06) | 0 |

The latches are the program and configuration of the three engines. In
plain mode only engine 0's third of them matters, so per latch of the
running engine the AVF is about three times the 7.36%. In TMR mode 0 of 318
latch upsets reached the pins (outvoted by the other two banks); a latch
keeps its wrong bit until the host rewrites it (section 3).

**By region (v3.1 `eng22`).** Regions are as `tools/seu_campaign.py` labels
them: a state element by the register it is in, a gate by what it feeds.
Shares are of the 54,487 cells with an output and of the 5,523 state elements.

| region | cells | share | state | share | TMR seu wrong | plain seu wrong | TMR all kinds wrong | plain all kinds wrong |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| engines | 25332 | 46.5% | 4001 | 72.4% | 0/716: 0.00% (0-0.53) | 40/808: 4.95% (3.66-6.67) | 0/2103: 0.00% (0-0.18) | 44/1786: 2.46% (1.84-3.29) |
| shared | 11579 | 21.3% | 33 | 0.6% | 0/7 | 0/9 | 0/649: 0.00% (0-0.59) | 6/451: 1.33% (0.61-2.87) |
| pins | 104 | 0.2% | 104 | 1.9% | 0/14: 0.00% (0-21.53) | 0/21: 0.00% (0-15.46) | 0/18: 0.00% (0-17.59) | 0/23: 0.00% (0-14.31) |
| voter | 2403 | 4.4% | 0 | 0 | - | - | 1/127: 0.79% (0.14-4.33) | 1/98: 1.02% (0.18-5.56) |
| tmr | 92 | 0.2% | 18 | 0.3% | 0/3 | 0/5 | 0/7 | 0/10 |
| host | 1540 | 2.8% | 227 | 4.1% | 5/45: 11.11% (4.84-23.50) | 8/54: 14.81% (7.70-26.60) | 9/124: 7.26% (3.87-13.22) | 13/99: 13.13% (7.84-21.18) |
| dac | 283 | 0.5% | 35 | 0.6% | 0/9 | 0/5 | 0/26 | 0/19 |
| dbg | 63 | 0.1% | 18 | 0.3% | 0/3 | 0/3 | 0/6 | 0/7 |
| reset | 1636 | 3.0% | 0 | 0 | - | - | 1/90: 1.11% (0.20-6.03) | 1/57: 1.75% (0.31-9.29) |
| clock | 1062 | 1.9% | 0 | 0 | - | - | 2/62: 3.23% (0.89-11.02) | 3/36: 8.33% (2.87-21.83) |
| time | 10213 | 18.7% | 1015 | 18.4% | 0/182: 0.00% (0-2.07) | 0/204: 0.00% (0-1.85) | 0/716: 0.00% (0-0.53) | 0/564: 0.00% (0-0.68) |
| insync | 84 | 0.2% | 60 | 1.1% | 0/14 | 0/14 | 0/17 | 0/15 |
| irq | 88 | 0.2% | 8 | 0.1% | 0/2 | 0/4 | 0/3 | 0/10 |

In plain mode, upsets in engine 0, the one running: 40 of 260 reached the
pins, 15.4% (11.5-20.3).

**What the region table says.**

- Upsets in the engines never reached the pins in TMR mode, 0 of 2,103 runs
  of any kind (0 of 4,699 across both v2 and v3.1 campaigns combined). The
  vote does what it was built for.
- Triplicating the pin registers in `src/pin_copies.v` eliminated the v2
  #1 SPOF (`pins`: 6/8 TMR SEU wrong in v2 -> 0/14 in v3.1).
- The new #1 residual SPOF in v3.1 is the single-copy host SPI port (9 of the
  13 total TMR failures: 5 SEUs in `addr[1,8,14,15]`, `u_host.bits[4]` and
  `u_core.bus_wdat[5]`, plus 4 `set_edge` pulses). Eight of those nine host
  faults were lost writes with the port still answering and no flag, which
  a host timeout does not catch; one (`bus_wdat[5]` mid-push) was wrong
  data. The remaining four TMR failures were all
  `set_edge` pulses on the clock tree (2), reset tree (1) and voter (1).
- Weighting each region's measured upset AVF by its share of the state gives
  0.46% for TMR and 4.20% for plain, against the 0.50% and 4.26% measured
  over all runs, confirming the uniform sampling and region labels agree.
- The new v3.1 sigma-delta DAC (`dac`, 283 cells) and hardware debugger
  (`dbg`, 63 cells) caused 0/26 and 0/6 failures. The time unit (18.4% of
  state) showed 0/716 because `uart_tx` does not use it; a protocol reading
  stamps would see its upsets in both modes.
- Program-latch fetch parity (~+3.1k um2) was evaluated as a potential v3.2
  addition and rejected on these measurements: `dlhrq` already has 0/318
  TMR failures (outvoted and flagged for scrubbing), while adding ~3.1k um2
  would push core utilization past the measured ~62.2% Metal3 routing knee
  (`docs/architecture.md`).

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
| pin out register | v2: one copy (34 flops with dir/od). v3.1: three copies of the 30 pad-facing bits (90 kept flops in `src/pin_copies.v`) | v2: wrong level on pad until rewritten. v3.1: single copy upset outvoted in both TMR and plain mode (0/18 TMR, 0/23 plain) | v2: silent (6/6). v3.1 TMR: copy off the vote names its engine and counts (proved and tested) | **verified closed in v3.1**: copy k follows engine k alone in TMR mode, and a resync rewrites the copies from their vote. Still open: two copies flipped in the same bit before rewrite/resync |
| pin direction and open drain registers | in the 34 above; tripled with them in v3 | v2: a pin turned to an output or input, which can fight the bus or go quiet; persists. v3: outvoted | v2: none on chip; readback of 0x8012-0x8015 where the protocol keeps them static. v3: as pin out | v3 as pin out; host readback and rewrite stay in the scrub, since a copy nothing writes stays wrong until a resync; board level series resistors limit a fight on a shared line |
| voter gates | 565 cells in v2 | v2: a wrong bit into the pin register on one clock edge, then as above. v3: the voter sits between the copies and the pads, so a pulse is not stored: it shows on the pad while it lasts, and the loop back of pins 4 to 9 or the DTC's change detect can catch it on an edge | none, silent (3 of 3 in v2) | none on chip; only pulses that straddle a clock edge mattered (set_edge), which delays would filter further |
| host SPI port and host registers | v3.4: 1871 cells, 324 flops (27 frame/address flops + 4 control flops triplicated in `tmr_copies`) | v3.1-v3.3: lost or misaddressed writes were the #1 residual (26 hidden after `wr_cnt` in paired v3.3 runs). v3.4: 0/50 TMR host SEUs in main campaign, 0/593 hidden host SEUs with CRC + `wr_cnt` on; 9 combinational `set_edge` pulses on `addr_n` remain | host write count (`0x8007`, `write_checked`), SPI CRC-8 (`0x8004`), ID (`0x8000`) and scratch (`0x8001`) readback | triplicated frame state + `wr_cnt` + CRC-8; write lock blocks program/config corruption while engines run (formal proof) |
| TX staging mux (`tx_lo(0)`) | 16 flops in `pemu_core.vhdl:445` | in TMR mode, an upset in `tx_lo(0)` between `TX_LO` and `TX_HI` writes corrupts `tx_word` broadcast to all three engines (2/1024 TMR SEUs in `eng25b`) | none on chip; end-to-end protocol CRC/parity sees corrupted payload | protocol framing checks; per-engine `tx_lo(k)` feed planned for v4 |
| reset tree and synchroniser | 1625 cells | part of the chip reset mid run; engines or pin state at reset values | partly: an engine reset alone is outvoted and flagged, the pin register reset is not | host reinitialises: id check, reload, TMR on, resync |
| clock tree | 1072 cells | an extra or missing edge on some flops | not on chip | no on chip protection; nothing seen in 82 runs, but with no delays the campaign cannot judge it. A clean board clock and supervisor |
| TMR mode bit and control flops (`tmr`, `lk_open`, `wdt_safe`, `fault_pin`) | v3.4: 4 triplicated flops (12 kept flops in `u_ctl`) | single upset masked and healed on the next clock (0/8 TMR SEUs in `eng25b`) | readback of `0x8018` / `0x8006` | triplicated in v3.4 (`formal/tmr.sby` proved); host rewrites during periodic scrub |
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
| A5 | N = 5688 state elements (3579 flops, 1980 latches, 129 clock gates), N_e = 1335 an engine | eng25b post-CTS netlist, `tools/avf.py` |
| A6 | f_d, the fraction of engine upsets that leave the engine out of step until repaired, lies between 0.15 and 1. 15.1% (13.2-17.3) of TMR engine upsets raised the flag inside the window, a lower bound since latent ones count as masked; 1 is the worst case | `docs/seu_gl.csv`, 171 of 1131 |
| A7 | the host scrubs and resyncs every T days, and a scrub fully repairs | host design choice |
| A8 | transients are left out of the totals: their rate per cell is as unknown as lambda and their width assumed | section 2 |

**Formulas.** Rates are output corrupting events a year, Y = 365.25 days.

Direct, one upset enough (v3.4 `eng25b` campaign, `python3 tools/avf.py --budget`):

    R_plain = lambda * N * Y * A_plain        A_plain = 0.0445 (0.0340-0.0580)
    R_tmr,1 = lambda * N * Y * A_tmr          A_tmr   = 0.0020 (0.0005-0.0071)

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
interval (`python3 tools/avf.py --budget` on v3.4 `eng25b`):

| lambda (/bit/day) | upsets on the chip a year | plain, wrong / unflagged | TMR, wrong / unflagged |
| --- | --- | --- | --- |
| 1e-9 | 0.0021 | 9.2e-5 (7.1e-5-1.2e-4) | 4.1e-6 (1.1e-6-1.5e-5) |
| 1e-8 | 0.021 | 9.2e-4 (7.1e-4-1.2e-3) | 4.1e-5 (1.1e-5-1.5e-4) |
| 1e-7 | 0.21 | 0.0092 (0.0071-0.012) | 4.1e-4 (1.1e-4-1.5e-3) |
| 1e-6 | 2.1 | 0.092 (0.071-0.12) | 0.0041 (0.0011-0.015) |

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

- The chip is small: 5523 state elements. At any lambda the expected
  number of upsets a year is 5523 * 365 * lambda, about 2e6 lambda.
- TMR mode lowers the direct upset rate by 8.5x for any wrong output
  (`0.50%` vs `4.26%`), and the unflagged rate as much. With pin registers
  triplicated in v3.1, what remains is the single-copy host SPI port (lost
  writes, unflagged), plus `set_edge` pulses on the clock tree, reset tree
  and pad voter.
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
| F4 | upset in shared pin, direction or open drain register | SEU | one pad wrong until rewritten | wrong level, silent; a direction flip can fight a shared bus | v2: none on chip; readback of static direction and open drain. v3.1: in TMR mode the copy's engine is named | v3.1: three copies voted at the pads (`src/pin_copies.v`), so one upset is masked in either mode (0/18 TMR, 0/23 plain); protocol checks (parity, CRC) at the far end; host rewrites; series resistors on shared lines | 3 / 3 in v2; 4 / 4 in v3.1 for a single upset | v2: 6/8 (75%) of upsets here reached a pad, most of the TMR residual. v3.1: 0/14 TMR SEU, taking TMR wrong data from 0.41% to 0.10% (unflagged TMR upsets 0.55% to 0.50%, as lost host writes took their place) |
| F5 | pulse in a voter gate | SET on a clock edge | one wrong bit into the pin register | as F4 | none | none on chip; electrical masking not modelled, so 11% of edge pulses is an upper estimate | 3 / 3 | small area, 1.1% of cells |
| F6 | pulse or upset on the clock tree | SET | extra or lost edge in a group of flops | engines may be upset alike, defeating the vote, or a pin register bit flips | flag if engines differ; otherwise none | none on chip; a clean board clock | 3 / 3 | 0 of 51 TMR runs, but the zero delay simulation cannot judge clock pulses; open |
| F7 | pulse on the reset tree | SET | a group of flops reset mid run | engines reset alone are outvoted; pin and host state reset is not; 5.2% of faults there wrong, one flagged | partly the flag; id and configuration readback | host reinitialisation; external reset held clean | 3 / 3 | the one TMR set (not on an edge) that reached a pin was here |
| F8 | TMR mode bit flipped | SEU in 0x8018 bit 0 | vote off, engine 0 alone | none until a second upset in engine 0, then as plain mode | readback of 0x8018 | host rewrites it every scrub | 4 latent, then 3 | one flop; found by hand, not in the campaign sample |
| F9 | host port upset or hang | SEU or SET in the SPI target or host registers | frames lost or misaddressed; port stops answering | TMR: 6.1% of faults there wrong, mostly lost writes with the port answering and no flag; programs protected by the lock | not by the id read or a timeout: the port keeps answering, and the TX level cannot tell a dropped push from one already taken; only an end to end check in the protocol sees it | host resets or power cycles the chip; the write lock stops a stray frame changing a running program (formal proof) | 3 / 3 | lost writes are silent unless the host checks; SPI CRC-8 does not catch them (paired runs) |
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
