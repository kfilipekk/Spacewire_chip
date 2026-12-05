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
  three delay line TDC channels, to about 180 ps. Channel 0 is the PPS pin,
  1 and 2 take any pin. A ring oscillator calibrates the delay lines
- a 48 bit timebase and a deadline per engine, so an output can change on
  an exact clock, or on an exact UTC second once the PPS is stamped
- an NCO per engine for bit rates, which can lock to incoming data with a
  phase and rate loop, so long frames need no start bits to resync on
- a line code unit per engine: CRC of any width, NRZI and bit stuffing,
  for CAN, USB and HDLC style framing

It closes timing at 60 MHz at the typical corner. The longest path, an
instruction fetched, decoded and through the 32 bit adder to a pin in one
clock, limits the slow corner (1.08 V, 125 C) to about 38 MHz.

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

`programs/` has UART, SPI (both ends), I2C, CAN, MIL-STD-1553B, 1-Wire, WS2812,
NEC IR and an I2C setup time meter, assembled with `tools/pasm.py`. The ISA
and register map are in `docs/isa.md` and `src/vhdl/pemu_top.vhdl`.

## External hardware

Anything that talks a serial protocol on 3.3 V. A GPS module's PPS on ui[3]
for UTC time stamps. uio pins can be open drain for I2C and 1-Wire, with
external pull ups.
