; mil-std-1553b transmit, manchester ii at one nco tick a half bit (2 mhz
; for 1 mbit/s). host words: bit 16 set for a command/status sync, clear for
; a data sync, bits 15:0 the data, bits 31:17 zero. the program adds the
; odd parity. words the host keeps queued go out back to back as one
; message, both lines drop low once the fifo runs dry.
; the line code unit drives the pins: out_base and with lc_diff the pin
; after it inverted, tx and tx-bar for a transceiver. set_base on out_base,
; set_count 2 (1 single ended). config: out_right off, lc_out, lc_msb, and
; lc_poly 1 << 31, a crc of x + 1 is the parity
.program m1553_tx
.wrap_target
    set pins, 0             ; idle, both lines low
    pull block
    out null, 15
sync:
    wait tick
    out pins, 1             ; 1.5 bits high for a command sync, low for data
    set x, 15
    lc load                 ; parity from 15, too low to reach bit 31
    wait tick
    wait tick
    wait tick
    stuff                   ; then 1.5 bits the other way
    wait tick
    wait tick
bit:
    wait tick
    out pins, 1             ; a 1 is high then low, a 0 low then high
    wait tick
    stuff
    jmp x--, bit
    lc read                 ; even parity in bit 31
    mov x, ~x               ; odd, with ones below
    mov osr, x
    wait tick
    out pins, 1
    wait tick
    stuff
    pull noblock            ; the next word straight on, or x back
    out y, 15
    jmp !y, sync
    wait tick               ; end of the parity bit
.wrap
