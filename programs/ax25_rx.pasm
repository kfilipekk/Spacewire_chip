; ax.25 receive, hdlc from the tone level on PIN (in_base) that afsk_demod
; drives. one nco tick a bit, the loop on PIN's edges keeps them mid bit.
; the line code unit undoes nrzi, takes out the stuff bits and runs crc-16/x.25
; (lc_nrzi, lc_ones, lc_stuff 5, lc_poly 0x8408 lsb first). a sixth one is a
; flag: the crc so far goes to the host inverted, 0xffff on top, and starts
; again from the 0xffff the host pushed. bytes come in bits 31:24
; (push_thresh 8). host/ax25.py splits them into frames and checks the crc
.define PIN 4
.program ax25_rx
    pull block              ; the crc start stays in osr
    set stsel, PIN
    set edge, 3
    lc reset
flag:
    lc read
    mov isr, ~x
    push
    mov x, osr
    lc load
    wait tick
    stuff in                ; the flag's last bit, a 0
    jmp f, bit              ; a seventh one is an abort, hunt on
.wrap_target
bit:
    wait tick
    in pins, 1
    push iffull
    jmp f, ones
.wrap
ones:
    wait tick
    stuff in
    jmp f, flag             ; a sixth one
    jmp bit
