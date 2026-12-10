; zero-adc 1200 bps bpsk cubesat receiver on tdc channel 1 (stsel 33, rising
; edges of a comparator-squared if carrier, e.g. 12-48 khz).
; host pushes one word: nominal carrier period T_nom in 24.8 clocks.
; on each rising edge, computes inter-edge period delta dt = stamp - prev,
; signed phase residual r = dt - T_nom, tests |r| > T_nom / 4 on chip
; (180-degree phase reversal -> half-period jump), pulses the set pin high on
; a detected reversal, and pushes (flag << 31) | (r & 0x7fffffff) to rx fifo.
; configured with in_right True, set_base 4
.program bpsk_rx
    pull block              ; osr = nominal carrier period T_nom (24.8)
    set stsel, 33           ; tdc channel 1
    set edge, 1             ; rising edges
    wait stamp
    mov y, stamp            ; y = first edge timestamp
.wrap_target
edge:
    wait stamp
    mov x, stamp            ; x = current rising edge stamp
    mov isr, x
    sub isr, y              ; isr = dt = stamp - prev_stamp
    mov y, x                ; y = current stamp for next edge
    sub isr, osr            ; isr = r = dt - T_nom (signed 24.8); f=1 if r < 0
    mov x, isr              ; x = r
    in osr, 32              ; isr = T_nom
    in null, 2              ; isr = T_nom / 4 (180-deg phase jump threshold)
    jmp f, neg              ; r < 0?
    sub isr, x              ; f=1 if r > T_nom / 4
    jmp done
neg:
    mov x, ~x               ; x = ~r = |r| - 1
    sub isr, x              ; f=1 if |r| - 1 > T_nom / 4
    mov x, ~x               ; restore x = r
done:
    in x, 31                ; isr[31:1] = r[30:0]
    jmp f, flip             ; 180-deg phase reversal?
    in null, 1              ; bit 31 = 0 (normal cycle)
    set pins, 0             ; phase-flip indicator low
    push noblock
    jmp edge
flip:
    set x, 1
    in x, 1                 ; bit 31 = 1 (180-deg phase reversal detected)
    set pins, 1             ; phase-flip indicator high
    push noblock
.wrap
.loop_cycles edge 18 19
