#headless libero soc tcl build script for mode a (exact asic twin) on
#microchip polarfire soc discovery kit (mpfs-disco-kit, mpfs095t-1fcsg325e).
#
#usage from repo root:
#  libero SCRIPT:fpga/mpfs_disco/build_mode_a.tcl LOGFILE:fpga/mpfs_disco/build_mode_a.log
#optional script_args:
#  SCRIPT_ARGS:USE_ARI1=0         (day-1 shift-register tdc fallback)
#  SCRIPT_ARGS:RUN_FLOW=0         (create project only, open in libero gui)

set script_dir [file dirname [file normalize [info script]]]
set repo_root  [file normalize [file join $script_dir .. ..]]
set proj_dir   [file join $script_dir build_mode_a]
set proj_name  "pemu_mpfs_disco_a"
set run_flow   1

if {[info exists argc] && $argc > 0} {
    foreach arg $argv {
        if {$arg eq "RUN_FLOW=0"} { set run_flow 0 }
    }
}

if {[file exists $proj_dir]} {
    file delete -force $proj_dir
}

#exact mpfs095t-1fcsg325e project settings verified against
#polarfire-soc/polarfire-soc-discovery-kit-reference-design
new_project \
    -location $proj_dir \
    -name $proj_name \
    -project_description {pemu mode a exact asic twin on mpfs-disco-kit} \
    -block_mode 0 \
    -standalone_peripheral_initialization 0 \
    -instantiate_in_smartdesign 1 \
    -ondemand_build_dh 1 \
    -use_relative_path 0 \
    -linked_files_root_dir_env {} \
    -hdl {VERILOG} \
    -family {PolarFireSoC} \
    -die {MPFS095T} \
    -package {FCSG325} \
    -speed {-1} \
    -die_voltage {1.0} \
    -part_range {EXT} \
    -adv_options {IO_DEFT_STD:LVCMOS 1.8V} \
    -adv_options {RESTRICTPROBEPINS:1} \
    -adv_options {RESTRICTSPIPINS:0} \
    -adv_options {SYSTEM_CONTROLLER_SUSPEND_MODE:0} \
    -adv_options {TEMPR:EXT} \
    -adv_options {VCCI_1.2_VOLTR:EXT} \
    -adv_options {VCCI_1.5_VOLTR:EXT} \
    -adv_options {VCCI_1.8_VOLTR:EXT} \
    -adv_options {VCCI_2.5_VOLTR:EXT} \
    -adv_options {VCCI_3.3_VOLTR:EXT} \
    -adv_options {VOLTR:EXT}

#import unmodified ghdl-generated asic rtl, polarfire leaves, uart bridge, and mode a top
import_files \
    -convert_EDN_to_HDL 0 \
    -library {work} \
    -hdl_source [file join $repo_root src generated pemu.v] \
    -hdl_source [file join $repo_root fpga bridge.v] \
    -hdl_source [file join $script_dir tdc_line.v] \
    -hdl_source [file join $script_dir dtc.v] \
    -hdl_source [file join $script_dir vernier_trim.v] \
    -hdl_source [file join $script_dir latch_mem.v] \
    -hdl_source [file join $script_dir latch_regs.v] \
    -hdl_source [file join $script_dir pin_copies.v] \
    -hdl_source [file join $script_dir ring.v] \
    -hdl_source [file join $script_dir mpfs_disco_top.v] \
    -io_pdc [file join $script_dir constraints bank_settings.pdc] \
    -io_pdc [file join $script_dir constraints mpfs_disco_io.pdc] \
    -fp_pdc [file join $script_dir constraints tdc_floorplan.pdc] \
    -sdc [file join $script_dir constraints timing.sdc]

set_root -module {mpfs_disco_top::work}
build_design_hierarchy
derive_constraints_sdc

set sdc_der [file join $proj_dir constraint mpfs_disco_top_derived_constraints.sdc]
set sdc_usr [file join $proj_dir constraint timing.sdc]
set pdc_bnk [file join $proj_dir constraint io bank_settings.pdc]
set pdc_io  [file join $proj_dir constraint io mpfs_disco_io.pdc]
set pdc_fp  [file join $proj_dir constraint fp tdc_floorplan.pdc]

organize_tool_files -tool {SYNTHESIZE} \
    -file $sdc_der -file $sdc_usr \
    -module {mpfs_disco_top::work} -input_type {constraint}

organize_tool_files -tool {PLACEROUTE} \
    -file $sdc_der -file $sdc_usr \
    -file $pdc_bnk -file $pdc_io -file $pdc_fp \
    -module {mpfs_disco_top::work} -input_type {constraint}

organize_tool_files -tool {VERIFYTIMING} \
    -file $sdc_der -file $sdc_usr \
    -module {mpfs_disco_top::work} -input_type {constraint}

configure_tool -name {PLACEROUTE} \
    -params {DELAY_ANALYSIS:MAX} \
    -params {EFFORT_LEVEL:true} \
    -params {REPAIR_MIN_DELAY:true} \
    -params {TDPR:true}

save_project

if {$run_flow} {
    run_tool -name {SYNTHESIZE}
    run_tool -name {PLACEROUTE}
    run_tool -name {VERIFYTIMING}
    run_tool -name {GENERATEPROGRAMMINGDATA}

    set exp_dir [file join $proj_dir export]
    file mkdir $exp_dir

    export_bitstream_file \
        -file_name $proj_name \
        -export_dir $exp_dir \
        -format {PPD STP DAT} \
        -limit_SVF_file_size 0 \
        -trusted_facility_file 1 \
        -trusted_facility_file_components {FABRIC SNVM} \
        -zeroization_likenew_action 0 \
        -zeroization_unrecoverable_action 0

    export_prog_job \
        -job_file_name $proj_name \
        -export_dir $exp_dir \
        -bitstream_file_type {TRUSTED_FACILITY} \
        -bitstream_file_components {FABRIC SNVM} \
        -zeroization_likenew_action 0 \
        -zeroization_unrecoverable_action 0 \
        -program_design 1

    save_project
}
