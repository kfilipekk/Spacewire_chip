![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg) ![](../../workflows/test/badge.svg) ![](../../workflows/formal/badge.svg)

# Protocol emulator

An entry for the Jane Street / Tiny Tapeout
[protocol emulator ASIC competition](https://tinytapeout.com/competitions/jane-street-tt-protocol-emulator/):
a small processor that runs serial protocols as software, so the chip can be
reprogrammed for protocols nobody planned for.

## What it is

Three PIO-style engines that run protocols as small programs, made
measurement grade:

- every pin edge time stamped to the clock, and three TDC channels (one on
  the GPS PPS pin) to about 180 ps, calibrated on chip by a ring oscillator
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
