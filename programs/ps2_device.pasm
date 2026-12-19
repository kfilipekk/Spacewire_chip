; ps/2 device to host on two open drain uio pins: side set is clk, pins is
; data. host pushes scancode bytes (low 8 bits) to the tx fifo, 2 deep. data
; changes while clk is high, the host samples on clk falling. frame: start 0,
; 8 data bits lsb first, odd parity, stop 1, 11 clocks. an nco tick is half a
; clock period: 2000 clocks is 15 khz, 1800 to 3000 clocks is 16.7 to 10 khz.
; if the host holds clk low the frame does not start; if it pulls clk low
; before the parity clock the frame aborts and the byte is sent again.
; config: side_base 10, side_n 1, side_opt; set_base 11, set_count 1;
; out_base 11, out_count 1; in_base 10; jmp_pin 10; shifts right (default);
; od and dirs at 10 and 11, out at 10 and 11 high; nco_inc = 2^32 / half
; period in clocks. pair is set (over 32 words). one idle clock with data
; high follows each frame, which the host ignores and sigrok's ps2 decoder
; needs to close the word.
.program ps2_device
.side_set 1 opt
.wrap_target
idle:
    wait 1 pin 0        side 1
    pull block          side 1
    mov isr, zero       side 1
    mov y, zero         side 1
    out x, 1
    in x, 1
    mov y, add x
    out x, 1
    in x, 1
    mov y, add x
    out x, 1
    in x, 1
    mov y, add x
    out x, 1
    in x, 1
    mov y, add x
    out x, 1
    in x, 1
    mov y, add x
    out x, 1
    in x, 1
    mov y, add x
    out x, 1
    in x, 1
    mov y, add x
    out x, 1
    in x, 1
    mov y, add x
    mov x, zero
tog:
    jmp !y, pdone
    mov x, invert x
    jmp y--, tog
pdone:
    jmp !x, even
    set x, 0
    jmp papp
even:
    set x, 1
papp:
    in x, 1
    set x, 1
    in x, 1
    in x, 1
    set x, 19
sh:
    in null, 1
    jmp x--, sh
    mov osr, isr
    set x, 9
send:
    out pins, 1         side 1
    wait tick           side 1
    jmp pin, ok         side 1
    jmp abort
ok:
    nop                 side 0
    wait tick
    nop                 side 1
    jmp x--, send side 1
    set x, 1
tail:
    out pins, 1         side 1
    wait tick           side 1
    nop                 side 0
    wait tick
    nop                 side 1
    jmp x--, tail side 1
.wrap
abort:
    wait 1 pin 0        side 1
    mov osr, isr        side 1
    set x, 9            side 1
    jmp send
