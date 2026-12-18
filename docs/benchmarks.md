# Benchmarks

How this chip compares with parts that cover some of the same ground. Every
figure for another part comes from the public document cited under
Sources; anything that document does not give is "not public" here rather
than a guess. The other parts are shipping silicon specified over process,
voltage and temperature. This chip's figures come from simulation and the
routed layout, and no silicon exists yet; `README.md` says how each was
checked.

## Against other parts

| Design | Programmable protocols | I/O timing resolution | Sub-clock capture / launch | Self calibration | Redundancy | Process / area |
| --- | --- | --- | --- | --- | --- | --- |
| This chip (v3.1) | yes: 3 engines of 32 instructions each, two pair for 64 | stamps in 1/256 of a clock (65 ps at 60 MHz); TDC taps 92 to 94 ps fast, 138 to 142 ps typical, 221 to 227 ps slow (routed `eng22e`, DNL -0.21..+1.09 LSB, INL <= 2.50 LSB); `half_tap` interleave into ch2 | capture on 3 TDC channels; launch on uo[2] via 8-bit x 4-inv DTC (85.5/128.5/203.2 ps/unit PEX, <=0.07% r/f asymmetry, host or engine 0 deadline fraction); 16-bit sigma-delta DAC on uo[7] | ring oscillator sets taps a clock on chip (with zero-downtime ch2 background cal); per-tap tables and 9-burst DTC weights via loopback | TMR mode: 3 engines + triplicated pin registers (`src/pin_copies.v`) voted 2-of-3 on pads, fault flag/count, resync, two-key latch write lock | IHP SG13CMOS5L 130 nm, 8x4 Tiny Tapeout tiles, 1724 x 711 um; 54,756 std cells, 62.24% util; 16.4/19.9/26.0 mW idle/1-eng/TMR at 60 MHz typ |
| Raspberry Pi RP2350 PIO [1] | yes: 3 PIO blocks of 4 state machines, 32 instructions a block shared by its 4 | one system clock, 6.67 ns at 150 MHz; every instruction one clock; a 16.8 fractional clock divider | no | n/a | none for PIO | not public |
| TI PRU-ICSS, AM335x [2] | yes: two 32 bit RISC cores, 8 KB instruction RAM each | 5 ns, single cycle cores at 200 MHz | no | n/a | parity (single error detection) on instruction, data and shared RAM | not public |
| XMOS xcore.ai, XU316 [3] | yes: software on 8 logical cores a tile | port counters on clock blocks, the reference clock 100 MHz by default (10 ns); ports sample an external clock up to 60 MHz | no | n/a | none stated | not public |
| NXP FlexIO, Kinetis KL43 [4] | configurable: shifters and timers set by registers, no instruction set | the FlexIO clock; 1.5 FlexIO clocks of input setup, so at most the FlexIO clock / 4 baud | no | n/a | none stated | not public |
| TI C2000 HRPWM, F2837xD [5] | no, fixed function PWM | MEP step 150 ps typical, 310 ps max | launch only | SFO software estimates MEP steps a clock while running | none stated | not public |
| TI C2000 HRCAP, F28004x [6] | no, fixed function capture | resolution 300 ps; accuracy ±390 ps typical, 540 ps max, up to 5 us | capture only | a hardware calibration block recalibrates at an interval with no down time | none stated | not public |
| ETH Zurich HMR cluster [7] | general compute, not I/O | one clock, 430 MHz | no | n/a | dual or triple core lockstep on demand, recovery in 24 cycles in hardware | GlobalFoundries 22 nm, 0.660 mm2 for the cluster with hardware recovery |
| ETH Zurich Trikarenos [8][9] | general compute, not I/O | one clock, up to 250 MHz | no | n/a | three Ibex cores in lockstep, voted; SEC-DED memory with scrubbing; neutron and 200 MeV proton tested | TSMC 28 nm, 2 mm2 die (0.17 mm2 logic, 0.56 mm2 SRAM) |
| Frontgrade Gaisler GR712RC [10] | no: SpaceWire with RMAP, MIL-STD-1553B BC/RT/BM and CAN as fixed IP cores | SpaceWire bit rate equal to its transmit clock, 10 Mbit/s start up | no | n/a | radiation hard by cell library; error correction on memories | Tower 180 nm with the Ramon.Space RadSafe library; area not public |
| Holt HI-6130 / HI-6131 [11] | no: MIL-STD-1553B bus controller, monitor and two remote terminals in hardware | not public | no | n/a | none stated | not public |

What the table shows. PIO, PRU-ICSS and xcore run protocols as software
but time their pins to whole clocks. HRPWM and HRCAP reach below a clock
and calibrate themselves, but are fixed function timers on a DSP. HMR and
Trikarenos vote compute cores, not timed I/O. GR712RC and the Holt parts
speak SpaceWire and 1553 in fixed hardware, the first radiation hard. This
chip puts sub-clock capture, one sub-clock output, calibration and a voted
mode on engines that run the protocols as programs. Each of those is an
established idea; the combination is what is new.

What it does not show. The TDC and DTC figures come from post-route OpenSTA
and PSP 103.6 ngspice RC PEX on the routed layout (`eng22` / `eng22e`),
against datasheet limits over PVT for the shipping parts; silicon mismatch
and on-die INL are unknown until tapeout returns. Only uo[2] has sub-clock
launch. The other parts are qualified products, and nothing here has been to
a beam (`docs/rha_fmeca.md`).

## This chip, v1, v2 and v3.1

All v3.1 figures below come from the signed-off routed builds `eng22` (single
routing pass, 3h 52m, 0 DRC, 0 LVS) and `eng22e` (1-round hold-safe
post-route sizeup, 0 Magic DRC, 0 Netgen LVS, 0 routing DRC, 0 antenna,
10/10 Tiny Tapeout precheck green).

| | v1 (`eng19h` / CI) | v2 (`eng20` / `eng20d`) | v3.1 (`eng22` single pass / `eng22e` 1-round) |
| --- | --- | --- | --- |
| Standard cells / core util | ~47k cells, ~54% | 52,251 cells post-CTS | 54,756 std cells (3,420 flops, 1,974 latches), 61.95% / 62.24% util |
| Power at 60 MHz typ (1.20 V, 25 C) | not extracted | not extracted | 16.42 mW idle / 19.86 mW active 1-eng / 25.97 mW active TMR (`scripts/sta_power.sh`, vectorless OpenSTA; fast 20.43/24.77/32.47 mW, slow 13.04/15.74/20.54 mW) |
| Setup at 60 MHz, fast and typ | met | met | met (0.000 ns slack, 0 vio); hold met across all 3 corners (+0.106 / +0.285 / +0.603 ns, 0 vio) |
| Setup at 60 MHz, slow (1.08 V, 125 C) | -1.72 ns CI (~54 MHz); -1.05 ns 2-round (~56 MHz) | -4.25 ns single pass (`eng20d`) | -7.363 ns single pass (41.6 MHz); -5.755 ns 1-round `eng22e` (44.6 MHz) |
| TDC taps, fast / typ / slow | 92 / ~140 / 221 ps | 92 / 139 / 221 ps | 92.3-94.3 / 138.3-142.1 / 221.3-227.2 ps (`eng22e` SDF); 0 out-of-order taps; PEX `94.6/143.5/227.6 ps` rise |
| Output DTC (uo[2]) | none | 7-bit x 6-inv host-only (16.7/24.2/37.8 ns) | 8-bit x 4-inv host + auto-deadline: OpenSTA 21.93/31.65/49.42 ns; PEX 21.79/32.77/51.81 ns, 0.03-0.07% r/f asym |
| Gate-level SEU campaign (TMR seu wrong / unflagged) | none | 7,216 runs (`eng20`): 0.55% wrong, 0.55% unflagged (`pins`: 6/8 wrong) | 7,200 runs (`eng22`): 0.50% wrong, 0.50% unflagged, mostly lost host writes (`pins`: **0/14**; `engines`: 0/2,103) |

## Sources

1. Raspberry Pi Ltd, *RP2350 Datasheet*, RP-008373-DS, chapter 11 (PIO),
   11.1 Overview: three PIO blocks of four state machines, 32 instruction
   memory, fractional clock divider of 16 integer and 8 fractional bits;
   "All PIO instructions execute in one clock cycle"; 150 MHz processors.
   https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf
2. Texas Instruments, *AM335x Sitara Processors*, SPRS717L, features:
   PRU-ICSS with two 32 bit load/store RISC processors at 200 MHz, 8KB of
   instruction RAM and 8KB of data RAM each with single error detection
   (parity), 12KB of shared RAM with parity.
   https://www.ti.com/lit/ds/symlink/am3358.pdf
3. XMOS, *XU316-1024-QF60A Datasheet*, XM014034B, 2021: 6.3 Hardware
   Response Ports (port counter, timestamps, single cycle port
   instructions), 6.4 Clock blocks (reference clock 100 MHz by default),
   features (port sampling up to 60 MHz with respect to an external clock,
   8 logical cores a tile).
   https://www.xmos.com/download/XU316-1024-QF60A-xcore.ai-Datasheet(22).pdf/
4. NXP (Freescale), *AN4955, Emulating the I2S Bus Master with the FlexIO
   Module*: timers and shifters configured per function; "the setup time
   for the receiver input is 1.5 FlexIO clock cycles. Therefore the maximum
   baud rate is the FlexIO clock frequency divided by four".
   https://www.nxp.com/docs/en/application-note/AN4955.pdf
5. Texas Instruments, *TMS320F2837xD Dual-Core Real-Time
   Microcontrollers*, SPRS880P, 6.11.4.1.2 High-Resolution PWM
   Characteristics: MEP step size 150 ps typical, 310 ps max; SFO
   functions estimate MEP steps per SYSCLK period while running.
   https://www.ti.com/lit/ds/symlink/tms320f28379d.pdf
6. Texas Instruments, *TMS320F28004x Real-Time Microcontrollers*,
   SPRS945H, 6.11.2 High-Resolution Capture Submodule and 6.11.2.1.1 HRCAP
   Switching Characteristics: resolution 300 ps; accuracy ±390 ps typical,
   540 ps max for measurements up to 5 us; a calibration block that
   recalibrates at a set interval with no down time.
   https://www.ti.com/lit/ds/symlink/tms320f280049c.pdf
7. M. Rogenmoser, Y. Tortorella, D. Rossi, F. Conti, L. Benini, *Hybrid
   Modular Redundancy: Exploring Modular Redundancy Approaches in RISC-V
   Multi-Core Computing Clusters for Reliable Processing in Space*, ACM
   Transactions on Cyber-Physical Systems, 2023; arXiv:2303.08706. GF 22
   nm, 430 MHz, DCLS and TCLS on demand, hardware recovery in 24 cycles at
   0.660 mm2. https://arxiv.org/abs/2303.08706
8. M. Rogenmoser et al., *Trikarenos: A Fault-Tolerant RISC-V-based
   Microcontroller for CubeSats in 28nm*, arXiv:2310.02045. TSMC 28 nm,
   triple core lockstep, ECC memory, up to 250 MHz.
   https://arxiv.org/abs/2310.02045
9. M. Rogenmoser et al., *Trikarenos: Design and Experimental
   Characterization of a Fault-Tolerant 28nm RISC-V-based SoC*, IEEE
   Transactions on Nuclear Science, 2024; arXiv:2407.05938. 2 mm2 die,
   0.17 mm2 logic, 0.56 mm2 SRAM, SEC-DED Hsiao code with scrubbing,
   neutron and 200 MeV proton results. https://arxiv.org/abs/2407.05938
10. Frontgrade Gaisler, *GR712RC User's Manual*, version 2.17, March 2025:
    1.1 Scope (RadSafe 180 nm library on Tower 180 nm CMOS), 1.2
    Architecture (6 SpaceWire links, two with RMAP, MIL-STD-1553B
    BC/RT/BM, 2 CAN, memories with error correction), 3.2 SpaceWire clock
    (SDR transmitter, bit rate equal to the transmit clock).
    http://download.gaisler.com/products/gr712rc/doc/gr712rc-usermanual-2_17.pdf
11. Holt Integrated Circuits, *HI-6130 / HI-6131 / HI-6132 MIL-STD-1553 /
    MIL-STD-1760 3.3V BC / MT / RT Multi-Terminal Device*, datasheet: one
    to four concurrent functions (BC, MT and two RTs), 16 bit parallel
    (HI-6130) or SPI (HI-6131) host interface, 64K bytes of on-chip RAM.
    https://www.holtic.com/documents/214-hi-6130_v-rev-z8pdf.do
