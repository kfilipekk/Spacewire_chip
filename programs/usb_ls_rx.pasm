; low speed usb receive on d- (in_base) and d+ (the pin after). waits for a
; packet, follows its edges, undoes nrzi and the stuff bits and pushes each
; byte as it comes in bits 31:24, sync first, then all ones at the end of
; packet. one nco tick a bit, the loop on d- with pll_p 0. DM is d- for the
; loop's edges
.define DM 10
.program usb_ls_rx
    set stsel, DM
    set edge, 3
.wrap_target
    lc reset                ; idle j
    wait 0 pin 0            ; d- falls, the sync's first k
    set y, 7
bit:
    wait tick
    mov osr, pins
    out x, 2                ; d- and d+
    jmp !x, eop             ; both low, se0
    in pins, 1
    jmp f, unstuff
next:
    jmp y--, bit
    push
    set y, 7
    jmp bit
unstuff:
    wait tick
    stuff in
    jmp next
eop:
    mov isr, ~zero
    push
    wait 1 pin 0            ; back to j
.wrap
