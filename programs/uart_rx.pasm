; uart receive, 8n1. the start edge resyncs the nco so every tick after it
; lands in the middle of a bit, whatever the baud rate drifted to
.program uart_rx
.wrap_target
    wait 0 pin 0
    ext 1               ; nco sync, first tick half a bit on
    wait tick           ; middle of the start bit
    set x, 7
bit:
    wait tick
    in pins, 1
    jmp x--, bit
    wait tick           ; stop bit
    in null, 24         ; byte down to the bottom of isr
    push block
.wrap
