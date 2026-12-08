![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg) ![](../../workflows/test/badge.svg) ![](../../workflows/formal/badge.svg)

# Protocol emulator

An entry for the Jane Street / Tiny Tapeout
[protocol emulator ASIC competition](https://tinytapeout.com/competitions/jane-street-tt-protocol-emulator/):
a small processor that runs serial protocols as software, so the chip can be
reprogrammed for protocols nobody planned for.

## Claims and evidence

No silicon exists yet. Each claim says how it is checked:
PROVEN (formal, `formal/`), LOCKSTEP (the RTL against the cycle exact
model every clock, `test/`), GL-SEU (faults injected into the gate
netlist), SPEF-STA (static timing on the routed layout's parasitics), SDF
(gate level simulation with the flow's delays), REAL-DATA (recorded
satellite passes through the model) or MODEL (the cycle exact model,
`tools/iss.py`, only). Commands run from the repo root after
`. scripts/env.sh`.

| Claim | Verification | Command to reproduce | Honest limit |
| --- | --- | --- | --- |
| Every protocol program behaves the same on the RTL as on the model, clock for clock, with random programs on top | LOCKSTEP | `make test` (`test/test_lockstep.py`, `test/test_random.py`, 32 seeds a push in CI) | RTL simulation in Icarus of the GHDL output; the CI gate level test is functional, no delays |
| The engine matches a second statement of the ISA from any state; FIFOs, shift counts, delays and stopped engines keep their invariants | PROVEN | `make formal` (`formal/engine.sby`, `formal/engine_eq.sby`) | one clock equivalence by k-induction, with the timeout invariant assumed; covers the engine, not the time unit |
| TMR: any two agreeing engines win the vote, the odd one is named; latches only take writes with the lock open and every engine stopped; open drain only pulls low; deselect drops a frame | PROVEN | `make formal` (`formal/top.sby`, `formal/host.sby`) | the logic only; the shared pin register and voter are single copies |
| In TMR mode no engine fault reached the pins, 0 of 2596; upsets gave wrong outputs in 0.55% of TMR runs against 5.32% plain, over 7216 runs | GL-SEU | `make seu NL=<post-CTS netlist>`; tables from `docs/seu_gl.csv` with `python3 tools/seu_campaign.py prep <netlist>` then `report`, and `python3 tools/avf.py` | zero delay cells, cells sampled uniformly, one workload (`uart_tx`, 760 clocks), the eng20 netlist; no beam data |
| TDC taps about 140 ps at the typical corner, 92 ps fast and 221 ps slow, in the routed layout | SPEF-STA, SDF | `scripts/sta_tdc_audit.sh <build>`; `python3 tools/tdc_taps.py <sdf>...`; `make sdf TAG=<build>` | v1 routed lines; the RTL tests model 180 ps taps; per tap calibration to 15 ps is simulation; v2 lines pending signoff |
| 60 MHz at the typical and fast corners. Slow corner (1.08 V, 125 C) about 54 MHz in the stock CI build (single routing pass, -1.72 ns) and about 56 MHz after two local post-route sizeup rounds (-1.05 ns) | SPEF-STA | `make harden TAG=x`, then `python3 scripts/signoff.py ~/Code/tt/ihp/build-x` | v1 figures. Setup signs off at typ and fast only. v2 is TBD: eng20d (no fences, single route) was -4.25 ns slow |
| Host SPI at 15 MHz writing and 7.5 MHz reading | LOCKSTEP, MODEL | `make test` (`test/test_fault.py` streams FIFOs with sck at clk / 8) | rates worked out from the synchroniser with margin (`docs/architecture.md`); no pad delays simulated |
| MIL-STD-1553B remote terminal answers on chip: status 5.26 to 5.46 us after the command's parity, inside the 4 to 12 us window | MODEL, LOCKSTEP | `python3 -m pytest -q tools/test_m1553_rt.py`; `COCOTB_TEST_FILTER=m1553_rt_answers make test` | transceiver delays not included; mode codes taken as subaddresses; no RT to RT |
| SpaceWire link layer (ECSS-E-ST-50-12C clause 8) reaches Run against an independent link end and sees a disconnect 783 to 933 ns after the last edge | MODEL | `python3 -m pytest -q tools/test_spw_link.py` | 10 Mbit/s only; credit counted by the host; no NULL hunt; time codes received, not sent. `spw_rx` and `spw_tx` alone are LOCKSTEP |
| RMAP (ECSS-E-ST-50-52C) matches annex A exactly: the CRC table and the commands and replies byte for byte, and runs over the link | MODEL | `python3 -m pytest -q tools/test_rmap.py` | RMAP is host software (`host/rmap.py`), not on chip; one logical address, no router |
| Real SatNOGS audio through a comparator and the model: ISS APRS 7 of 7 bursts decode with a good FCS; CUTE-1 Doppler residual stays within 3.6 Hz | REAL-DATA | `python3 tools/real_pass.py`; `python3 tools/real_pass.py --carrier`; offline: `python3 -m pytest -q tools/test_realistic.py` | the model, not the chip; audio already FM demodulated by SatNOGS; CUTE-1 is the residual after the TLE's Doppler; needs network, ffmpeg and sgp4 |
| A pulse per second placed through the DTC on a second chip: 52, 96 and 98 ps rms against the master at fast, typical and slow | MODEL | `python3 -m pytest -q tools/test_pps.py` | taps and DTC unit scaled to the routed means; pads taken as alike; DTC code steps alone are LOCKSTEP (`dtc_codes_climb_into_ch1`) |
| SpaceWire skew schmoo finds a receiver's setup and hold window to within 58 ps | MODEL | `python3 -m pytest -q tools/test_schmoo.py` | the receiver is a model (`tools/spw_ref.py`); board and pad skew not seen |

Comparisons with other parts are in `docs/benchmarks.md`.

## What it is

Three PIO-style engines that run protocols as small programs, made
measurement grade:

- every pin edge time stamped to the clock, and three TDC channels (one on
  the GPS PPS pin) to about 140 ps, calibrated on chip by a ring oscillator
- a line code unit per engine: CRC of any width, NRZI and bit stuffing, so
  CAN and USB framing are a few instructions
- an NCO per engine that can lock to the data with a phase and rate loop,
  the GPSDO loop applied to bits
- deadlines on a 48 bit timebase, so a frame can start on an exact clock

Programs in `programs/`: UART, SPI controller and target, I2C, CAN transmit and
receive, MIL-STD-1553B transmit, receive and a remote terminal, SpaceWire
transmit and receive at the 10 Mbit/s a link starts at and its link layer, the
clause 8 state machine with its timers (`spw_link`, `spw_ltx`), 1-Wire, WS2812,
NEC IR, an I2C setup time meter, a SpaceWire data to strobe skew meter, two way
time transfer and a cable meter (`tt_ping`, `tt_echo`), and APRS from a squared
tone, an AFSK demodulator on zero crossings and an AX.25 receiver
(`afsk_demod`, `ax25_rx`). On the host above them, RMAP over the SpaceWire
link and CSP over CAN (`host/rmap.py`, `host/csp.py`). The ISA is in
`docs/isa.md`, how it is checked in
`docs/verification.md`, and a satellite pass and its packets without an ADC in
`docs/space.md`.
How the chip is built, with a block diagram, is in `docs/architecture.md`.

## The brief

| | |
| --- | --- |
| Must speak | UART, SPI and I2C; low speed USB or 10 Mbit Ethernet as stretch goals |
| Process | IHP 130 nm CMOS5L, `ihp-sg13cmos5l` |
| Area | 8x4 tiles, 1724 x 711 um, roughly 1K cells a tile |
| Pins | 8 in, 8 out, 8 bidirectional, plus clk and rst_n, all digital |
| Clock | your choice once it closes timing, 60 MHz accepted, ~66 MHz pad limit |
| Memory | IHP SRAM macros allowed, e.g. 1024x16 is 237 x 336 um |
| State | lost when the design is deselected, so programs reload every time |
| Deliver | public repo, RTL, tests, passing GDS and precheck, ISA docs, an assembler with example programs per protocol, a verification write-up, AI use declared |
| Judged on | flexibility first, then protocols shown, novel architecture, verification, write-up |
| Deadline | 18 January 2027, winners early February, March 2027 shuttle |

## Getting started

```sh
make setup     #once: tt-support-tools and librelane 3.1.0.dev4 in ~/Code/tt/ihp
make test      #rtl tests and the bus model self checks
make area      #yosys area estimate in seconds
make harden    #full local harden, same steps as ci, TAG=name for the build dir
make gl        #gate level test on that harden
make formal    #every proof in formal/
```

Simulation and formal use oss-cad-suite through `scripts/env.sh`
(`OSS_CAD` to point elsewhere). Hardening needs docker; the PDK lands in
`~/Code/tt/ihp/pdk` on the first run (`TT_HOME` to move it).

## Layout

| Path | What |
| --- | --- |
| `src/vhdl/` | the RTL, VHDL-2008 |
| `src/generated/pemu.v` | all of it through one GHDL run, what is simulated and hardened |
| `src/*.v` | the hand placed cells: delay lines, ring oscillator, latches |
| `isa/`, `tools/` | the ISA tables, assembler (`pasm.py`) and the cycle exact model (`iss.py`) |
| `programs/` | protocols as programs |
| `host/` | the host library, and the pc end of the fpga bridge |
| `test/` | cocotb: lockstep against the model, random programs, device models |
| `formal/` | SymbiYosys proofs, a task with no assertions fails |
| `fpga/` | an fpga build with fewer engines |
| `scripts/` | setup, env, vhdl, harden and area |
| `docs/` | ISA, verification, and the datasheet Tiny Tapeout builds |
