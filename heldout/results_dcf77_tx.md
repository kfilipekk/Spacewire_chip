# dcf77_tx

- works: `programs/dcf77_tx.pasm` sends 59 dcf77 bits a minute as high pulses on pin 4 (uo[2]): 100 ms for a 0, 200 ms for a 1, and no pulse in second 59. the host pushes two 32 bit words a minute (bits 0..31 then bits 32..58), built by the 59 bit helper with minute, hour, day, weekday, month and year in bcd and even parity p1, p2 and p3.
- words: 23 of 32, asserted by the test.
- engines: one, engine 0 in the tests, no pairing.
- rates tested: one model clock is treated as 1 ms (1000 clocks a second), 50 nco ticks a second, 20 ms tick = 20 clocks, nco_inc 214748365, vcd timescale 1 us with 1000 us a clock.
- 60 mhz nco setting: nco_inc 3579 gave a tick period within 2 clocks of 2^32 / 3579 = 1200046.7 clocks, within 0.01 ms of 20 ms, measured on the model.
- model and sigrok: 119000 clocks (119 s) sent two minutes. sigrok dcf77 decoded minute 45, hour 23, day 18, Friday, month 12, year 26, all parities OK, bits 0..58 equal to the sent word, and no warnings.
- broken case: one program word changed (`set x, 9` to `set x, 4`) makes sigrok read minutes 0 and different bits; the test asserts the fields and bits differ.
- rtl lockstep: `test/test_heldout_dcf77_tx.py` passed at 4000 clocks (4 s scaled): rtl and model match every clock, the 4 pulses are 1000 clocks apart, and their widths are 100 or 200 clocks within 4 clocks.
- limits: dcf77 is one way, so there is no device side, ack or inhibit to test.
- limits: the model trace is scaled, not at 60 mhz; the 60 mhz nco check covers one tick period on the model only.
- limits: the rtl test covers 4 seconds, not a full minute, because 4000 clocks took 26 s.
- limits: special bits 1..14 come from the host word (0 in the main test); second 59 is the automatic no pulse.
