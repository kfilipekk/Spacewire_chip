#spacewire time codes on a deadline and their arrival to a tap.
#programs/spw_tc.pasm sends a code on the d and s pins spw_tx_yield.pasm
#sends data on, programs/spw_tc_stamp.pasm stamps one in. runs under
#micropython too
#
#times are 24.8 clocks on each chip's own timebase. the tick goes up at
#the second, the deadline is lead clocks on, and the code's first edge,
#strobe rising, leaves the pad TX_LAT clocks after the deadline, exactly.
#the far end's stamp of it, less TX_LAT, the lead and the path, is the
#second on the far end's timebase

from timing import span

M32 = 0xFFFFFFFF
TX_LAT = 6       #clocks from the deadline to the esc's edge on the pad
LEAD = 250       #clocks from the tick to the deadline: a word and a null
NULL = [0, 1, 1, 1, 0, 1, 0, 0]  #after an even character, as sent


def code_word(t):
    #spw_tc's third word: a null, the esc, the time and a null to end on an
    #even character, 30 bits lsb first
    p = bin(t & 0xFF).count("1") & 1
    bits = NULL + [0, 1, 1, 1, 1, 0] + [(t >> i) & 1 for i in range(8)] + [p] + NULL[1:]
    return sum(b << i for i, b in enumerate(bits))


def words(second, t, lead=LEAD):
    #all three for a code at second, whole clocks
    return [second & M32, (second + (lead << 8)) & M32, code_word(t)]


def sent(second, lead=LEAD):
    #when the code's first edge is on the pad
    return (second + ((lead + TX_LAT) << 8)) & M32


def one_way(second, stamp, path, fix=None, lead=LEAD):
    #the far end's clock less the sender's, in clocks, from one code and a
    #path taken as known, clocks
    d = span(sent(second, lead), stamp)
    if fix:
        d += fix(stamp)
    return d - path


def two_way(t1, t2, t3, t4, fix_a=None, fix_b=None):
    #a code from a at t1 in at b at t2, one from b at t3 in at a at t4, each
    #a sent() or a stamp on its own chip: b's clock less a's and the path,
    #clocks, for a path the same both ways
    ab = span(t1, t2) + (fix_b(t2) if fix_b else 0)
    ba = span(t3, t4) + (fix_a(t4) if fix_a else 0)
    return (ab - ba) / 2, (ab + ba) / 2
