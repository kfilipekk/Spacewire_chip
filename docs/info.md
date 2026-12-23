<!---
This file is used to generate the project datasheet.
-->

## How it works

Three small engines run serial protocols as programs, in the style of the
RP2040's PIO: each has X and Y, shift registers in and out with FIFOs to
the host, side set, delays, and 32 instructions of its own (two engines can
pair up for 64). Every instruction takes one clock plus its delay, so
programs are cycle exact.

On top of that the chip measures time:

- every edge on a pin can be time stamped, to the clock or, through one of
  three delay line TDC channels, to about 140 ps typical (94 ps fast, 226 ps
  slow, routed). Channel 0 is the PPS pin, 1 and 2 take any pin; an
  interleaved 4-bit Vernier trimmer routes channel 1 into channel 2 (with
  the same trimmer on uo[3]), and a ring oscillator calibrates the delay
  lines (with zero-downtime background calibration on channel 2)
- an 8-bit even-inverter output DTC on uo[2] (about 84.9/122.3/190.6 ps a
  unit fast/typ/slow in `eng25b` OpenSTA, 0.03 to 0.07% rise/fall asymmetry
  in post-layout PEX) that can be driven by the host or directly from engine
  0's deadline fraction
- a 48 bit timebase and a deadline per engine, so an output can change on
  an exact clock, or on an exact UTC second once the PPS is stamped
- an NCO per engine for bit rates, which can lock to incoming data with a
  phase and rate loop, so long frames need no start bits to resync on
- a line code unit per engine: CRC of any width, NRZI and bit stuffing,
  for CAN, USB and HDLC style framing, plus per-engine FIFO join (4-deep
  unidirectional bursts)
- a 60 MHz 16-bit sigma-delta VCXO DAC on uo[7] (host or autonomous from
  engine 0), a hardware coincidence gate on pin 19 (XOR or AND), a per-engine
  single-step and 6-bit PC breakpoint debugger, an optional SPI write CRC-8,
  a host write counter (0x8007), an 8-bit watchdog safe state, a standalone
  14-bit ring counter (0x8008), and a TMR mode with triplicated pin
  registers, triplicated 27-bit SPI frame state and 4 control flops, a
  dedicated TMR fault pin on uo[6], a live 0-flop BIST fault injector
  (0x8018[13:12]) and a two-key latch write lock

It closes timing at 60 MHz at the typical (75.76 MHz Fmax) and fast corners
with zero hold violations across all three corners. At the slow corner
(1.08 V, 125 C) the routed v3.4 layout (`eng25b`) runs at about 47.46 MHz
after one hold-safe post-route upsize pass (-4.4051 ns).

The host loads programs and talks to the engines over an SPI target on
ui[2:0] and uo[0]. State is lost when the design is deselected, so the host
loads the programs each time.

## How to test

With the RP2350 on the demo board as the host, `host/pemu.py` loads a
program, sets an engine's pins and rate, and starts it, for example a UART
transmitter on pin 4 (uo[2]):

```python
chip = Pemu(spi_xfer)          #spi mode 0, sck to 15 mhz writing, 7.5 reading
chip.program(0, uart_tx_words, out_base=4, side_base=4,
             nco_inc=nco_inc(60_000_000, 115200))
chip.pins(dirs=1 << 4)
chip.start(0b001)
chip.push(0, ord("A"))
```

`programs/` has 55 programs covering UART, SPI (both ends), I2C (both ends)
and I2C setup-time metering, 1-Wire, WS2812, NEC IR, low-speed USB, CAN, MIL-STD-1553B
(including an autonomous Remote Terminal), SpaceWire (including a Clause 8
link layer and skew schmoo), two-way time transfer, sub-nanosecond PLL,
optical M-PPM, autonomous GPSDO, muon/SPAD coincidence ToT/ToF, TMR
micro-thruster PWM, PN-code ranging, zero-ADC BPSK/AFSK/AX.25/Doppler/AoA
radio and a 1-bit phase correlator, assembled with `tools/pasm.py`. The ISA
and register map are in `docs/isa.md`, `regs/pemu.rdl` and `src/vhdl/pemu_core.vhdl`.

## External hardware

Anything that talks a serial protocol on 3.3 V. A GPS module's PPS on ui[3]
for UTC time stamps. uio pins can be open drain for I2C and 1-Wire, with
external pull ups.
