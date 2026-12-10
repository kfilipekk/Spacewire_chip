; 1-bit radio-astronomy phase correlator using pin 19 (A XOR B, 0x8017 bit 15
; = 0). for each integration gate, host pushes:
;   1) T_start: gps-disciplined gate start deadline in 24.8 clocks
;   2) N_gate: number of 3-clock samples per gate (>= 1)
; waits until TB >= T_start, then samples pin 19 every 3 clocks (20 ms/s at
; 60 mhz) with identical 3-clock paths for XOR=0 and XOR=1, pushing count_ones
; (number of XOR=1 samples in 0..N_gate) to the rx fifo.
; configured with jmp_pin 19
.program correlator
.wrap_target
gate:
    pull block              ; T_start: gps-disciplined gate deadline (24.8)
    mov t, osr
    pull block              ; N_gate: number of 3-clock samples (>= 1)
    mov y, osr              ; y = N_gate (decremented on each XOR=1)
    mov x, osr              ; x = N_gate
    jmp x--, armed          ; x = N_gate - 1
armed:
    wait time               ; start gate on exact gps-disciplined clock
sample:
    jmp pin, one            ; 1 clk: branch if pin 19 (A XOR B) == 1
    jmp next                ; 1 clk: XOR=0 path
one:
    jmp y--, next           ; 1 clk: XOR=1 path, decrement y
next:
    jmp x--, sample         ; 1 clk: exact 3 clocks/sample
    mov isr, osr            ; isr = N_gate
    sub isr, y              ; isr = N_gate - y = count of XOR=1 samples
    push
.wrap
.loop_cycles sample 3
