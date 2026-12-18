#ccsds 301.0-b-4 time codes: cuc (3.2) and cds (3.3), each a p-field
#(preamble) and a t-field, big endian as sent. level 1 is the 1958 january 1
#tai epoch, level 2 an epoch the agency picks. runs under micropython too
#
#cuc: p-field bit 0 the extension flag, 1-3 the id (001 level 1, 010 level
#2), 4-5 coarse octets less one, 6-7 fine octets. a second octet, with bit
#0 set in the first, adds 0-3 coarse octets in its bits 1-2 and 0-7 fine in
#3-5. coarse is whole seconds, fine a binary fraction of one.
#cds: p-field bit 0 the extension flag, 1-3 100, 4 the epoch (0 level 1, 1
#level 2), 5 the day's length (0 16 bits, 1 24), 6-7 the rest of a
#millisecond (00 none, 01 microseconds in 16 bits, 10 picoseconds in 32).
#then the day from the epoch, the milliseconds of the day, and that

DAY_S = 86400
SUB_BITS = {0: 0, 1: 16, 2: 32}   #cds 6-7 to the submillisecond field's bits
SUB_UNIT = {0: 1, 1: 1000, 2: 1000000000}  #counts a millisecond


def _be(v, n):
    return bytes((v >> (8 * (n - 1 - i))) & 0xFF for i in range(n))


def _int(b):
    v = 0
    for x in b:
        v = (v << 8) | x
    return v


def cuc_encode(seconds, frac=0, coarse=4, fine=2, level=1):
    #whole seconds from the epoch and a fraction of one, 0 <= frac < 1, or
    #frac as an int already in units of 2^-(8 * fine)
    assert 1 <= coarse <= 7 and 0 <= fine <= 10 and level in (1, 2)
    if isinstance(frac, float):
        f = int(frac * (1 << (8 * fine)) + 0.5)
        if f >> (8 * fine):           #rounded up to the next second
            seconds, f = seconds + 1, 0
    else:
        f = frac
    assert 0 <= seconds < 1 << (8 * coarse) and 0 <= f < 1 << (8 * fine)
    c1, f1 = min(coarse, 4) - 1, min(fine, 3)
    ext = coarse > 4 or fine > 3
    p = bytes([(ext << 7) | (level << 4) | (c1 << 2) | f1])
    if ext:
        p += bytes([((coarse - 4 if coarse > 4 else 0) << 5) | ((fine - 3 if fine > 3 else 0) << 2)])
    return p + _be(seconds, coarse) + _be(f, fine)


def cuc_decode(b):
    #(seconds, fine as an int, fine octets, level), and fine / 2^(8 * fine
    #octets) is the fraction
    p = b[0]
    level = (p >> 4) & 7
    assert level in (1, 2), "not a cuc p-field"
    coarse, fine, k = ((p >> 2) & 3) + 1, p & 3, 1
    if p >> 7:
        coarse += (b[1] >> 5) & 3
        fine += (b[1] >> 2) & 7
        k = 2
    assert len(b) == k + coarse + fine, "t-field length"
    return _int(b[k:k + coarse]), _int(b[k + coarse:]), fine, level


def cds_encode(day, ms, sub=0, res=2, day24=False, level=1):
    #day from the epoch, milliseconds of the day (to 86400999 for a day with
    #a leap second), and sub of the millisecond in res's unit: 0 none, 1
    #microseconds, 2 picoseconds
    assert res in SUB_BITS and level in (1, 2)
    assert 0 <= day < 1 << (24 if day24 else 16) and 0 <= ms < DAY_S * 1000 + 1000
    assert 0 <= sub < SUB_UNIT[res]
    p = bytes([(0b100 << 4) | ((level - 1) << 3) | (day24 << 2) | res])
    return p + _be(day, 3 if day24 else 2) + _be(ms, 4) + _be(sub, SUB_BITS[res] // 8)


def cds_decode(b):
    #(day, ms of the day, sub of the ms, res, level)
    p = b[0]
    assert (p >> 4) & 7 == 0b100 and not p >> 7, "not a cds p-field"
    level, day24, res = ((p >> 3) & 1) + 1, (p >> 2) & 1, p & 3
    assert res in SUB_BITS, "reserved submillisecond length"
    n = 3 if day24 else 2
    assert len(b) == 1 + n + 4 + SUB_BITS[res] // 8, "t-field length"
    return _int(b[1:1 + n]), _int(b[1 + n:5 + n]), _int(b[5 + n:]), res, level


def cds_from_ps(t_ps, day24=False, level=1):
    #picoseconds from the epoch on a scale with no leap seconds, as tai is
    ms, sub = divmod(t_ps, 1000000000)
    day, ms = divmod(ms, DAY_S * 1000)
    return cds_encode(day, ms, sub, 2, day24, level)


def cds_to_ps(b):
    day, ms, sub, res, _ = cds_decode(b)
    return ((day * DAY_S * 1000 + ms) * 1000000000) + sub * (1000000000 // SUB_UNIT[res])
