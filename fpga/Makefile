#tang nano 9k build of the chip with two engines. the vhdl goes through
#ghdl with ENGINES set to 2, the delay lines and ring become luts
DEVICE := GW1NR-LV9QN88PC6/I5
FAMILY := GW1N-9C
B      := build
VHDL   := $(addprefix ../src/vhdl/,pemu_pkg.vhdl prog_mem.vhdl host_spi.vhdl engine.vhdl tdc.vhdl pemu_top.vhdl)
SRC    := $(B)/pemu2.v tdc_line.v ring.v bridge.v top.v

all: $(B)/pemu.fs

$(B)/pemu2.v: $(VHDL)
	@mkdir -p $(B)/vhdl
	cp $(VHDL) $(B)/vhdl/
	sed -i 's/constant ENGINES : natural := 4;/constant ENGINES : natural := 2;/' $(B)/vhdl/pemu_pkg.vhdl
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
