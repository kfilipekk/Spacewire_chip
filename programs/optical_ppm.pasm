; sub-clock deep-space optical ppm transmit (ccsds 142.0-b style) on uo[2]
; through engine 0's dtc with auto on (0x802f bit 10, units a clock in
; 0x802e). the host pushes the frame period in 24.8 clocks, then 32-bit
; words of packed BITS-bit symbols (lsb first, 8 symbols a word for 16-ppm,
; 16 for 4-ppm). sends one slot-0 sync pulse so the receiver locks frame
; phase, then places each symbol at frame_start + symbol * 2^SHIFT / 256
; clocks. both rise and fall take the same t fraction, so the pulse width
; stays PW+1 clocks (3 clocks, clearing the 2-clock dtc_auto spacing rule).
; configured with set_base 4, in_right False, out_right True
.define BITS 4
.define SHIFT 5
.define PW 2
.program optical_ppm
    pull block              ; frame period in 24.8 clocks
    mov y, osr
    out null, 32            ; mark osr empty for symbol words
    mov x, tb               ; frame clock origin
    add x, y                ; sync pulse one frame ahead
    mov t, x
    wait time
    set pins, 1 [PW]        ; slot-0 sync pulse
    set pins, 0
    add x, y                ; first data frame
.wrap_target
sym:
    pull ifempty block      ; next word of packed symbols
    out isr, BITS           ; symbol 0..(2^BITS-1)
    in null, SHIFT          ; isr = symbol * slot_dt in 24.8 clocks
    mov t, x
    add t, isr              ; pulse deadline
    wait time
pulse:
    set pins, 1 [PW]        ; rise at t's fraction via dtc_auto
fall:
    set pins, 0             ; fall at same fraction, constant width
    add x, y                ; next frame start
.wrap
.expect_cycles pulse fall 3
.max_loop sym 11
