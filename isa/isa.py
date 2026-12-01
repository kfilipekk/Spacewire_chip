#the instruction set in one place. the assembler, the model and the vhdl
#constants all come from here, so they cannot drift apart. see docs/isa.md

#instruction word: op[15:13] d[12:9] arg[8:0]
OP_JMP, OP_WAIT, OP_IN, OP_OUT, OP_FIFO, OP_MOV, OP_SET, OP_EXT = range(8)
OPS = {"jmp": OP_JMP, "wait": OP_WAIT, "in": OP_IN, "out": OP_OUT,
       "mov": OP_MOV, "set": OP_SET, "ext": OP_EXT,
       "push": OP_FIFO, "pull": OP_FIFO, "irq": OP_FIFO}

JMP_COND = ["always", "!x", "x--", "!y", "y--", "x!=y", "pin", "f"]

WAIT_SRC = ["gpio", "pin", "irq", "event"]
WAIT_EVENT = ["tick", "time", "stamp", "txne", "rxnf"]

IN_SRC = ["pins", "x", "y", "null", "stamp", "tb", "isr", "osr"]
OUT_DST = ["pins", "x", "y", "null", "pindirs", "pc", "t", "isr"]

FIFO_SUB = ["push", "pull", "irq"]

MOV_DST = ["pins", "x", "y", "t", "pc", "isr", "osr", "to"]
MOV_OP = ["copy", "invert", "add", "sub"]
MOV_SRC = ["pins", "x", "y", "zero", "stamp", "tb", "isr", "osr"]

SET_DST = ["pins", "x", "y", "pindirs", "to", "stsel", "edge", "f"]

#ext arg[8:6], then flags in the low bits
EXT_SUB = ["sync", "stuff", "lc"]
EXT_FLAGS = {"sync": {"half": 1, "clear": 2},  #nco phase to 0 or half, loop rate cleared
             "stuff": {"in": 1},               #send a stuff bit, or take one in
             "lc": {"load": 1, "read": 2, "reset": 4}}  #crc from x, x from crc, line idle

EDGE_RISE, EDGE_FALL = 1, 2
STSEL_TDC = 32  #stsel 32 + k picks tdc channel k, below that a pin

ENGINES = 3      #each with a bank of 32 words, two pair up for 64
PINS = 20        #real pins and pin 19, two of them xored; the index space is 32
STAMP_FRAC = 8   #stamps are 24.8 fixed point clock cycles
SYNC = 1         #clocks from a pin being sampled to an engine seeing it
PPS = 18                 #ui[3], also tdc channel 0
XOR = 19                 #pin xa xor pin xb, for spacewire data and strobe
IN_ONLY = (0, 1, 2, 3, PPS, XOR)  #ui[7:4], the pps and the xor, never driven
OUT_ONLY = range(4, 10)  #uo[7:2], always driven
BIDIR = range(10, 18)    #uio[7:0], the only pins open drain applies to


def word(op, d, arg):
    assert 0 <= op < 8 and 0 <= d < 16 and 0 <= arg < 512, (op, d, arg)
    return (op << 13) | (d << 9) | arg


def split(w):
    return w >> 13, (w >> 9) & 0xF, w & 0x1FF


def side_delay(d, side_n, side_opt=False):
    #the top bits of d are side set, the rest delay. with opt the top bit
    #enables the side set, so the result is (enabled, value, delay)
    field = side_n + side_opt
    delay = d & ((1 << (4 - field)) - 1)
    if not field:
        return False, 0, delay
    side = d >> (4 - field)
    if side_opt:
        return bool(side >> side_n), side & ((1 << side_n) - 1), delay
    return True, side, delay
