# ip: wishbone wrapper for pemu

`pemu_wb.vhdl` is a wishbone b4 classic slave that drives the same
internal register bus that `host_spi` drives, so a cpu can read and
write every register the spi host can. 16 bit data bus, 16 bit word
addresses, same map as `docs/architecture.md`.

## the seam

`pemu_top.vhdl` does not expose this bus today. it only exposes spi
pins (`ui_in(2:0)`, `uo_out(0)`). inside, `host_spi` drives and the
register logic reads these signals (names from `pemu_top.vhdl`):

| signal | width | dir from bus view | meaning |
| --- | --- | --- | --- |
| `addr` | `unsigned(15 downto 0)` | in | word address, stable during strobe |
| `wdat` | `std_logic_vector(15 downto 0)` | in | write data, stable during `we` |
| `rdat` | `std_logic_vector(15 downto 0)` | out | read data, see timing below |
| `we` | `std_logic` | in | single clock write strobe |
| `re` | `std_logic` | in | single clock read strobe |
| `take` | `std_logic` | in | single clock pulse when the host clocks the first bit of a read word, pops rx |

`pemu_wb` has these as ports (`bus_addr`, `bus_wdat`, `bus_rdat`,
`bus_we`, `bus_re`, `bus_take`) with the same widths and types, ready
to wire to a core whose top exposes the seam.

## timing

* writes: `we` one clock, `addr` and `wdat` stable that clock. the core
  registers them on the next edge.
* reads: `re` one clock with `addr` stable. the core registers plain
  reads on the next edge, program bank reads one edge later still
  (`hr_rd` pipeline). `host_spi` samples `bus_rdat` on the third clock
  after the strobe. `pemu_wb` holds `re` for two clocks (so the rx
  tracking `rq` lines up for `take`), samples `bus_rdat` on the third
  clock, and acks on the fourth. `take` pulses for one clock with ack.
  the core ignores it except on rx lo reads with data, where it pops.
  unlike spi there is no fetch ahead, so each wishbone rx lo read
  returns the head and then pops it.

## what is done and what remains

done: `pemu_wb.vhdl` (no dependency on `src/`, ghdl clean) and a
behavioural check `tb_pemu_wb.vhdl` (write then read, 16 bit words).

remains: exposing the seam as ports of a new top entity is a small rtl
change to make after the tapeout freeze. `pemu_top` (`tt_um_..._pemu`)
cannot be rewired without touching `src/`, which stays frozen, so a
copy free `pemu_core_wb.vhdl` wrapper is not possible today. after the
freeze, add a top that instantiates the engines, program memory, time
unit and pin logic with the seam as ports, then wire `pemu_wb.bus_*`
straight to it. clock and reset are shared.
