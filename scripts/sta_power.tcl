#post-route vectorless power extraction with opensta across 4 activity scenarios.
#env: NL (routed netlist), SPEF, LIB (stdcell liberty), SDC (optional), CORNER
#note: uses opensta set_power_activity assumptions, not vcd switching traces.
read_liberty $env(LIB)
read_verilog $env(NL)
link_design tt_um_kfilipekk_pemu
read_spef $env(SPEF)
if {[info exists env(SDC)] && $env(SDC) ne "" && [file exists $env(SDC)]} {
    read_sdc $env(SDC)
} else {
    create_clock -name clk -period 16.667 [get_ports clk]
    set_propagated_clock [get_clocks clk]
}

proc qpins_of_nets {pats} {
    set seen [dict create]
    set out {}
    foreach pat $pats {
        foreach n [get_nets -quiet $pat] {
            foreach p [get_pins -quiet -of_objects $n -filter "direction == output"] {
                set c [get_cells -of_objects $p]
                if {[string match "*df*" [get_property $c ref_name]]} {
                    set fn [get_full_name $p]
                    if {![dict exists $seen $fn]} {
                        dict set seen $fn 1
                        lappend out $p
                    }
                }
            }
        }
    }
    return $out
}

#filter eng_g[0] nets to those with a twin in eng_g[1], dropping shared top buses
set e1_sufs [dict create]
foreach n [get_nets -quiet {*eng_g\[1\]_u_eng*}] {
    set nm [get_full_name $n]
    if {[regexp {eng_g\[1\]_u_eng(.*)$} $nm -> suf]} {
        dict set e1_sufs $suf 1
    }
}
set e0_q {}
set e0_seen [dict create]
foreach n [get_nets -quiet {*eng_g\[0\]_u_eng*}] {
    set nm [get_full_name $n]
    if {[regexp {eng_g\[0\]_u_eng(.*)$} $nm -> suf] && [dict exists $e1_sufs $suf]} {
        foreach p [get_pins -quiet -of_objects $n -filter "direction == output"] {
            set c [get_cells -of_objects $p]
            if {[string match "*df*" [get_property $c ref_name]]} {
                set fn [get_full_name $p]
                if {![dict exists $e0_seen $fn]} {
                    dict set e0_seen $fn 1
                    lappend e0_q $p
                }
            }
        }
    }
}

set e1_q [qpins_of_nets [list {*eng_g\[1\]_u_eng*}]]
set e2_q [qpins_of_nets [list {*eng_g\[2\]_u_eng*}]]
set host_q [qpins_of_nets [list {*u_host.*} {addr\[*} {u_core.addr\[*} {bus_wdat\[*} {u_core.bus_wdat\[*} {bus_we} {u_core.bus_we} {re} {u_core.re} {take} {u_core.take} {miso}]]
set pins_q [qpins_of_nets [list {*cp_q\[*}]]
set tmr_q [qpins_of_nets [list {*dvq\[*} {*dmq\[*}]]
set all_ff [get_pins -quiet -filter "direction == output" -of_objects [get_cells -quiet -filter "ref_name =~ *df*"]]
set all_lat [get_pins -quiet -filter "direction == output" -of_objects [get_cells -quiet -filter "ref_name =~ *dlh*"]]

proc parse_power {txt} {
    set d [dict create seq 0.0 comb 0.0 clk 0.0 leak 0.0 intr 0.0 sw 0.0 tot 0.0]
    foreach line [split $txt "\n"] {
        set t [regexp -all -inline {\S+} $line]
        if {[llength $t] < 5} continue
        set k [lindex $t 0]
        if {$k eq "Sequential"} {
            dict set d seq [expr {[lindex $t 4] * 1000.0}]
        } elseif {$k eq "Combinational"} {
            dict set d comb [expr {[lindex $t 4] * 1000.0}]
        } elseif {$k eq "Clock"} {
            dict set d clk [expr {[lindex $t 4] * 1000.0}]
        } elseif {$k eq "Total"} {
            dict set d intr [expr {[lindex $t 1] * 1000.0}]
            dict set d sw   [expr {[lindex $t 2] * 1000.0}]
            dict set d leak [expr {[lindex $t 3] * 1000.0}]
            dict set d tot  [expr {[lindex $t 4] * 1000.0}]
        }
    }
    return $d
}

proc run_case {corner name desc} {
    sta::redirect_string_begin
    report_power -digits 6
    set rpt [sta::redirect_string_end]
    set p [parse_power $rpt]
    puts [format "%-22s %-16s %8.3f %8.3f %8.3f %8.4f %8.3f | %s" \
        $corner $name \
        [dict get $p seq] [dict get $p comb] [dict get $p clk] \
        [dict get $p leak] [dict get $p tot] $desc]
}

set corner [expr {[info exists env(CORNER)] ? $env(CORNER) : "nom_typ_1p20V_25C"}]
puts "#corner=$corner method=vectorless_opensta_set_power_activity (not_vcd)"
puts [format "#pins: all_ff=%d all_lat=%d e0=%d e1=%d e2=%d host=%d pins=%d tmr_pipe=%d" \
    [llength $all_ff] [llength $all_lat] [llength $e0_q] [llength $e1_q] [llength $e2_q] \
    [llength $host_q] [llength $pins_q] [llength $tmr_q]]
puts [format "%-22s %-16s %8s %8s %8s %8s %8s | %s" \
    "corner" "scenario" "seq_mW" "comb_mW" "clk_mW" "leak_mW" "tot_mW" "activity_assumptions"]

#1. default signoff: stock opensta defaults (input=0.10, duty=0.50, propagated)
run_case $corner "default_signoff" "stock opensta default (input=0.10, duty=0.50)"

#2. idle: all 3 engines stopped, clock running, latches static
set_power_activity -input -activity 0.01 -duty 0.5
if {[llength $all_ff]}  { set_power_activity -pins $all_ff  -activity 0.01 -duty 0.5 }
if {[llength $all_lat]} { set_power_activity -pins $all_lat -activity 0.00 -duty 0.5 }
run_case $corner "idle" "input=0.01, all_ff=0.01, lat=0.00, duty=0.50"

#3. active single-engine: engine 0 active, engines 1-2 stopped, host spi active
set_power_activity -input -activity 0.05 -duty 0.5
if {[llength $e0_q]}   { set_power_activity -pins $e0_q   -activity 0.20 -duty 0.5 }
if {[llength $host_q]} { set_power_activity -pins $host_q -activity 0.10 -duty 0.5 }
run_case $corner "active_1eng" "e0=0.20, e1/e2=0.01, host=0.10, input=0.05, lat=0.00, duty=0.50"

#4. active tmr: all 3 engines active in lockstep, triplicated pins + voters active
if {[llength $e1_q]}   { set_power_activity -pins $e1_q   -activity 0.20 -duty 0.5 }
if {[llength $e2_q]}   { set_power_activity -pins $e2_q   -activity 0.20 -duty 0.5 }
if {[llength $pins_q]} { set_power_activity -pins $pins_q -activity 0.20 -duty 0.5 }
if {[llength $tmr_q]}  { set_power_activity -pins $tmr_q  -activity 0.20 -duty 0.5 }
run_case $corner "active_tmr" "e0/e1/e2=0.20, pins/tmr=0.20, host=0.10, input=0.05, lat=0.00, duty=0.50"
