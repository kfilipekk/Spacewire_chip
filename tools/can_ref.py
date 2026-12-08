#a can node of its own, iso 11898-1 data frames, base and extended, to put
#on the bus against can_tx and can_rx. it shares no code with the programs
#or host/can.py: its own bit timing on its own clock (a hard sync on start
#of frame, a resync on each recessive to dominant edge, sampling mid bit),
#stuffing, crc-15, the ack it gives and the ack it looks for, and a frame
#sent again when nobody acked it. no arbitration: a bit error drops the
#frame and it goes again. it runs a clock at a time as an iss device on
#one open drain pin

def crc15(bits):
    crc = 0
    for b in bits:
        fb = ((crc >> 14) & 1) ^ b
        crc = (crc << 1) & 0x7FFF
        if fb:
            crc ^= 0x4599
    return crc


def bits_of(ident, data, ext):
    out = [0]
    if ext:
        out += [(ident >> k) & 1 for k in range(28, 17, -1)] + [1, 1]
        out += [(ident >> k) & 1 for k in range(17, -1, -1)] + [0, 0, 0]
    else:
        out += [(ident >> k) & 1 for k in range(10, -1, -1)] + [0, 0, 0]
    out += [(len(data) >> k) & 1 for k in (3, 2, 1, 0)]
    for byte in data:
        out += [(byte >> k) & 1 for k in range(7, -1, -1)]
    c = crc15(out)
    return out + [(c >> k) & 1 for k in range(14, -1, -1)]


def stuff(bits):
    out, run, last = [], 0, None
    for b in bits:
        out.append(b)
        run = run + 1 if b == last else 1
        last = b
        if run == 5:
            out.append(1 - b)
            run, last = 1, 1 - b
    return out


def val(bits):
    v = 0
    for b in bits:
        v = (v << 1) | b
    return v


class CanNode:
    def __init__(self, pin, bit, ack=True):
        self.pin, self.bit = pin, float(bit)
        self.ack = ack            #acks good frames
        self.queue = []           #(ident, data, ext) to send
        self.got = []             #(ident, data, ext) taken with a good crc
        self.sent = []            #(ident, data, ext) acked
        self.errors = []          #(clock, why)
        self.out = 1
        self.prev = 1
        self.quiet_from = 0       #the bus recessive since, 11 bits to join
        self.mode = "idle"
        self.ack_from = self.ack_to = -1

    def drive(self, n, pad):
        bus = (pad >> self.pin) & 1
        fell = self.prev == 1 and bus == 0
        quiet = n - self.quiet_from
        if bus == 0:
            self.quiet_from = n
        self.prev = bus
        if self.mode == "tx":
            self._tx(n, bus)
        elif self.mode == "rx":
            if fell:
                self.next = n - 1 + self.bit / 2   #resync on the edge
            if n >= self.next:
                self.next += self.bit
                self._rx_bit(n, bus)
        if self.mode == "idle":
            if fell and quiet >= 10 * self.bit:   #eof and intermission
                self._rx_start(n)
            elif self.queue and quiet >= 11 * self.bit:
                self._tx_start(n)
        self.out = 0 if self.ack_from <= n < self.ack_to else 1
        if self.mode == "tx":
            self.out = self.tx_bits[min(int((n - self.t0) / self.bit), len(self.tx_bits) - 1)]
        return 1 << self.pin, self.out << self.pin

    #receive
    def _rx_start(self, n):
        self.mode = "rx"
        self.next = n - 1 + self.bit / 2 + self.bit   #sof was the edge itself
        self.bits = [0]
        self.run, self.last = 1, 0
        self.need = None
        self.after = 0

    def _rx_bit(self, n, b):
        done = self.need is not None and len(self.bits) >= self.need
        if done and not (self.after == 0 and self.run == 5):   #a stuff bit after the crc
            self.after += 1
            if self.after == 1:              #crc delimiter
                if b != 1:
                    return self._rx_fail(n, "form")
                if self.good and self.ack:
                    self.ack_from = n + self.bit / 2   #the ack slot, its whole bit
                    self.ack_to = self.ack_from + self.bit
            elif self.after >= 3:
                self.mode = "idle"
            return
        if self.run == 5:
            if b == self.last:
                return self._rx_fail(n, "stuff")
            self.run, self.last = 1, b
            return
        self.run = self.run + 1 if b == self.last else 1
        self.last = b
        self.bits.append(b)
        k = len(self.bits)
        if self.need is None and k >= 14:
            hdr = 39 if self.bits[13] else 19
            if k == hdr:
                self.need = hdr + 8 * min(val(self.bits[hdr - 4:hdr]), 8) + 15
        if self.need is not None and k == self.need:
            fb = self.bits
            self.good = crc15(fb) == 0
            if not self.good:
                self.errors.append((n, "crc"))
                return
            ext = fb[13]
            if ext:
                ident, at = (val(fb[1:12]) << 18) | val(fb[14:32]), 39
            else:
                ident, at = val(fb[1:12]), 19
            dlc = min(val(fb[at - 4:at]), 8)
            data = bytes(val(fb[at + 8 * i:at + 8 * i + 8]) for i in range(dlc))
            self.got.append((ident, data, bool(ext)))

    def _rx_fail(self, n, why):
        self.errors.append((n, why))
        self.mode = "idle"

    #transmit
    def _tx_start(self, n):
        ident, data, ext = self.queue[0]
        body = stuff(bits_of(ident, data, ext))
        self.ack_at = len(body) + 1
        self.tx_bits = body + [1] * 10    #crc and ack delimiters, ack slot, eof
        self.t0 = n
        self.k = -1
        self.acked = False
        self.mode = "tx"

    def _tx(self, n, bus):
        i = int((n - 1 - self.t0 - self.bit / 2) // self.bit)
        if i <= self.k or i < 0:
            return
        self.k = i
        if i == self.ack_at:
            self.acked = bus == 0
        elif i < len(self.tx_bits) and bus != self.tx_bits[i]:
            self.errors.append((n, "bit"))
            self.mode = "idle"
            self.out = 1
            return
        if i >= len(self.tx_bits) - 1:
            self.mode = "idle"
            self.out = 1
            if self.acked:
                self.sent.append(self.queue.pop(0))
            else:
                self.errors.append((n, "no ack"))
