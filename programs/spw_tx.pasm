; spacewire transmit on data (set_base) and strobe (the pin after it,
; set_count 2), one nco tick a bit, on a paired engine. strobe changes on
; every bit data does not, and the program works out the odd parity. host
; words: bit 0 the flag, then 8:1 the data lsb first, or for a control
; character 2:1 the code, the first bit sent in 1 (fct 0, eop 2, eep 1, esc
; 3), and the bit after it set if another character follows in the word, so
; esc and its time code go as one: 0xf | t << 5. sends nulls while nothing
; is queued. isr is 0 or all ones, the parity of the last character's data
; bits at the start of the next. a bit takes 11 clocks at least, 5 mbit/s
; is 12
.program spw_tx
    jmp top
even:
    jmp !x, e0
    mov isr, ~isr
    wait tick
    set pins, 1             ; d 1 s 0, d xor s goes to 1
    jmp odd
e0:
    wait tick
    set pins, 2
odd:
    out x, 1
    jmp !x, o0
    mov isr, ~isr
    wait tick
    set pins, 3             ; d 1 s 1, back to 0
    out x, 1                ; the next even bit, or past the last one more
    jmp y--, even
    jmp x--, char
.wrap_target
top:
    set x, 31               ; a null, esc then fct, if the fifo is empty
    pull noblock
char:
    out x, 1                ; the flag
    jmp !x, data
    mov x, isr              ; parity 1 after odd data bits
    jmp !x, cp0
    wait tick
    set pins, 1
    mov isr, ~isr
    jmp cf
cp0:
    wait tick
    set pins, 2
cf:
    out x, 1
    set y, 0                ; one pair of code bits
    wait tick
    set pins, 3             ; the flag
    jmp even
data:
    mov x, ~isr             ; parity 1 after even data bits
    jmp !x, dp0
    wait tick
    set pins, 1
    jmp df
dp0:
    wait tick
    set pins, 2
    mov isr, ~isr           ; data flips on a 0 parity bit, control on a 1
df:
    out x, 1
    set y, 3                ; four pairs of data bits
    wait tick
    set pins, 0             ; the flag
    jmp even
o0:
    wait tick
    set pins, 0
    out x, 1
    jmp y--, even
    jmp x--, char
.wrap
