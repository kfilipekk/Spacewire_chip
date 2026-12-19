; hdmi cec initiator on one open drain pin (uio pin 10 in the tests).
; config: out_base=10 set_base=10 in_base=10 out_count=1 set_count=1,
; out_right=0 in_right=0 pair=1 (38 words), nco one tick each 0.1 ms
; (nco_inc 715827 at 60 mhz, 6000 clocks a tick).
; host pushes one word per block: bit 31 start bit before the block,
; bits 30:23 the 8 data bits msb first, bit 22 the eom bit (1 last
; block, 0 more blocks). a word comes back per block: bit 0 the ack line
; (0 acked, 1 not acked).
.program cec
main:
    pull block
    out x, 1
    jmp !x, send
    set pins, 0
    set y, 36
s1:
    wait tick
    jmp y--, s1
    set pins, 1
    set y, 7
s2:
    wait tick
    jmp y--, s2
send:
    set y, 8
data:
    out x, 1
    set pins, 0
    jmp !x, b0
    set x, 5
l1:
    wait tick
    jmp x--, l1
    set pins, 1
    set x, 17
    jmp hi
b0:
    set x, 14
l0:
    wait tick
    jmp x--, l0
    set pins, 1
    set x, 8
hi:
    wait tick
    jmp x--, hi
    jmp y--, data
    set x, 10
ack1:
    wait tick
    jmp x--, ack1
    in pins, 1
    set x, 12
ack2:
    wait tick
    jmp x--, ack2
    push
    jmp main
