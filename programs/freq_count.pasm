; reciprocal frequency counter on tdc channel 1. stamps a rising edge, counts
; N more on the pin (in_base, the same pin channel 1 times) and stamps the
; last, re-arming the stamp unit each cycle so it holds the last edge. host:
; N - 1, answers: the two stamps. the frequency is N cycles over their
; difference, to a tap over the gate (180 ps over 1 ms is 0.18 ppm). the pin
; has to stay at least 3 clocks each side, under 10 mhz at 60 mhz
.program freq_count
    pull block
    mov y, osr              ; N - 1
    set edge, 1
.wrap_target
    set stsel, 33
    wait stamp
    mov isr, stamp
    push                    ; the first edge
    mov x, y
cycle:
    wait 0 pin 0
    wait 1 pin 0
    set stsel, 33           ; let go of the stamp, keep the next
    jmp x--, cycle
    wait stamp
    mov isr, stamp
    push                    ; the nth
.wrap
