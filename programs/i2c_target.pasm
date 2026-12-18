; i2c target on two open drain pins side by side, sda then scl: sda is the
; in, out, set and jmp pin, scl the next in pin. the host pushes the 7 bit
; address first, in bits 31:25, then one word a byte the controller will
; read, msb first in bits 31:24, queued ahead since scl is never stretched.
; bytes written to it come back to the host one a word. a start, stop or
; repeated start shows as sda moving while scl is high: the program watches
; for one with a 2 clock timeout on its wait for scl to fall
.program i2c_target
    pull block
    out y, 7                ; the address
    jmp idle
hold:
    wait 0 pin 1            ; scl fell first: no start
    jmp f, watch            ; timed out, scl still high
idle:
    set to, 0
    wait 1 pin 1            ; scl high
    jmp pin, armed          ; sda high too, a start can come
    jmp idle
armed:
    set to, 2
watch:
    jmp pin, hold           ; sda falling while scl is high is a start
start:
    set to, 0
    mov isr, zero
    set x, 6
abit:
    wait 0 pin 1
    wait 1 pin 1
    in pins, 1
    jmp x--, abit
    mov x, isr
    jmp x!=y, idle          ; another device's address
    mov isr, zero
    wait 0 pin 1
    wait 1 pin 1
    in pins, 1              ; read or write
    mov x, isr
    wait 0 pin 1
ack:
    set pins, 0             ; ack, x 0 for a write and 1 for a read
.wrap_target
    wait 1 pin 1
    wait 0 pin 1
    jmp !x, wbyte
rbyte:
    pull block
    set x, 7
rbit:
    out pins, 1             ; sda moves while scl is low
    wait 1 pin 1
    wait 0 pin 1
    jmp x--, rbit
    set pins, 1             ; let go for the controller's ack
    wait 1 pin 1
    jmp pin, idle           ; no ack: the controller has all it wants
    wait 0 pin 1
    jmp rbyte
wbyte:
    set pins, 1             ; let go of the ack
    mov isr, zero
    wait 1 pin 1
    in pins, 1              ; the first bit, or the level before a stop
    set to, 2
    jmp pin, one
zero:
    jmp pin, idle           ; sda rose while scl was high: stop
    wait 0 pin 1
    jmp f, zero
    jmp rest
one:
    jmp pin, one_w
    jmp start               ; sda fell while scl was high: repeated start
one_w:
    wait 0 pin 1
    jmp f, one
rest:
    set to, 0
    set x, 6
wbit:
    wait 1 pin 1
    in pins, 1
    wait 0 pin 1
    jmp x--, wbit
    set pins, 0             ; ack the byte as soon as scl falls
    push noblock
    set x, 0                ; then on to held by the wrap
.wrap
