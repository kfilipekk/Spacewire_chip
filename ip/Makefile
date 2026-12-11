#wishbone b4 and axi4-lite full-core simulation tests
SHELL := /bin/bash
ENV   := . ../scripts/env.sh >/dev/null &&
B     := build
CORE_VHDL := ../src/vhdl/pemu_pkg.vhdl ../src/vhdl/prog_mem.vhdl ../src/vhdl/engine.vhdl ../src/vhdl/tdc.vhdl ../src/vhdl/pemu_core.vhdl
CELL_V    := ../src/tdc_line.v ../src/vernier_trim.v ../src/dtc.v ../src/ring.v ../src/latch_mem.v ../src/latch_regs.v ../src/pin_copies.v ../test/cells.v

.PHONY: all wb_unit wb axil param clean

all: wb_unit wb axil param

wb_unit:
	@mkdir -p $(B)/wb_unit
	$(ENV) ghdl -a --std=08 --workdir=$(B)/wb_unit pemu_wb.vhdl tb_pemu_wb.vhdl
	$(ENV) ghdl -e --std=08 --workdir=$(B)/wb_unit -o $(B)/wb_unit/tb tb_pemu_wb
	$(ENV) $(B)/wb_unit/tb

wb:
	@mkdir -p $(B)
	$(ENV) ghdl synth --std=08 -Wno-binding --out=verilog $(CORE_VHDL) pemu_wb.vhdl pemu_wb_top.vhdl -e pemu_wb_top > $(B)/pemu_wb_top.v
	$(ENV) iverilog -g2012 -o $(B)/wb_sim $(B)/pemu_wb_top.v $(CELL_V) tb_pemu_wb_top.v
	$(ENV) vvp $(B)/wb_sim

axil:
	@mkdir -p $(B)
	$(ENV) ghdl synth --std=08 -Wno-binding --out=verilog $(CORE_VHDL) pemu_axil_top.vhdl -e pemu_axil_top > $(B)/pemu_axil_top.v
	$(ENV) iverilog -g2012 -o $(B)/axil_sim $(B)/pemu_axil_top.v $(CELL_V) tb_pemu_axil_top.v
	$(ENV) vvp $(B)/axil_sim

#check non-default generic parameterization synthesizes cleanly
param:
	@mkdir -p $(B)
	$(ENV) ghdl synth --std=08 -Wno-binding -gENGINES_N=2 -gPROG_DEPTH=32 -gFIFO_DEPTH=4 --out=verilog $(CORE_VHDL) -e pemu_core > $(B)/pemu_core_2_32_4.v
	@echo "param synth 2/32/4 ok"

clean:
	rm -rf $(B)
