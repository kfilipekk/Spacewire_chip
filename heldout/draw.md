# The draw

drand quicknet round 34939012 (2026-12-18T19:00:00Z), the same from both
relays `tools/heldout.py` uses:

```
randomness 14bc9ebf79671fd3040cd41100691758c85601b20298b220e0d5c117b9d280c7
signature  83025a5a13dd581b58ad0597201797e71bc06396fff13f2ab2969798cd19fa96c35c3c18b3aaedb00a6044083a778d03
```

`python3 tools/heldout.py` gives, in order:

1. ps2_device
2. i2s_tx
3. miller_tx
4. cec
5. dcf77_tx
6. usb_ls_device

All six have a sigrok decoder (ps2, i2s, miller, cec, dcf77, usb_packet),
so each is judged by a decoder written by someone else. Results, whatever
they are, go in `results.md`.
