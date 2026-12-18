#the held out protocol trial: six protocols drawn from heldout/candidates.txt
#by a drand round that did not exist when the list was committed. the list's
#sha256 is checked first, so neither the list nor the draw can move after
#
#python3 tools/heldout.py              fetch the round and print the draw
#python3 tools/heldout.py <randomness>  the same from a randomness given

import hashlib
import json
import os
import sys
import urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
LIST = os.path.join(HERE, "..", "heldout", "candidates.txt")
SHA = "73f4c88452d7eebb145dd45582617fe93b0722c94ef2288ed2b673a514480bd1"
CHAIN = "52db9ba70e0cc0f6eaf7803dd07447a1f5477735fd3f661792ba94600c84e971"  #quicknet
ROUND = 34939012   #2026-12-18T19:00:00Z
DRAW = 6
RELAYS = ["https://api.drand.sh", "https://drand.cloudflare.com"]


def candidates():
    raw = open(LIST, "rb").read()
    assert hashlib.sha256(raw).hexdigest() == SHA, "candidates.txt is not the committed list"
    return [line.split(":")[0] for line in raw.decode().splitlines() if line.strip()]


def randomness():
    for r in RELAYS:
        try:
            with urllib.request.urlopen(f"{r}/{CHAIN}/public/{ROUND}", timeout=20) as f:
                d = json.load(f)
            assert d["round"] == ROUND
            return d["randomness"]
        except Exception as e:  # noqa: BLE001
            print(f"{r}: {e}", file=sys.stderr)
    sys.exit("no relay gave the round")


def draw(rand, names):
    left, picks = list(names), []
    for i in range(DRAW):
        h = hashlib.sha256(bytes.fromhex(rand) + i.to_bytes(4, "big")).digest()
        picks.append(left.pop(int.from_bytes(h, "big") % len(left)))
    return picks


def main():
    names = candidates()
    rand = sys.argv[1] if len(sys.argv) > 1 else randomness()
    print(f"round {ROUND} randomness {rand}")
    for p in draw(rand, names):
        print(p)


if __name__ == "__main__":
    main()
