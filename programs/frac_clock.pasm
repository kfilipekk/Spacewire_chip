; a fractional-n clock on uo[2], edges on a deadline that adds up in 24.8
; clocks. wait time gives the whole clocks and the dtc the rest: with auto
; on (0x802f bit 10, the units a clock in 0x802e) a pin 4 edge engine 0
; makes takes its code from t's fraction. the host pushes the half period,
; 4 clocks or more. each edge lands 4 clocks and the dtc's lead after t,
; to half a unit. configured with set_base 4
.program frac_clock
    pull block
    mov y, osr
    mov t, tb
.wrap_target
loop:
    add t, y
    wait time
    set pins, 1
fall:
    add t, y
    wait time
    set pins, 0
.wrap
.expect_cycles loop fall 3
.expect_cycles fall loop 3
.max_loop loop 6
