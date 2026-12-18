; low speed usb device transmit on d- (out_base and set_base, set_count 2)
; and d+ (the pin after), paired, started by usb_ls_dev_rx's irq 0 and
; timed from the end of the packet that raised it. host: lc_out, nrzi,
; lc_diff, stuffing after six ones, crc16 (0xa001), the nco a tick a bit,
; in_right off, fjoin_tx for four words, pin 19 set to d- xor d+. the host
; queues each reply ahead in one burst: data bits << 16 | pid << 8 | 0x80,
; then the data lsb first, 32 bits a word. the crc16 goes on the end of a
; packet with data. with nothing queued the reply is a nak. the reply's sync
; starts three bit times after the se0 to j edge of the host's end of packet
.program usb_ls_dev_tx
.wrap_target
    set x, 0x16
    mov isr, x
    set x, 0x28
    in x, 6
    in null, 4
    mov x, isr              ; 0x5a80, sync and nak, for an empty fifo
    irq clear 0             ; our own data packet raised it
    wait 1 irq 0            ; the receiver saw in, data0 or data1
    wait 0 gpio 19          ; its se0
    wait 1 gpio 19          ; and j
    sync
    lc reset                ; the wire idle j
    set y, 15
    wait tick
    wait tick
    set pindirs, 3          ; j, the host has let go
    pull noblock            ; the reply, or the nak from x
head:
    wait tick
    out pins, 1
    jmp f, s1
n1:
    jmp y--, head
    mov y, osr              ; data bits
    mov osr, ~zero
    out null, 16
    mov x, osr
    lc load                 ; the crc starts ffff after the pid
    jmp !y, eop             ; a handshake
    jmp y--, first          ; bits less one
first:
    pull block
data:
    pull ifempty
    wait tick
    out pins, 1
    jmp f, s2
n2:
    jmp y--, data
    lc read
    mov osr, ~x             ; crc16 goes out inverted
    set y, 15
crc:
    wait tick
    out pins, 1
    jmp f, s3
n3:
    jmp y--, crc
eop:
    wait tick
    set pins, 0             ; se0 for two bits
    wait tick
    wait tick
    set pins, 1             ; then j
    wait tick
    set pindirs, 0
.wrap
s1:
    wait tick
    stuff
    jmp n1
s2:
    wait tick
    stuff
    jmp n2
s3:
    wait tick
    stuff
    jmp n3
