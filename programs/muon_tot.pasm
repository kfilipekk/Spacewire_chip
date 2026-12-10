; cosmic-ray muon telescope / dual-spad lidar coincidence, time-over-threshold
; (tot, energy proxy), and ~70 ps interleaved time-of-flight (tof) capture.
;
; pin 19 is configured as hardware AND (0x8017 bit 15 = 1) of detector a
; (pin 0, tdc ch1 + half-tap interleaved ch2 via 0x802f bit 11) and detector b
; (pin 18 / ui[3], tdc ch0). single-detector dark counts leave pin 19 low and
; are rejected 100% on chip with zero fifo traffic.
;
; because pin 19 wakes the engine 1 clock after coincidence while tdc stamps
; land 4 clocks after sampling, executing set edge, 3 right after wait 1 gpio 19
; flushes any stale dark-count stamp and arms both edges before the live
; coincidence rising stamp arrives (supports |tof| <= 1 clock, ~16 ns).
;
; each coincidence pushes two 32-bit words in 24.8 clocks:
;   word 0: t_rise (rising-edge timestamp for interleaved tof)
;   word 1: tot = t_fall - t_rise (pulse width >= 2 clocks / 33.4 ns)
;
; run on engine 0 (CH=32, det b), engine 1 (CH=33, det a), and engine 2
; (CH=34, det a interleaved +half-tap).
.define CH 33
.program muon_tot
    set stsel, CH
.wrap_target
arm:
    wait 1 gpio 19          ; hardware AND coincidence gate
    set edge, 3             ; flush stale dark-count stamp, arm rise+fall
    wait stamp              ; capture live rising edge
    mov x, stamp            ; x = t_rise (24.8 clocks)
    mov isr, x
    push noblock            ; word 0: t_rise
    wait stamp              ; capture falling edge
    mov y, stamp            ; y = t_fall (24.8 clocks)
    sub y, x                ; y = tot = t_fall - t_rise
    mov isr, y
    push noblock            ; word 1: tot
    wait 0 gpio 19          ; wait for coincidence pulse to clear
.wrap
.loop_cycles arm 12
