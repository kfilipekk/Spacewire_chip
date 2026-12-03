; interferometer phase between two antennas, by the tdc. one lo takes both
; to the same if, and comparators square them onto tdc channels 1 and 2.
; stamps an antenna a rise, then the next antenna b rise, and pushes the
; time between in 1/256 of a clock, with the two stamps' low bytes for the
; host's per tap table: time << 16 | b << 8 | a. the host takes it round the
; if period, so offsets either side of a whole period average as phasors.
; the time has to fit 16 bits, an if over 250 khz, and the pins have to
; stay 3 clocks each side, under 10 mhz. push blocks, so the host samples
; as fast as it reads
.program aoa_phase
    set edge, 1
.wrap_target
    set stsel, 33           ; antenna a
    wait stamp
    mov x, stamp
    set stsel, 34           ; the next rise on antenna b
    wait stamp
    mov y, stamp
    in x, 8
    in y, 8
    sub y, x
    in y, 16
    push
.wrap
