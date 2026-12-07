; a pulse per second out of uo[2] on a deadline, its edge timed back. the
; host pushes the deadline, tb as 24.8 in whole clocks, and puts tdc channel
; 2 on the dtc's output (29). the pin rises at the deadline, through the dtc
; at the code the host set, on the pad 3 clocks later as in tt_ping, and
; falls once its stamp is pushed. answers: the stamp
.program pps_out
    set edge, 1
.wrap_target
    pull block
    mov t, osr
    set stsel, 34
    wait time
    set pins, 1
    wait stamp
    mov isr, stamp
    push
    set pins, 0
.wrap
