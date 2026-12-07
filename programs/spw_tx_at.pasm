; spw_tx from a deadline, so two engines can send the same characters a set
; number of clocks apart: the host pushes the start first, tb as 24.8 in
; whole clocks, then words as for spw_tx. the nco starts over at the start,
; so every bit after it is the same clocks on. configured as spw_tx
.program spw_tx_at
    set x, 46               ; a null, 0 1 1 1 0 1 0 0, then the stop bit
    in x, 6
    set x, 4
    in x, 3
    in null, 23
    pull block
    mov t, osr
    wait time
    sync
word:
    mov x, isr
    pull noblock            ; the null if the fifo is empty
.wrap_target
pair:
    wait tick
    out pins, 1             ; d, s not d
    out y, 1
    mov x, osr              ; the stop bit and what is left
    jmp x--, odd            ; 0 after the last pair
odd:
    wait tick
    mov pins, sub y         ; d and s both y
    jmp !x, word
.wrap
