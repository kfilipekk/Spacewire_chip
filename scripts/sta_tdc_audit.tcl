#post-route audit of the tdc lines with opensta, one corner a run
#env: NL (routed netlist), SPEF, LIB (stdcell liberty), OUT (csv prefix)
#each line's input gets a clock of its own, so every tap's rise and fall
#arrival comes from the routed cells and wires (icarus drops the sdf
#interconnect). a tap is passed at a clock if it lands before its snap
#flop's clock, so the order that matters is arrival minus that clock.
#then the worst path from the snap flops into the encoder at the real
#clock: its slack is the settling time a metastable snap flop has
read_liberty $env(LIB)
read_verilog $env(NL)
link_design tt_um_kfilipekk_pemu
read_spef $env(SPEF)
create_clock -name clk -period 16.667 [get_ports clk]
set_propagated_clock [get_clocks clk]
#ps, so the two decimals sta prints are 0.01 ps
set_cmd_units -time ps

set taps 192
proc arr {pin} {
    #rise and fall arrival at a pin, worst of min:max, from its clock
    sta::redirect_string_begin
    report_arrival [get_pins $pin]
    set s [sta::redirect_string_end]
    set r ""; set f ""
    foreach l [split $s "\n"] {
        if {[regexp {\^\) r [0-9.]+:([0-9.]+)} $l -> v]} { set r $v }
        if {[regexp {v\) r \S+ f [0-9.]+:([0-9.]+)} $l -> v]} { set f $v }
    }
    return [list [expr {$r / 1000.0}] [expr {$f / 1000.0}]]
}
proc snap_ff {net} {
    #the flop whose d is this tap
    foreach p [get_pins -of_objects [get_nets $net]] {
        if {[get_property $p direction] ne "input"} continue
        set c [get_cells -of_objects $p]
        if {[string match "*dfr*" [get_property $c ref_name]]} { return [get_full_name $c] }
    }
    return ""
}

for {set l 0} {$l < 3} {incr l} {
    create_clock -name t$l -period 1000 [get_pins "u_time.u_line$l.g\[0\].u_dly/A"]
}
for {set l 0} {$l < 3} {incr l} {
    set fh [open "$env(OUT)_line$l.csv" w]
    puts $fh "tap,rise_ns,fall_ns,clk_ns,eff_rise_ns,eff_fall_ns"
    set pr -1e9; set pf -1e9; set bad 0; set ff_list {}
    for {set k 1} {$k <= $taps} {incr k} {
        set net "u_time.u_line$l.tap\[$k\]"
        lassign [arr "u_time.u_line$l.g\[[expr {$k - 1}]\].u_dly2/X"] r f
        #a falling edge can be reported from the clock's fall, 500 ns on
        if {$f > 250.0} { set f [expr {$f - 500.0}] }
        set ff [snap_ff $net]
        lappend ff_list $ff
        lassign [arr "$ff/CLK"] c -
        set er [expr {$r - $c}]; set ef [expr {$f - $c}]
        puts $fh [format "%d,%.4f,%.4f,%.4f,%.4f,%.4f" $k $r $f $c $er $ef]
        if {$er <= $pr || $ef <= $pf} { incr bad }
        set pr $er; set pf $ef
    }
    close $fh
    puts [format "line %d: %d taps, last rise %.3f ns fall %.3f ns, %d out of order as the flops see them" \
        $l $taps $r $f $bad]
    #snap flops into the encoder, at the system clock
    set worst ""
    foreach pe [find_timing_paths -from [get_cells $ff_list] -path_delay max -group_path_count 1 -endpoint_path_count 1] {
        set worst [format %.3f [expr {[get_property $pe slack] / 1000.0}]]
    }
    puts [format "line %d: worst snap to encoder slack %s ns (t_res, settling left after setup)" $l $worst]
}
