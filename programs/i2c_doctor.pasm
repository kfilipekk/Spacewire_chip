; i2c bus doctor on two open drain pins side by side, sda then scl, both
; driven low by their direction: sda the out pin and in base, scl the set
; pin. a host word names an op by its address in bits 4:0, and a line bit of
; 1 pulls that line low, sda bit 0 and scl bit 1. rise and clock answer with
; two words, what they found and tb when they began
;   rise   20 bits timeout, the lines to hold, the lines after: channel 1
;          stamps the first rise past the threshold after a known clock, so
;          the rc delay of the bus, a stretch, or f set on a timeout
;   clock  16 bits timeout, nine sda bits: nine scl clocks at the nco's
;          ticks, waiting out a stretch, sda and scl sampled each clock
;   lines  steps less one, then two bits a step, each held a tick: start,
;          stop, anything else, no answer
.program i2c_doctor
lines:
    out y, 3                ; boot comes through here and lets both go
step:
    out pindirs, 2
    wait tick
    jmp y--, step
.wrap_target
top:
    pull block
    out pc, 5
clock:
    out y, 16
    mov to, y
    mov x, tb
    set y, 8
bit:
    set pindirs, 1          ; scl low
    out pindirs, 1          ; sda moves
    wait tick
    set pindirs, 0          ; let go of scl
    wait 1 pin 1            ; a target may hold it, up to the timeout
    in pins, 2
    wait tick
    jmp y--, bit
    jmp report
rise:
    out y, 20
    mov to, y
    out pindirs, 2      [15]
    set stsel, 33           ; a rise from here on
    set f, 0
    mov x, tb
    out pindirs, 2          ; on the pad 3 clocks after x
    wait stamp
    mov isr, stamp
report:
    set to, 0
    push
    mov isr, x
    push
.wrap
