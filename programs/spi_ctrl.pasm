; spi controller, mode 0, msb first, 8 bits a word from the tx fifo, what
; comes back on miso goes to the rx fifo. side set is sck, cs is set pin 0
.program spi_ctrl
.side_set 1
.wrap_target
    pull block      side 0
    set pins, 0     side 0      ; cs low
    set x, 7        side 0
bit:
    out pins, 1     side 0 [4]  ; mosi out while sck is low, long enough
                                ; for miso to come back through the sync
    in pins, 1      side 1 [2]  ; miso in as sck rises
    jmp x--, bit    side 1
    push block      side 0
    set pins, 1     side 0      ; cs high
.wrap
