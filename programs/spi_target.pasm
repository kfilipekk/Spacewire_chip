; spi target, mode 0, msb first. in_base is mosi with sck and cs the two
; pins after it, jmp_pin is cs, out_base miso. bytes in are pushed, replies
; are pulled (as byte << 24), and a target with no reply sends zeros. the
; next reply's first bit goes out straight after a byte, so sck needs only
; 6 clocks low, 5 mhz at 60 mhz
.program spi_target
.wrap_target
frame:
    wait 1 pin 2
    wait 0 pin 2            ; cs low, a frame starts
    pull noblock            ; the reply, or x if there is none
    set y, 7
bit:
    out pins, 1             ; miso, out before sck rises
mid:
    wait 1 pin 1
    in pins, 1              ; mosi on the rise
    wait 0 pin 1
    jmp y--, bit
    pull noblock
    out pins, 1             ; the next reply's first bit
    push noblock
    set y, 7
    jmp pin, frame          ; cs went back up
    jmp mid
.wrap
