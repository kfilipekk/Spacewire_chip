#a pulse per second on uo[2] at another chip's second, white rabbit style:
#the offset from the two way exchange (timing.py), the whole clocks of it by
#an engine deadline (programs/pps_out) and the rest by the dtc code nearest
#it from the stage weights (dtc_cal.py). the edge comes back through the
#loop back on tdc channel 2, and from then on the code picked is the one
#measured nearest. runs under cpython and micropython.
#
#delays are ps over code 0, as DtcCal has them. the loop back reads an edge
#to a tap, so a code measured beats the weights' sum once the weights are
#off by more than that, and the dtc's unit is the floor either way


def place(second, offset):
    #the slave's deadline for the master's second, both 24.8 on their own
    #timebases, and the fraction of a clock after it. offset is the slave's
    #clock less the master's in clocks, as two_way gives it
    t = second / 256 + offset
    whole = int(t // 1)
    return (whole << 8) & 0xFFFFFFFF, t - whole


class Pps:
    def __init__(self, cal, trim=0.0):
        self.cal = cal
        self.period = cal.period_ps
        self.trim = trim    #ps channel 2 reads late against channel 1
        self.seen = {}      #code -> ps over code 0 through the loop back

    def est(self, code):
        #what a code measured, else its weights moved by the error of the
        #measured code nearest it in delay
        if code in self.seen:
            return self.seen[code]
        d = self.cal.delay(code)
        if not self.seen:
            return d
        near = min(self.seen, key=lambda c: abs(self.cal.delay(c) - d))
        return d + self.seen[near] - self.cal.delay(near)

    def pick(self, frac):
        #(clocks on, code) for an edge frac of a clock after a deadline: the
        #codes thought just under and just over it, each tried once, then
        #the one measured nearest. past the last code, the next clock's 0
        want = frac * self.period
        under = [c for c in range(1 << len(self.cal.w)) if self.est(c) <= want]
        over = [c for c in range(1 << len(self.cal.w)) if self.est(c) > want]
        near = [max(under, key=self.est)] if under else []
        near += [min(over, key=self.est)] if over else []
        near.sort(key=lambda c: abs(self.est(c) - want))
        code = next((c for c in near if c not in self.seen), None)
        if code is None:
            code = min(self.seen, key=lambda c: abs(self.seen[c] - want))
        if self.period - want < abs(self.est(code) - want):
            return 1, 0
        return 0, code

    def back(self, code, stamp, fix):
        #the loop back's stamp of an edge sent with code: its ps after the
        #clock it left on, less code 0's, kept near what was expected
        t = ((stamp & 0xFF) / 256 + fix(stamp)) * self.period - self.trim
        d = (t - self.cal.base) % self.period
        d += round((self.est(code) - d) / self.period) * self.period
        self.seen[code] = d
        return d
