#post-route upsizing at the slow corner, then the touched nets rerouted and
#the antennas repaired as librelane's detailed routing step does. detailed
#routing moves wires around congestion that global routing never saw, and
#leaves drive 1 cells on long ones; only sizing fixes them without new cells.
#env: ENV_TCL (a slow corner sta step's env), IN_ODB, GUIDE, SPEF, LIB, OUT
#(prefix for the odb and drc), MARGIN (setup slack to aim for, ns)
source $::env(ENV_TCL)
#the sta step leaves these out
if {![info exists ::env(DIODE_CELL)]} { set ::env(DIODE_CELL) sg13cmos5l_antennanp }
if {![info exists ::env(GRT_ADJUSTMENT)]} { set ::env(GRT_ADJUSTMENT) 0.12 }
read_db $::env(IN_ODB)
#the global router has to hold routes, or every resize crashes it
read_guides $::env(GUIDE)
read_liberty $::env(LIB)
read_sdc $::env(SIGNOFF_SDC_FILE)
set_propagated_clock [all_clocks]
set_wire_rc -signal -layer Metal3
set_wire_rc -clock -layer Metal4
read_spef $::env(SPEF)
set_routing_layers -signal Metal2-Metal4 -clock Metal2-Metal4
set_global_routing_layer_adjustment Metal2-Metal4 $::env(GRT_ADJUSTMENT)
global_route -start_incremental
puts "sizeup: before"
report_worst_slack -max
repair_timing -setup -setup_margin $::env(MARGIN) -sequence "sizeup" -skip_pin_swap \
    -skip_gate_cloning -skip_buffering -skip_buffer_removal -skip_last_gasp
puts "sizeup: after"
report_worst_slack -max
detailed_placement
check_placement -verbose
global_route -end_incremental -allow_congestion
detailed_route -droute_end_iter 64 -or_seed 42 -verbose 1 -output_drc $::env(OUT).drc
set i 1
while {$i <= 3 && [check_antennas]} {
    if {![repair_antennas $::env(DIODE_CELL) -ratio_margin 10 -allow_congestion]} {
        break
    }
    detailed_route -droute_end_iter 64 -or_seed 42 -verbose 1 -output_drc $::env(OUT).drc
    incr i
}
write_db $::env(OUT).odb
