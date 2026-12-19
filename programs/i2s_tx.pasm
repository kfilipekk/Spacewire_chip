; i2s transmitter, philips format, 16 bit stereo, msb first.
; pins: sd on out_base, sck on side_base, ws on side_base + 1 (side_set 2 opt).
; config: out_right=false, nco_inc=round(2**32 * 2 * f_sck / 60e6) (two ticks
; per sck period; min half period 3 clocks, sck up to 10 mhz / 312.5 khz).
; host sets pin out = 1 << ws (sck=0, ws=1, sd=0), dirs on sck, ws, sd, and
; pushes 32 bit words holding left in bits 31:16 and right in bits 15:0.
.program i2s_tx
.side_set 2 opt
    pull block      side 0b10   ; idle sck=0, ws=1 until first frame
    wait tick
    nop             side 0b00   ; lead-in sck with ws=0 before first msb
    wait tick
    set x, 14       side 0b01   ; sck=1, ws=0; 15 msbs of left
    jmp left
.wrap_target
frame:
    wait tick
    pull block      side 0b00   ; sck=0, ws=0; stalls here when tx empty
    out pins, 1                 ; left msb (bit 15)
    wait tick
    jmp x--, left   side 0b01   ; sck=1, ws=0 (x: 14 -> 13)
left:
    wait tick
    out pins, 1     side 0b00   ; sck=0, ws=0, left bits 14..1 (or 15..1 first)
    wait tick
    jmp x--, left   side 0b01   ; sck=1, ws=0
    wait tick
    out pins, 1     side 0b10   ; sck=0, ws=1 (1 sck before right msb), left lsb
    wait tick
    set x, 14       side 0b11   ; sck=1, ws=1; 15 msbs of right
right:
    wait tick
    out pins, 1     side 0b10   ; sck=0, ws=1, right bits 15..1
    wait tick
    jmp x--, right  side 0b11   ; sck=1, ws=1
    wait tick
    out pins, 1     side 0b00   ; sck=0, ws=0 (1 sck before left msb), right lsb
    wait tick
    set x, 14       side 0b01   ; sck=1, ws=0; 15 msbs of next left
.wrap
