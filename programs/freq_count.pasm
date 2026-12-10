; reciprocal frequency counter on tdc channel 1. stamps a rising edge, counts
; N more on the pin (in_base, the same pin channel 1 times) and stamps the
; last, re-arming the stamp unit each cycle so it holds the last edge. host:
; N - 1, answers: the two stamps. the frequency is N cycles over their
; difference, to a tap over the gate (140 ps typ over 1 ms is 0.14 ppm). the pin
; has to stay at least 3 clocks each side, under 10 mhz at 60 mhz
; after each accepted rising edge the pin is ignored for a holdoff of
; 2 + 2 * HOLD clocks, to ride out comparator chatter right after the edge.
; HOLD 14 is 30 clocks, half a 1 mhz period at 60 mhz. the re-arm runs at
; once, before the true stamp lands 4 clocks on, so the stamp still holds
; the true nth edge, not a chatter edge. freq_count_hold is the same code
; with HOLD 14 for noisy inputs
.program freq_count
    .define HOLD 0
    pull block
    mov y, osr              ; N - 1
    set edge, 1
.wrap_target
    set stsel, 33
    wait stamp
    mov isr, stamp
    push [HOLD]             ; the first edge, then holdoff
    mov x, y [HOLD]
cycle:
    wait 0 pin 0
    wait 1 pin 0
    set stsel, 33 [HOLD]    ; let go of the stamp, keep the next, then holdoff
    jmp x--, cycle [HOLD]
    wait stamp
    mov isr, stamp
    push                    ; the nth
.wrap
