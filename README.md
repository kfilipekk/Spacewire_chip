![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg) ![](../../workflows/test/badge.svg) ![](../../workflows/formal/badge.svg)

# Protocol emulator

An entry for the Jane Street / Tiny Tapeout
[protocol emulator ASIC competition](https://tinytapeout.com/competitions/jane-street-tt-protocol-emulator/):
a small processor that runs serial protocols as software, so the chip can be
reprogrammed for protocols nobody planned for.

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
| `src/` | RTL, `config.json` for LibreLane |
| `test/` | cocotb, `bus.py` has UART, SPI and I2C device models that attach to any pin |
| `formal/` | SymbiYosys proofs, a task with no assertions fails |
| `scripts/` | setup, env, harden and area |
| `docs/info.md` | the datasheet Tiny Tapeout builds |
