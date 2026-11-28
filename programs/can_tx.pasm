; can transmit, one nco tick a bit. host: the number of bits - 1 from sof to
; the end of the data, then those bits msb first in 32 bit words. the line
; code unit adds the crc and the stuff bits. answers with the ack slot, 0
; when someone acked
.program can_tx
.wrap_target
    set x, 0
    lc load reset           ; crc from 0, bus idle recessive
    pull block
    mov x, osr
    pull block
    set y, 1
bit:
    pull ifempty
    wait tick
    out pins, 1
    jmp f, stuff
next:
    jmp x--, bit
    jmp !y, tail
    lc read                 ; then the crc, stuffed too
    mov osr, x
    set x, 14
    set y, 0
    jmp bit
stuff:
    wait tick
    stuff
    jmp next
tail:
    wait tick
    set pins, 1             ; crc delimiter, recessive from here on
    wait tick
    sync half               ; middle of the ack slot
    wait tick
    in pins, 1
    push
    set x, 9                ; eof and intermission
eof:
    wait tick
    jmp x--, eof
.wrap
