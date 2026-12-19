# Results

All six protocols drawn (`draw.md`) run as programs on the unchanged chip:
`src/` and `info.yaml` are the same at the draw commit and at these results.
Each was checked three ways: its model test, a stock sigrok decoder reading
the pins (with a broken case that sigrok must then read differently), and
the RTL in lockstep with the model on every clock. None was run on the gate
netlist (the tests skip at gate level), and none on silicon.

| Protocol | Words, engines | sigrok decoder | Model | RTL lockstep | What it does not do |
| --- | --- | --- | --- | --- | --- |
| ps2_device | 64, a pair | ps2: 1c a5 00 ff, parity ok | 11 pass, 10 to 16.7 kHz, host inhibit and mid frame abort with the byte resent | pass, 56,000 clocks | no host to device commands; one extra idle clock after each byte |
| i2s_tx | 27, one | i2s: every sample at 48, 192 and 312.5 kHz frames | 5 pass | 2 pass, live SPI streaming | 16 bit stereo only; controller only |
| miller_tx | 30, one | miller: every bit string, 1 to 64 bits | 5 pass, up to 3.75 Mbaud | 2 pass | transmit only; standard Miller, not ISO 14443 modified Miller |
| cec | 38, a pair | cec: `14:36`, header and data acked | 3 pass, a follower that acks and one that does not | pass, 9,360 clocks | initiator only, the follower is a model; no arbitration or retries; run on a slowed model clock |
| dcf77_tx | 23, one | dcf77: a whole minute, all fields and parities | pass, on a clock scaled to 1 ms, plus the 60 MHz NCO setting checked | pass, 4 scaled seconds | the trace is scaled, not 60 MHz real time |
| usb_ls_device | 31 + 57, all three | usb_packet: SETUP, DATA0, ACK, IN, DATA1, ACK, status stage | 11 pass; turnaround 127 clocks (3.17 bit times) | 2 pass, host over the real SPI port | the host builds every reply; no CRC check inside the turnaround; one descriptor, no full enumeration |

Every number above is from `results_<protocol>.md`, which gives the test
commands and the limits in full. Two needed an engine pair (64 words) and
the USB device all three engines; four fit one 32 word bank.
