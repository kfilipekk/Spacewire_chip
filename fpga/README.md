# fpga porting guide

this is a port of the asic chip to gowin (and, with changes, other
fpgas). the vhdl synthesises with ghdl to verilog, the leaf cells are
swapped for fpga versions, then yosys and nextpnr place and route it.

## what is physical in src/

these five verilog leaves use ihp sg13cmos5l cells and cannot
synthesise on an fpga as is:

* `src/tdc_line.v`: 192 tap delay line, two `buf_1` a tap, `keep` so
  synthesis keeps the buffers, sampled every clock.
* `src/ring.v`: ring oscillator (nand plus inverters) with a ripple
  divider, free running against the clock for tdc calibration.
* `src/dtc.v`: delay for `uo[2]`, a lead plus eight binary weighted
  stages of `inv_1` units behind `mux2_1` cells.
* `src/latch_mem.v`: program memory in latches with a clock gate
  (`lgcp` plus `dlhrq`), comes up cleared.
* `src/latch_regs.v`: engine configuration in latches, only used bits
  built, `INV` bits reset to 1.

## what fpga/ replaces them with

* `fpga/tdc_line.v`: same ports, the buffer pair becomes one `LUT1`
  per tap (still `keep`), sampled the same way. slower and less even
  than the asic line, calibrated the same way by the ring.
* `fpga/ring.v`: same ports, the nand becomes a `LUT2`, inverters
  become `LUT1`, divider stays flops. gated by `en` as on the asic.
* `fpga/dtc.v`: same ports, the edge goes straight through
  (`dout = din`). the host code register still reads and writes, but
  the code sets no delay.
* `fpga/latch_mem.v`: same ports, plain flops behind the same ports,
  reset clears.
* `fpga/latch_regs.v`: same ports, flops with the asic reset values
  (`INV`).
* `fpga/bridge.v`: uart to spi master. the pc sends a length then that
  many bytes, they go out on spi with cs held, miso bytes come back up
  the uart. mode 0, `HALF` clocks half an sck period.
* `fpga/top.v`: power on reset counter plus `s1` button, wires the
  bridge to `tt_um_kfilipekk_pemu`, tristates `pin_io` from `uio_oe`,
  leds for debug.
* `fpga/pins.cst` and `fpga/Makefile`: pins for the tang nano 9k and
  the build (below).

## build for the tang nano 9k today

from the repo root:

```
make -C fpga
```

what the makefile does: copies the vhdl to `build/vhdl` with
`ENGINES` set (default 2, one engine is about 15k luts so 3 does not
fit a 9k), runs `ghdl synth --std=08` to `pemu2.v`, then
`yosys -p "read_verilog ... ; synth_gowin -top pemu_fpga"`,
`nextpnr-himbaechel` for `GW1NR-LV9QN88PC6/I5` at 27 mhz with
`pins.cst`, `gowin_pack` to `pemu.fs`. `make -C fpga flash` loads it
with `openFPGALoader -b tangnano9k` (sram, gone on power cycle).

## moving to a larger board

suggestion only, not in the code:

* tang nano 20k: set `ENGINES=3` (`make -C fpga ENGINES=3`), same
  sources, pins need a new `pins.cst` for the 20k header.
* ecp5 or artix-7: replace `fpga/tdc_line.v` with a carry chain tdc
  (one muxcy or carry8 per tap instead of luts) and recalibrate;
  replace `fpga/latch_mem.v` and `fpga/latch_regs.v` with block ram or
  registers to suit the new synth; retarget the yosys synth
  (`synth_ecp5`, `synth_xilinx`) and the placer. keep the bridge and
  top structure, change the clock (the current design runs at the 27
  mhz board clock, not 60 mhz) with a pll as needed.
