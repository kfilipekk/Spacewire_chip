# fpga porting guide

this is a port of the asic chip to gowin (and, with leaf swaps, ecp5 or
artix-7 fpgas). the vhdl (`pemu_core.vhdl` and friends) synthesises with
ghdl to verilog, the leaf cells are swapped for fpga versions behind the
same module ports, then yosys and nextpnr place and route it.

## what is physical in src/

these seven verilog leaves use ihp sg13cmos5l cells (or keep attributes
around them) and cannot synthesise on an fpga as is:

* `src/tdc_line.v`: 192 tap delay line, two `buf_1` a tap, `keep` so
  synthesis keeps the buffers, sampled every clock.
* `src/vernier_trim.v`: 4-bit Vernier trim (`inv_1` pairs + `mux2_1`)
  feeding ch2 from ch1 when `tdc_interleave` (`0x802f` bit 11) is set,
  and fine output skew trim on `uo[3]`.
* `src/ring.v`: ring oscillator (nand plus inverters) with a ripple
  divider, free running against the clock for tdc calibration.
* `src/dtc.v`: 8-bit delay for `uo[2]`, a lead plus eight binary weighted
  stages of `inv_1` units behind `mux2_1` cells.
* `src/latch_mem.v`: program memory in latches with a clock gate
  (`lgcp` plus `dlhrq`), comes up cleared.
* `src/latch_regs.v`: engine configuration in latches, only used bits
  built, `INV` bits reset to 1.
* `src/pin_copies.v`: triplicated pad-state flip-flops (`dfrbp_1`, `keep`
  so synthesis does not merge the three TMR copies).

## what fpga/ replaces them with

all seven leaves have drop-in fpga shims in `fpga/` and are wired into
`fpga/Makefile`:

* `fpga/tdc_line.v`: same ports (`clk, din, snap[N-1:0]`), the buffer pair
  becomes one `LUT1` per tap (still `keep`), sampled the same way. slower
  and less even than the asic line, calibrated the same way by the ring.
* `fpga/vernier_trim.v`: same ports (`din, sel[3:0], dout`), pass-through
  wire on the baseline lut build (`dout = din`).
* `fpga/ring.v`: same ports, the nand becomes a `LUT2`, inverters
  become `LUT1`, divider stays flops. gated by `en` as on the asic.
* `fpga/dtc.v`: same ports (`din, sel[7:0], dout`), pass-through on the
  baseline build (`dout = din`). the 8-bit host code register still reads
  and writes, but sets no delay until swapped for a carry/delay shim.
* `fpga/latch_mem.v`: same ports, plain flops behind the same ports,
  reset clears.
* `fpga/latch_regs.v`: same ports, flops with the asic reset values
  (`INV`).
* `fpga/pin_copies.v`: same ports (`pin_copies` and `tmr_copies`), plain
  flops. on a 3-engine tmr fpga build, add `(* keep = "true", dont_touch = "true" *)`
  if the synthesiser merges redundant registers.
* `fpga/bridge.v`: uart to spi master. the pc sends a length then that
  many bytes, they go out on spi with cs held, miso bytes come back up
  the uart. mode 0, `HALF` clocks half an sck period.
* `fpga/top.v`: power on reset counter plus `s1` button, wires the
  bridge to `tt_um_kfilipekk_pemu`, tristates `pin_io` from `uio_oe`,
  leds for debug.
* `fpga/pins.cst` and `fpga/Makefile`: build flow and pin template.

## build flow

from the repo root:

```
make -C fpga ENGINES=1
```

what the makefile does: copies the vhdl (`pemu_pkg.vhdl`, `prog_mem.vhdl`,
`host_spi.vhdl`, `engine.vhdl`, `tdc.vhdl`, `pemu_core.vhdl`,
`pemu_top.vhdl`) to `build/vhdl` with `ENGINES` set, runs
`ghdl synth --std=08` to `pemu2.v`, then
`yosys -p "read_verilog ... ; synth_gowin -top pemu_fpga"`,
`nextpnr-himbaechel`, and `gowin_pack` to `pemu.fs`. `make -C fpga flash`
loads it with `openFPGALoader` (sram, gone on power cycle).

## target boards and engine budgets

one engine plus its fifos and line-code unit is about 15k luts, so
sizing follows the lut budget directly:

* **tang nano 20k (GW2AR-18, ~20k luts): 1 engine (`ENGINES=1`).**
  fits one engine, the 3-channel time unit, dac, debugger, and uart-spi
  bridge. set `DEVICE := GW2AR-LV18QN88C8/I7`, `FAMILY := GW2A-18C`,
  `ENGINES=1`, and supply a 20k `pins.cst`. tmr voting is inactive when
  `ENGINES=1`.
* **microchip polarfire soc discovery kit (`MPFS-DISCO-KIT`, `MPFS095T`,
  93k le): 3 engines + full TMR (`ENGINES=3`), ready to build in
  [`fpga/mpfs_disco/`](mpfs_disco/README.md).**
  includes polarfire `ARI1` carry-chain `tdc_line.v`, `PF_IOD`/`PF_CCC`
  or tapped-`ARI1` `dtc.v`, schematic-verified bank 0 (1.8 v) and bank 1
  (3.3 v) pdc constraints, libero tcl flows for both mode a (exact asic
  spi twin with `SW1` hardware `[S0]` bist fault injection) and mode b
  (mss risc-v linux `FIC_0` axi4-lite wrapper), and linux uio demo script.
* **lattice ecp5 (LFE5U-45F / LFE5U-85F) or xilinx artix-7 (XC7A50T /
  XC7A100T): 3 engines + full TMR (`ENGINES=3`).**
  fits all three engines with 2-of-3 pad voting, fault naming, and
  saturating seu counting (`pemu_core.vhdl` `ENGINES_N=3`). replace
  `fpga/latch_mem.v` with distributed ram or block ram if desired,
  retarget yosys (`synth_ecp5` or `synth_xilinx`) and the placer
  (`nextpnr-ecp5` or `nextpnr-xilinx` / vivado), and drive `clk` at
  60 mhz from an on-chip pll so host timings match silicon.

## carry-chain tdc / dtc shim path

the baseline `LUT1` delay line in `fpga/tdc_line.v` is coarse (~300-600 ps
a tap) and sensitive to routing. for sub-100 ps resolution on fpga, keep
the exact leaf module ports (`tdc_line`, `vernier_trim`, `dtc`) so
`src/vhdl/tdc.vhdl` and `src/vhdl/pemu_core.vhdl` need zero rtl edits,
and swap only those three leaf files for a dedicated carry-chain shim:

| target family | `tdc_line.v` primitive | `vernier_trim.v` shim | `dtc.v` shim |
| --- | --- | --- | --- |
| microchip polarfire (`fpga/mpfs_disco/`) | `ARI1` fast carry chain (`FCI->FCO`, `syn_keep` + pdc column lock) | pass-through or `ARI1` fine offset | tapped `ARI1` carry mux or `PF_IOD` / `PF_CCC` dynamic phase shift |
| gowin (tang nano 20k) | `ALU` (`ALU_MODE=0`, `CIN->COUT` chain, 1 tap/alu, `(* keep *)`) | 1-lut / fixed routing offset into ch2 carry chain | tapped `ALU` carry chain + 8-stage mux (or pass-through if only tdc is needed) |
| lattice ecp5 | `CCU2C` (`CIN->COUT` chain, 2 taps/slice, column-locked) | single `CCU2C` tap or dedicated route offset feeding ch2 | `DELAYG` fine-delay element or tapped `CCU2C` mux behind `sel[7:0]` |
| xilinx artix-7 | `CARRY4` (`CI->CO[3:0]`, 4 taps/slice, ~15-25 ps/tap, sampled by same-clb ffs) | 1-tap `CARRY4` / `LUT1` offset feeding ch2 for interleaved capture | `MMCME2_ADV` fine phase shift or tapped `CARRY4` mux (`ODELAYE2` is absent on artix-7 hr banks per UG471) |

implementation notes for the carry-chain shims:

1. **tdc_line (`clk, din, snap[N-1:0]`):** drive `din` into the carry-in
   of stage 0, tie all propagate inputs high (`S=1` on `CARRY4`,
   `A=1, B=0` on `CCU2C` / Gowin `ALU`) and generate inputs low so the
   edge ripples strictly along the dedicated fast carry routing, and
   register every carry-out (`CO` / `COUT`) on `posedge clk` into `snap`
   in the same slice/tile to minimise skew. keep `N = 192` (or adjust
   `TAPS` in `pemu_pkg.vhdl` if a 15-25 ps `CARRY4` chain needs more taps
   to span a 16.67 ns clock at 60 mhz; at 20 ps/tap, 192 taps spans ~3.8 ns,
   so either clock the core faster or tap every 4th `CO[3]` output for
   ~80-100 ps/tap across a full 60 mhz clock).
2. **vernier_trim (`din, sel[3:0], dout`):** place one carry stage (or a
   constrained routing/lut offset of half an effective tap) between `din`
   (ch1) and `dout` (ch2). when `0x802f` bit 11 (`tdc_interleave`) is set,
   both carry chains capture the same edge offset by ~0.5 tap, and
   `host/tdc_cal.py` (`combine_interleaved` / `stamp_interleaved`)
   merges them unchanged.
3. **dtc (`din, sel[7:0], dout`):** map `sel[7:0]` either to a binary
   mux selecting taps along a dedicated carry chain (preserving the
   monotonic 8-bit weight model of `host/dtc_cal.py`) or to a native
   io/pll delay block (`PF_IOD`/`PF_CCC`, `DELAYG`, or `MMCME2_ADV` fine
   phase shift) scaled from `sel`.
4. **calibration after place-and-route:** run the existing ring code
   density calibration (`host/tdc_cal.py` `TdcCal`, or background ch2
   calibration `bg_cal`) and dtc loopback sweep (`host/dtc_cal.py`).
   per-tap bin tables absorb carry-chain slice-boundary jumps and
   ultra-wide bins automatically with no host or sdk changes.
