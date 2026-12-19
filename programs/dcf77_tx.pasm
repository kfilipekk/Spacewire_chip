; dcf77 time code transmit on pin 4 (uo[2]), high pulses. one nco tick is 20
; ms: 50 ticks a second, so 5 ticks high is a 0 bit, 10 a 1 bit, and no
; pulse in second 59. host: side_base 4, side_n 1, side_opt 1, out_right 1,
; pull_thresh 32, nco_inc = round(2^32 * 50 / f_clk) (3579 at 60 mhz).
; host pushes two words a minute: bits 0..31, then bits 32..58, where bit k
; is dcf77 second k. bit 0 is the start of minute, bit 20 is 1, bits 21..58
; carry minute, hour, day, weekday, month, year bcd with even parity bits
; p1, p2 and p3. the program loops every 60 seconds.
.program dcf77_tx
.side_set 1 opt
.wrap_target
top:
    pull block
    set y, 58
bit:
    wait tick
    out x, 1        side 1
    jmp !x, zero
one:
    set x, 9
onew:
    wait tick
    jmp x--, onew
    nop             side 0
    set x, 38
    jmp rest
zero:
    set x, 4
zerow:
    wait tick
    jmp x--, zerow
    nop             side 0
    set x, 43
rest:
    wait tick
    jmp x--, rest
    pull ifempty
    jmp y--, bit
    set x, 49
gap:
    wait tick
    jmp x--, gap
.wrap
