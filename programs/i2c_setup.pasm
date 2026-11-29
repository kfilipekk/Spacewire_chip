; i2c data setup time, measured by the tdc: from each sda change to the scl
; rise after it. the host puts channel 1 on sda and channel 2 on scl, and
; gets each setup time in 1/256 of a clock. at 60 mhz the scl rise has to
; come at least 6 clocks after the sda change, 100 ns, the fast mode minimum
.program i2c_setup
.wrap_target
    set edge, 3
    set stsel, 33           ; sda, either way
    wait stamp
    mov x, stamp
    set edge, 1
    set stsel, 34           ; the next scl rise
    wait stamp
    mov y, stamp
    sub y, x
    mov isr, y
    push
.wrap
