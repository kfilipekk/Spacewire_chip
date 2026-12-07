; can receive on a paired engine. destuffs and checks the crc on the way,
; pushes the bits from sof to the end of the crc in 32 bit words, then the
; crc remainder (0 when good), and acks a good one. one nco tick a bit, the loop
; follows falling edges on the bus. the dlc takes 11 clocks to work out and
; the ack lands a few clocks late, so a bit wants 20 clocks (1 mbit/s is 60).
; HDR is the bits from sof to the dlc less one: 18 for an 11 bit identifier,
; 38 for a 29 bit one, a host setting
.define BUS 10
.define HDR 18
.program can_rx
.side_set 1 opt
    set stsel, BUS
    set edge, 2
.wrap_target
top:
    set x, 0
    lc load reset
    wait 1 pin 0            ; a later ack can hold the bus past ours
    wait 0 pin 0            ; start of frame
    sync half               ; ticks mid bit from here
    set y, 2
    set x, HDR              ; sof to dlc
bit:
    wait tick
    in pins, 1
    push iffull
    jmp f, unstuff
next:
    jmp x--, bit
    jmp y--, phase
    lc read                 ; remainder, 0 for a good frame
    wait tick               ; middle of the crc delimiter
    sync half               ; next tick on the bit edge
    wait tick
    jmp !x, ack
    jmp done
ack:
    nop             side 0  ; ack a good frame, before the host has to keep up
done:
    wait tick
    nop             side 1
    push                    ; the last bits
    mov isr, x
    push
.wrap
phase:
    jmp !y, crc
    mov osr, isr
    out x, 4                ; dlc
    jmp !x, crc
    add x, x
    add x, x
    add x, x
    jmp x--, data           ; eight bits a byte, less one
data:
    jmp bit
crc:
    set y, 0
    set x, 14
    jmp bit
unstuff:
    wait tick
    stuff in
    jmp next
