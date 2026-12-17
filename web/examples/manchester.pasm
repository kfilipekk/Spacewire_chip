; manchester, ieee 802.3: a 0 is high then low, a 1 low then high, so every
; bit has an edge in its middle. not one of the chip's programs: written for
; the playground in eight instructions. bytes from the tx fifo, lsb first, one nco
; tick a half bit, on out_base
.program manchester
.wrap_target
    pull block
    set x, 7
bit:
    out y, 1
    wait tick
    mov pins, ~y            ; first half, not the bit
    wait tick
    mov pins, y             ; second half, the bit
    jmp x--, bit
.wrap
