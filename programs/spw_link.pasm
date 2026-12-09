; spacewire exchange level, ecss-e-st-50-12c clause 8, receive side and the
; state machine. a pair: 64 words, engine 1 lends its bank and stays
; stopped. starts at reset. data on in_base and jmp_pin, d xor s on pin 19,
; one bit a change of it, at 10 mbit/s or slower. spw_ltx on engine 2 sends,
; told what by the two side set pins, attn (side_base) and off: both in
; errorreset and errorwait, neither started, attn connecting, off run.
; config: pair, in_right off, lc_in, lc_poly 1, nco 6 clocks; host
; restarts at reset to take the link down, see host/spw_link.py
;
; y holds the state as the address its null goes to, and 63 - y is where
; its fct goes (mov pc, ~y): run all ones (63, and so x == y after the
; data loop), errorwait ew_null, started st_null, connecting cn_null.
; a control character jumps on its isr bits: parity, flag, code, and the
; two bits before it, 11 only right after an esc, so the tables sit at 4,
; 12 (parity 0 and 1) and 52 (after an esc).
;
; time: a wait times out after 42 clocks. inside a character that is a
; disconnect. waiting for one it is a unit of 45 clocks, and a null in
; errorwait or connecting is one too. osr holds 32 ones, a unit takes two
; and the 17th finds none: 12.9 us quiet, 13.7 us of nulls at 10 mbit/s.
; errorreset is 64 nco ticks, 6.4 us. a gap between characters before run
; is a unit, not a disconnect; in run osr is empty and it is one
;
; pushes a word a character in run, the low 10 bits: parity, flag, then
; data msb last, or the code and six zeros. bits 11:10 set: a time code.
; eop and eep are pushed in any state, the host checks those
.program spw_link
.side_set 2 opt
fctr:
    in null, 6              ; 0 an fct in run; eop, eep: as long as data
push:
    push noblock            ; 1 full: f, and the link resets
    jmp fbw                 ; 2
    jmp reset               ; 3
    mov pc, ~y              ; 4 fct, parity 0
    jmp fctr                ; 5 eop
    jmp fctr                ; 6 eep
    jmp fbw                 ; 7 esc
    jmp reset               ; 8
st_null:
    set y, cn_null side 1   ; 9 started, a null: connecting, one fct
    mov osr, ~zero          ; 10
    jmp fbw                 ; 11
    mov pc, ~y              ; 12 fct, parity 1
    jmp fctr                ; 13
    jmp fctr                ; 14
    jmp fbw                 ; 15 esc
fexp:
    set x, ew_null          ; 16 time up: errorwait goes on, the rest reset
    jmp x!=y, reset         ; 17
    set y, st_null side 0   ; 18 started: nulls
    jmp tail                ; 19
cn_null:
    mov y, y                ; 20 connecting, a null: a unit
ew_null:
fbu:
    out x, 2                ; 21 errorwait, a null; or a quiet unit
    jmp !x, fexp            ; 22
fbw:
    wait 1 gpio 19          ; 23 a character, or a unit
    jmp f, fbu              ; 24
    in pins, 1              ; 25 parity
hdr:
    set x, 1                ; 26
    wait 0 gpio 19          ; 27
    in pins, 1              ; 28 flag
    jmp f, reset            ; 29 disconnect
    lc load read            ; 30 x: the parity error
    jmp x--, reset          ; 31
    jmp pin, ctrl           ; 32 while the flag is on the pin
    set x, 3                ; 33
data:
    wait 1 gpio 19          ; 34
    in pins, 1              ; 35
    wait 0 gpio 19          ; 36
    in pins, 1              ; 37
    jmp f, reset            ; 38
    jmp x--, data           ; 39 leaves x all ones
    jmp x!=y, reset         ; 40 an n-char, only in run
    jmp push                ; 41
    jmp reset               ; 42 errorwait, an fct
cn_fct:
    mov y, ~zero side 2     ; 43 connecting, an fct: run
    mov osr, zero           ; 44 so a gap is a disconnect
    jmp fbw                 ; 45
ctrl:
    wait 1 gpio 19          ; 46
    in pins, 1              ; 47
    wait 0 gpio 19          ; 48
    in pins, 1              ; 49
    jmp f, reset            ; 50
    mov pc, isr             ; 51
    mov pc, y               ; 52 esc fct: a null; esc eop, eep, esc: escape error
reset:
    set to, 42              ; 53
    set y, ew_null          ; 54
    set x, 63 side 3        ; 55 tx off
er:
    wait tick               ; 56 errorreset
    jmp x--, er             ; 57
    set x, 1                ; 58 errorwait
    lc load                 ; 59 the parity check starts at 1
tail:
    mov isr, zero           ; 60
    mov osr, ~zero          ; 61 12.8 us
    jmp pin, hdr            ; 62 a first bit missed: it was a 0 parity
run_null:
    jmp fbw                 ; 63
.max_loop data 6
.max_loop er 2
.expect_cycles hdr data 8
.expect_cycles fbw fbu 2
.expect_cycles reset er 3
