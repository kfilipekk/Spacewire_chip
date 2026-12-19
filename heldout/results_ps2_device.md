# Held out protocol: ps2_device
`programs/ps2_device.pasm` is 64 words on engine 0 with `pair=True`; it borrows the next bank, so engine 1 stays stopped.
It drives CLK on uio[0] (pin 10) and DATA on uio[1] (pin 11), both open drain; the host sets dirs, od and out high on both pins.
Host: push one scancode byte (bits 7:0) per word to engine 0 TX FIFO (2 deep). Config: side_base 10, side_n 1, side_opt;
set_base 11, set_count 1; out_base 11, out_count 1; in_base 10; jmp_pin 10; nco_inc = 2^32 / half period.
Frame: start 0, 8 data bits LSB first, odd parity, stop 1, 11 clocks. DATA changes while CLK is high; host samples on CLK falling.
One idle clock with DATA high follows each frame; the host ignores it and sigrok's ps2 decoder needs it to close the word.
Host CLK low before a frame blocks the start; CLK low before the 10th falling clock aborts and the whole byte is sent again.
Model tests (`tools/test_heldout_ps2_device.py`): 11 passed. Rates tested on the model: 10.0, 12.5, 15.0 and 16.7 kHz.
Host model got 1c a5 00 ff; pre-frame inhibit worked; aborts after 4 and 9 bits resent the byte whole with no bad frames.
Sigrok `ps2` decoded 1c a5 00 ff with parity OK. One flipped data bit decoded as 14 with parity error.
Changing one program word (`set x, 19` to `set x, 18`) gave different decoded bytes.
RTL lockstep (`test/test_heldout_ps2_device.py`): passed, 56000 clocks, RTL matched the model every clock.
Host pulled CLK low at clock 3000.37 and released at 9000.37; byte 1c aborted after one start clock and was resent whole.
The RTL test is `@cocotb.test(skip=GL)` and runs only at 15 kHz.
Limits: the 64 word program fills an engine pair (engine 0 runs, engine 1 bank borrowed).
The trailing idle clock with DATA high is extra, not typical PS/2, and adds one clock after each byte.
Host CLK low at or after the 10th falling clock is not treated as an abort; no host-to-device commands or clock stretching are handled.
The host TX FIFO holds 2 bytes; no resend if the host does not release CLK; all checks are model or RTL lockstep, not silicon.
