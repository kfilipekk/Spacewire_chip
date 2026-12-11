; short-pulse dual-channel time-over-threshold (tot) capture using fjoin_rx.
;
; single-channel muon_tot.pasm needs pulses >= 33.4 ns (2 clocks) because a
; falling stamp on the clock right after the rising stamp arrives while
; st_ready is still set. splitting rising and falling edges across two tdc
; channels on the same input pin removes st_val overwrite completely:
;   engine 1: CH=33 (tdc ch1), EDGE=1 (rising),  fjoin_rx=1 (4-word burst)
;   engine 2: CH=34 (tdc ch2), EDGE=2 (falling), fjoin_rx=1 (4-word burst)
;
; captures any clock-straddling pulse down to ~2 ns (exact limit: the pulse
; must cross at least one 60 mhz clock edge so snap(0) changes; a pulse that
; rises and falls strictly between two adjacent clock edges is not seen).
; optional pin 19 AND coincidence gating can run on engine 0 (CH=32) or host
; software pairs timestamps by |t_fall - t_rise|.
.define CH 33
.define EDGE 1
.program muon_tot_short
    set stsel, CH
    set edge, EDGE
.wrap_target
loop:
    wait stamp              ; arm single polarity only (zero st_val collision)
    mov isr, stamp          ; 24.8 clock timestamp
    push noblock            ; into 4-deep joined rx fifo
.wrap
.loop_cycles loop 3
