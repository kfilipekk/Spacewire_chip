# Held out result: miller_tx

- Status: pass (model + sigrok and RTL lockstep).
- Program: `programs/miller_tx.pasm`, 30 of 32 words, 1 engine (unpaired), 7 static WCET checks passed (`tools/pasm.py --wcet`).
- What works: standard Miller (delay) modulation transmit, LSB first, arbitrary frame lengths (`nbits >= 1`) across 32-bit word boundaries (`pull ifempty`), zero-jitter edge placement (every edge 1 clock after `wait tick`), automatic start `0`, stop `0`, and 3 idle bit cells between back-to-back frames.
- Rates tested at 60 MHz: 106 kbaud (sigrok default, fractional NCO), 1 Mbaud, 1.5 Mbaud (RTL SPI stream), and 3.75 Mbaud (exact 8 clocks/half-bit ceiling).
- Sigrok check (`tools/test_heldout_miller_tx.py`, 5/5 passed): stock `sigrok-cli` decoder `miller` (`edge=either`) matches all sent bitstrings with zero `ERROR` annotations across 1-, 7-, 8-, 16-, 32-, 40-, and 64-bit frames at 106 kbaud, 1 Mbaud, and 3.75 Mbaud; at 3.75 Mbaud every intra-frame edge delta is exactly 16, 24, or 32 clocks.
- Negative checks: flipping one half-bit interval in the VCD trace and replacing word 18 (`jmp f, zero_edge`) with `nop` both cause sigrok to disagree with the sent bitstrings.
- RTL lockstep (`test/test_heldout_miller_tx.py`, 2/2 passed): matches `tools/iss.py` clock for clock on a 16-bit frame at 3.75 Mbaud (400 clocks) and on live SPI-streamed 40-bit plus 8-bit back-to-back frames at 1.5 Mbaud (2880 clocks).
- Limits:
  - Rate ceiling is 8 clocks per half-bit (16 clocks/bit, 3.75 Mbaud at 60 MHz) due to the 8-clock worst-case path between consecutive `wait tick` instructions.
  - Implements standard Miller (`edge=either`), not pulse-based ISO 14443A modified Miller (`edge=falling`); transmit only, no receiver or reply framing.
  - Requires `nbits >= 1`; `nbits = 0` still pulls a dummy data word.
  - Frames always add start `0`, stop `0`, and 3 idle bit cells (3.5 bit cells after the stop `0` boundary) to trigger sigrok's 3-bit EOM timeout cleanly between frames.
  - Multi-word frames (> 32 bits) require the host to refill the 2-deep TX FIFO (4-deep with `fjoin_tx`) before `pull ifempty` every 32 bits, or the bit cell stretches; output pin must start low to match `isr = 0`, and idle polarity after a frame follows edge parity.
