; 1-wire controller on one open drain pin, side set and out both on it.
; host words: bit 0 set is a reset, bits 15:1 the low time and bits 30:16
; the presence sample time in clocks, the answer's bit 31 is 0 if a device
; is there. bit 0 clear sends bits 8:1 lsb first, reading at the same time
; (send ff to read), the answer is in bits 31:24. nco ticks every 3 us.
; the long waits are timeouts on irq 7, which nothing should set
.program onewire
.side_set 1 opt
.wrap_target
top:
    pull block
    out x, 1
    jmp !x, byte
    out y, 15
    out x, 15
    mov to, y       side 0  ; reset low
    wait 1 irq 7
    mov to, x       side 1  ; let go, wait for the presence pulse
    wait 1 irq 7
    in pins, 1
    mov to, y               ; and the rest of the reset
    wait 1 irq 7
    set to, 0
    push
    jmp top
byte:
    set x, 7
bit:
    wait tick       side 1  ; recovery, and each slot starts on a tick
    nop             side 0
    wait tick               ; 3 us low
    out pins, 1             ; a 1 lets go, a 0 holds the line
    set y, 2
w1:
    wait tick
    jmp y--, w1
    in pins, 1              ; 12 us in, a device holds the line for a 0
    set y, 15
w2:
    wait tick
    jmp y--, w2             ; to 60 us
    jmp x--, bit
    push            side 1
.wrap
