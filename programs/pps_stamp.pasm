; gps pps stamps on tdc channel 0, wired to the pps pin (ui[3], pin 18).
; pushes the stamp of each rising edge, one word a second, for
; host/discipline.py. runs on an engine of its own next to freq_count,
; which takes channel 1. push blocks: a host that falls behind gets the
; oldest pulses and loses later ones, a gap it sees in the receiver's seconds
.program pps_stamp
    set edge, 1
    set stsel, 32
.wrap_target
    wait stamp
    mov isr, stamp
    push
.wrap
