; low speed usb, a packet out on d- (out_base and set_base) and d+ (the pin
; after), one nco tick a bit at 1.5 mbit/s, on a paired engine. host words:
; data bits << 16 | the crc init ffff, then sync | pid << 8, then the data
; lsb first, 32 bits a word. the line code unit does nrzi, the stuff bits
; and the crc16, which goes on the end of a packet with data. then the end
; of packet, and the pins let go for the host to answer. the host sets the
; pins to j before the first packet
.program usb_ls_tx
.wrap_target
    pull block
    out x, 16               ; crc init
    mov isr, osr            ; data bits, 0 for a handshake
    lc reset                ; the wire idle j
    set pindirs, 3
    pull block              ; sync and pid
    set y, 15
head:
    wait tick
    out pins, 1
    jmp f, s1
n1:
    jmp y--, head
    lc load                 ; the crc starts after the pid
    mov y, isr
    jmp !y, eop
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
