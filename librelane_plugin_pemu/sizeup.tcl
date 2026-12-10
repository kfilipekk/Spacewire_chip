#one post-route sizeup round, run by sizeup.py: upsizing only at the sizeup
#corners against the round's extracted parasitics, then detailed placement,
#a full reroute and the antenna repair loop of librelane's drt.tcl
#env: _PEMU_SPEFS (corner spef pairs), _PEMU_MARGIN (setup slack to aim for, ns)
source $::env(SCRIPTS_DIR)/openroad/common/io.tcl
source $::env(SCRIPTS_DIR)/openroad/common/resizer.tcl
read_current_odb
#the global router has to hold routes or every resize crashes it in
#addDirtyNet. the routed odb keeps the guides detailed routing followed
write_guides $::env(STEP_DIR)/in.guide
read_guides $::env(STEP_DIR)/in.guide
file delete $::env(STEP_DIR)/in.guide
set_propagated_clock [all_clocks]
source $::env(SCRIPTS_DIR)/openroad/common/set_rc.tcl
foreach {corner spef} $::env(_PEMU_SPEFS) {
    puts "Reading parasitics for the '$corner' corner at '$spef'…"
    read_spef -corner $corner $spef
}
source $::env(SCRIPTS_DIR)/openroad/common/set_routing_layers.tcl
source $::env(SCRIPTS_DIR)/openroad/common/set_layer_adjustments.tcl
set_macro_extension $::env(GRT_MACRO_EXTENSION)

proc drt_run {i args} {
    set dir "$::env(STEP_DIR)/drt-run-${i}"
    file mkdir $dir
    log_cmd detailed_route {*}$args -output_drc $dir/$::env(DESIGN_NAME).drc
    file copy -force $dir/$::env(DESIGN_NAME).drc $::env(STEP_DIR)/$::env(DESIGN_NAME).drc
}

set ws [worst_slack -max]
write_metric_num pemu__sizeup__ws_before $ws
puts "sizeup: worst setup slack $ws ns, aiming for $::env(_PEMU_MARGIN) ns"
report_tns
if { $ws >= 0 } {
    puts "sizeup: setup met, layout left as it is"
} else {
    set_dont_touch_objects
    global_route -start_incremental
    set hmargin [expr {[info exists ::env(GRT_RESIZER_HOLD_SLACK_MARGIN)] ? $::env(GRT_RESIZER_HOLD_SLACK_MARGIN) : 0.10}]
    log_cmd repair_timing -setup -setup_margin $::env(_PEMU_MARGIN) \
        -sequence "sizeup" \
        -skip_pin_swap -skip_gate_cloning -skip_buffering -skip_buffer_removal -skip_last_gasp
    #upsizing can speed up short paths at the fast corner; fix any hold
    #violations before rerouting
    if { [worst_slack -min] < $hmargin } {
        log_cmd repair_timing -hold -hold_margin $hmargin -setup_margin 0.0
    }
    set ws [worst_slack -max]
    set wh [worst_slack -min]
    write_metric_num pemu__sizeup__ws_estimate $ws
    puts "sizeup: worst setup slack $ws ns, worst hold slack $wh ns before rerouting"
    unset_dont_touch_objects
    source $::env(SCRIPTS_DIR)/openroad/common/dpl_cell_pad.tcl
    log_cmd detailed_placement \
        -max_displacement [subst { $::env(PL_MAX_DISPLACEMENT_X) $::env(PL_MAX_DISPLACEMENT_Y) }]
    check_placement -verbose
    set grt_args [list]
    append_if_flag grt_args GRT_ALLOW_CONGESTION -allow_congestion
    log_cmd global_route -end_incremental {*}$grt_args
    #re-run full global routing on the upsized, legalised placement so drt
    #gets fresh 0-overflow guides instead of stale pre-antenna ones
    log_cmd global_route -congestion_iterations $::env(GRT_OVERFLOW_ITERS) {*}$grt_args

    set drt_args [list -droute_end_iter $::env(DRT_OPT_ITERS) -or_seed 42 -verbose 1]
    set i 0
    drt_run $i {*}$drt_args
    incr i
    if { [info exists ::env(DIODE_CELL)] && $::env(DRT_ANTENNA_REPAIR_ITERS) > 0 } {
        set ant_args [list [lindex [split $::env(DIODE_CELL) "/"] 0]]
        lappend ant_args -ratio_margin $::env(GRT_ANTENNA_REPAIR_MARGIN)
        append_if_flag ant_args GRT_ALLOW_CONGESTION -allow_congestion
        append_if_flag ant_args DRT_ANTENNA_REPAIR_JUMPER_ONLY -jumper_only
        append_if_flag ant_args DRT_ANTENNA_REPAIR_DIODE_ONLY -diode_only
        while { $i <= $::env(DRT_ANTENNA_REPAIR_ITERS) && [log_cmd check_antennas] } {
            puts "\[INFO\] Running antenna repair iteration $i…"
            set inserted [log_cmd repair_antennas {*}$ant_args]
            if { !$inserted && !$::env(DRT_ANTENNA_REPAIR_JUMPER_ONLY) } {
                break
            }
            drt_run $i {*}$drt_args
            incr i
        }
    }
    write_views
}
