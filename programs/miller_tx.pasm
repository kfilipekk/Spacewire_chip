; miller (delay) modulation transmit, lsb first, one nco tick per half bit.
; pins: out_base (output, out_count 1, starts low matching isr = 0).
; config: nco_inc = round((1 << 32) * 2 * baud / 60e6), half_bit >= 8 clocks
; (up to 3.75 mbaud at 60 mhz); out_right true, pull_thresh 32 (defaults).
; host words: bit count (nbits >= 1), then data words packed 32 bits each,
; lsb first. each frame sends start 0 (edge), nbits data bits, stop 0, and
; 3 idle bit cells for sigrok miller (edge=either).
.program miller_tx
.wrap_target
    pull block              ; bit count (nbits >= 1)
    mov x, osr
    pull block              ; first data word
    mov isr, ~isr           ; toggle level for start 0
    wait tick               ; start 0 boundary (edge)
    mov pins, isr
    set f, 1                ; prev bit was 0
    wait tick               ; start 0 middle
bit:
    jmp !x, zero            ; all data bits sent, emit stop 0
    pull ifempty
    out y, 1
    jmp !y, zero
    set f, 0                ; bit 1: no boundary edge, prev = 1
one_b:
    wait tick               ; 1 boundary
    mov isr, ~isr
one_m:
    wait tick               ; 1 middle (edge)
    mov pins, isr
    jmp x--, bit
zero:
    jmp f, zero_edge        ; prev was 0 too (clears f)
zero_b:
    wait tick               ; 0 after 1 boundary
    jmp mid0
zero_edge:
    mov isr, ~isr
zero_e:
    wait tick               ; 0 after 0 boundary (edge)
    mov pins, isr
mid0:
    set f, 1                ; prev bit was 0
mid0_w:
    wait tick               ; 0 middle
    jmp x--, bit            ; x == 0 finishes stop 0 and falls through
    set x, 5                ; 3 idle bit cells (6 half bit ticks)
idle:
    wait tick
    jmp x--, idle
.wrap
.expect_cycles one_b one_m 2
.expect_cycles zero_b mid0_w 3
.expect_cycles zero_e mid0_w 3
.expect_cycles bit one_b 5
.expect_cycles zero zero_b 1
.expect_cycles zero zero_e 2
.max_loop idle 2
