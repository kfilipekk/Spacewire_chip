; spacewire data to strobe skew, by the tdc. the host puts channel 1 on
; data and channel 2 on strobe. stamps a data edge, then the next strobe
; edge, and pushes the time between in 1/256 of a clock: a whole number of
; bits plus the skew, strobe late is positive. the host takes the bits off,
; or fits the bit period and the skew to a run, and a tap is about 140 ps typ.
; push blocks, so the host samples edges as fast as it reads
.program ds_skew
    set edge, 3
.wrap_target
    set stsel, 33           ; data, either way
    wait stamp
    mov x, stamp
    set stsel, 34           ; the next strobe edge
    wait stamp
    mov y, stamp
    sub y, x
    mov isr, y
    push
.wrap
