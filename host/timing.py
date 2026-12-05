#two way time transfer and cable length from what tt_ping and tt_echo
#answer. runs under cpython and micropython.
#
#times are the chip's 24.8 clocks. a send is the deadline the engine
#pushed, and the edge is on the pad TX_LAT clocks after it, exactly. a
#receive is a tdc stamp, to a tap, and fix (TdcCal.fix with the chip's
#recip, see tdc_cal.py) takes it to its tap's middle

C = 299792458.0
VF = 0.66      #velocity factor of a solid polyethylene coax
TX_LAT = 3     #clocks from a deadline to the edge on the pad


def span(a, b):
    #b - a in clocks, stamps wrap at 2^24 clocks
    d = (b - a) & 0xFFFFFFFF
    if d >> 31:
        d -= 1 << 32
    return d / 256


def flight(sent, got, fix=None):
    #clocks from an edge leaving one pad to its stamp at the other, on
    #the receiver's clock less the sender's
    t = span(sent + (TX_LAT << 8), got)
    if fix:
        t += fix(got)
    return t


def length(rt, ref, period_s, vf=VF):
    #metres of a cable looped at the far end, so the edge runs it twice.
    #ref is the round trip with no cable: pads, board and the tdc's offset
    return (rt - ref) * period_s * vf * C / 2


def two_way(t1, t2, t3, t4, fix_m=None, fix_s=None):
    #sync out of the master at t1, in at the slave at t2, the answer out of
    #the slave at t3 and back in at t4, each on its own clock. gives the
    #slave's clock less the master's and the one way delay, in clocks, for a
    #path the same both ways. offsets have to be under 2^23 clocks, the
    #seconds come from somewhere else
    ms = flight(t1, t2, fix_s)
    sm = flight(t3, t4, fix_m)
    return (ms - sm) / 2, (ms + sm) / 2
