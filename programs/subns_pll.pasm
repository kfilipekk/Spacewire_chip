; autonomous sub-nanosecond hardware pll on engine 0, with no host traffic
; in the loop. stamps a periodic reference on tdc channel 1 (stsel 33),
; compares each stamp against its predicted deadline x (24.8 clocks), runs a
; proportional-integral loop on chip, and drives locked pulses on pin 4
; (uo[2]) via wait time and the dtc's auto code (0x802f bit 10, units a
; clock in 0x802e).
;
; the host pushes one word before starting: the nominal period in 24.8
; shifted left by KI_SHIFT (20.12 fixed point, 30 to 1048575 clocks, about
; 57 hz to 2 mhz at 60 mhz). y holds the integrated period in 20.12, so
; adding the signed 24.8 phase error to y gives K_i = 1/16 with no deadzone
; and sigma-delta dithering of sub-lsb fractional periods. proportional gain
; K_p = 1/2 uses a two's complement sign check (~e < e) and symmetric right
; shift. closed-loop poles sit at 0.848 and 0.590 (overdamped). each locked
; output rising edge lands 4 clocks plus the dtc lead (and the tdc's ~0.5
; tap quantization bias) after the reference rising edge. configured with
; set_base 4
.define KP_SHIFT 1
.define KI_SHIFT 4
.program subns_pll
    set edge, 1
    set stsel, 33
    pull block
    mov y, osr              ; y: period in 20.12 (24.8 << KI_SHIFT)
    mov x, tb               ; x: predicted deadline in 24.8
    out null, KI_SHIFT
    add x, osr              ; first deadline one nominal period ahead
.wrap_target
loop:
    mov t, x
    wait time
    set pins, 1 [3]         ; uo[2] rise with dtc auto from t[7:0], 4 clocks high
    set pins, 0
    wait stamp
    mov osr, stamp
    sub osr, x              ; osr: signed phase error e = stamp - x
    add y, osr              ; integral update: y += e (K_i = 2^-KI_SHIFT)
    mov isr, ~osr
    sub isr, osr            ; f = (~e < e), set iff e < 0
    jmp f, neg
    out null, KP_SHIFT      ; e >= 0: osr = e >> KP_SHIFT
    add x, osr
step_p:
    mov osr, y
    out null, KI_SHIFT      ; period estimate in 24.8
    add x, osr              ; next deadline
.wrap
neg:
    mov isr, zero
    sub isr, osr            ; isr = -e = |e|
    mov osr, isr
    out null, KP_SHIFT      ; osr = |e| >> KP_SHIFT
    sub x, osr
    jmp step_p
.expect_cycles loop loop 19 23
.expect_cycles neg step_p 6
.max_loop loop 23
