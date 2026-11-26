; uart transmit, 8n1, lsb first. bytes come from the tx fifo, the nco sets
; the baud rate and the line idles high on the side set pin
.program uart_tx
.side_set 1 opt
.wrap_target
    pull block      side 1
    wait tick
    set x, 7        side 0      ; start bit
bit:
    wait tick
    out pins, 1
    jmp x--, bit
    wait tick
    nop             side 1      ; stop bit
    wait tick
.wrap
