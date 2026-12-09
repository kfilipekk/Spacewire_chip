; sub-clock optical ppm receive on tdc channel 1 (stsel 33). the host pushes
; the frame period in 24.8 clocks, matching optical_ppm. locks frame phase on
; the initial slot-0 sync pulse, then stamps each rising edge, recovers the
; sub-clock slot index 0..(2^BITS-1) and pushes one symbol a word. a 1-unit
; (65 ps) early-late loop on the sub-slot remainder tracks out sync jitter
; and clock offset (up to +-1/T_frame, +-200 ppm at 20 clocks a frame).
; defaults match 16-ppm with 1/8-clock (2.08 ns) slots: SHIFT=5, HALF=16,
; TOT=SHIFT+BITS=9, PAD=32-BITS=28. configured with in_right True
.define SHIFT 5
.define HALF 16
.define TOT 9
.define PAD 28
.program optical_ppm_rx
    pull block              ; osr keeps the frame period in 24.8 clocks
    set stsel, 33           ; tdc channel 1
    set edge, 1             ; rising edges
    wait stamp              ; lock on slot-0 sync pulse
    mov y, stamp
    set x, HALF             ; center the decision window by -slot_dt/2
    sub y, x
.wrap_target
loop:
    add y, osr              ; expected frame start - slot_dt/2
    wait stamp
    mov x, stamp
    sub x, y                ; delta = arrival - expected (mod 2^32)
    mov isr, x
    sub isr, osr            ; f=1 if delta < T_frame (non-negative)
    jmp f, pos
    mov x, zero             ; early slot-0 arrival: clamp to 0
pos:
    in x, TOT               ; isr[31:32-BITS] = symbol
    in null, PAD            ; right-align symbol in isr
    push noblock
    in x, SHIFT             ; isr[31] = sub-slot late/early sign bit
    in null, 31             ; isr = 1 if late, 0 if early
    mov x, isr
    jmp !x, early
    add y, x                ; late: nudge frame estimate +1 unit (65 ps)
    jmp loop
early:
    set x, 1
    sub y, x                ; early: nudge frame estimate -1 unit (65 ps)
.wrap
