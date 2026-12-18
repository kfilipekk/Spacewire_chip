; low speed usb device receive on d- (in_base) and d+ (the pin after), the
; usb_ls_rx loop with the device's decisions in it. host: lc_in, nrzi,
; stuffing after six ones, the nco a tick a bit with the loop on (pll_p 0),
; jmp_pin 19 with pin 19 set to d- xor d+ (low only in se0), push_thresh 24.
; words come in 24 bits at a time in bits 31:8, the first bit lowest, and
; at the end of packet one word with what is left top aligned and the bits
; in the packet less 15 in bits 8:0, odd for whole bytes, up to 65 of
; them. after a pid of in, data0 or data1 it raises irq 0, which starts the
; transmitter. fjoin_rx gives the host four words of slack. DM is d- for
; the loop's edges
.define DM 10
.program usb_ls_dev_rx
    set stsel, DM
    set edge, 3
.wrap_target
    lc reset                ; idle j
    wait 0 pin 0            ; d- falls, the sync's first k
    set y, 15               ; bits to the end of the pid, less one
bit:
    wait tick
    jmp pin, ok             ; j or k
    mov isr, sub y          ; se0: what is left, and the bits less 15
    push
    set f, 0                ; the borrow
    wait 1 pin 0            ; back to j
.wrap
ok:
    in pins, 1
    jmp f, unstuff
next:
    jmp y--, more
    mov osr, isr            ; the pid is in, in bits 31:24
    out null, 24
    out x, 4
    set y, 9                ; in
    jmp x!=y, notin
    jmp hit
notin:
    mov osr, x
    out x, 2
    set y, 3                ; data0, data1, data2, mdata
    jmp x!=y, done
hit:
    irq 0
done:
    mov y, ~zero            ; the count goes on from 16 bits
more:
    push iffull
    jmp bit
unstuff:
    wait tick
    stuff in
    jmp next
