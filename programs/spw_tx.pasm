; spacewire transmit, ecss-e-st-50-12c, on data (out_base) and strobe (the
; pin after it), out_count 2, lc_out and lc_diff, one nco tick a bit: 10
; mbit/s is 6 clocks a bit, and it keeps up to 5. the host sends the
; bits data carries, parity worked out, lsb first with a stop bit after the
; last, up to 30 a word. a word holds whole characters, an esc with what
; follows it, the parity worked out as if the link started there, and ends
; on a character with even parity data or code, a null on the end if need
; be, so the nulls sent while the fifo is empty fit between any two words.
; bits 0, 2, 4.. go out through the line code unit's differential pair, d
; and not d, the odd ones as 0 - y onto both, so strobe changes on every
; bit data does not
.program spw_tx
    set x, 46               ; a null, 0 1 1 1 0 1 0 0, then the stop bit
    in x, 6
    set x, 4
    in x, 3
    in null, 23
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
.expect_cycles pair odd 5
.expect_cycles odd pair 3 5
.expect_cycles pair pair 8 10
.max_loop pair 8
