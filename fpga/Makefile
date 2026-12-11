#fpga build of the chip with fewer engines. the vhdl goes through ghdl with
#ENGINES set, the delay lines, ring and latches become luts and flops. one
#engine is about 15k luts, past a tang nano 9k, so this wants a 20k or more
#and its pins in pins.cst
DEVICE := GW1NR-LV9QN88PC6/I5
FAMILY := GW1N-9C
B      := build
ENGINES ?= 2
VHDL   := $(addprefix ../src/vhdl/,pemu_pkg.vhdl prog_mem.vhdl host_spi.vhdl engine.vhdl tdc.vhdl pemu_core.vhdl pemu_top.vhdl)
SRC    := $(B)/pemu2.v tdc_line.v vernier_trim.v ring.v dtc.v latch_mem.v latch_regs.v pin_copies.v bridge.v top.v

all: $(B)/pemu.fs

$(B)/pemu2.v: $(VHDL)
	@mkdir -p $(B)/vhdl
	cp $(VHDL) $(B)/vhdl/
	sed -i 's/constant ENGINES : natural := [0-9]*;/constant ENGINES : natural := $(ENGINES);/' $(B)/vhdl/pemu_pkg.vhdl
	cd $(B)/vhdl && ghdl synth --std=08 -Wno-binding --out=verilog $(notdir $(VHDL)) -e tt_um_kfilipekk_pemu > ../pemu2.v

$(B)/pemu.json: $(SRC)
	yosys -q -l $(B)/yosys.log -p "read_verilog $(SRC); synth_gowin -top pemu_fpga -json $@"

$(B)/pnr.json: $(B)/pemu.json pins.cst
	nextpnr-himbaechel --json $< --write $@ --freq 27 --device $(DEVICE) \
		--vopt family=$(FAMILY) --vopt cst=pins.cst 2> $(B)/nextpnr.log

$(B)/pemu.fs: $(B)/pnr.json
	gowin_pack -d $(FAMILY) -o $@ $<

#sram, gone on power cycle
flash: $(B)/pemu.fs
	openFPGALoader -b tangnano9k $<

clean:
	rm -rf $(B)

.PHONY: all flash clean
