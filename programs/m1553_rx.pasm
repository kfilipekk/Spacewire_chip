; mil-std-1553b receive from a transceiver's two outputs: in_base on RXA,
; high while the bus is positive, and the pin after it while negative, both
; low when idle. one nco tick a half bit. the first half of the sync gives
; its type, the edge in its middle restarts the nco so the ticks land mid
; half bit. pushes bit 17 set for a parity error, bit 16 set for a
; command/status sync, bits 15:0 the data. a word the host has not made
; room for is dropped. config: in_right off, lc_in, lc_poly 1, the parity
; check is a crc of x + 1
.define RXA 10
.program m1553_rx
    set stsel, RXA
.wrap_target
top:
    mov osr, pins
    out x, 2                ; 1 command/status sync, 2 data, 0 idle
    jmp !x, top
    lc load                 ; parity from 1 or 2, either ends 0 for a good word
    set edge, 3             ; forget edges so far
    wait stamp              ; the middle of the sync
    sync half
    in x, 1
    set y, 2
sync:
    wait tick
    jmp y--, sync           ; the rest of the sync
    set y, 15
bit:
    wait tick
    in pins, 1              ; the first half is the bit
    wait tick
    jmp y--, bit
    mov y, isr
    wait tick
    in pins, 1              ; the parity bit, through the check
    lc read
    mov isr, x
    in y, 17
    push noblock
    wait tick
    wait tick               ; into the next sync, or idle
.wrap
