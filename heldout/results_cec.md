# held out protocol cec results

- `programs/cec.pasm` is an hdmi cec initiator on one open drain pin: 38 words, so `pair=True` on engine 0 borrows bank 1 of engine 1; only engine 0 runs.
- the host pushes one word per block: bit 31 start bit, bits 30:23 the byte msb first, bit 22 eom (1 last block, 0 more blocks). one word comes back per block with bit 0 the ack line (0 acked, 1 not acked).
- the nco gives one 0.1 ms tick: start bit 3.7 ms low and 4.5 ms total, data bit 2.4 ms with 0.6 ms low for 1 and 1.5 ms low for 0; the follower samples at 1.05 ms and pulls ack low for 1.5 ms.
- model pytest: 3 passed. frame header 0x14 plus data 0x36, follower acks both blocks, host reads ack words `[0, 0]`, follower frames bytes `[0x14, 0x36]` eoms `[0, 1]` acks `[True, True]`.
- sigrok-cli decoder cec on the vcd: frame `14:36`, bytes `0x14` and `0x36`, EOM=N then EOM=Y, two ACK, no NACK, zero warnings, exact section `HDR: Recording_1, Playback_1 | OPC: STANDBY | R: ACK`.
- broken case: flipping bit 7 of the header in the trace changes the sigrok bytes to `0x94` and `0x36`, different from what was sent.
- follower at address 5 does not ack a frame for destination 4: host reads ack words `[1, 1]` and follower records bytes `[0x14, 0x36]` with acks `[False, False]`.
- rtl cocotb lockstep: 1 test passed, 9360 clocks, rtl and model agree every clock, same ack words `[0, 0]` and same follower frame as the model.
- rate tested: 160 khz model clock with 16 clocks per 0.1 ms tick, so the 2 block frame runs 8400 clocks; this scaling keeps the model and icarus run short; the same program header gives the 60 mhz nco setting, which was not simulated.
- limit: the initiator samples the ack at 11 ticks (1.1 ms), not 1.05 ms, because the nco tick is 0.1 ms.
- limit: 38 words exceed the 32 word single engine bank, so engine 0 must be paired with engine 1's bank.
- limit: only the initiator is on chip; the follower and its ack are a model device in the tests, not a chip program. no retransmission, arbitration, or error counters are implemented.
- limit: real 60 mhz timing and the sigrok check on larger frames or other addresses were not run.
