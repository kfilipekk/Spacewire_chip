; ws2812 leds, one word per led from the host, grb in bits 31:8. three nco
; ticks a bit (tick = 1.25 us / 3): high for one tick is a 0, two a 1
.program ws2812
.side_set 1 opt
.wrap_target
top:
    pull ifempty    side 0  ; a new led every 24 bits, low while waiting
    out x, 1
    wait tick
    nop             side 1  ; every bit starts high
    wait tick
    jmp !x, zero
    wait tick               ; a 1 stays high for a second tick
.wrap
zero:
    nop             side 0
    wait tick
    jmp top
