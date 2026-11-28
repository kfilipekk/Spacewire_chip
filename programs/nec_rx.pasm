; nec infrared receive from the time stamps of falling edges on an ir
; receiver's output. the host pushes the split between a 0 and a 1 (about
; 1.7 ms) in stamp units, frames come back as 32 bits, first bit at the
; bottom. a gap over two splits is a leader or a repeat, and starts over
.define PIN 0
.program nec_rx
    pull block              ; the split stays in osr
    set stsel, PIN
    set edge, 2
    wait stamp
    mov y, stamp            ; y: the last fall
.wrap_target
edge:
    wait stamp
    mov x, stamp
    sub x, y                ; x: time since the last fall
    add y, x                ; y: this fall
    sub x, osr
    jmp f, zero             ; under the split, a 0
    sub x, osr
    jmp f, one              ; under two, a 1
    mov isr, zero
    jmp edge
one:
    set x, 1
    in x, 1
    push iffull
    jmp edge
zero:
    in null, 1
    push iffull
.wrap
