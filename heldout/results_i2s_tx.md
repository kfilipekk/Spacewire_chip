# Held out result: `i2s_tx`

- Status: pass (model, sigrok `i2s`, and RTL lockstep).
- Program: `programs/i2s_tx.pasm`, 27 words (of 32), 1 engine (`pair=False`), `.side_set 2 opt` for SCK and WS, `out pins, 1` for SD.
- What works: Philips-format 16-bit stereo I2S transmit, MSB first, WS toggling 1 SCK period before each word's MSB (low = left, high = right), SD and WS changing on SCK falling and stable on SCK rising, host pushing 32-bit `(left << 16) | right` words, and clean stall/resume with SCK=0 WS=0 on TX underrun.
- Rates tested (at 60 MHz, two NCO ticks per SCK period):
  - 48 kHz stereo 16-bit: SCK = 1,536,000.0 Hz (39 or 40 clocks/bit, mean 39.0625, NCO 219902326).
  - 192 kHz stereo 16-bit: SCK = 6,144,000.0 Hz (9 or 10 clocks/bit, mean 9.7656, NCO 879609302).
  - 312.5 kHz stereo 16-bit: SCK = 10,000,000.0 Hz (exact 6 clocks/bit, 3 clocks/half-period, NCO 1431655765).
- Sigrok (`tools/test_heldout_i2s_tx.py`, 5/5 passed): `sigrok-cli -P i2s` decodes all 12 samples (6 stereo frames) with 0 warnings at 48 kHz, 192 kHz, 312.5 kHz, and across a 3000-clock TX FIFO pause/resume; a passive Philips I2S receiver matches all samples with 0 SD/WS changes on SCK rising. Broken checks fail as required: flipping 1 bit on SD changes frame 0 left by bit 12, and changing 1 program word (`set x, 14` to `set x, 13` on right) causes mismatched samples and sigrok word-length warnings.
- RTL lockstep (`test/test_heldout_i2s_tx.py`, 2/2 passed): clock-for-clock match with `tools/iss.py` at 48 kHz (5400 clocks, 4 frames / 8 samples with live host SPI streaming, SCK = 1,536,000.0 Hz) and 192 kHz (1500 clocks, 4 frames / 8 samples with `fjoin_tx=True`, SCK = 6,144,000.0 Hz).
- Limits:
  - Fixed to 16-bit stereo words packed two samples per 32-bit TX word; 24-bit words would require a modified program pulling one TX word per channel.
  - Hard floor of 3 system clocks per SCK half-period (10 MHz SCK / 312.5 kHz 16-bit stereo max); on frames after the first, left MSB updates 1 clock (16.7 ns) after SCK falls because `pull block` runs on the falling edge before `out pins, 1`.
  - Non-integer NCO divisors have 1-clock (16.7 ns peak-to-peak) SCK period jitter (39/40 clocks at 48 kHz, 9/10 at 192 kHz), as outputs stay on the 60 MHz clock grid.
  - Controller-mode transmit only (no external SCK/WS target mode, no MCLK output); gate-level simulation (`GATES=yes`) was not run.
