; afsk demodulator without an adc. a comparator squares the audio and the
; stamp unit times both edges of it on PIN to the clock. at each crossing
; the last two half cycles make a full one: longer than the split the host
; pushes (stamp units) is mark, shorter is space, and the tone goes out on
; the set pin as a level, mark high, for ax25_rx on another engine. a full
; cycle has the edge noise of a half one and twice the gap between tones.
; bell 202 at 1200 baud: cycles of 50000 and 27273 clocks at 60 mhz, split
; 0.67 of a bit. 9 clocks a crossing, 10 on space
.define PIN 0
.program afsk_demod
    pull block              ; the split stays in osr
    set stsel, PIN
    set edge, 3
    wait stamp
    mov y, stamp            ; y: the last crossing
.wrap_target
cross:
    wait stamp
    mov x, stamp
    sub x, y                ; x: this half cycle
    add y, x                ; y: this crossing
    add isr, x              ; isr: the last one, now the full cycle
    sub isr, osr
    mov isr, x
    jmp f, space            ; under the split
    set pins, 1
.wrap
space:
    set pins, 0
    jmp cross
