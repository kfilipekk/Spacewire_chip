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

set pfx ""
if {[llength [get_pins -quiet "u_core.u_time.u_line0.g\[0\].u_dly/A"]]} {
    set pfx "u_core."
}
for {set l 0} {$l < 3} {incr l} {
    create_clock -name t$l -period 1000000 [get_pins "${pfx}u_time.u_line$l.g\[0\].u_dly/A"]
}
for {set l 0} {$l < 3} {incr l} {
    set fh [open "$env(OUT)_line$l.csv" w]
    puts $fh "tap,rise_ns,fall_ns,clk_ns,eff_rise_ns,eff_fall_ns"
    set pr -1e9; set pf -1e9; set bad 0; set ff_list {}
    for {set k 1} {$k <= $taps} {incr k} {
        set net "${pfx}u_time.u_line$l.tap\[$k\]"
        lassign [arr "${pfx}u_time.u_line$l.g\[[expr {$k - 1}]\].u_dly2/X"] r f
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
    if {$l == 1} { set l1_r $r; set l1_f $f }
    #snap flops into the encoder, at the system clock
    set worst ""
    foreach pe [find_timing_paths -from [get_cells $ff_list] -path_delay max -group_path_count 1 -endpoint_path_count 1] {
        set worst [format %.3f [expr {[get_property $pe slack] / 1000.0}]]
    }
    puts [format "line %d: worst snap to encoder slack %s ns (t_res, settling left after setup)" $l $worst]
}
#the dtc, if there is one: each stage's delay is its chain, the arrival at
#its mux's delayed input less the bypass input, for a rise and a fall
if {[llength [get_pins -quiet "${pfx}u_time.u_dtc.g\[0\].u_dmux/A0"]]} {
    create_clock -name td -period 1000000 [get_pins "${pfx}u_time.u_dtc.lead\[0\].u_dinv/A"]
    set fh [open "$env(OUT)_dtc.csv" w]
    puts $fh "stage,units,rise_ns,fall_ns,unit_rise_ps,unit_fall_ps"
    for {set k 0} {$k < 8} {incr k} {
        lassign [arr "${pfx}u_time.u_dtc.g\[$k\].u_dmux/A0"] r0 f0
        lassign [arr "${pfx}u_time.u_dtc.g\[$k\].u_dmux/A1"] r1 f1
        foreach v {f0 f1} { if {[set $v] > 250.0} { set $v [expr {[set $v] - 500.0}] } }
        set dr [expr {$r1 - $r0}]; set df [expr {$f1 - $f0}]; set u [expr {1 << $k}]
        puts $fh [format "%d,%d,%.4f,%.4f,%.1f,%.1f" $k $u $dr $df [expr {$dr * 1000 / $u}] [expr {$df * 1000 / $u}]]
        puts [format "dtc stage %d: %3d units, rise %.3f ns fall %.3f ns, %.1f/%.1f ps a unit" $k $u $dr $df [expr {$dr * 1000 / $u}] [expr {$df * 1000 / $u}]]
    }
    close $fh
}
#4-bit symmetric vernier trimmers (ch2 phase trim + uo[3] fine skew trim)
proc audit_vernier {inst tag out_csv l1_mean} {
    if {![llength [get_pins -quiet "${inst}.g\[0\].u_vmux/A0"]]} { return }
    set drv ""
    foreach p [get_pins -of_objects [get_nets -of_objects [get_pins "${inst}.g\[0\].u_vmux/A0"]]] {
        if {[get_property $p direction] eq "output"} { set drv [get_full_name $p]; break }
    }
    if {$drv eq ""} { return }
    create_clock -name "tv_$tag" -period 1000000 -add [get_pins $drv]
    set fh [open $out_csv w]
    puts $fh "stage,units,rise_ns,fall_ns,unit_rise_ps,unit_fall_ps"
    set tot_r 0.0; set tot_f 0.0
    for {set k 0} {$k < 4} {incr k} {
        lassign [arr "${inst}.g\[$k\].u_vmux/A0"] r0 f0
        lassign [arr "${inst}.g\[$k\].u_vmux/A1"] r1 f1
        foreach v {f0 f1} { if {[set $v] > 250.0} { set $v [expr {[set $v] - 500.0}] } }
        set dr [expr {$r1 - $r0}]; set df [expr {$f1 - $f0}]; set u [expr {1 << $k}]
        set tot_r [expr {$tot_r + $dr}]; set tot_f [expr {$tot_f + $df}]
        puts $fh [format "%d,%d,%.4f,%.4f,%.1f,%.1f" $k $u $dr $df [expr {$dr * 1000 / $u}] [expr {$df * 1000 / $u}]]
        puts [format "%s stage %d: %2d units, rise %.3f ns fall %.3f ns, %.1f/%.1f ps a unit" $tag $k $u $dr $df [expr {$dr * 1000 / $u}] [expr {$df * 1000 / $u}]]
    }
    close $fh
    puts [format "%s total (15 units): rise %.3f ns fall %.3f ns (mean %.1f ps/unit, ratio %.3f of tap)" \
        $tag $tot_r $tot_f [expr {($tot_r + $tot_f) * 500.0 / 15.0}] [expr {($tot_r + $tot_f) * 500.0 / 15.0 / $l1_mean}]]
    delete_clock [get_clocks "tv_$tag"]
}
set l1_mean [expr {($l1_r + $l1_f) * 500.0 / $taps}]
delete_clock [get_clocks {td t0 t1 t2}]
audit_vernier "${pfx}u_time.u_vtrim" "vtrim_ch2" "$env(OUT)_vtrim.csv" $l1_mean
audit_vernier "${pfx}u_uo3_trim" "vtrim_uo3" "$env(OUT)_uo3_trim.csv" $l1_mean
#total ch2 minus ch1 interleaved launch offset at ch2_trim=0 (bypass) from shared ch1 mux
set vt_in "${pfx}u_time.u_vtrim.g\[0\].u_vmux/A0"
if {[llength [get_pins -quiet $vt_in]]} {
    set drv ""
    foreach p [get_pins -of_objects [get_nets -of_objects [get_pins $vt_in]]] {
        if {[get_property $p direction] eq "output"} { set drv [get_full_name $p]; break }
    }
    if {$drv ne ""} {
        set_case_analysis 0 [get_pins -quiet "${pfx}u_time.u_vtrim.g\[*\].u_vmux/S"]
        create_clock -name ti -period 1000000 -add [get_pins $drv]
        lassign [arr "${pfx}u_time.u_line1.g\[0\].u_dly/A"] i1r i1f
        lassign [arr "${pfx}u_time.u_line2.g\[0\].u_dly/A"] i2r i2f
        foreach v {i1f i2f} { if {[set $v] > 250.0} { set $v [expr {[set $v] - 500.0}] } }
        set dr_ps [expr {($i2r - $i1r) * 1000.0}]
        set df_ps [expr {($i2f - $i1f) * 1000.0}]
        puts [format "vtrim_ch2 bypass skew ch2-ch1: rise %.1f ps (%.2f taps) fall %.1f ps (%.2f taps)" \
            $dr_ps [expr {$dr_ps / $l1_mean}] $df_ps [expr {$df_ps / $l1_mean}]]
    }
}
