; autonomous single-chip white rabbit / ocxo gpsdo on engine 0, with zero
; host spi traffic during acquisition and tracking. stamps periodic reference
; pps pulses on tdc channel 0 (stsel 32, edge 1), runs an on-chip pi loop in
; registers, updates the 16-bit sigma-delta vcxo dac autonomously (dac_en=1,
; dac_auto=1 via y[15:0] on irq 7), and steers locked output pulses on uo[2]
; (pin 4) through wait time and dtc_auto (0x802f bit 10, units in 0x802e).
;
; before starting, the host pushes two 32-bit words into engine 0's tx fifo:
;   word 0: nominal reference period N_nom in 24.8 clocks (held in crc reg)
;   word 1: initial 16-bit vcxo dac trim word (typically 0x8000 midscale)
;
; the first pps edge locks the initial deadline x = stamp (24.8). each cycle
; advances x by N_nom, fires a 4-clock pulse on uo[2] at t = x via dtc_auto,
; stamps the next pps on channel 0, computes signed phase error e = x - stamp
; (>0 means vcxo slow), updates integral y += e << KI_SHIFT, latches
; (y + (e << KP_SHIFT))[15:0] into dac_val via irq 7, and restores y.
; configured with set_base 4, in_right False
.define KP_SHIFT 9
.define KI_SHIFT 5
.program auto_gpsdo
    set edge, 1
    set stsel, 32           ; tdc channel 0 (pps on ui[3])
    pull block              ; word 0: nominal pps period N_nom in 24.8 clocks
    mov x, osr
    lc load                 ; crc holds N_nom across loop iterations
    pull block              ; word 1: initial 16-bit vcxo dac trim word
    mov y, osr              ; y holds pi integral state
    irq 7                   ; latch initial dac_val = y[15:0]
    wait stamp              ; lock initial phase to first pps edge
    mov x, stamp            ; x = first pps deadline (24.8)
.wrap_target
loop:
    mov osr, x              ; save current deadline
    lc read                 ; x = N_nom
    add osr, x              ; osr = x + N_nom
    mov x, osr              ; x = next deadline (24.8)
    mov t, x                ; arm deadline + dtc_auto fraction t[7:0]
    wait time
pulse:
    set pins, 1 [3]         ; uo[2] rise via dtc_auto, 4 clocks high
fall:
    set pins, 0
    wait stamp              ; capture pps on tdc channel 0
    mov osr, x
    sub osr, stamp          ; osr = signed error e = x - stamp (>0 => slow)
    mov isr, osr
    in null, KI_SHIFT       ; isr = e << KI_SHIFT (two's complement)
    add y, isr              ; integral update: y += e << KI_SHIFT
    mov isr, osr
    in null, KP_SHIFT       ; isr = e << KP_SHIFT
    mov osr, y              ; save integral state y
    add y, isr              ; y = integral + proportional control word
    irq 7                   ; dac_auto latches y[15:0] into dac_val
    mov y, osr              ; restore integral state y
.wrap
.expect_cycles pulse fall 4
.loop_cycles loop 23
