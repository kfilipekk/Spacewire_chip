#the host's part of the spacewire link layer on programs/spw_link.pasm
#(engine 0, paired with 1's bank) and spw_ltx.pasm (engine 2). the chip
#keeps the states, their timers, disconnect, parity, escape and the null
#and fct rules; the host keeps the credit: it sends an n-char only on
#credit, counts the fcts the chip pushes, grants fcts as its buffer frees,
#and resets the link on a credit error or an eop or eep before run. no
#timing rests on it
#
#runs under micropython too: words in and out through callables

LINK_RESET = 53   #spw_link's reset, to restart engine 0 at
ATTN, OFF = 1, 2  #the side set pins as a state
STATES = {ATTN | OFF: "reset", 0: "started", ATTN: "connecting", OFF: "run"}
CODES = {"fct": (0, 0), "eop": (0, 1), "eep": (1, 0), "esc": (1, 1)}
NAMES = {v: k for k, v in CODES.items()}


def tx_word(c):
    #one character for spw_ltx: parity as after an even body, lsb first, a
    #null after it when its body is odd so the next word starts even, then
    #the stop bit. a time code ("time", v) is an esc and the data character v
    chars = ["esc", c[1]] if isinstance(c, tuple) else [c]
    bits, prev = [], [0, 0]
    for ch in chars + (["esc", "fct"] if _odd(chars[-1]) else []):
        f = int(isinstance(ch, str))
        body = list(CODES[ch]) if f else [(ch >> i) & 1 for i in range(8)]
        bits += [(1 + sum(prev) + f) % 2, f] + body
        prev = body
    return sum(b << i for i, b in enumerate(bits)) | (1 << len(bits))


def _odd(c):
    body = CODES[c] if isinstance(c, str) else [(c >> i) & 1 for i in range(8)]
    return sum(body) % 2


FCT_WORD = tx_word("fct")
NULL_WORD = 0b100101110  #spw_ltx's first word: esc fct and the stop bit


def rx_char(w):
    #a word from spw_link: the low 10 bits are parity, flag and the rest
    #first bit highest; bits 11:10 set mark a time code
    if (w >> 8) & 1:
        return NAMES[((w >> 7) & 1, (w >> 6) & 1)]
    v = sum(((w >> (7 - i)) & 1) << i for i in range(8))
    return ("time", v) if (w >> 10) & 3 == 3 else v


class SpwLinkHost:
    def __init__(self, rx_space=56):
        self.rx_space = rx_space
        self.queue = []     #n-chars to send
        self.times = []     #time codes to send, 8 bits each, ahead of the rest
        self.got = []       #n-chars and time codes in
        self.state = "reset"
        self.resets = 0
        self.errors = []
        self._down()

    def _down(self):
        self.tx_credit = 0
        self.rx_out = 0

    def poll(self, pins, pop, push, restart):
        #pins: the two side set pins as ATTN | OFF. pop gives engine 0's
        #next word or None, push hands engine 2 a word and says if it fit,
        #restart puts engine 0 back at LINK_RESET
        st = STATES[pins]
        if st != self.state:
            if st == "run":
                self.tx_credit = 8   #the fct that took it to run
                self.rx_out = 8      #the chip's own fct in connecting
            elif self.state == "run":
                self._down()
            self.state = st
        while True:
            w = pop()
            if w is None:
                break
            if self.state != "run":
                #eop and eep come up in any state: before run they are an
                #error the chip leaves to the host
                if self.state in ("started", "connecting") and rx_char(w) in ("eop", "eep"):
                    self._error(rx_char(w) + " in " + self.state, restart)
                    return
                continue
            c = rx_char(w)
            if c == "fct":
                self.tx_credit += 8
                if self.tx_credit > 56:
                    self._error("credit", restart)
                    return
            elif not isinstance(c, tuple):
                if self.rx_out == 0:
                    self._error("rx credit", restart)
                    return
                self.rx_out -= 1
                self.got.append(c)
            else:
                self.got.append(c)
        if self.state != "run":
            return
        #time codes first and with no credit, then fcts, then n-chars, the
        #order ecss-e-st-50-12c gives a transmitter
        while self.times and push(tx_word(("time", self.times[0]))):
            self.times.pop(0)
        if self.rx_out + 8 <= self.rx_space and push(FCT_WORD):
            self.rx_out += 8
        while self.queue and self.tx_credit and push(tx_word(self.queue[0])):
            self.queue.pop(0)
            self.tx_credit -= 1

    def _error(self, why, restart):
        self.errors.append(why)
        self.resets += 1
        self._down()
        restart()
