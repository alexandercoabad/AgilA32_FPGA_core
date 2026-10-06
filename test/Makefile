# Makefile
# See https://docs.cocotb.org/en/stable/quickstart.html for more info

# defaults
SIM ?= icarus
FST ?= -fst # Use more efficient FST format
TOPLEVEL_LANG ?= verilog
SRC_DIR = $(PWD)/../src
PROJECT_SOURCES = tt_um_agila32_core_fpga.v rv32i_core.v fpga_core_mem.v

ifneq ($(GATES),yes)

# RTL simulation:
SIM_BUILD				= sim_build/rtl
VERILOG_SOURCES += $(addprefix $(SRC_DIR)/,$(PROJECT_SOURCES))

else

# Gate level simulation:
SIM_BUILD				= sim_build/gl
COMPILE_ARGS    += -DGL_TEST
COMPILE_ARGS    += -DFUNCTIONAL
COMPILE_ARGS    += -DSIM
# PDK / PDK_ROOT are set by the GL-test action from the GDS run's pdk.json, so this works
# for both ihp-sg13g2 (libs sg13g2_*) and ihp-sg13cmos5l (libs sg13cmos5l_*).
PDK ?= ihp-sg13g2
PDK_LIB = $(patsubst ihp-%,%,$(PDK))
VERILOG_SOURCES += $(PDK_ROOT)/$(PDK)/libs.ref/$(PDK_LIB)_io/verilog/$(PDK_LIB)_io.v
VERILOG_SOURCES += $(PDK_ROOT)/$(PDK)/libs.ref/$(PDK_LIB)_stdcell/verilog/$(PDK_LIB)_stdcell.v

# this gets copied in by the GDS action workflow
VERILOG_SOURCES += $(PWD)/gate_level_netlist.v

endif

# Allow sharing configuration between design and testbench via `include`:
COMPILE_ARGS 		+= -I$(SRC_DIR)

# Include the testbench sources:
VERILOG_SOURCES += $(PWD)/tb.v
TOPLEVEL = tb

# List test modules to run, separated by commas and without the .py suffix:
COCOTB_TEST_MODULES = test

# include cocotb's make rules to take care of the simulator setup
include $(shell cocotb-config --makefiles)/Makefile.sim

