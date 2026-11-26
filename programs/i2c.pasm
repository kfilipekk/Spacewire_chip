; i2c controller on two open drain pins, sda the out/set/in base and scl the
; side set. a word from the host: bit 0 start, bit 1 stop, then nine bits in
; the order they go out, eight data and the ack slot. 1 releases the line,
; so reads send ones and the device's bits come back. the nine bits seen on
; sda go to the rx fifo, the ack in bit 0
.program i2c
.side_set 1
idle:
    pull block          side 1      ; bus idle, both lines up
    jmp go              side 1
more:
    pull block          side 0      ; mid transfer, scl held low
go:
    out x, 1            side 0
    jmp !x, nostart     side 0
    set pins, 1         side 0 [7]  ; (repeated) start: sda up,
    nop                 side 1 [7]  ; scl up,
    set pins, 0         side 1 [7]  ; sda falls while scl is high
nostart:
    out y, 1            side 0
    set x, 8            side 0 [3]
bit:
    out pins, 1         side 0 [7]  ; sda moves while scl is low
    in pins, 1          side 1 [7]  ; scl high, sample sda
    jmp x--, bit        side 1
    push block          side 0 [3]
    jmp !y, more        side 0
    set pins, 0         side 0 [7]  ; stop: sda low, scl up, sda up,
    nop                 side 1 [7]  ; then back to idle by the wrap
    set pins, 1         side 1 [7]
