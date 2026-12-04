#programs/m1553_rt.pasm as a remote terminal on the model, against a bus
#controller written here: its own manchester ii encoder for the commands
#and data, its own decoder for the answers, and the response time measured
#as the standard has it, from the mid bit zero crossing of the last word's
#parity to the mid sync zero crossing of the status

import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "host"))
from iss import Chip, Waveform  # noqa: E402
from pasm import assemble  # noqa: E402
from pemu import m1553_data, m1553_parity, m1553_rt_define, m1553_status  # noqa: E402

HERE = os.path.dirname(__file__)
RXA, TXA = 0, 4   #transceiver outputs on ui[4:5], tx and tx-bar on uo[2:3]
HALF = 30         #clocks a half bit at 60 mhz, 1 mbit/s
ECHO = 12         #clocks of transceiver delay, the rt hears itself
SPI = 240         #clocks the host takes for one fifo access, 4 us
RT = 5
NS = 1000 / 60    #ns a clock


def command(rt, tr, sa, wc):
    return (rt << 11) | (tr << 10) | (sa << 5) | (wc & 31)


def halves(sync, word, parity=None):
    #40 half bits, 1 the bus positive. command/status sync positive first
    if parity is None:
        parity = m1553_parity(word)
    out = [1, 1, 1, 0, 0, 0] if sync else [0, 0, 0, 1, 1, 1]
    for b in [(word >> (15 - i)) & 1 for i in range(16)] + [parity]:
        out += [b, 1 - b]
    return out


class Bus:
    #what the rt's receiver puts out: the controller's words, or the rt's
    #own transmit a little later, a transceiver hearing its own output
    def __init__(self, chip, wave):
        self.chip, self.wave = chip, wave

    def drive(self, n, pad):
        v = self.wave.word(n) & 3
        tr = self.chip.trace
        if n >= ECHO:
            p = tr[n - ECHO] >> TXA
            v |= (p & 1) | ((p >> 1) & 1) << 1
        return 3 << RXA, v << RXA


def rt_words(trace, t0, t1, half):
    #the controller's decoder: words on tx between two times, each found
    #from its mid sync crossing and sampled a quarter bit into each half.
    #gives (sync, word, parity ok, mid sync time in clocks)
    state = [((v >> TXA) & 1) - ((v >> (TXA + 1)) & 1) for v in trace]
    #trace[k] is what was driven over the clock before, so a change seen at
    #k happened on edge k - 1
    level = lambda t: state[min(len(state) - 1, int(t) + 1)]
    out, t = [], t0
    while t < t1:
        if level(t) == 0:
            t += 1
            continue
        first = level(t)
        k = int(t)
        while level(k) == first:
            k += 1
        mid = k  #mid sync crossing
        bits = []
        for i in range(17):
            a = level(mid + (3 + 2 * i + 0.5) * half)
            b = level(mid + (4 + 2 * i + 0.5) * half)
            assert a == -b != 0, ("no mid bit crossing", mid, i)
            bits.append(int(a > 0))
        word = sum(b << (15 - i) for i, b in enumerate(bits[:16]))
        out.append((int(first > 0), word, sum(bits) % 2 == 1, mid))
        t = mid + 38 * half  #into the next sync, or idle
    return out


def run(msgs, speed=1.0, rt=RT, gap=7, stage=True, clocks=HALF):
    #each message is (words, data to stage for transmit). words are
    #(sync, word) or (sync, word, parity). the controller leaves room for
    #the answer it expects and 10 us more before the next command
    half = clocks / speed
    wave = Waveform()
    t = 50.37
    plan = []
    for words, tx in msgs:
        start = t
        for w in words:
            lvl = None
            for h in halves(*w):
                if h != lvl:
                    wave.edge(RXA, t, h)
                    wave.edge(RXA + 1, t, 1 - h)
                    lvl = h
                t += half
        wave.edge(RXA, t, 0)
        wave.edge(RXA + 1, t, 0)
        last_parity = t - half  #the mid bit crossing of the last parity bit
        plan.append((start, last_parity, list(tx)))
        t += (14 + 20 * (len(tx) + 1)) * 2 * clocks + 600
    chip = Chip(wave)
    chip.devices.append(Bus(chip, wave))
    prog = assemble(open(os.path.join(HERE, "..", "programs", "m1553_rt.pasm")).read(),
                    m1553_rt_define(rt))
    chip.load(0, prog.words)
    c = prog.config()
    c.update(pair=True, in_base=RXA, in_right=False, out_right=False, out_base=TXA,
             set_base=TXA, set_count=2, nco_inc=(1 << 32) // clocks, lc_in=True,
             lc_out=True, lc_diff=True, lc_poly=1)
    chip.config(0, **c)
    chip.start(0)
    #the host: keeps one status staged, feeds transmit data as there is
    #room, takes a word off the rx fifo when there is one, each access 4 us
    got, busy, k = [], 0, 0
    queue = []
    ends = [p[0] for p in plan[1:]] + [t]
    status = m1553_status(rt, gap=gap)
    while chip.n < t:
        n = chip.n
        if k < len(plan) and n >= plan[k][0] - 600:
            #before the command, between messages: the status and data
            #a status left from a message with no answer stays
            queue = [status] * (stage and not chip.eng[0].tx) + [m1553_data(d) for d in plan[k][2]]
            k += 1
        if not busy:
            if queue and len(chip.eng[0].tx) < Chip.FIFO:
                chip.push_tx(0, queue.pop(0))
                busy = SPI
            elif chip.eng[0].rx:
                got.append(chip.pop_rx(0))
                busy = SPI
        else:
            busy -= 1
        chip.step()
    while chip.eng[0].rx:
        got.append(chip.pop_rx(0))
    #what the controller heard after each message
    answers = []
    for (start, lp, _), end in zip(plan, ends):
        ws = rt_words(chip.trace, lp, end - 100, half)
        resp = (ws[0][3] - lp) * NS * HALF / clocks if ws else None
        answers.append(([(s, w, ok) for s, w, ok, _ in ws], resp))
    return answers, got


def bad(sync, word):
    return (sync, word, 1 - m1553_parity(word))


def raw(sync, word, parity=None):
    #a word as the engine pushes it
    if parity is None:
        parity = m1553_parity(word)
    return (1 << 17 if sync else 1 << 18) | (word << 1) | parity


RESP = []  #every response time measured, ns


def check(answers, want):
    for (ws, resp), w in zip(answers, want):
        assert ws == w, (ws, w)
        if w:
            RESP.append(resp)
            assert 4000 <= resp <= 7000, resp
    return [r for _, r in answers]


def status_word(rt=RT):
    return (1, rt << 11, True)


def test_rt_receive_one_word_and_32():
    for wc, n in ((1, 1), (0, 32)):
        data = [(0, 0x1111 * (i % 15)) for i in range(n)]
        cmd = command(RT, 0, 3, wc)
        answers, got = run([([(1, cmd)] + data, [])])
        check(answers, [[status_word()]])
        assert got == [raw(1, cmd)] + [raw(0, d) for _, d in data], [hex(g) for g in got]


def test_rt_transmit_words():
    for wc, n in ((3, 3), (0, 32)):
        data = [0xA5A5 ^ i for i in range(n)]
        answers, _ = run([([(1, command(RT, 1, 7, wc))], data)])
        check(answers, [[status_word()] + [(0, d, True) for d in data]])


def test_rt_ignores_other_address_broadcast_and_bad_parity():
    msgs = [([(1, command(6, 0, 3, 2)), (0, 1), (0, 2)], []),    #another rt
            ([(1, command(31, 0, 3, 1)), (0, 0x0BCA)], []),       #broadcast
            ([bad(1, command(RT, 1, 3, 1))], []),                 #bad parity
            ([(1, command(RT, 0, 3, 2)), (0, 7)], []),            #a word short
            ([(1, command(RT, 0, 3, 2)), (0, 7), bad(0, 8)], []),  #bad data parity
            ([(1, command(RT, 0, 4, 1)), (0, 9)], [])]            #then answers
    answers, got = run(msgs)
    check(answers, [[], [], [], [], [], [status_word()]])
    #the broadcast's data still reach the host
    assert raw(0, 0x0BCA) in got
    #nothing staged, no answer
    answers, _ = run([([(1, command(RT, 1, 3, 1))], [])], stage=False)
    check(answers, [[]])


def test_rt_messages_back_to_back_off_frequency():
    #the controller 0.5% fast and slow, receive and transmit in one run
    msgs = [([(1, command(RT, 0, 1, 2)), (0, 0x1234), (0, 0xFFFF)], []),
            ([(1, command(RT, 1, 2, 2))], [0x8001, 0x0000]),
            ([(1, command(9, 1, 2, 1))], []),
            ([(1, command(RT, 0, 1, 1)), (0, 0)], [])]
    want = [[status_word()], [status_word(), (0, 0x8001, True), (0, 0, True)], [],
            [status_word()]]
    for speed in (1.005, 0.995, 1.0):
        answers, _ = run(msgs, speed=speed)
        check(answers, want)


def test_rt_response_window():
    #every response measured above, against 4 to 12 us and notice 1's 7
    if not RESP:
        test_rt_receive_one_word_and_32()
        test_rt_messages_back_to_back_off_frequency()
    lo, hi = min(RESP), max(RESP)
    print(f"response {lo:.0f} to {hi:.0f} ns over {len(RESP)} messages")
    assert 4000 <= lo and hi <= 7000
