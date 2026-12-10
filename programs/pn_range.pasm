; deep-space pn-code ranging transmitter on engine 0 using the hardware
; line-code lfsr and uo[2]'s dtc with auto on (0x802f bit 10, units a clock
; in 0x802e). host pushes:
;   1) chip period in 24.8 clocks (>= 7 clocks, e.g. 15.37 = 3.90 mchip/s)
;   2) nonzero lfsr seed (e.g. 1)
; reports the first chip deadline T_0 (24.8 clocks) back on rx fifo for range
; referencing, then streams the maximal-length pn sequence continuously with
; zero host fifo traffic. configured with out_base 4, out_count 1,
; out_right True, in_base 5 (unused uo[3] held low), lc_in True,
; lc_out False, lc_msb False, lc_poly 0x60 (x^7 + x + 1, 127-chip m-sequence)
.program pn_range
    pull block              ; chip period in 24.8 clocks
    mov y, osr
    pull block              ; nonzero lfsr seed
    mov x, osr
    lc load reset           ; load seed into hardware crc/lfsr register
    mov isr, tb             ; capture origin timebase (24.8)
    add isr, y              ; first chip deadline T_0
    mov t, isr              ; arm T_0
    push                    ; report T_0 to host for range reference
.wrap_target
chip:
    lc read                 ; x = current lfsr state
    mov osr, x              ; lsb of osr is the next pn chip
    wait time               ; wait until tb >= t
    out pins, 1             ; drive uo[2] at t's fraction via dtc_auto
    in pins, 1              ; step hardware galois lfsr (uo[3] low -> b=0)
    add t, y                ; advance deadline by chip period (24.8)
.wrap
.loop_cycles chip 6
