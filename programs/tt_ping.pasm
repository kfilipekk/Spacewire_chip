; time transfer master and cable meter. the host pushes when to send, in
; clocks from now as 24.8, at least 3 whole. the engine puts a rising edge
; out at that deadline and stamps the next rising edge back on tdc channel
; 1. answers: the deadline, then the stamp. the edge is on the pad 2 clocks
; after the deadline: wait time passes on the clock tb reaches it, set runs
; on the next and the pin changes on the edge after
.program tt_ping
    set edge, 1
.wrap_target
    pull block
    mov x, tb
    add x, osr
    mov t, x
    set stsel, 33           ; armed before the edge can come back
    wait time
    set pins, 1
    mov isr, x
    push                    ; sent
    wait stamp
    mov isr, stamp
    push                    ; back
    set pins, 0
.wrap
