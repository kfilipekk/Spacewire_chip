# Held out protocol trial

The question the competition asks first is whether the chip can be
reprogrammed for protocols it was not designed for. Picking those protocols
ourselves proves little, so six are drawn at random from a list fixed before
the randomness existed.

`candidates.txt` lists 24 protocols this repo had no program for when it was
committed, each with the independent checker its result is judged by, a
sigrok decoder where one exists. Its sha256 is
`73f4c88452d7eebb145dd45582617fe93b0722c94ef2288ed2b673a514480bd1`.

The draw is drand quicknet round 34939012, published at
2026-12-18T19:00:00Z, after this commit was pushed. `tools/heldout.py`
checks the list's hash, fetches the round and picks six without
replacement, each pick `sha256(randomness || i)` modulo what is left.
Anyone can run it and get the same six.

For each protocol drawn, the result is reported whatever it is: a program
that passes its checker on the model, the RTL in lockstep and the gate
netlist, or the reason it does not fit (most likely the 32 word bank, or 64
for an engine pair). The results go in `results.md` once they exist.
