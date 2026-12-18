; a spacewire time code on a deadline, to the clock, on the d and s pins
; programs/spw_tx_yield.pasm sends data on. config: out_base d, out_count
; 2, lc_out and lc_diff, set_base the tick (spw_tx_yield's jmp_pin), fjoin_tx.
; the host pushes three words a code: when the tick goes up, the deadline,
; both tb as 24.8 in whole clocks, then 30 bits lsb first, no stop bit: a
; null, the esc, the time and a null (host/spw_time.py). the tick stops the
; data engine at its next word boundary; from there the first null's 8 bits
; are spread evenly over the time left to the deadline, each on a deadline
; of its own, and the code's esc goes out a fixed number of clocks after it,
; its bits 6 clocks apart. the tick falls when the code is out
.program spw_tc
.wrap_target
    pull block              ; when the tick goes up
    mov t, osr
    wait time
    set pins, 1             ; the data engine stops at its next boundary
    wait 1 irq 5            ; and has
    pull block              ; the deadline
    mov isr, osr
    pull block              ; the null and the code
    mov isr, sub tb         ; the time left
    in null, 3              ; an eighth of it a bit
    set x, 3                ; the null's 4 pairs
    mov t, tb
null:
    wait time
    out pins, 1             ; d, s not d
    mov t, add isr
    out y, 1
    wait time
    mov pins, sub y         ; d and s both y
    mov t, add isr
    jmp x--, null
    set y, 6
    in y, 24                ; 6 clocks a bit from here
    set x, 10               ; the code's 11 pairs
code:
    wait time
    out pins, 1
    mov t, add isr
    out y, 1
    wait time
    mov pins, sub y
    mov t, add isr
    jmp x--, code
    set pins, 0             ; the tick falls, the data goes on
.wrap
