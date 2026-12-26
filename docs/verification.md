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
simulated delay line has 180 ps taps (the routed v3.1 layout measures 138 to
142 ps typical, 92 to 94 ps fast, 221 to 227 ps slow), works out how many taps an edge got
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
| top | hardware debugger: single-step (`0x801e`) advances a stopped engine by exactly 1 clock; a breakpoint (`bp_pc` + `bp_en`) halts the engine on exact PC match and raises uo[1] |
| top | pin 19 coincidence: outputs `A XOR B` when mode bit 15 is 0 and `A AND B` when mode bit 15 is 1 |

All four proof tasks pass (`make formal`, 75 assertions total: `engine` 6,
`engine_eq` 40, `host` 1, `top` 28), and every new v3.1 property was checked
against a deliberate mutation.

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

## Post-layout RC PEX (ngspice + PSP 103.6)

OpenSTA checks the routed layout with NLDM cell tables. To verify transistor
physics, pulse survival and even-inverter rise/fall cancellation directly,
`scripts/pex_sim.py` extracts the routed TDC line 0 (384 `buf_1` + 192
`dfrbpq_1` snap-flop loads), the 8-bit x 4-inv DTC (1,024 `inv_1` + 8
`mux2_1`) and the `half_tap` / interleaved `ch2-ch1` launch path together
with all 1,429 routed OpenRCX SPEF RC nets and runs `ngspice` transient
sweeps with the IHP SG13CMOS5L PSP 103.6 MOS models (`mos_ff` 1.32 V -40 C,
`mos_tt` 1.20 V 25 C, `mos_ss` 1.08 V 125 C):

| Macro (routed `eng22e` SPEF) | Fast (1.32 V, -40 C) | Typ (1.20 V, 25 C) | Slow (1.08 V, 125 C) | OpenSTA agreement / check |
| --- | --- | --- | --- | --- |
| TDC line 0, 192 taps (rise / fall) | 18.159 / 17.797 ns (94.6 / 92.7 ps/tap) | 27.550 / 26.780 ns (143.5 / 139.5 ps/tap) | 43.701 / 42.471 ns (227.6 / 221.2 ps/tap) | 0.9 to 1.7% vs OpenSTA; 2.55 ns pulse survives cleanly (`1.320 ns` out at slow) |
| 8-bit x 4-inv DTC span (code 255 - 0) | 21.791 / 21.798 ns (85.5 ps/unit) | 32.769 / 32.787 ns (128.5 ps/unit) | 51.809 / 51.846 ns (203.2 ps/unit) | 0.03 / 0.05 / 0.07% r/f asymmetry; 3.0 ns pulse survives all 1,024 inverters (`3.10-3.21 ns` out) |
| `u_htap` + `ch2-ch1` launch skew (`eng22e`) | `u_htap` 149.9 / 101.7 ps; skew 710.2 / 589.0 ps | `u_htap` 253.8 / 167.5 ps; skew 1105.6 / 873.8 ps | `u_htap` 436.2 / 287.2 ps; skew 1756.6 / 1300.4 ps | within 0.4% of OpenSTA (`1100.8 / 883.0 ps` typ) |

## v3.2 additions

What changed against v3.1 and how each part is checked:

- FIFO join (`fjoin_tx`, `fjoin_rx`): `formal/engine_eq` holds the engine to the
  independent spec with the join bits free, 40 asserts, including the borrowed
  slots; `tools/test_v32_model.py` and `test/test_v32.py::fjoin_tx_rx_lockstep`
  fill, drain and block the joined FIFOs in the model and in lockstep with the
  RTL.
- Vernier trims (`u_vtrim` on channel 2, `u_uo3_trim` on `uo[3]`): lockstep
  sweeps both codes (`vernier_ch2_and_uo3_skew_sweep`: channel 2 minus channel 1
  codes monotonic, `uo[3]` lands exactly `90 ps` a unit in the RTL cell model);
  routed delays by `scripts/sta_tdc_audit.sh` and PSP 103.6 `scripts/pex_sim.py`
  (table below).
- SPI CRC-8 and watchdog: `formal/host` proves a bad frame never writes and a
  good one always does; `formal/top` proves a bad frame sets `crc_err` and the
  interrupt, and that `wdt_safe` forces every `uio` output enable and
  `uo[7:2]` low. Lockstep: `spi_crc8_accept_and_reject`,
  `wdt_safe_hiz_and_auto_resync`.
- Breakpoint match is registered a clock early (`bp_eq`); `formal/top` proves
  `bp_eq` tracks the PC and the halt still lands on the exact PC.
- Program reads go through the engine's instruction register instead of the
  latch array, which takes the false `prog_mem` to `reg_dat` path out of timing.
  `rev_cap_and_prog_readback` reads every bank back over SPI.
- Mutations: each new property fails on a deliberate break (FIFO capacity,
  CRC compare, watchdog output enable, CRC error flag, `bp_eq`), 5 of 5.

Counts on commit `1c9d3ff`: `make formal` 86 asserts (`engine` 8, `engine_eq`
40, `host` 3, `top` 35); `make ip` 4/4; `make test` in CI green (65 cocotb
tests, with `test_v32` 6/6); `make gl` 5 pass and 60 skipped on the `eng23c`
netlist (the RTL-only lockstep tests skip at gate level), `make sdf` 1/1.

Routed Vernier trims, `eng23c` (a unit is two `inv_1`):

| Trim | Corner | OpenSTA ps a unit (rise / fall) | PSP 103.6 span, 15 units | r/f asymmetry |
| --- | --- | --- | --- | --- |
| channel 2 `u_vtrim` | fast | 48.9 mean | 656 / 660 ps | 0.57% |
| channel 2 `u_vtrim` | typ | 72.6 mean | 996 / 1002 ps | 0.61% |
| channel 2 `u_vtrim` | slow | 116.2 mean | 1583 / 1594 ps | 0.71% |
| `uo[3]` `u_uo3_trim` | fast | 47.6 mean | 661 / 665 ps | 0.51% |
| `uo[3]` `u_uo3_trim` | typ | 70.4 mean | 1003 / 1009 ps | 0.58% |
| `uo[3]` `u_uo3_trim` | slow | 111.9 mean | 1594 / 1604 ps | 0.58% |

One unit is about 0.49 of a TDC tap in every corner. The routed channel 2 minus
channel 1 skew with the trim at 0 is 4.84 / 5.10 taps (fast, rise / fall),
5.05 / 5.25 (typ) and 5.10 / 5.25 (slow). A unit is about half a tap, so the
trim can set the fractional part of the skew to near one half on average but
cannot remove the 0.2 tap rise against fall difference, which comes from the
asymmetric mux and wire path. `host/tdc_cal.interleave_cal` picks the code that
puts both edges closest to 0.5, and its model test uses an invented skew, not
silicon.

The Tiny Tapeout `precheck` passes on `eng23c` (KLayout SG13CMOS5L DRC,
pin label overlap, zero area, top cell name, forbidden layers, boundary, pins
against the LEF and the 8x4 template, Verilog syntax: 0 errors). The
gate-level SEU campaigns and RTL-to-netlist equivalence proof (completed on
v3.4 `eng25b`) are below.

v3.3 (`eng24`, archived on `v3.3-silicon`): 0 Magic DRC, 0 Netgen LVS, 0
routing DRC, 0/0 antenna; setup met at the fast and typical corners and
-4.6285 ns at the slow one (46.96 MHz at 1.08 V and 125 C), 0 hold violations
at all three; 63.41% utilisation, 55,323 cells. The Tiny Tapeout `precheck`
passes with 0 errors; `make gl TAG=eng24` gives 7 passes (the 65 RTL only
tests skip) and `make sdf TAG=eng24` 1 of 1. `make formal` proves 88
assertions (engine 8, engine_eq 40, host 3, top 37), the two write count
properties among them, each failing on a deliberate mutation before it was
reverted.

### v3.4 (`eng25b`) additions

v3.4 (`eng25b`, the submitted layout in `gds/`) closes the host-port address
SPOF measured on v3.3 and adds live voter BIST without hurting timing:

- **Host SPI frame state and control flop TMR (`tmr_copies`):** all 27 SPI
  frame flops (`bits`, `rd`, `md`, `addr[15:0]`, `fetch`) and 4 control flops
  (`tmr`, `lk_open`, `wdt_safe`, `fault_pin`) are triplicated with kept
  `dfrbpq` cells and 2-of-3 voted (`formal/tmr.sby`, 5 assertions proving any
  single-copy upset is masked and healed on the next clock).
- **Hardware TMR fault pin (`0x8018[1]`) and 0-flop BIST injector
  (`0x8018[13:12]`):** `uo[6]` outputs `tmr and or(tmr_fault)` when enabled
  (forced low in `wdt_safe`). Writing `1`/`2`/`3` to `0x8018[13:12]` in TMR
  mode when no fault is active inverts one bit of copy 0/1/2's pin-copy
  register on that clock so the voter flags it, increments `seu_cnt` and
  raises `uo[6]` with zero pad glitch; a second injection before resync is
  blocked. Proved by 5 PSL assertions in `formal/top.sby` and verified in
  gate-level simulation (`test_v34.bist_fault_injector_live`).
- **Standalone 14-bit ring counter (`0x8008`, `0x802f[13]`)** and revision
  registers (`0x8002 = 0x0340`, `0x8009 = 0x001f`).
- **Signoff (`eng25b`):** 0 Magic DRC, 0 Netgen LVS, 0 routing DRC, 0/0
  antenna, 0 power grid violations, Tiny Tapeout `precheck` passed with 0
  errors; 0 hold violations at all three corners (+0.0572 / +0.2630 / +0.5714
  ns); 60 MHz met at fast and typical (75.76 MHz typical Fmax) and -4.4051 ns
  at slow (47.46 MHz, 266 paths, +223 ps faster than `eng24`); 64.12%
  utilisation, 56,196 standard cells (3,579 flops, 1,980 latches, 129 clock
  gates); worst VPWR IR drop 0.276 mV (0.02% of 1.2 V).
- **Routed timing and power (`eng25b`):** all three 192-tap TDC lines have 0
  out-of-order taps across all three corners (`t_res >= 11.80 / 9.11 / 4.54`
  ns fast/typ/slow); `vtrim_ch2` 49.4 / 73.5 / 117.8 ps/unit (`0.51` tap),
  `vtrim_uo3` 46.4 / 68.6 / 108.9 ps/unit (`0.48` tap), `ch2-ch1` bypass skew
  892.3 / 895.8 ps typ (3.5 ps / 0.02 taps r/f asymmetry); DTC stage 7
  84.9 / 122.3 / 190.6 ps/unit rise (84.7 / 121.8 / 190.0 ps fall). OpenSTA
  power at 60 MHz typ: 16.98 mW idle, 20.43 mW 1-engine, 26.55 mW active TMR
  (0.033 mW leak); fast 21.12 / 25.47 / 33.19 mW; slow 13.49 / 16.20 / 21.00
  mW.
- **Counts on v3.4 (`eng25b`):** `make formal` 110 assertions across 5 tasks
  (`engine` 8, `engine_eq` 40, `host` 4, `tmr` 5, `top` 53); `make ip` 4/4;
  `make test` 89 cocotb tests (80 main + 9 held-out, `test_v34` 8/8);
  `make gl TAG=eng25b` 9 pass (including live BIST on routed gates) and 80
  RTL-only tests skipped; `make sdf TAG=eng25b` 1/1; `pytest -q tools` 361
  tests (including 63 sigrok/held-out and C99 SDK parity).
- **v3.4 properties against hand mutants:** the vote, scrub, frame state,
  control reset and write mutants each give a real counterexample. Eight
  mutants of the fault pin and ring counter need a host write to reach,
  which the depth 2 base case of `formal/top.sby` cannot do, so those fail
  only the induction step and were run against `test_v34` instead: 7 of 8
  fail it. The one left moves the ring counter's edge detect one
  synchroniser stage earlier (`ro_s(1) /= ro_s(0)`); it counts the same
  edges a clock sooner and costs only metastability margin, which no
  simulation sees.
- **Bring-up errata (documented, no silicon change):** (1) hold `rst_n = 0`
  for at least 4 clocks with `cs_n = 1` so the 2-FF reset sync and SPI
  deselect settle; (2) wait at least 5 clocks after reset before reading TDC
  `hits`; (3) wait at least 36 clocks after a manual write to `cal`
  (`0x802C`) before reading `recip` (`0x802E`); (4) keep `clk >= 45` MHz at
  the fast corner if reading the 14-bit `ring_cnt` (`0x8008`) so the
  16,384-clock window does not saturate.

## Logic equivalence (RTL to routed netlist)

`formal/lec.py` proves logical equivalence between the unsynthesized RTL
(`src/generated/pemu.v` and `src/*.v`) and the routed post-PnR netlist
(`final/nl/tt_um_kfilipekk_pemu.nl.v`) using Yosys and Berkeley ABC in under
5 GB RAM:

- **Stage 2 (`06-yosys-synthesis` == `final/nl`, `abc cec`):** strips
  non-logical decap/fill/antenna cells, breaks the ring oscillator loop at
  `g[30].u_inv`, verifies all 5,688 state elements (3,579 flops, 1,980
  latches, 129 clock gates) 1-to-1 by cell type and instance name, and checks
  all 16,959 combinational output cones across 5,707 inputs unconditionally.
  On `eng25b`: `Networks are equivalent.` in 0.44 s.
- **Stage 1 (direct `src/` RTL == `final/nl`, `abc dsec` + `fraig` +
  `dprove`):** matches 3,525 flops by signed buffer/inverter graph plus 37
  reset-to-1 flops by AIGER fanin/fanout structural fingerprinting alongside
  all 1,980 latches and 129 clock gates (5,671 total cutpoints -> 5,691 PIs,
  16,834 POs), wraps the remaining merged reset synchronizers in an identical
  1-cycle power-on reset, and solves sequentially. On `eng25b`: `dsec`
  reduced 167,988 AIG nodes and 52 latches to 2 latches (4,778 nodes) in
  149.8 s; `fraig -C 500000` reduced the residual miter to 2 AND gates
  (`Proof = 41, Fail = 0, po0 -> 0`); `dprove` confirmed `UNSATISFIABLE` in
  0.01 s.
- **Non-vacuity negative test (`--neg-test`):** flips one real logic gate
  (`sg13cmos5l_and2_1 -> sg13cmos5l_or2_1`) in a copy of `final/nl` and
  requires both stages to reject it. Stage 2 `cec` caught it in 0.10 s (on
  `s_d_2566`) and Stage 1 direct `dsec` caught it in 79.94 s
  (`Networks are NOT EQUIVALENT after simulation.`), overall `neg-test PASS`.

## RTL mutation campaign

`tools/mutate.py` injects single-point textual mutations across the four core
VHDL files (1,121 sites on v3.4), synthesizes each mutant with GHDL, and runs
the cocotb regression in fail-fast stages. On a 100-mutant sample (`--seed 1`,
90 compiled, 10 `not_compiled`, 0 `timeout`), the cocotb suite killed **76/90
(84.4%, 95% CI 75.6-90.5%)** raw: `engine.vhdl` 25/27 (92.6%), `host_spi.vhdl`
5/5 (100.0%), `pemu_core.vhdl` 32/40 (80.0%), and `tdc.vhdl` 14/18 (77.8%).
Manual triage of all 14 survivors finds 6 provably equivalent mutants, 2
already killed by `formal/top.sby` (`bp_eq_tracks`), and 6 genuine cocotb test
gaps (watchdog auto-kick idle expiry, WDT safe-state `enable` check, WDT bit-8
W1C alone, cycle-0 `hr_rd` reset, ch1 tap-mask swap, and 7-cycle reset ring
holdoff), giving **76/84 (90.5%)** non-equivalent killed by cocotb and
**78/84 (92.9%)** with formal (`docs/mutation.md`).

## Against sigrok's decoders

`tools/test_sigrok.py` runs the same scenarios as the device model tests,
writes the model's pin trace out as a VCD at the chip's 60 MHz
(`tools/sigrok_check.py`, every change at its exact time on a 1 ns grid)
and decodes it with the stock `sigrok-cli` 0.7.2 protocol decoders
(libsigrokdecode 0.5.3), set as on a bench: baud from the NCO increment,
SPI mode 0 MSB first, CAN at the program's bit rate, USB low speed. A pass
means sigrok reads back exactly the bytes or frames the test sent, with no
warnings. Every family also has a broken case, one bit flipped in the
trace, one program word changed or the wrong SPI mode, which sigrok must
then read differently. 25 cases pass, in CI too.

Sigrok confirms uart_tx, uart_rx (a 2% fast sender), spi_ctrl, spi_target,
i2c against the register device, i2c against i2c_target engine to engine
(write, read, repeated start, NACK of another address), can_tx with
can_rx's ACK, onewire (reset, presence, Skip ROM, a read byte), nec_rx,
ws2812 and usb_ls_tx (DATA0, DATA1 with stuffing, ACK, sigrok checking the
CRC-16 itself). For the receive programs it decodes the same input the
program saw and has to agree with what the program pushed. Sigrok has no
decoder for MIL-STD-1553B, SpaceWire, AX.25 over AFSK, BPSK, optical PPM
or PN ranging; those keep only the decoders in the repo.

No program disagreed with sigrok on content. Two limits are worth knowing:

- CAN: the 0.5.3 decoder's CRC check is a stub that passes everything, and
  it reports no stuff errors, so the CRC-15 field is held to the test's
  CRC, which is pinned to the reveng CRC-15/CAN check value 0x059E.
- 1-Wire: the test asks for a 480 us reset, exactly the spec minimum, and
  the program holds it one clock longer (28801 clocks, 480.017 us). Sigrok
  counts a reset from 480 us, so at the model's rounded 16666 ps clock
  (479.997 us) it rejects the reset. The program is right, but one clock is
  35 ppm of margin: a host should ask for 490 us or more.

## Faults in the gate netlist

Injecting into flops of the RTL only finds what the vote was built to
catch. `tools/seu_campaign.py` injects into the post-CTS gate netlist with
behavioural models of the cells checked against the PDK's on every input.
One fault a run, on a cell picked uniformly at random, at a random time in
the first 680 clocks of `uart_tx` sending four bytes, two of them pushed
over SPI while it runs: a bit flip in a flop or latch (`seu`), a 300 ps
pulse on a cell's output at any time (`set`) or across a rising clock edge
(`set_edge`). Each run is compared with an undisturbed one on every output
for 760 clocks. In TMR mode all three engines run and uo[1] going high is
the flag; plain mode is engine 0 alone with TMR off.

Three campaigns, one a netlist: v2 (`eng20`, 52,251 cells, 7,216 runs, 72
controls), v3.1 (`eng22`, 54,487 cells, 7,200 runs, 77 controls) and v3.2
(`eng23c`, 55,205 cells: 3,476 flops, 1,980 latches, 129 clock gates; 7,200
runs, seed 2323, 74 controls). Every control came out clean.

How a run is classed. **Wrong**: any output differs from the undisturbed
run. **Unflagged**: wrong, the fault flag (uo[1], TMR mode only) never rose,
and the host port still answers; it splits into **wrong data** (every UART
byte still went out) and **lost** (fewer than the four bytes decode, with the
port still answering, so a host timeout does not see it: in TMR mode 6 of
the 7 v3.2 runs are a host write over SPI that was dropped, on one engine
22 of 25 are garbled frames). **Hang**: the host port stopped answering. The
tables before 2026-12-17 called the lost runs hangs and gave "silent" as
wrong data only. No run hung in v3.1 or v3.2; 2 did in v2 (TMR
`set_edge`). Rates are
unflagged / wrong, Wilson 95% intervals for v3.2:

| mode | fault | v2 | v3.1 | v3.2 runs | v3.2 wrong | v3.2 unflagged | of which wrong data / lost |
| --- | --- | --- | --- | --- | --- | --- | --- |
| TMR | seu | 0.55% / 0.55% | 0.50% / 0.50% | 1054 | 0.47% (0.20-1.11) | 0.47% (0.20-1.11) | 1 / 4 |
| plain | seu | 5.32% / 5.32% | 4.26% / 4.26% | 1088 | 2.94% (2.09-4.12) | 2.94% (2.09-4.12) | 20 / 12 |
| TMR | set | 0.00% / 0.08% | 0.00% / 0.00% | 814 | 0.00% (0.00-0.47) | 0.00% (0.00-0.47) | 0 / 0 |
| plain | set | 0.13% / 0.13% | 0.11% / 0.11% | 942 | 0.32% (0.11-0.93) | 0.32% (0.11-0.93) | 1 / 2 |
| TMR | set_edge | 0.62% / 0.79% | 0.33% / 0.38% | 2059 | 0.34% (0.16-0.70) | 0.29% (0.13-0.63) | 3 / 3 |
| plain | set_edge | 1.54% / 1.54% | 1.63% / 1.63% | 1169 | 1.63% (1.04-2.52) | 1.63% (1.04-2.52) | 8 / 11 |

What TMR does. Faults in the engines never reached the pins in TMR mode: 0
of 2,093 in v3.2 across all fault kinds (0 of 749 upsets), 0 of 2,103 in
v3.1 and 0 of 2,596 in v2, against 32 of 254 engine 0 upsets in plain mode
(v3.2). Program and configuration latches: 0 of 364 TMR upsets, 18 of 380
in plain mode. Upsets reaching a pin drop from 2.94% on one engine to 0.47%
in TMR mode, about 6x.

What TMR does not do. It masks faults where there are three copies, and it
flags what it masks; it neither masks nor flags the single copy logic, and
in all three versions almost every TMR failure left is unflagged. The
unflagged TMR upset rate did not move between versions within the
intervals (0.55%, 0.50%, 0.47%). Triplicating the pin registers in v3.1
did remove the v2 pin register failures (6 of 8 TMR upsets there in v2, 0
of 14 in v3.1, all wrong data), and the earlier "4.1x fewer silent TMR
upsets" came from counting wrong data only: what replaced them are lost
host writes. In v3.2 the 12 TMR failures are the host SPI port 8 (7 lost
writes, 1 wrong data from the frame bit counter `u_host.bits[2]`), voter
gates 3 (`set_edge`, wrong data) and the reset tree 1 (`set_edge`, flagged).
v3.1's 13 were the host port 9, the clock tree 2, the reset tree 1 and a
voter gate 1.

![where the faults that reached the pins were, TMR mode](seu_map_tmr.svg)

Every fault injected in TMR mode, at its cell's place on the routed die
(`tools/plot_seu_map.py`, `docs/seu_map_plain.svg` for one engine): the
engines are spread over the whole die, unfenced, and none of the red dots,
the faults that reached a pin, is in one.

SPI CRC-8 against the host port faults. A paired run of 600 faults in the
host port's 1,925 cells only, TMR mode, seed 77, a 900 clock window so the
longer CRC frames fit, once with CRC off and once on (`seu_campaign.py run
--region host --mode tmr [--crc] --window 900`; 8 controls each, clean):

| host port faults | runs | correct | wrong, flagged | unflagged |
| --- | --- | --- | --- | --- |
| CRC off | 592 | 548 (92.6%) | 2 (0.34%) | 42 (7.09%, 5.29-9.45) |
| CRC on | 592 | 533 (90.0%) | 14 (2.36%) | 45 (7.60%, 5.73-10.02) |

CRC turns corrupted frame contents into a flagged error (2 to 14), but the
unflagged rate does not fall: 30 of the 42 unflagged faults stay unflagged
with CRC on. Most are upsets in the frame bit counter and address registers
that end a frame early or late, so the frame is never checked, and a frame
that never completes is a lost write. CRC alone cannot close this, and the
TX level in an engine's status word cannot tell a dropped push from a word
the engine has already taken.

v3.3: the write count. The host port counts every write word it takes
(0x8007, `write_checked` in `host/pemu.py`), so a host that reads it before
and after a batch sees a write that went missing. The same campaign on the
v3.3 netlist (`eng24`, 55,323 cells, 7,200 runs, seed 2424, 78 controls
clean), with the testbench host reading the count after every run:

| mode | fault | runs | wrong | unflagged | unflagged with the count checked |
| --- | --- | --- | --- | --- | --- |
| TMR | seu | 1022 | 0.39% (0.15-1.00) | 0.39% (0.15-1.00) | 0.00% (0.00-0.37) |
| TMR | set | 814 | 0.37% (0.13-1.08) | 0.12% (0.02-0.69) | 0.12% (0.02-0.69) |
| TMR | set_edge | 2028 | 0.49% (0.27-0.91) | 0.35% (0.17-0.71) | 0.25% (0.11-0.58) |
| plain | seu | 1150 | 4.78% (3.69-6.17) | 4.70% (3.62-6.08) | 4.70% (3.62-6.08) |

All four TMR upsets that reached a pin were dropped host writes, and the
count shows each of them. The six TMR failures it leaves hidden are pulses,
not upsets: three in the pad voter, two in host port logic and one in
logic shared by the engines. Engines in TMR mode: 0 of 2,025 faults reached
a pin. The paired runs into the host port say where the count stops: of 34
unflagged failures in 592 faults (CRC off; the same 34 with CRC on) it
shows 8, the dropped writes (upsets in the bit counter, `rd` and the input
synchronisers), and misses 26, writes that land and are counted but at the
wrong address (upsets in `addr`, and pulses in the logic in front of it).
Those need the address register itself voted.

v3.4 (`eng25b`, `docs/seu_gl.csv` on this branch): triplicating the 27 host
SPI frame flops and 4 control flops cuts total TMR failures from 17/3,864
(`eng24`) to 12/3,860 (`eng25b`, 56,196 std cells, 55,366 labelled post-CTS
cells, 7,200 runs, seed 2424, 78 controls all clean):

| mode | fault | runs | wrong | unflagged | unflagged with the count checked |
| --- | --- | --- | --- | --- | --- |
| TMR | seu | 1024 | 0.20% (0.05-0.71) | 0.20% (0.05-0.71) | 0.20% (0.05-0.71) |
| TMR | set | 810 | 0.25% (0.07-0.90) | 0.12% (0.02-0.70) | 0.12% (0.02-0.70) |
| TMR | set_edge | 2026 | 0.39% (0.20-0.78) | 0.30% (0.14-0.64) | 0.20% (0.08-0.51) |
| plain | seu | 1146 | 4.45% (3.40-5.80) | 4.45% (3.40-5.80) | 4.19% (3.17-5.51) |

Host-port SEUs dropped to 0/50 in TMR mode (control flops 0/8, pin copies
0/24, program/config latches 0/357, clock gates 0/25, inside the three
engines 0/2,010). The only two TMR upsets that reached a pin (`tx_lo[33]`
and `tx_lo[39]`) uncovered a pre-existing single-copy staging mux at
`src/vhdl/pemu_core.vhdl:445`: although `tx_lo(0..2)` is written identically
in TMR mode, `tx_word` muxes `tx_lo(0)` before broadcasting to all three TX
FIFOs. The remaining 10 TMR failures are all 300 ps transients (3 flagged:
clock buffer, `crc_en`, reset buffer; 7 unflagged: 1 `set` in the pad voter
and 6 `set_edge` pulses in combinational host/reset logic, 2 of which the
write count catches). In the paired host-port campaign (593 faults + 7 clean
controls each, seed 77, 900-clock window), hidden failures after `wr_cnt`
dropped from 26 (`eng24`) to 11 with CRC off (1 data-bit SEU + 10 `set_edge`)
and to 9 with CRC on (0/593 flop SEUs, 9 `set_edge` pulses on combinational
`addr_n`).

What it leaves out: no delays, so no electrical masking of pulses;
cells sampled uniformly, not by area; one workload; faults left latent at
the end of a run are not counted, and a flip in a flop never yet written
counts as masked. `docs/seu_gl.csv` has every v3.4 (`eng25b`) run (earlier
campaigns are archived on their version branches), and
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
python3 -m pytest -q tools      #model, assembler, wcet, sdk, programs, sigrok (361 tests in ci)
make test                       #rtl: unit, lockstep, random, fault, v3.1-v3.4, i2c doctor, time codes, held-out (89 tests)
RANDOM_SEEDS=200 make test      #more seeds
RANDOM_ONLY=1003 make test      #replay one
make formal                     #110 psl assertions across 5 tasks
python3 formal/lec.py <build>   #rtl-to-routed-netlist lec (--neg-test for 1-gate planted fault)
make ip                         #wishbone b4, axi4-lite and 2/32/4 param synth
```
