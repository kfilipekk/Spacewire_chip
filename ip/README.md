# ip: bus wrappers for pemu_core

`pemu_core.vhdl` exposes the synchronous register bus seam (`bus_addr`,
`bus_wdat`, `bus_we`, `bus_re`, `bus_take`, `bus_rdat`, `host_irq`) and
generics (`ENGINES_N`, `PROG_DEPTH`, `FIFO_DEPTH`).

## wrappers

* `pemu_wb.vhdl` + `pemu_wb_top.vhdl`: wishbone b4 classic slave (16 bit
  data, 16 bit word addresses, same map as `pemu_core.vhdl`).
* `pemu_axil_top.vhdl`: axi4-lite slave (32 bit data carrying 16 bit
  register words in bits 15:0 at word-aligned byte addresses `addr << 2`,
  independent aw/w ordering, backpressure-safe r/b channels).

## timing

* writes: `bus_we` one clock with `bus_addr` and `bus_wdat` stable.
* reads: `bus_re` held for two clocks (aligning the core's `rq` rx-pop
  tracker), `bus_rdat` sampled on the third clock after the first `bus_re`
  (covering plain registers, engine registers and program bank reads), and
  `bus_take` pulsed for one clock to pop the rx fifo head on rx_lo reads.

## tests

run `make -C ip` to run:
* `tb_pemu_wb.vhdl` (ghdl unit check of `pemu_wb`)
* `tb_pemu_wb_top.v` (full-core wishbone b4 sim: id, scratch, write lock,
  program load/readback, engine run, pins, irq, rx fifo pop)
* `tb_pemu_axil_top.v` (full-core axi4-lite sim: same checks plus split
  aw/w ordering and rready/bready backpressure)
* parameterized synthesis check (`ENGINES_N=2`, `PROG_DEPTH=32`,
  `FIFO_DEPTH=4`)
