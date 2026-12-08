#can frames for programs/can_tx.pasm and from programs/can_rx.pasm, base
#(11 bit) and extended (29 bit) data frames. can_rx wants HDR 38 for
#extended ones (rx_define). runs under micropython too

def rx_define(ext):
    return {"HDR": 38 if ext else 18}


def frame_bits(ident, data, ext=True):
    #sof to the end of the data, before stuffing and crc
    if ext:
        bits = [0] + [(ident >> (28 - i)) & 1 for i in range(11)] + [1, 1]  #srr, ide
        bits += [(ident >> (17 - i)) & 1 for i in range(18)] + [0, 0, 0]   #rtr, r1, r0
    else:
        bits = [0] + [(ident >> (10 - i)) & 1 for i in range(11)] + [0, 0, 0]
    bits += [(len(data) >> (3 - i)) & 1 for i in range(4)]
    bits += [(b >> (7 - i)) & 1 for b in data for i in range(8)]
    return bits


def tx_words(ident, data, ext=True):
    #what can_tx takes: the bit count less one, then the bits msb first
    bits = frame_bits(ident, data, ext)
    out = [len(bits) - 1]
    for k in range(0, len(bits), 32):
        chunk = bits[k:k + 32]
        out.append(sum(b << (31 - i) for i, b in enumerate(chunk)))
    return out


def _bits(w, n):
    return [(w >> (n - 1 - i)) & 1 for i in range(n)]


def _num(bits):
    v = 0
    for b in bits:
        v = (v << 1) | b
    return v


class CanRx:
    #can_rx's words back into frames: full words of 32 bits msb first, the
    #rest of the frame low in one more, then the crc remainder. frames gets
    #(ident, extended, data, crc good)
    def __init__(self):
        self.words = []
        self.frames = []

    def feed(self, w):
        self.words.append(w)
        while self._one():
            pass

    def _one(self):
        ws = self.words
        if not ws:
            return False
        ext = (ws[0] >> 18) & 1          #ide, bit 13
        if not ext:
            dlc = (ws[0] >> 13) & 15     #bits 15 to 18
        elif len(ws) < 2:
            return False
        else:
            #bits 35 to 38 if the second word is full. a frame of 0 or 1
            #bytes ends in it: 22 or 30 bits there, and these read 0
            dlc = (ws[1] >> 25) & 15
            if dlc < 2:
                dlc = 1 if (ws[1] >> 23) & 15 == 1 else 0
        n = (39 if ext else 19) + 8 * min(dlc, 8) + 15
        full, rest = divmod(n, 32)
        if len(ws) < full + 2:
            return False
        bits = [b for w in ws[:full] for b in _bits(w, 32)] + _bits(ws[full], rest)
        good = ws[full + 1] == 0
        del ws[:full + 2]
        if ext:
            ident = (_num(bits[1:12]) << 18) | _num(bits[14:32])
            at = 39
        else:
            ident, at = _num(bits[1:12]), 19
        data = bytes(_num(bits[at + 8 * i:at + 8 * i + 8]) for i in range(min(dlc, 8)))
        self.frames.append((ident, bool(ext), data, good))
        return True
