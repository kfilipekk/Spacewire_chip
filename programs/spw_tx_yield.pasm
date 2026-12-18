; spw_tx that gives the line up for a time code (programs/spw_tc.pasm on
; another engine, the same d and s pins). config as spw_tx: data on
; out_base, strobe after it, out_count 2, lc_out and lc_diff, nco 6 clocks a
; bit, words from the host as spw_tx takes them. jmp_pin and in_base are the
; tick spw_tc raises. at the first word boundary that sees it the engine
; stops with d and s as the last character left them, sets irq 5 and waits
; for the tick to fall, then goes on with its fifo. the look costs the
; spare clock spw_tx has at 6 clocks a bit
.program spw_tx_yield
    set x, 46               ; a null, 0 1 1 1 0 1 0 0, then the stop bit
    in x, 6
    set x, 4
    in x, 3
    in null, 23
word:
    mov x, isr
    jmp pin, yield
next:
    pull noblock            ; the null if the fifo is empty
.wrap_target
pair:
    wait tick
    out pins, 1             ; d, s not d
    out y, 1
    mov x, osr
    jmp x--, odd
odd:
    wait tick
    mov pins, sub y         ; d and s both y
    jmp !x, word
.wrap
yield:
    irq set 5               ; the line is spw_tc's
    wait 0 pin 0
    jmp next
.expect_cycles pair odd 5
.expect_cycles odd word 3
.expect_cycles word next 2 5
.expect_cycles next pair 1
