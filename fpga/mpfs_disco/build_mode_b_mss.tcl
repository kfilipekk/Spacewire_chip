#libero soc tcl hook for mode b (commercial soc demo): attaches pemu_axil_top
#onto the microchip polarfire-soc-discovery-kit-reference-design mss fic_0
#axi4-lite slave slot at 0x6002_0000 (125 mhz fic_0_aclk, or 50 mhz ccc clock)
#and routes irq_o to mss_int_f2m[16] (plic irq 134).
#
#usage:
#  1. clone microchip's polarfire-soc/polarfire-soc-discovery-kit-reference-design
#     and generate the base project via MPFS_DISCOVERY_KIT_REFERENCE_DESIGN.tcl.
#  2. source this script inside that libero project (or pass via libero SCRIPT:):
#     libero SCRIPT:fpga/mpfs_disco/build_mode_b_mss.tcl SCRIPT_ARGS:PROJ:<ref_proj.prjx>
#  3. in smartdesign FIC_0_PERIPHERALS, add one AXI4LITE 32-bit slave port on
#     FIC0_INITIATOR mapped to 0x6002_0000..0x6005_FFFF (256 kb for 18-bit addr),
#     connect mpfs_disco_axil_wrapper_0 to that port, tie irq_o to MSS_INT_F2M[16],
#     and promote pps, pin_in[3:0], pin_out[5:0], pin_io[7:0] to top-level j10 pins.

set script_dir [file dirname [file normalize [info script]]]
set repo_root  [file normalize [file join $script_dir .. ..]]

#import vhdl core + axi4-lite bridge + polarfire physical leaves + mode b wrapper
import_files \
    -convert_EDN_to_HDL 0 \
    -library {work} \
    -hdl_source [file join $repo_root src vhdl pemu_pkg.vhdl] \
    -hdl_source [file join $repo_root src vhdl prog_mem.vhdl] \
    -hdl_source [file join $repo_root src vhdl engine.vhdl] \
    -hdl_source [file join $repo_root src vhdl tdc.vhdl] \
    -hdl_source [file join $repo_root src vhdl pemu_core.vhdl] \
    -hdl_source [file join $repo_root ip pemu_axil_top.vhdl] \
    -hdl_source [file join $script_dir tdc_line.v] \
    -hdl_source [file join $script_dir dtc.v] \
    -hdl_source [file join $script_dir vernier_trim.v] \
    -hdl_source [file join $script_dir latch_mem.v] \
    -hdl_source [file join $script_dir latch_regs.v] \
    -hdl_source [file join $script_dir pin_copies.v] \
    -hdl_source [file join $script_dir ring.v] \
    -hdl_source [file join $script_dir mpfs_disco_axil_wrapper.v]

#vhdl-2008 is required by pemu_core.vhdl and ip/pemu_axil_top.vhdl
configure_tool -name {SYNTHESIZE} -params {SYNPLIFY_OPTIONS:set_option -vhdl2008 1}

build_design_hierarchy
save_project

puts "pemu mode b sources imported. wire mpfs_disco_axil_wrapper_0 on fic_0 at 0x60020000 (plic 134)."
