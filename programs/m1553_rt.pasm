; mil-std-1553b remote terminal on a paired engine, no host in the response.
; receive as m1553_rx: RXA on in_base, RXB the pin after, one nco tick a half
; bit, resynced on each sync's middle. every word goes to the host as it
; comes, bit 18 a data sync, bit 17 a command/status sync, 16:1 the word,
; 0 its parity. a command with good parity and this rt's address is
; answered on chip: receive (t/r 0) takes the count of data words then sends
; the status, transmit sends the status then the count of words, 0 is 32.
; bad parity, another address, broadcast (31, no status) or a short message
; get nothing.
; transmit as m1553_tx on out_base and the pin after. the host keeps one
; status staged: bits 31:18 the gap in half bits, 17 set for the sync, 16:1
; the word, 0 odd parity. the status mid sync lands 1.86 + gap / 2 us after
; the last word's parity mid bit, 0.11 of it the pipeline. transmit data
; follow as 17:0 with bit 17 clear, pulled as they go. no status staged, no
; answer.
; config: pair, in_right off, out_right off, set_count 2, lc_in, lc_out,
; lc_diff, lc_poly 1, the parity a crc of x + 1. RT is 32 plus the address
.define RT 37
.program m1553_rt
.wrap_target
next:
    wait tick
    wait tick               ; into the next sync, or idle
top:
    in pins, 2              ; 1 command/status sync, 2 data, 0 idle
    mov x, isr
    jmp !x, top
    lc load                 ; parity from 1 or 2, a good word ends 0
    set x, 16
    set edge, 3             ; forget edges so far
    wait stamp              ; the middle of the sync
    sync half
    wait tick
    wait tick               ; the rest of the sync
bit:
    wait tick
    wait tick
    in pins, 1              ; the first half is the bit, 16 and parity
    jmp x--, bit
done:
    lc read
    mov osr, isr
    push noblock
    jmp x--, drop           ; a parity error
    out x, 14
    jmp x--, data
    out x, 6                ; the sync and the address
    set y, RT
    jmp x!=y, drop          ; another rt, or broadcast
    out x, 1                ; t/r
    out null, 5             ; subaddress
    out y, 5                ; word count
    jmp !y, w32
tr:
    jmp !x, next            ; receive: count the data words
respond:
    pull noblock
    out x, 14               ; the gap
    jmp !x, drop            ; nothing staged
gap:
    wait tick
    jmp x--, gap
sync:
    out pins, 1             ; 1.5 bits high for a status sync, low for data
    wait tick
    wait tick
    wait tick
    set x, 16
    stuff                   ; then 1.5 bits the other way
    wait tick
    wait tick
txbit:
    wait tick
    out pins, 1             ; a 1 is high then low, a 0 low then high
    wait tick
    stuff
    jmp x--, txbit
    jmp y--, more
    wait tick
    set pins, 0             ; idle, both lines low
drop:
    set y, 0
data:
    jmp !y, next            ; not for this rt
    jmp y--, last
last:
    jmp !y, respond
.wrap
w32:
    set y, 32
    jmp tr
more:
    pull block
    out x, 14
    jmp gap
.max_loop top 3
.max_loop bit 4
.max_loop txbit 5
.expect_cycles done respond 8 16
.expect_cycles respond gap 3
.expect_cycles sync txbit 8
.expect_cycles more gap 3
