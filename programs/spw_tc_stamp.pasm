; spacewire time codes in, each stamped to a tap. config: in_base and
; jmp_pin data, the host makes pin 19 data xor strobe and puts tdc channel
; 1 on strobe. frames characters from the first bit as spw_rx does, without
; parity, and keeps the stamp of the first rising strobe edge after the
; character before: a code from spw_tc follows a null, which leaves d and s
; both low, so that is its esc's first edge. pushes two words a time code,
; the time in 31:24, then the stamp. nothing else is pushed
.program spw_tc_stamp
    set stsel, 33
    set edge, 1
.wrap_target
char:
    mov y, stamp            ; armed for this character's first strobe rise
    wait 1 gpio 19          ; parity
    wait 0 gpio 19          ; flag
    jmp pin, ctrl
    set y, 3
skip:
    wait 1 gpio 19          ; data, let go
    wait 0 gpio 19
    jmp y--, skip
.wrap
ctrl:
    wait 1 gpio 19
    jmp pin, ee
    wait 0 gpio 19          ; fct or eop
    jmp char
ee:
    wait 0 gpio 19
    jmp pin, esc
    jmp char                ; eep
esc:
    wait 1 gpio 19          ; what follows it
    wait 0 gpio 19
    jmp pin, ctrl           ; a control: a null, the stamp let go
    set y, 3
time:
    wait 1 gpio 19
    in pins, 1
    wait 0 gpio 19
    in pins, 1
    jmp y--, time
    push noblock            ; the time
    mov isr, stamp
    push noblock            ; its esc's strobe edge
    jmp char
