; spacewire receive, ecss-e-st-50-12c, on data (in_base, and jmp_pin) and
; strobe. the host makes pin 19 data xor strobe, which changes once a bit,
; and each change clocks in a bit: no nco, so any rate up to the limit, 10
; mbit/s is 6 clocks a bit. characters are framed from the first bit, as
; when a link starts. one word a character: bit 0 the parity bit, 1 the
; flag, 2 set for a parity error, then 10:3 the data lsb first, or for a
; control character the code in 4:3, the first bit sent in 3 (fct 0, eop 2,
; eep 1, esc 3). a null is esc then fct. a word the host has not made room
; for is dropped. config: lc_in, lc_poly 1, the check is a crc of x + 1
.program spw_rx
    set x, 1
    lc load                 ; odd parity takes the check from 1 to 0
.wrap_target
char:
    wait 1 gpio 19
    in pins, 1              ; parity
    set x, 1
    set y, 3
    wait 0 gpio 19
    in pins, 1              ; flag
    jmp pin, ctrl           ; while the flag is still on the pin
    lc load read            ; x the parity error, the check starts again
    in x, 1
data:
    wait 1 gpio 19
    in pins, 1
    wait 0 gpio 19
    in pins, 1
    jmp y--, data
    in null, 21
    push noblock
.wrap
ctrl:
    lc load read
    in x, 1
    wait 1 gpio 19
    in pins, 1
    wait 0 gpio 19
    in pins, 1
    in null, 27
    push noblock
    jmp char
