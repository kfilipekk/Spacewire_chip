![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg) ![](../../workflows/test/badge.svg) ![](../../workflows/formal/badge.svg) ![](../../workflows/ip/badge.svg)

# pemu: a time-native spacecraft bus and metrology coprocessor

An entry for the Jane Street / Tiny Tapeout
[protocol emulator ASIC competition](https://tinytapeout.com/competitions/jane-street-tt-protocol-emulator/).
Three small engines run serial protocols as software, and they do three
things at once that no programmable I/O part we found does
(`docs/benchmarks.md`):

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

## Four results

| Result | How it is checked |
| --- | --- |
| **Time codes to tens of picoseconds.** SpaceWire time codes leave exactly 6 clocks after a deadline and are stamped on arrival: two chips agree to 37 ps rms per code (72 ps worst) over 1 to 100 ns cables, where stock time codes wander 7.5 to 15.7 bit periods | model with two chips, programs in RTL lockstep; one hop, no LVDS transceivers (`docs/space.md`) |
| **A bus doctor with no extra parts.** The I2C bus capacitance from its rise time on the TDC: 20 to 400 pF within 1 pF or 1% with one reference capacitor, a 5 pF fingertip step seen, a jammed bus freed by the UM10204 clear and logged | model with an RC bus, RTL lockstep (`docs/space.md`) |
| **Faults it cannot hide.** In TMR mode 0 of 2,025 faults injected into the engines reached a pin (v3.3), and upsets reaching a pin fall from 4.78% on one engine to 0.39%; every one of those was a host write dropped in the single copy SPI port, and v3.3's write count, checked by the host, shows each (0 of 1,022 upsets left hidden). Writes that land at the wrong address it cannot see | 7,200 runs on the routed v3.3 gate netlist, plus 592 aimed at the host port (`docs/verification.md`) |
| **Protocols nobody chose.** Six protocols drawn by a drand beacon from a list sealed before the draw: 6 of 6 pass on the model, a stock sigrok decoder and the RTL | `heldout/results.md` |

![TMR mode: where the faults that reached a pin were](docs/seu_map_tmr.svg)

Every fault injected in TMR mode at its cell's place on the routed v3.3
die; red are the 17 of 3,864 that reached a pin (host port 7, reset 6,
pad voter 3, shared logic 1), none in the three engines spread across the
die. The 6 in reset raised the fault flag or were caught by the write
count.

Start with `docs/overview.md`: what is new, the numbers and how each is
checked, in a few pages.

## Try it in a browser

`web/` is a playground: edit a protocol program and the Python that drives
it, run it on `tools/iss.py` (the cycle exact model the RTL is checked
against) and see the pins. It has SpaceWire, MIL-STD-1553B, CAN, UART, SPI,
I2C (both ends), TDC time stamps and a Manchester encoder written only for it. The
`playground` workflow builds it on every push and publishes it to GitHub
Pages from `main`; locally, `python3 web/build.py` and serve `_site/` over
HTTP. `tools/test_playground.py` runs every example.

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
| Every protocol program behaves the same on the RTL as on the model, clock for clock, with random programs on top (70/70 RTL tests) | LOCKSTEP | `make test` (`test/test_lockstep.py`, `test/test_random.py`, `test/test_fault.py`, `test/test_v31.py`, `test/test_v32.py`, `test/test_i2cdoc.py`, `test/test_spwtime.py`, 32 random seeds a push in CI) | RTL simulation in Icarus of the GHDL output; `make gl` is functional (5 pass on `eng23c`, the RTL only tests skipped), `make sdf` checks routed tap timing (1/1) |
| The engine matches a second statement of the ISA from any state; FIFOs, shift counts, delays and stopped engines keep their invariants | PROVEN | `make formal` (`formal/engine.sby`, `formal/engine_eq.sby`, 48 asserts) | one clock equivalence by k-induction, with the timeout invariant assumed; covers the engine, not the time unit |
| TMR (engines and pin register copies), write lock, open drain, SPI deselect, hardware debugger single-step/breakpoint and pin 19 XOR/AND coincidence | PROVEN | `make formal` (`formal/top.sby`, `formal/host.sby`, 38 asserts; 86 asserts total) | the logic only; the pad voter is a single copy |
| TMR mode masks the engines and pin registers: 0/2,093 engine faults (v3.2) and 0/18 triplicated pin-register faults (v3.1, from 6/8 in v2) reached the pads, and upsets reaching a pin fall from 2.94% on one engine to 0.47% (v3.2, 7,200 runs) | GL-SEU | `python3 tools/seu_campaign.py prep <netlist>` then `report`, and `python3 tools/avf.py` (`docs/seu_gl.csv`) | what gets through is almost all unflagged: lost host writes from the single copy SPI port and voter pulses (unflagged TMR upsets 0.55%, 0.50%, 0.47% in v2, v3.1, v3.2, no change within the intervals), and SPI CRC-8 does not catch them (paired runs, `docs/verification.md`); zero delay cells, cells sampled uniformly, one workload (`uart_tx`), post-CTS netlists; no beam data |
| Routed v3.1 TDC taps 92.3-94.3 ps fast, 138.3-142.1 ps typ, 221.3-227.2 ps slow (0 out-of-order, INL <= 2.50 LSB); 8-bit x 4-inv DTC 21.93/31.65/49.42 ns OpenSTA and 21.79/32.77/51.81 ns PSP 103.6 PEX with <= 0.07% r/f asymmetry | SPEF-STA, SDF, PEX | `scripts/sta_tdc_audit.sh <build>`; `python3 tools/tdc_taps.py <sdf>...`; `python3 scripts/pex_sim.py <build>`; `make sdf TAG=<build>` | `eng22e` routed layout; RTL tests model 180 ps taps; `half_tap` routed `ch2-ch1` skew is 7.66 taps rise / 6.15 taps fall typ (calibrated via `interleave_cal`); silicon mismatch unknown |
| v3.1 physical signoff (`eng22e`): 60 MHz fast/typ (0 vio), 0 hold violations across all 3 corners, 44.6 MHz slow (-5.755 ns, 1-round hold-safe sizeup; 41.6 MHz / -7.363 ns single pass `eng22`), 0 Magic DRC, 0 Netgen LVS, 0 antenna, 10/10 TT precheck green; 16.4/19.9/26.0 mW idle/1-eng/TMR typ | SPEF-STA, DRC/LVS | `make harden TAG=x`, `python3 scripts/signoff.py ~/Code/tt/ihp/build-x`, `scripts/sta_power.sh <build>` | setup signs off at typ and fast only (`SETUP_VIOLATION_CORNERS`); power is vectorless OpenSTA, not VCD; v1 (`eng19h`) slow corner was 56 MHz (-1.05 ns) |
| v3.2 physical (`eng23c`, branch `v3.2-silicon`): 60 MHz fast/typ (0 vio), 0 hold violations across all 3 corners, 47.1 MHz slow (-4.549 ns, 1-round sizeup; 44.2 MHz / -5.940 ns single pass `eng23b`), 0 Magic DRC, 0 Netgen LVS, 0 antenna, TT precheck passed, 63.4% utilisation; 16.6/19.9/26.1 mW idle/1-eng/TMR typ; worst IR drop 0.63 mV | SPEF-STA, DRC/LVS, PDNSim | `python3 scripts/signoff.py ~/Code/tt/ihp/build-eng23c`, `scripts/sta_power.sh <build>` | stock GitHub `gds` ran 6h07m and hit the time limit, so submission is a custom GDS; power vectorless |
| v3.3 physical (`eng24`, the submitted layout, `gds/`): 60 MHz fast/typ (0 vio), 0 hold violations across all 3 corners, 46.96 MHz slow (-4.6285 ns, 1-round sizeup), 0 Magic DRC, 0 Netgen LVS, 0 antenna, TT precheck passed, 63.41% utilisation; gate level 7 pass, SDF 1/1; adds the host write count at 0x8007 (`write_checked`), 2 formal properties, 88 assertions in all | SPEF-STA, DRC/LVS, GL, PROVEN | `python3 scripts/signoff.py ~/Code/tt/ihp/build-eng24`, `make gl TAG=eng24`, `make formal` | setup signs off at typ and fast only; PEX and power measured on v3.2 `eng23c`, not re-run |
| v3.2 features: 4 bit Vernier trims on channel 2 and `uo[3]` (routed 44 to 106 ps a unit, 0.5 to 0.7% r/f asymmetry, PSP 103.6), FIFO join to 4 deep, SPI write CRC-8, 8 bit watchdog with safe state, revision and capability registers, short-pulse `muon_tot_short` | FORMAL, LOCKSTEP, PEX | `make formal` (86 asserts), `make test` (`test_v32`), `python3 -m pytest -q tools/test_v32_model.py`, `python3 scripts/pex_sim.py <build>` | the trim unit is about half a tap, so it cannot remove the 0.2 tap rise/fall skew difference; the interleave calibration is tested on a model skew only; the watchdog safe state is untested on a board |
| Host SPI at 15 MHz writing and 7.5 MHz reading | LOCKSTEP, MODEL | `make test` (`test/test_fault.py` streams FIFOs with sck at clk / 8) | rates worked out from the synchroniser with margin (`docs/architecture.md`); no pad delays simulated |
| MIL-STD-1553B remote terminal answers on chip: status 5.26 to 5.46 us after the command's parity, inside the 4 to 12 us window | LOCKSTEP, MODEL | `python3 -m pytest -q tools/test_m1553_rt.py`; `COCOTB_TEST_FILTER=m1553_rt_answers make test` | transceiver delays not included; mode codes taken as subaddresses; no RT to RT |
| SpaceWire link layer (ECSS-E-ST-50-12C clause 8) reaches Run against an independent link end and sees a disconnect 783 to 933 ns after the last edge | LOCKSTEP, MODEL | `python3 -m pytest -q tools/test_spw_link.py`; `COCOTB_TEST_FILTER=spw_link_startup_and_disconnect make test` | 10 Mbit/s only; credit counted by the host; no NULL hunt; time codes are encoded by the host and go out ahead of the FCTs and data, so their latency is the host's |
| RMAP (ECSS-E-ST-50-52C) matches annex A exactly: the CRC table and the commands and replies byte for byte, and runs over the link | MODEL | `python3 -m pytest -q tools/test_rmap.py` | RMAP is host software (`host/rmap.py`), not on chip; one logical address, no router |
| Real SatNOGS audio through a comparator and the model: ISS APRS 7 of 7 bursts decode with a good FCS; CUTE-1 Doppler residual stays within 3.6 Hz | REAL-DATA | `python3 tools/real_pass.py`; `python3 tools/real_pass.py --carrier`; offline: `python3 -m pytest -q tools/test_realistic.py` | the model, not the chip; audio already FM demodulated by SatNOGS; CUTE-1 is the residual after the TLE's Doppler; needs network, ffmpeg and sgp4 |
| A pulse per second placed through the DTC on a second chip: 27, 77 and 49 ps rms against the master at fast, typical and slow | MODEL | `python3 -m pytest -q tools/test_pps.py` | taps and DTC unit scaled to the routed means; pads taken as alike; DTC code steps alone are LOCKSTEP (`dtc_codes_climb_into_ch1`) |
| uo[2] edges at a deadline's fraction with the DTC's auto code: every fraction of 256 within a unit, the RTL's edges within 2 ps of the model's; a fractional-N clock jitters 59 ps rms against 4.8 ns on the clock grid | LOCKSTEP, MODEL | `COCOTB_TEST_FILTER=frac_clock_lands_at_t make test`; `python3 -m pytest -q tools/test_dtc_cal.py` | 180 ps sim unit; the units a clock is rounded to a whole unit, so up to a unit worst; engine 0 only |
| On-chip sub-nanosecond PLL (`subns_pll`, 29 words, zero host traffic in lock): 60.0, 77.7 and 91.9 ps rms about mean at fast, typical and slow (against 4.88 ns on the clock grid with auto off) | MODEL | `python3 -m pytest -q tools/test_subns_pll.py` | model only; ~104 to 217 ps fixed mean from TDC rounding and `dtc_cal`; 57 Hz minimum from 20.12 period register |
| Sub-clock optical PPM (16-PPM at 2.08 ns slots, 12 Mbit/s, and 4-PPM at 4.17 ns, 6 Mbit/s) through engine 0's auto DTC into TDC channel 1: 61 ps rms placement, 0/256 SER at 200 ps jitter (16-PPM) and 500 ps (4-PPM), tracks +/-100 ppm offset; fails (73-88% SER) with auto off | MODEL | `python3 -m pytest -q tools/test_optical_ppm.py` | model only; laser driver, APD front end and Reed-Solomon/SCPPM FEC not modelled; 180 ps sim unit (also tested at fast/typ/slow corners) |
| Autonomous VCXO GPSDO (`auto_gpsdo`, 30 words, zero host SPI traffic in lock): -22 to -31 ppb mean frequency error (against +20 ppm open loop), 4-17 ps phase rms / 129-308 ps worst raw across PVT corners (against 10.55 ns with `dtc_auto` off), autonomous re-lock on +20 to +35 ppm step | LOCKSTEP, MODEL | `python3 -m pytest -q tools/test_auto_gpsdo.py`; `COCOTB_TEST_FILTER=auto_gpsdo_rtl_lockstep make test` | PPS period scaled to 1000 clocks (16.7 us) with RC LPF tau = 250 clocks; real 1 Hz VCXO loop scales gains and filter |
| Cosmic-ray muon / dual-SPAD coincidence (`muon_tot`, 13 words/engine, pin 19 AND + interleaved Ch1/Ch2): 100% dark-count rejection (40/40), 48/48 direction accuracy, ToT RMS halved from 57.7 to 29.1 ps typ (81.3 to 34.4 ps sim) and edge RMS from 36.8 to 21.1 ps typ | LOCKSTEP, MODEL | `python3 -m pytest -q tools/test_muon_tot.py`; `COCOTB_TEST_FILTER=muon_tot_rtl_lockstep make test` | requires pulse width >= 33.4 ns (2 clocks) and `|ToF| <= 16 ns` (1 clock); analog comparator walk not modelled; routed `half_tap` skew is calibrated via `interleave_cal` |
| TMR micro-thruster MIB pulse driver (`thruster_pwm`, 10 words, TMR + `dtc_auto`): 113.8 ps rms (310.8 ps worst) pulse-width accuracy over 50-500 ns typ vs 6.83 ns with `dtc_auto` off; 0 spurious pulses / 0.0 ps glitch on mid-pulse engine 1/2 and pin-copy upsets, healed by resync | MODEL | `python3 -m pytest -q tools/test_thruster_pwm.py` | model only; minimum width 50 ns (3 clocks); `dtc_auto` reads engine 0's `T[7:0]` outside the pad voter |
| Deep-space PN-code ranging (`pn_range` 15w + `pn_range_rx` 5w, 127-chip LFSR on auto DTC + TDC Ch1 both edges): 79.5 ps rms TX placement; 0.44 cm two-way rms at 1 ns jitter and 1.71 cm at 2 ns rms edge jitter (11.6x to 40.6x gain over single-pulse) | MODEL | `python3 -m pytest -q tools/test_pn_range.py` | model only; RF transponder front end and chip-rate Doppler not modelled; high chip rates exceed sustained SPI readout |
| Zero-ADC 1200 bps BPSK receiver (`bpsk_rx`, 30w on TDC Ch1): on-chip phase-reversal flag decodes 128-bit payload with 0/160 errors; coherent residual demod holds 0 errors across +/-1% CFO and up to 14% `T_c` rms jitter, including unscaled 60 MHz / 48 kHz IF / 1200 bps | MODEL | `python3 -m pytest -q tools/test_bpsk_rx.py` | model only; analog IF BPF, AGC and FEC not modelled; host performs CFO tracking and bit integration |
| 1-bit radio-astronomy correlator (`correlator`, 14w on Pin 19 XOR, exact 3-clock / 20 MS/s loop): 0.198 deg rms (3000-clock gate) and 1.097 deg rms (999-clock gate) across 0 to 180 deg VHF IF, 0.90/1.45 deg at 25/15 dB SNR, and 0.0216 rms rho via Van Vleck on Gaussian noise | MODEL | `python3 -m pytest -q tools/test_correlator.py` | model only; single XOR channel resolves `|phi|` in 0 to 180 deg without quadrature sign; needs IF non-commensurate with 20 MHz |
| Ring-oscillator TRNG (`host/trng.py`) with NIST-style online health checks, SHA-256 / von Neumann / XOR conditioners and CSP nonces: passes on Ch1 and Ch2 with 20 ps/cycle thermal jitter; rejects jitter-free deterministic (`r1 = +0.593`), stuck and stalled rings | MODEL | `python3 -m pytest -q tools/test_trng.py` | thermal phase jitter is injected in the test model; real silicon ring jitter and bias require hardware characterization |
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

The ISA is in `docs/isa.md`, how the chip is built in
`docs/architecture.md`, how it is checked in `docs/verification.md`, the
space buses and the radio without an ADC in `docs/space.md`, and the
radiation analysis in `docs/rha_fmeca.md`.

## Programs

Every protocol is a program in `programs/`. An engine holds 32 words; a
program over 32 runs paired, borrowing the next engine's bank, which then
stays stopped. Words are as `python3 tools/pasm.py programs/<name>.pasm`
counts them. Rates are the ones the docs or the program's header state, at
60 MHz; a dash means none is stated.

**Speaks the mission buses**

| Program(s) | What it does | Words | Engines | Max rate stated |
| --- | --- | --- | --- | --- |
| `spw_tx`, `spw_rx` | SpaceWire data and strobe, characters and parity | 15, 27 | 1 each | tx 12 Mbit/s (5 clocks a bit), rx 15 Mbit/s (4 clocks) |
| `spw_link`, `spw_ltx` | SpaceWire link layer, the clause 8 state machine and timers | 64 (paired), 28 | all three | 10 Mbit/s |
| `spw_tc`, `spw_tx_yield`, `spw_tc_stamp` | SpaceWire time codes on a deadline: data yields at a word boundary, the code leaves exactly 6 clocks after the deadline, the far end stamps its ESC on the TDC; two way offset 37 ps rms on the model (`host/spw_time.py`, CCSDS CUC/CDS in `host/ccsds_time.py`) | 32, 19, 30 | 3 | 10 Mbit/s |
| `m1553_tx`, `m1553_rx` | MIL-STD-1553B words, Manchester II, both syncs, parity | 29, 26 | 1 each | 1 Mbit/s |
| `m1553_rt` | 1553B remote terminal answering with no host in the loop | 60 (paired) | 1 + a bank | 1 Mbit/s |
| `can_tx`, `can_rx` | CAN frames, stuffing and CRC-15 in the line code unit; CSP over CAN on the host | 30, 42 (paired) | 1, 1 + a bank | 1 Mbit/s tested; `can_rx` needs 20 clocks a bit |
| `i2c` | I2C controller on open drain pins, ACK and reads | 18 | 1 | - |
| `i2c_target` | I2C target: its address matched, ACK, written bytes to the host, read bytes from its queue, start, stop and repeated start | 64 | 2, paired | tested at 16 clocks a bit against `i2c`, no clock stretching |
| `spi_ctrl`, `spi_target` | SPI mode 0 controller and target | 8, 15 | 1 each | target: sck 6 clocks low, 5 MHz |
| `uart_tx`, `uart_rx` | UART 8N1, receive resyncs on each start bit | 9, 10 | 1 each | - |

**Sees the physical layer and time while it speaks**

| Program(s) | What it does | Words | Engines | Max rate stated |
| --- | --- | --- | --- | --- |
| `i2c_doctor` | I2C bus doctor: bus capacitance from the rise time on the TDC, UM10204 bus clear, stretch and NACK timing, time stamped events (`host/i2c_doctor.py`) | 32 | 1, TDC 1 | 20 to 400 pF within 1 pF or 1% on the model |
| `i2c_setup` | I2C data setup time by the TDC | 11 | 1, TDC 1 and 2 | SCL 6 clocks after SDA, 100 ns |
| `ds_skew` | SpaceWire data to strobe skew by the TDC | 10 | 1, TDC 1 and 2 | to a tap |
| `spw_tx_at` | `spw_tx` started on a deadline, for the skew schmoo | 19 | 1 (2 for a schmoo) | 10 Mbit/s |
| `tt_ping`, `tt_echo` | two way time transfer and a cable meter | 14, 15 | 1 each, TDC 1 | - |
| `pps_stamp` | stamps a GPS PPS on TDC channel 0 for discipline | 5 | 1, TDC 0 | one pulse a second |
| `pps_out` | a pulse out of uo[2] on a deadline through the DTC, timed back | 10 | 1, DTC, TDC 2 | - |
| `frac_clock` | a fractional-N clock on uo[2], each edge at its deadline's fraction through the DTC's auto code | 9 | engine 0, DTC | half period of 4 clocks or more |
| `subns_pll` | autonomous sub-nanosecond PI PLL on uo[2] locking to a TDC channel 1 reference with no host traffic in the loop | 29 | engine 0, DTC, TDC 1 | 57 Hz to 2 MHz (30 to 1,048,575 clocks) |
| `auto_gpsdo` | autonomous single-chip VCXO GPSDO: Ch0 PPS stamp, on-chip PI loop driving 16-bit sigma-delta DAC (`dac_auto` via `irq 7`) and phase-locked `uo[2]` via `dtc_auto` | 30 | engine 0, TDC 0, DAC, DTC | zero host traffic in lock |
| `freq_count`, `freq_count_hold` | reciprocal frequency counter, Doppler from a squared IF; `_hold` rides out comparator chatter | 15, 15 | 1, TDC 1 | input under 10 MHz |
| `aoa_phase` | interferometer phase between two antennas | 12 | 1, TDC 1 and 2 | IF 250 kHz to 10 MHz |

**Proof of generality: the six held out protocols (`heldout/`), then the rest**

| Program(s) | What it does | Words | Engines | Max rate stated |
| --- | --- | --- | --- | --- |
| `ps2_device` | PS/2 keyboard device: odd parity, host inhibit, a frame aborted mid byte resent whole | 64 (paired) | 1 + a bank | 10 to 16.7 kHz tested |
| `i2s_tx` | I2S (Philips) 16 bit stereo transmit, WS a clock ahead of the MSB | 27 | 1 | 312.5 kHz frames (10 MHz SCK) |
| `miller_tx` | Miller (delay) modulation transmit | 30 | 1 | 3.75 Mbaud |
| `cec` | HDMI CEC initiator: start bit, blocks with EOM, the follower's ACK read back | 38 (paired) | 1 + a bank | the standard's 2.4 ms bit |
| `dcf77_tx` | DCF77 time code, a minute of BCD fields with parity | 23 | 1 | one bit a second |
| `usb_ls_dev_rx`, `usb_ls_dev_tx` | USB low speed device: SETUP, IN and status stages, ACK or NAK in 3.17 bit times, replies built by the host | 31, 57 (paired) | all three | 1.5 Mbit/s |
| `onewire` | 1-Wire reset, presence, write and read slots | 29 | 1 | - |
| `ws2812` | WS2812 LED data | 10 | 1 | 1.25 us a bit, as the part wants |
| `nec_rx` | NEC IR frames from edge stamps | 21 | 1 | - |
| `usb_ls_tx`, `usb_ls_rx` | low speed USB packets: NRZI, stuffing, CRC-16 | 44 (paired), 21 | 1 + a bank, 1 | 1.5 Mbit/s |
| `optical_ppm`, `optical_ppm_rx` | sub-clock optical M-PPM (CCSDS 142.0-B style): packed symbol TX through engine 0's auto DTC and TDC Ch1 demodulator with 65 ps early-late tracking | 19, 26 | engine 0 + DTC, 1 + TDC 1 | 3 Msym/s (12 Mbit/s 16-PPM at 2.08 ns slots, 6 Mbit/s 4-PPM at 4.17 ns) |
| `muon_tot` | pin 19 AND coincidence gate rejecting dark counts, `set edge, 3` ToT pulse width, and interleaved Ch1/Ch2 ~70 ps ToF capture | 13 | 3 engines, TDC 0/1/2, pin 19 | pulses >= 33.4 ns, `\|ToF\| <= 16 ns` |
| `muon_tot_short` | split Ch1 rise / Ch2 fall ToT capture into `fjoin_rx` 4-deep FIFOs, for clock-straddling sub-clock pulses down to ~2 ns | 5 | 2 engines, TDC 1/2, `fjoin_rx` | pulse must cross a clock edge |
| `thruster_pwm` | TMR lockstep micro-thruster MIB pulse driver on `uo[2]` with 24.8 start/duration deadlines and `dtc_auto` on both edges | 10 | all 3 (TMR), DTC | width >= 50 ns (3 clocks) |
| `pn_range`, `pn_range_rx` | 127-chip hardware LFSR PN ranging TX on engine 0 auto DTC and both-edge TDC Ch1 stamper | 15, 5 | engine 0 + DTC, 1 + TDC 1 | up to 10 Mchip/s (6 clocks/chip); tested at 3.90 Mchip/s |
| `bpsk_rx` | zero-ADC BPSK carrier period residual and on-chip 180-deg phase-reversal detector on TDC Ch1 | 30 | 1, TDC 1 | 1200 bps on 12 to 48 kHz IF (up to 3.15 MHz IF, 19 clocks/edge) |
| `correlator` | GPS-disciplined 1-bit phase correlator sampling Pin 19 (A XOR B) on an exact 3-clock loop | 14 | 1, Pin 19 XOR | 20 MS/s at 60 MHz |
| `afsk_demod`, `ax25_rx` | Bell 202 AFSK from zero crossings, then AX.25 with NRZI, destuffing and CRC-16 | 16, 20 | 2 | 1200 baud as used; the shape to 1.5 Mbaud |

On the host above them: the bus flight recorder that turns all of it into CCSDS
telemetry (`host/flight_recorder.py`), RMAP over the SpaceWire link, CSP 1 and 2 over CAN,
the SpaceWire credit and AX.25 frames (`host/rmap.py`, `host/csp.py`,
`host/spw_link.py`, `host/ax25.py`).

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
make model     #model, assembler and program tests
make test      #rtl tests and the bus model self checks
make area      #yosys area estimate in seconds
make harden    #full local harden, same steps as ci, TAG=name for the build dir
make gl        #gate level test on that harden
make formal    #every proof in formal/
```

Simulation and formal use oss-cad-suite through `scripts/env.sh`
(`OSS_CAD` to point elsewhere). Hardening needs docker; the PDK lands in
`~/Code/tt/ihp/pdk` on the first run (`TT_HOME` to move it).

## What is what

What someone would reuse, and what is there to check it.

**Deliverables**

| Path | What |
| --- | --- |
| `src/vhdl/` | the design, VHDL-2008 (`pemu_core.vhdl` parameterized core, `pemu_top.vhdl` TT SPI wrapper, `engine.vhdl`, `tdc.vhdl`, `prog_mem.vhdl`, `host_spi.vhdl`) |
| `src/*.v` | the hand placed cells: delay lines, `vernier_trim.v`, 8-bit DTC, ring oscillator, latches, triplicated `pin_copies.v` |
| `src/generated/pemu.v` | the VHDL through one GHDL run, what is simulated and hardened; generated, not edited |
| `programs/`, `tools/pasm.py`, `isa/` | the 55 protocol programs, the assembler with static WCET/cycle verification (`--wcet`) and the ISA tables it shares with the model |
| `host/` | the Python driver (`pemu.py`), TDC and DTC calibration, GPS discipline, time transfer, TRNG (`trng.py`), the RMAP, CSP, SpaceWire link and AX.25 layers, the supervisor that scrubs and resyncs, and `bringup.py`, one command board bring-up |
| `ip/` | verified SoC bus wrappers around `pemu_core.vhdl`: Wishbone B4 (`pemu_wb_top.vhdl`), AXI4-Lite (`pemu_axil_top.vhdl`) and parameterized 2/32/4 synth check (`make ip`) |
| `regs/` | SystemRDL 2.0 (`regs/pemu.rdl`) and IEEE 1685 IP-XACT (`regs/pemu_ipxact.xml`) register maps, generated and checked alongside `sdk/pemu_regs.h` by `tools/gen_sdk.py --check` |
| `librelane_plugin_pemu/` | the flow plugin: `Pemu.FixCtsClockGates` (129/129 latch clock gates), optional engine fences (`PEMU_FENCES`) and 3-corner hold-safe post-route sizeup (`Pemu.PostRouteSizeup`) |
| `sdk/` | the C99 driver for a flight computer: `pemu.h`, `pemu.c` and `pemu_regs.h` generated from the VHDL maps by `tools/gen_sdk.py`; static, no malloc, no floats, 4,088 B text on a Cortex-M7 (`-Os`), checked byte for byte against `host/pemu.py` (`sdk/README.md`) |
| `fpga/` | portable FPGA build with carry-chain TDC/DTC shim notes (`fpga/README.md`) |

**Verification harnesses**

| Path | What |
| --- | --- |
| `tools/iss.py` | the cycle exact model everything is checked against |
| `tools/test_*.py` | pytest: programs against device models and independent link ends (`spw_ref.py`, `can_ref.py`), standards' test vectors, TMR, the pass and the radio (`make model`) |
| `tools/seu_campaign.py`, `tools/avf.py` | gate netlist fault injection and its analysis |
| `tools/real_pass.py`, `tools/realistic_rf.py`, `tools/tdc_taps.py`, `tools/plot_*.py` | recorded passes, the front end model, tap delays from SDFs, the plots in `docs/` |
| `test/` | cocotb: lockstep against the model, random programs, faults and the write lock, gate level SEU (`make test`) |
| `formal/` | SymbiYosys proofs and an independent engine spec; a task with no assertions fails (`make formal`) |
| `scripts/` | setup, env, VHDL to Verilog, harden, signoff check, TDC timing audit, OpenSTA multi-scenario power (`sta_power.sh`), PSP 103.6 RC PEX (`pex_sim.py`), post-route sizeup |
| `docs/` | ISA, architecture, routed floorplan (`floorplan.svg`), verification, space, RHA and FMECA, benchmarks, and the datasheet Tiny Tapeout builds |
