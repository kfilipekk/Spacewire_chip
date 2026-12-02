; time transfer slave. stamps a rising edge on tdc channel 1 and answers
; with one a fixed time after it sees the stamp: the turnaround, which the
; host pushes first, clocks as 24.8, at least 3 whole. answers: the stamp,
; then the deadline the answer went at, on the pad 2 clocks later as in
; tt_ping
.program tt_echo
    pull block
    mov y, osr              ; turnaround
    set edge, 1
.wrap_target
    set stsel, 33
    wait stamp
    mov isr, stamp
    push                    ; in
    mov x, tb
    add x, y
    mov t, x
    wait time
    set pins, 1 [15]
    mov isr, x
    push                    ; out
    set pins, 0
.wrap
