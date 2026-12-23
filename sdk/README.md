# C SDK

A C99 library for driving the chip from a spacecraft computer: an STM32H7,
a LEON3, a Vorago part, an RP2350, anything with an SPI controller and a C
compiler. It is a port of `host/pemu.py`, the reference driver, and of the
DTC calibration in `host/dtc_cal.py`, and it sends the same bytes for the
same calls.

- static: no malloc, no stdio, nothing writable outside the caller's
  structs. All state is one `pemu_t` the caller owns, about 150 bytes with
  the default 64 byte frame buffers.
- no floating point. Times are `int32_t` femtoseconds.
- builds clean with `gcc -std=c99 -Wall -Wextra -Werror -pedantic
  -Wconversion`, and for a Cortex-M7 with `arm-none-eabi-gcc`, where it is
  about 4.0 kB of code. It needs only the compiler's own helpers (64 bit
  division, and `memset` that gcc may emit).

| File | What |
| --- | --- |
| `pemu.h`, `pemu.c` | the library |
| `pemu_regs.h` | addresses, fields and ISA numbers, generated, do not edit |
| `../regs/pemu.rdl` | SystemRDL 2.0 register map, generated alongside `pemu_regs.h` |
| `test/sdk_test.c` | the program `tools/test_sdk.py` drives |

## Porting

The library knows nothing about the platform. It calls one function:

```c
int xfer(void *user, const uint8_t *tx, uint8_t *rx, size_t n, int end);
```

Clock `n` bytes of `tx` out on MOSI and put the `n` bytes that came in on
MISO into `rx`. Pull CS low before the first piece of a frame and release
it after a piece with `end` set. A frame longer than `PEMU_CHUNK` bytes
(64 by default) comes in several pieces with CS held low between them, so a
long FIFO stream needs no large buffer. Return 0 on success; anything else
is passed back to the caller as `PEMU_EIO`.

The chip's SPI target is mode 0, MSB first. Writes run up to the chip
clock / 4 and reads up to clock / 8 (`docs/architecture.md`).

```c
static int spi(void *user, const uint8_t *tx, uint8_t *rx, size_t n, int end)
{
    static int held;
    if (!held) {
        cs_low();
        held = 1;
    }
    if (spi_transfer(user, tx, rx, n))
        return 1;
    if (end) {
        cs_high();
        held = 0;
    }
    return 0;
}

pemu_t chip;
pemu_init(&chip, spi, &spi2, 60000000);
```

Two settings, both macros that can be set on the compiler's command line:
`PEMU_CHUNK`, the frame buffer, and `PEMU_POLL_MAX`, how many reads a busy
wait for a TDC hit makes before it returns `PEMU_ETIMEOUT` (0 waits for
ever). `chip.poll_max` can also be changed at run time.

Every call returns 0 or a negative `PEMU_E*` code, except the pure
functions, which return their value.

## What is covered

| Area | Calls | From |
| --- | --- | --- |
| bus | `pemu_write`, `pemu_read` with the counting, hold and flip address modes, `pemu_write1`, `pemu_read1`, `pemu_id`, `pemu_rev`, `pemu_cap`, `pemu_cap2` | `Pemu.write`, `Pemu.read`, `Pemu.id`, `rev`, `cap`, `cap2` |
| write lock | `pemu_unlock`, the two keys on one held address | `Pemu.unlock` |
| integrity and WDT | `pemu_spi_crc8`, `pemu_spi_crc`, `pemu_spi_crc_status`, `pemu_write_count`, `pemu_write_checked`, `pemu_wdt_config`, `pemu_wdt_kick`, `pemu_wdt_status`, `pemu_set_trim`, `pemu_get_trim` | `Pemu.spi_crc`, `write_count`, `write_checked`, `wdt_*`, `set_trim`, `get_trim` |
| engines | `pemu_cfg_default`, `pemu_cfg_regs` (including `fjoin_tx`/`fjoin_rx`), `pemu_nco_inc`, `pemu_program` (one bank or a pair), `pemu_start`, `pemu_stop`, `pemu_restart`, `pemu_status` | `DEFAULTS`, `cfg_regs`, `nco_inc`, `Pemu.program` and the rest |
| FIFOs | `pemu_push` (any number of words in one flipped frame), `pemu_pop`, `pemu_pop_all` | `Pemu.push`, `pop`, `pop_all` |
| TMR | `pemu_tmr_mode`, `pemu_program_tmr`, `pemu_resync`, `pemu_tmr_status`, `pemu_upsets`, `pemu_fault_pin`, `pemu_inject_fault` | `Pemu.program_tmr`, `resync`, `tmr_status`, `fault_pin`, `inject_fault` |
| pins | `pemu_pins`, `pemu_pin19` (XOR or AND coincidence on pin 19) | `Pemu.pins`, `Pemu.pin19` |
| DAC | `pemu_dac_set`, `pemu_dac_ctrl` (1-bit sigma-delta VCXO DAC on `uo[7]`) | `Pemu.dac_set`, `Pemu.dac_ctrl` |
| debugger | `pemu_step`, `pemu_bp_hits`, `pemu_breakpoint` (single-step and 6-bit PC breakpoints) | `Pemu.step`, `Pemu.bp_hits`, `Pemu.breakpoint` |
| time unit | `pemu_tdc_pins`, `pemu_tdc_interleave`, `pemu_tdc_bg_cal`, `pemu_ring_run`, `pemu_ring_count`, `pemu_taps`, `pemu_recip`, `pemu_calibrate`, `pemu_last_stamp`, `pemu_tdc_collect`, `pemu_ring_codes` | `Pemu.tdc_pins`, `ring_run`, `ring_count`, `calibrate`, `last_stamp`, `ring_codes`, `tdc_cal.interleave`, `background_cal`, `collect` |
| DTC | `pemu_dtc_write`, `pemu_dtc_burst`, `pemu_dtc_measure` (the eight bursts), `pemu_dtc_weights`, `pemu_dtc_delay`, `pemu_dtc_best`, `pemu_dtc_skew`, `pemu_circ_mean`, `pemu_linear_fs` | `dtc_cal.burst`, `measure`, `DtcCal`, `skew`, `circ_mean`, `linear` |
| MIL-STD-1553B | `pemu_m1553_parity`, `pemu_m1553_status`, `pemu_m1553_data`, `pemu_m1553_rt_define` | `m1553_*` |
| RMAP | `pemu_rmap_crc8` | `rmap.crc8` |

`pemu_last_stamp` gives the raw 24.8 stamp where Python divides by 256.
`pemu_pop_all` takes at most the number of words the caller has room for.

The DTC calibration is in fixed point: a clock is `pemu_period_fs`, 1e15 /
clock rounded to a femtosecond, and every time after it is an integer of
femtoseconds, which fits a clock down to about 470 kHz. Means and the
unwrapping round half to even, as Python's `round` does. A code to time
function (`pemu_ps_fn`, returning fs, for a per tap table) can be passed
in; with `NULL` every tap is the same, from the chip's taps a clock.

Not ported: the per tap table builder `tdc_cal.TdcCal` (a histogram and
floats, better done on the ground or once at start), and the higher layers
in `host/` (supervisor, health, CSP, RMAP packets, AX.25), which are host
policy rather than chip access.

## The register header and SystemRDL map

`pemu_regs.h` and `regs/pemu.rdl` are written by `tools/gen_sdk.py` and
nothing in them is copied by hand. Addresses come from the host map in the
header of `src/vhdl/pemu_core.vhdl` and the time unit map in
`src/vhdl/tdc.vhdl`, sizes from `src/vhdl/pemu_pkg.vhdl`, latch resets from
`src/latch_regs.v`, configuration field positions from `cfg_regs` in
`host/pemu.py`, time unit mode bits from `host/tdc_cal.py`, and the ISA
numbers from `isa/isa.py`. Where two sources state the same number the
generator checks they agree and stops if they do not.

```sh
python3 tools/gen_sdk.py           #rewrite sdk/pemu_regs.h and regs/pemu.rdl
python3 tools/gen_sdk.py --check   #fail if either is out of date, as ci does
```

## How it is checked

`tools/test_sdk.py` builds `test/sdk_test.c` with the flags above and runs
it with a pipe for its SPI: every piece of every frame comes to Python, a
device model there answers it byte by byte, and the same device answers
`host/pemu.py`. The tests then compare:

- a scripted sequence (read the id, unlock, load a program with every
  configuration field set, load a paired program, start, push 2 words and
  40 words streamed to one FIFO address, pop, pop all, restart, status,
  stop, TMR on, `program_tmr`, TMR status and upsets, resync, TMR off,
  pins, TDC calibration, a stamp, ring codes, DTC code writes): the frames
  must be the same bytes and the decoded results the same, at 64 byte
  pieces and at 5 byte pieces
- the DTC calibration and skew on the cycle model `tools/iss.py`: the same
  frames as `dtc_cal.measure` and `dtc_cal.skew`, the weights within 2 fs of
  the Python floats, and each weight within a tap of the model's own
- the DTC math alone on fixed bursts at 25, 60 and 120 MHz (at 120 MHz the
  top stages pass a clock and must be unwrapped) against `dtc_cal.measure`,
  and the best code for 43 wanted delays against `DtcCal.best`
- RMAP CRC-8 on all 256 bytes, the test patterns and every prefix of every
  packet of ECSS-E-ST-50-52C annex A.4, against `rmap.crc8` and the annex's
  own table
- NCO increments and 1553 status, data and RT words against `host/pemu.py`

```sh
python3 -m pytest -q tools/test_sdk.py
```
