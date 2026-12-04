; spacewire transmit for the link layer, with spw_link. as spw_tx: data on
; out_base, strobe after it, lc_out and lc_diff, nco 6 clocks a bit, a host
; word whole characters lsb first with a stop bit, the first word a null.
; jmp_pin is spw_link's attn. while it is low words go out as they come,
; nulls between; while high each word boundary looks at off (pin 7): set,
; d and s low and what the host left dropped until attn falls; clear, one
; fct a connect (irq 6 remembers it), then nulls. that look costs two bit
; times on the last bit of the word before
.program spw_ltx
    pull block              ; a null and its stop bit
    mov isr, osr
off:
    set to, 0
    mov pins, zero
    irq clear 6
drain:
    pull noblock
    jmp pin, drain
word:
    mov x, isr
    jmp pin, slow
    pull noblock            ; the null if the fifo is empty
.wrap_target
pair:
    wait tick
    out pins, 1             ; d, s not d
    out y, 1
    mov x, osr
    jmp x--, odd
odd:
    wait tick
    mov pins, sub y         ; d and s both y
    jmp !x, word
.wrap
slow:
    set to, 1
    mov osr, x              ; a null
    wait 0 gpio 7           ; off: f
    jmp f, off
    wait 0 irq 6            ; the fct gone already: f
    jmp f, done
    out null, 4             ; the fct of the null
    irq set 6
done:
    set to, 0
    jmp pair
