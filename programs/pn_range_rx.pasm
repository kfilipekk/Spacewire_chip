; deep-space pn-code ranging receiver on tdc channel 1 (stsel 33, both edges).
; stamps every rising and falling return edge of the pn sequence and pushes
; the 24.8-clock timestamp to the rx fifo for host cross-correlation
.program pn_range_rx
    set stsel, 33           ; tdc channel 1
    set edge, 3             ; both rising and falling edges
.wrap_target
edge:
    wait stamp
    mov isr, stamp
    push noblock
.wrap
.loop_cycles edge 3
