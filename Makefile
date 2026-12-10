#make model     the python model and assembler tests
#make test      rtl tests and the bus model self checks
#make gl        gate level on a local harden, the nl netlist like ci (TAG=x)
#make ip        wishbone b4 and axi4-lite full-core tests
#make formal    every proof in formal/
#make seu       single events on a post cts netlist, N more runs (NL=netlist)
#make area      quick yosys area estimate
#make harden    full local harden, same as ci (TAG=x)
#make setup     one time toolchain install
SHELL := /bin/bash
ENV   := . scripts/env.sh >/dev/null &&
TAG   ?= x
N     ?= 1000

.PHONY: sdf model test gl seu formal ip area harden setup clean
model:
	$(ENV) python3 -m pytest -q tools

test:
	$(ENV) $(MAKE) -C test -B
	$(ENV) cd test && $$(cocotb-config --python-bin) -m cocotb_tools.check_results results.xml

gl:
	cp "$${TT_HOME:-$$HOME/Code/tt/ihp}/build-$(TAG)/runs/wokwi/final/nl/"*.nl.v test/gate_level_netlist.v
	$(ENV) $(MAKE) -C test -B GATES=yes PDK_ROOT=$$(ls -d $$PDK_ROOT/ciel/ihp-sg13/versions/*/ | head -1)

#the tdc line at gate level with the typical corner's delays
sdf:
	cp "$${TT_HOME:-$$HOME/Code/tt/ihp}/build-$(TAG)/runs/wokwi/final/nl/"*.nl.v test/gate_level_netlist.v
	python3 scripts/sdf_cells.py $$(find "$${TT_HOME:-$$HOME/Code/tt/ihp}/build-$(TAG)/runs/wokwi/final/sdf" \
		-path "*typ*" -name "*.sdf" | head -1) test/gate_level_netlist.v > test/cells.sdf
	$(ENV) $(MAKE) -C test -B GATES=yes COCOTB_TEST_MODULES=test COCOTB_TEST_FILTER=tdc_code \
		SDF=$(CURDIR)/test/cells.sdf \
		PDK_ROOT=$$(ls -d $$PDK_ROOT/ciel/ihp-sg13/versions/*/ | head -1)

seu:
	$(ENV) python3 tools/seu_campaign.py prep $(NL)
	$(ENV) python3 tools/seu_campaign.py run -n $(N) --seed $$RANDOM
	$(ENV) python3 tools/seu_campaign.py report

formal:
	$(ENV) $(MAKE) -C formal

ip:
	$(ENV) $(MAKE) -C ip

area:
	./scripts/area.sh

harden:
	./scripts/harden.sh $(TAG)

setup:
	./scripts/setup.sh

clean:
	rm -rf test/sim_build test/results.xml test/__pycache__ test/*.fst test/gate_level_netlist.v
	$(MAKE) -C formal clean
	$(MAKE) -C ip clean
