# Makefile
# See https://docs.cocotb.org/en/stable/quickstart.html for more info

# defaults
SIM ?= icarus
WAVES ?= 0
ifeq ($(WAVES),1)
COMPILE_ARGS += -DWAVES
FST = -fst
#suppress cocotb's duplicate dump module; tb.v opens tb.fst directly
override WAVES :=
else
FST = -none
endif
TOPLEVEL_LANG ?= verilog
SRC_DIR = $(PWD)/../src
PROJECT_SOURCES = generated/pemu.v tdc_line.v vernier_trim.v dtc.v ring.v latch_mem.v latch_regs.v pin_copies.v

ifneq ($(GATES),yes)

# RTL simulation:
SIM_BUILD				= sim_build/rtl
VERILOG_SOURCES += $(addprefix $(SRC_DIR)/,$(PROJECT_SOURCES))
#delayed stand-ins for the kept cells
VERILOG_SOURCES += $(PWD)/cells.v

else

# Gate level simulation:
SIM_BUILD				= sim_build/gl
COMPILE_ARGS    += -DGL_TEST
COMPILE_ARGS    += -DSIM
ifneq ($(SDF),)
#the flow's cell delays on the models' specify blocks. icarus cannot put
#wire delays on the top's ports, so the make target leaves them out
COMPILE_ARGS    += -gspecify -DSDF_FILE=\"$(SDF)\"
else
COMPILE_ARGS    += -DFUNCTIONAL
endif
# Cell models for the PDK in $(PDK) (ihp-sg13cmos5l or ihp-sg13g2), e.g. sg13cmos5l_stdcell.v
PDK ?= ihp-sg13cmos5l
PDK_CELL_PREFIX = $(patsubst ihp-%,%,$(PDK))
PDK_LIBS_REF = $(PDK_ROOT)/$(PDK)/libs.ref
VERILOG_SOURCES += $(PDK_LIBS_REF)/$(PDK_CELL_PREFIX)_io/verilog/$(PDK_CELL_PREFIX)_io.v
# Newer PDK versions ship the UDP (user-defined primitive) models in a separate file
VERILOG_SOURCES += $(wildcard $(PDK_LIBS_REF)/$(PDK_CELL_PREFIX)_stdcell/verilog/$(PDK_CELL_PREFIX)_udp.v)
VERILOG_SOURCES += $(PDK_LIBS_REF)/$(PDK_CELL_PREFIX)_stdcell/verilog/$(PDK_CELL_PREFIX)_stdcell.v

# this gets copied in by the GDS action workflow
VERILOG_SOURCES += $(PWD)/gate_level_netlist.v

endif

# Allow sharing configuration between design and testbench via `include`:
COMPILE_ARGS 		+= -I$(SRC_DIR)

# Include the testbench sources:
VERILOG_SOURCES += $(PWD)/tb.v
TOPLEVEL = tb

# List test modules to run, separated by commas and without the .py suffix:
COCOTB_TEST_MODULES = test,test_bus,test_lockstep,test_random,test_fault,test_v31,test_v32,test_v33,test_i2cdoc,test_spwtime,test_heldout_usb_ls_device,test_heldout_ps2_device,test_heldout_i2s_tx,test_heldout_miller_tx,test_heldout_cec,test_heldout_dcf77_tx

# include cocotb's make rules to take care of the simulator setup
include $(shell cocotb-config --makefiles)/Makefile.sim
