; tmr micro-thruster / adcs minimum-impulse-bit (mib) precision pulse driver
; on uo[2] (pin 4) with dtc_auto (0x802f bit 10, units a clock in 0x802e).
; runs on all three engines in lockstep in tmr mode (0x8018 bit 0 = 1) so any
; single-engine or pin-register upset is masked by the 2-of-3 pad voter with
; zero spurious valve openings or pulse-width glitches.
;
; for each thrust pulse the host pushes two 32-bit words in 24.8 clocks:
;   word 0: T_start, absolute rising-edge deadline (24.8 clocks)
;   word 1: dt, pulse width (>= 3.0 clocks, 50 ns at 60 mhz)
;
; leading and trailing edges each take their own t[7:0] fraction through the
; dtc, giving ~136 ps typical (180 ps sim) pulse-width resolution.
; configured with set_base 4
.program thruster_pwm
    set pins, 0             ; safe idle low (valve closed)
.wrap_target
idle:
    pull block              ; word 0: T_start (24.8 clocks)
    mov t, osr              ; arm leading-edge deadline + dtc_auto fraction
    pull block              ; word 1: dt (24.8 clocks, >= 3.0 clocks)
    mov x, osr
    wait time               ; hold until TB >= T_start
rise:
    set pins, 1             ; valve open at T_start[7:0] via dtc_auto
    add t, x                ; T_end = T_start + dt (after dfq latched T_start)
    wait time               ; hold until TB >= T_end
fall:
    set pins, 0             ; valve close at T_end[7:0] via dtc_auto
.wrap
.expect_cycles rise fall 3
.max_loop idle 9
