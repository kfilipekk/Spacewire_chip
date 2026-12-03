#ax.25 frames from what ax25_rx pushes. runs under cpython and micropython.
#
#a byte comes in bits 31:24 with the rest 0. at every flag the program
#pushes its crc inverted, 0xffff in the top half, and starts the crc again.
#the crc has then run over the frame, its fcs, and the flag's first six
#bits (0 then five ones) before the sixth one gave the flag away, so a good
#frame leaves RESIDUE. the host checks that, and the fcs again on its own

POLY = 0x8408  #crc-16/x.25, lsb first
MIN_FRAME = 17  #two addresses, control and fcs


def crc_bits(crc, bits):
    for b in bits:
        crc = (crc >> 1) ^ (POLY if (crc ^ b) & 1 else 0)
    return crc


def fcs(data):
    #crc-16/x.25: init and xorout ffff, sent low byte first
    crc = 0xFFFF
    for byte in data:
        crc = crc_bits(crc, [(byte >> i) & 1 for i in range(8)])
    return crc ^ 0xFFFF


#a good frame and its fcs leave 0xf0b8, then the flag's six bits go in
RESIDUE = crc_bits(0xF0B8, [0, 1, 1, 1, 1, 1])


def frames(words):
    #(bytes, chip crc good) for each run of bytes between two flags long
    #enough to be a frame
    out, cur = [], []
    for w in words:
        if w & 0xFFFFFF:
            if len(cur) >= MIN_FRAME:
                out.append((bytes(cur), (~w & 0xFFFF) == RESIDUE))
            cur = []
        else:
            cur.append(w >> 24)
    return out


def call(field):
    #a callsign from its seven address bytes, with the ssid if not 0 and a
    #star once a digipeater has repeated it
    name = "".join(chr(b >> 1) for b in field[:6]).strip()
    ssid = (field[6] >> 1) & 15
    if ssid:
        name += "-%d" % ssid
    return name


def parse(frame):
    #a ui frame with its fcs on the end into its parts, None if the fcs
    #is wrong or it is not a frame
    if len(frame) < MIN_FRAME or fcs(frame[:-2]) != frame[-2] | (frame[-1] << 8):
        return None
    body, addrs, i = frame[:-2], [], 0
    while True:
        field = body[i:i + 7]
        if len(field) < 7:
            return None
        addrs.append(field)
        i += 7
        if field[6] & 1:
            break
    if len(addrs) < 2 or len(body) < i + 2:
        return None
    path = [call(a) + ("*" if a[6] & 0x80 else "") for a in addrs[2:]]
    return {"dest": call(addrs[0]), "src": call(addrs[1]), "path": path,
            "control": body[i], "pid": body[i + 1], "info": bytes(body[i + 2:])}


def tnc2(p):
    #the usual one line form, RS0ISS>CQ,ARISS:info
    head = ",".join([p["src"] + ">" + p["dest"]] + p["path"])
    return head + ":" + p["info"].decode("ascii", "replace")
