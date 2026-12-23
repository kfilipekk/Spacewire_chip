# A space instrument on one tile

The chip is two things a spacecraft or a ground station needs, built from
the same three engines, the line code unit and three TDC channels that time
an edge to about 140 ps typical (93 ps fast, 224 ps slow in the routed v3.1
layout; 180 ps in the behavioural RTL model):

1. a radio ground station with no ADC: everything comes from the edges of a
   comparator. Doppler to a fraction of a hertz, which side of the sky a
   satellite is on from two antennas, GPS time, and CubeSat packets.
2. spacecraft buses: SpaceWire at the 10 Mbit/s a link starts at with its
   data to strobe skew measured and RMAP over it, MIL-STD-1553B, CSP over
   CAN, an I2C bus doctor, and two way time transfer to tens of picoseconds
   in the model (before board and transceiver asymmetry).

Every number here comes from the cycle exact model (`tools/iss.py`), which
the RTL matches clock for clock, and each piece has a lockstep test on the
RTL too. The front end beyond the comparator, mixers, filters, antennas and
cables, is not modelled; where it would limit a real system, that is said.

## One pass, all at once

The flagship run is one simulated overhead pass, ISS like, 420 km up and 60
degrees at its highest, of a 145.825 MHz beacon, with everything the three
engines can do together running together (`tools/test_pass.py`):

- the chip's clock is a cheap crystal, 25 ppm fast and warming 3 ppm more
  through the pass, and the GPS PPS on channel 0 has 20 ns of jitter and a
  receiver's sawtooth: engine 0 runs `pps_stamp`
- two antennas half a wavelength apart east to west share one LO down to a
  1 MHz IF, squared by comparators onto pins 0 and 1, 150 ps of jitter on
  every edge: engine 1 runs `freq_count` on the east antenna through TDC
  channel 1, engine 2 runs `aoa_phase` across channels 1 and 2. Both read
  channel 1 at once, since every engine has a stamp latch of its own.

The host fits the PPS stamps to UTC, scales the Doppler by the fitted rate,
fits the pass to the Doppler, and picks the side of the sky and the bearing
from the phase. The same pass mirrored to the west runs too.

| | crystal taken as 60 MHz | after GPS discipline |
| --- | --- | --- |
| Doppler, one 1 ms gate, rms | 26.7 Hz | 0.18 Hz |
| Doppler, fitted curve, worst | 43.6 Hz | 0.054 Hz |
| closest approach in UTC | 782 ms early | 0.13 ms |
| side of the sky, both passes | right | right |
| bearing, worst (az / el) | 1.45 / 0.45 degrees | 0.006 / 0.004 degrees |
| one IF edge in UTC | over 10 ms | 3.5 ns rms, 8.9 ns worst |

The east and west passes give Doppler readings the same to the bit and
opposite phases, which is the point: Doppler alone cannot tell them apart.
A single gate's worst error is 0.47 Hz, from the edge jitter; with none it
is 0.16 Hz. This is the model, every piece of which matches the RTL clock
for clock in its own lockstep test. The three engines together run on the
RTL in `one_pass_three_engines`, scaled to a PPS every 1500 clocks and a
2.5 MHz IF, with a host draining all three FIFOs over SPI: the RTL and the
model agree every clock, and the stamps, both gates and the phases land
within a tap of the truth. Packet decode needs two engines of
its own and an FM receiver's audio, so it is a second configuration of the
same tile, below.

![one pass](pass.svg)

## Part 1: a ground station with no ADC

### Doppler from edges

`programs/freq_count.pasm` is a reciprocal frequency counter. It stamps one
rising edge on a TDC channel, counts N more cycles on the same pin, and
stamps the last. The frequency is N over the time between the two stamps.
Nothing needs an ADC: a comparator turns the receiver's IF into a square
wave, and only the edges matter.

The resolution is one tap over the gate. A tap is about 140 ps typical
(180 ps in the behavioural model), so a 1000 cycle gate on a 1 MHz IF (1 ms)
resolves 0.14 ppm (0.18 ppm in the 180 ps model), or under 0.2 Hz.

A low earth orbit pass makes a Doppler S curve. For a 145.825 MHz beacon on
an ISS like orbit, 420 km up with a 60 degree pass, the shift runs from
about +3.5 kHz at rise to -3.5 kHz at set. The plot is that pass through the
model of the chip: 41 one millisecond gates from five minutes before closest
approach to five minutes after. The largest error is 0.21 Hz, about the tap
limit, and the zero crossing puts closest approach within a fraction of a
second of the truth. Closest approach is where the range rate, and so the
Doppler, crosses zero.

![doppler pass](doppler.svg)

The chip's own clock error would show up as a frequency error, so channel 0
stamps the GPS PPS: counting clocks between PPS edges measures the chip's
clock against GPS, and the host scales the readings by it, as below.

```sh
. scripts/env.sh && python3 tools/plot_doppler.py
```

### Time from GPS

`programs/pps_stamp.pasm` stamps each PPS edge on channel 0 next to
`freq_count`, and `host/discipline.py` fits the counts to UTC by least
squares, offset, rate and drift over a minute around the time asked.
Stamps wrap every 0.28 s and the host cannot read the 48 bit timebase, so
it unwraps each from the last pulse plus the seconds since at 60 MHz, fine
for a crystal under 14% off. `tools/test_gps.py` runs the pass above on a
crystal 25 ppm fast that warms 3 more, with a PPS of 20 ns rms jitter and
a slow 10 ns sawtooth, the model run only around each pulse and gate
(ten minutes is 3.6e10 clocks). Before is 60 MHz as it is, set to UTC once:

| | before | after |
| --- | --- | --- |
| Doppler, worst | 27.6 Hz | 0.24 Hz |
| closest approach | 0.48 s early | 1.3 ms |
| a stamp in UTC | 17 ms | 3.5 ns rms, 9 ns worst |

The rate is right to 3 ppb as it warms. Leaving the sawtooth in, without
qErr, takes UTC to 5.7 ns rms. Channel 0 has no ring, so no per tap table:
250 ps of INL and a line 5% off channel 1's cal cost 2e-12 in rate, 0.2 ns
in UTC. An LO on the crystal is 3.6 kHz off at 145.8 MHz, which the same
rate takes out (the model's LO is exact). The RTL matches four pulses 1200
clocks apart.

### Which side of the sky

A pass east of the station and its mirror west have the same range at every
moment, so the same Doppler. Two antennas 1.03 m apart east to west, half a
wavelength, tell them apart: one LO takes both to the 1 MHz IF and TDC
channels 1 and 2 take the two square waves, so the RF phase between the
antennas is the same share of the IF period between their edges.
`programs/aoa_phase.pasm` pushes the time from an east rise to the next west
rise, and `host/interferometer.py` averages them as phasors round the period
the Doppler gives, so times either side of a period at broadside give 0, not
half a turn. Through the model, both passes, 150 ps of jitter an edge and
about 200 times a 1 ms gate: the chip's Doppler readings of the two are the
same to the bit, within 0.42 Hz, and fit closest approach to 2 ms and the
maximum elevation to 0.003 degrees. The phases run from 18 degrees at the
horizon to 90 overhead, positive east, and the right side fits them to
0.0001 rad rms against 1.6 for the mirror, which is 163 degrees off at the
top. Each phase is within 0.016 degrees, the angle to the baseline 0.005,
and the bearing on the Doppler track 0.005 (`tools/plot_aoa.py`).

![which side](aoa.svg)

A tap is 0.065 degrees of a 1 MHz IF, so the chip is not the limit: 5 ns of
jitter, a 27 dB signal to noise, still averages to 0.1 degrees at broadside.
The front ends are, at 2.7 degrees a cm of coax, so they want calibrating.

### CubeSat packets

The ISS digipeater and many CubeSats send AX.25 on 145.825 MHz as 1200 baud
Bell 202 AFSK, mark 1200 Hz and space 2200 Hz. A comparator squares the FM
receiver's audio and `programs/afsk_demod.pasm` stamps both edges to the
clock: the last two half cycles make a full one, over 0.67 of a bit is mark,
and the engine drives the tone as a level on a pin. `programs/ax25_rx.pasm`
on a second engine reads it with `in pins, 1`, its NCO loop on the level's
edges, and the line code unit undoes NRZI, takes out stuff bits and runs
CRC-16/X.25. A sixth one is a flag, where it pushes the CRC, and
`host/ax25.py` checks that and the FCS on its own. In the model a 63 byte
`RS0ISS>CQ,ARISS:` position decodes with the tones alone 8% low to 10% high,
tones and baud both 2% off, or 2% of a bit rms on every edge (17 us), and a
flipped bit fails. The suite runs 200 clocks a bit; the real 50000 (27M
clocks, over a stamp wrap) decodes the same. A crossing takes 9 or 10
clocks, so the shape works to 40 clocks a bit, 1.5 Mbaud, and HDLC alone
to 8. A tone change shows at a crossing, which leaves an eye of half a bit.
The loop is phase only, its finest rate step is too coarse for 50000 clocks
a bit, and 9600 baud G3RUH needs a descrambler the chip does not have.

### Real signals

`tools/real_pass.py` takes passes from the SatNOGS archive. In observation
15573334, the ISS's 437.825 MHz APRS downlink heard near Phoenix on 2
December 2026, 30 degrees up at best, the FM audio goes through a 900 to
2500 Hz filter and a comparator with hysteresis (`tools/realistic_rf.py`),
and only its edges reach `afsk_demod` and `ax25_rx` on the model: all seven
bursts decode with a good FCS, the five different frames SatNOGS decoded.
In 15573410, CUTE-1's 436.836 MHz beacon 86 degrees up, the station has
taken the TLE's Doppler out, so `freq_count` on the tone's edges sees the
real Doppler less the TLE's. Where C/N0 is 30 dB-Hz or more its 85 ms gates
agree with the audio's phase slope to 0.62 Hz rms, and the residual stays
within 3.6 Hz, so the TLE's +9.4 to -9.4 kHz curve held to that. The chip
only saw the residual here: following the whole swing needs IQ or an
uncorrected receiver, which SatNOGS does not publish.

`tools/plot_snr.py` sweeps thermal noise, C/N0 being the SNR in a bandwidth
plus 10 log10 of it. AFSK at 3 kHz deviation in a 15 kHz FM IF decodes 90%
of frames from 9.4 dB in the IF (51.2 dB-Hz), the FM threshold, and from 26
dB (67.8 dB-Hz) in Rayleigh fading at 1 Hz. A count on a 1 MHz IF in a 10
kHz filter, wide enough for the Doppler, is noise at a gate's two ends, 1 /
(2 pi T sqrt(SNR)): 1 Hz rms needs 41.9 dB (81.9 dB-Hz) with a 1 ms gate and
23.2 dB (63.2 dB-Hz) with 10 ms; cycles slip under 10 dB. The 150 ps of
jitter in the pass above is 57 dB in 10 kHz, so its 0.18 Hz is a strong
signal; a beacon at 20 to 46 dB-Hz, like CUTE-1's, needs gates near a second
or a narrower filter that follows the carrier.

![decode and doppler against noise](snr.svg)

## Part 2: spacecraft buses

### SpaceWire

SpaceWire (ECSS-E-ST-50-12C) is the data-strobe link on most ESA and NASA
spacecraft. Data carries the bits and strobe changes whenever data does
not, so data xor strobe changes once a bit. The chip makes that xor as
pin 19, and `programs/spw_rx.pasm` takes a bit on each change of it, with
no NCO: it frames characters, checks the odd parity that runs across them
and pushes one word a character, at any rate down to 4 clocks a bit, 15
Mbit/s at 60 MHz, past the 10 Mbit/s a link starts at. NULLs arrive as ESC
then FCT, so on an idle link at 10 Mbit/s the host has to take two words
every 0.8 us or lose them.

`programs/spw_tx.pasm` sends at 10 Mbit/s, 6 clocks a bit on one NCO
tick each, and keeps up down to 5 clocks, 12 Mbit/s. The host works out
the characters and their parity and sends the bits data carries, up to 30
a word with a stop bit after them, so the program only shifts them out:
the first bit of each pair goes through the line code unit's differential
pair as data and not data, the second onto both pins at once, and that is
strobe changing whenever data does not, with no branch on any bit. A word
holds whole characters, an ESC kept with the time code after it, and ends
on a character whose data or code has even parity, with a NULL on the end
if it has to. That is the state a link starts in, so whenever the FIFO
runs dry the program sends NULLs of its own between two words and the
parity runs on: an idle link needs nothing from the host. A full word
lasts 3 us at 10 Mbit/s and a push takes about 4 us over SPI at 15 MHz, so
a long burst goes out with NULLs between some of its words, which a link
allows anywhere between characters.

What a flight harness is checked for is skew between data and strobe,
which eats into the bit the receiver has to tell them apart. `programs/ds_skew.pasm`
puts the two lines on TDC channels 1 and 2 and times each data edge to the
strobe edge after it. Each is a whole number of bits plus the skew, so a
straight line through a run gives both the bit period and the skew, and
the model finds a strobe 1.3 ns late to within a tap (180 ps in the model,
about 140 ps typical on the routed layout).

#### A margin schmoo

Measuring a harness's skew says how much it has; what a receiver can stand
is found by breaking it. `programs/spw_tx_at.pasm` is `spw_tx` started on a
deadline, so two engines send the same characters a set number of clocks
apart. Data comes from the first one's pair on uo[2], through the DTC, and
strobe from the second's, so the skew is whole clocks from the two starts
and the rest in DTC units, either way round (`host/schmoo.py`). The units
are the eight burst weights and code 0's delay is taken from the loop back,
so each skew is a calibrated one, not a count of units.

The receiver, `Window` in `tools/spw_ref.py`, clocks on data xor strobe,
its clock a fixed delay behind inside, and its flop takes data with a setup
and a hold; data moving inside them counts as an error, and every edge has
60 ps rms of jitter. So data has to sit still over a window after each
edge: 0.9 to 1.9 ns for a 1.5 ns clock, 0.6 ns setup and 0.4 ns hold. At 10
Mbit/s nothing breaks until the skew nears a bit. Strobe late, a bit
clocked by strobe fails when data moves for the next bit before the
window's far end, at a bit less 1.9 ns. Data late, the strobe's next edge
overtakes it and clocks the bit data moved for, which fails at a bit plus
the window's near end. The sweep goes a clock at a time out from zero, then
8 units at a time across that clock, then single units, and takes where the
errors among the bits that side can break cross half (`tools/test_schmoo.py`,
30 random bytes, four draws of jitter each):

| Window set | Strobe late fails at | Data late fails at | Window found |
| --- | --- | --- | --- |
| 0.9 to 1.9 ns | 98.102 ns | 100.844 ns | 0.848 to 1.894 ns |
| 2.2 to 3.4 ns | 96.630 ns | 102.174 ns | 2.178 to 3.366 ns |
| 0.2 to 1.4 ns | 98.631 ns | 100.138 ns | 0.142 to 1.365 ns |

Every edge of every window is within 58 ps, under a quarter of the sims'
270 ps unit. What is left is the weights and code 0's own reading, each to
a tap at one phase, and the jitter drawn; the steps land where the
calibrated codes put them, not exactly a unit apart.

![skew schmoo](schmoo.svg)

On silicon the pads and board add a skew of their own between uo[2] and
the strobe's pin, which the loop back cannot see; `ds_skew` on the two
lines looped into ui[0] and ui[1] would take it out to a tap. In the model
the other pins leave exactly on the clock edge. Only uo[2] has the DTC, so
data is always the line on it and the other way round is the strobe
starting first.

#### The link layer

The exchange level of ECSS-E-ST-50-12C clause 8 runs as two programs.
`programs/spw_link.pasm` is the receiver and the state machine together,
64 words on engine 0 paired with engine 1's bank, so engine 1 stays
stopped. `programs/spw_ltx.pasm` (28 words) on engine 2 sends. The state
goes out on two side set pins, which tell the sender to stay low, send
NULLs, send one FCT, or send the host's words, and which the host reads
as the link's state. `host/spw_link.py` does the rest.

On the chip, with no host in the loop:

- the states ErrorReset, ErrorWait, Started, Connecting and Run, and the
  way back to ErrorReset on every error
- ErrorReset from 64 NCO ticks, the 12.8 us windows from a count of quiet
  42 clock timeouts and received NULLs
- disconnect: no edge for 42 clocks inside a character
- parity on every character, ESC followed by ESC, EOP or EEP, an FCT
  before Connecting, data or a time code before Run
- Started to Connecting on a NULL, Connecting to Run on an FCT, the FCT
  that Connecting sends

On the host: credit both ways. It sends a character only on credit,
counts the FCTs the chip pushes, resets the link on a credit error over
56, and grants an FCT for each 8 characters of buffer it frees. It also
resets the link on an EOP or EEP in Started or Connecting. None of this is
timed.

`tools/spw_ref.py` is a link end of its own, with the standard's NULL
hunt, states, timers and credit, and shares no code with the programs.
Against it on the model, over the D and S pins (`tools/test_spw_link.py`):

| | |
| --- | --- |
| both ends from reset to Run | 21.3 us, the far end 20.9 us |
| far end starting 60 us later, to Run | 25.3 to 26.1 us after it starts |
| ErrorReset | 6.42 us |
| ErrorWait and Started, quiet line | 12.92 us |
| Connecting, NULLs and no FCT | 13.72 us |
| disconnect, from the last edge, 14 cut points | 783 to 933 ns |

A parity error, an escape error, a broken cable mid packet and too many
FCTs each take both ends back through ErrorReset to Run. With one FCT of
credit the sender stops after 8 characters and goes on at the next FCT.
Packets with EOP and EEP cross both ways, and a time code from the far
end arrives marked.

Where it falls short of the standard:

- credit is counted by the host, so a credit error is caught when the
  host reads the FCT, not on the clock. The chip sends one FCT in
  Connecting, the host the rest.
- the receiver frames from the first edge after a quiet line instead of
  hunting for a NULL. That is where a far end coming out of reset puts
  one; a stream joined in the middle fails parity and goes round again.
- before Run a gap between characters counts toward the state's timer
  rather than as a disconnect. Inside a character, and in Run, it is one.
- the windows are 17 units: 12.92 us when quiet, 13.7 us of NULLs.
- in ErrorWait an EOP or EEP is dropped rather than an error; in Started
  and Connecting the host catches it.
- Ready always goes on to Started; the host holds a link down by stopping
  the engines.
- the sender sees a state change at its next word, within 1.8 us, and in
  Connecting each word costs two more bit times on the bit before it.
- it receives at up to 10 Mbit/s and sends at 10. A full 2 word FIFO
  resets the link rather than lose a character, and at about 4 us a word
  over SPI the host is the limit on throughput either way.
- time codes go both ways. The host encodes one to send (`times` in
  `host/spw_link.py`) and it goes out ahead of FCTs and data, with no
  credit, as the standard orders them; when it leaves depends on the host
  and the 2 word FIFO, so this is not a time master (time codes on a
  deadline, below, is).

#### RMAP

The Remote Memory Access Protocol, ECSS-E-ST-50-52C (5 February 2010), is
how most SpaceWire nodes are read and written. `host/rmap.py` builds and
parses its commands and replies: write (verified or not, with a reply or
not, incrementing or to one address), read, and read-modify-write, with the
target and reply SpaceWire address fields, key, transaction identifier, 40
bit address, 24 bit length, and the header and data CRCs. The CRC is the
standard's x^8 + x^2 + x + 1 from 0, each byte least significant bit first
as SpaceWire sends it. There is a target over a memory, with one logical
address and one key, and an initiator that numbers its transactions and
matches the replies.

`tools/test_rmap.py` checks the CRC against the standard's look up table
(annex A.3) and the four commands and four replies of annex A.4 byte for
byte, with and without SpaceWire addresses, and the target's status codes
one by one. Then over the link on the model, with the initiator on the
chip's host (`spw_link` and `spw_ltx`) and the target behind
`tools/spw_ref.py`, at 10 Mbit/s:

| | |
| --- | --- |
| 32 byte verified write, command to reply | 82 us |
| 32 byte read, command to reply | 71 us |
| read-modify-write | the old bytes back, the masked bits changed |
| a bit flipped in the header CRC | dropped, no reply, recorded by the target |
| the wrong key | status 3, invalid key, nothing written |

The link stays in Run throughout. What it does not do:

- the target takes a packet once it has arrived whole, as a host would. A
  hardware target streams an unverified write into memory as it comes.
- the error information is a list in the target, not registers that RMAP
  can read.
- a failed read or read-modify-write gets a reply with no data; the
  standard allows data, an error code or both.
- one logical address and one key a target, and no SpaceWire router: the
  test takes the target SpaceWire address off, and the reply SpaceWire
  address goes on the front of the reply.
- the initiator does not time a transaction out; an unanswered one stays
  pending.

#### Link margin in flight

ECSS-E-ST-50-12C asks for a skew and jitter budget held over the mission,
radiation and ageing included, and a receiver that sees a disconnect after
727 ns to 1 us without a transition. Today that is checked on the ground
with test sets. `host/spw_margin.py` makes the same three checks with the
programs already here and returns them as one telemetry record:

- `skew_ps`: `ds_skew` stamps the incoming data and strobe edges and a least
  squares fit gives the skew. 500, 1300 and 2600 ps injected come back as
  486, 1275 and 2620 ps, each within a tap.
- `disconnect_ns`: with the link in Run against `tools/spw_ref.py`, the
  transmitting engine stops for a gap swept from 600 to 1100 ns a clock at a
  time; the shortest gap that sends the far end to ErrorReset is its
  threshold. The reference end gives 883 ns, inside the rule; one with a
  650 ns timer gives 683 ns and is reported outside.
- `rate_mbps`: the spacing of the far end's NULL edges gives 10.000 and
  5.000 Mbit/s for far ends at 10 and 5.

These run on the model (`tools/test_spw_margin.py`), through the test
bench's link, not a cable: no LVDS transceivers, connectors or board delays.
On the chip the gap would come from a program that idles a set number of
clocks, since the host's SPI cannot time it to a clock, and the rate from
the stamp unit rather than the model's pin trace.
#### Time codes on a deadline

A time code waits for the character going out to finish, so in the
standard each hop adds up to a character of jitter. Here a code leaves on a
deadline instead. `programs/spw_tx_yield.pasm` (19 words) is `spw_tx` with
one look at a tick pin per word, the clock `spw_tx` has spare at 10 Mbit/s.
`programs/spw_tc.pasm` (32 words) on another engine, on the same D and S
pins, raises the tick at the second; the data engine stops at its next word
boundary and says so on irq 5, and `spw_tc` spreads the 8 bits of one NULL
evenly over the time left, each on a deadline of its own, so the code's
ESC goes out a fixed 6 clocks after its deadline. Data waits in its FIFO
for that window and goes on after. `programs/spw_tc_stamp.pasm` (30 words)
at the far end frames characters and pushes each code with the TDC stamp
of its first edge, strobe rising, as a code from `spw_tc` always starts.
`host/spw_time.py` makes the words and turns sends and stamps into an
offset, one way or two; `host/ccsds_time.py` writes the result as CUC or
CDS (CCSDS 301.0-B-4), with CDS to the picosecond.

On the model (`tools/test_spw_timecode.py`), with data from the host as fast
as the FIFO takes it, every code's first edge is 6 clocks after its
deadline and every bit 6 to 30 clocks long, the NULL before a code 8 to 30.
Two chips alike, the master's second from a PPS on ui[3] stamped by
channel 0, a code each way each second over 20 cables of 1 to 100 ns at
random phases and timebases, single codes, no averaging:

| | no jitter | 100 ps rms on every edge |
| --- | --- | --- |
| two way offset, mean / rms / worst | +0 / 37 / 72 ps | -2 / 84 / 264 ps |
| two way path delay, mean / rms | +1 / 33 ps | +6 / 84 ps |
| one way, path taken as the pads | off by the cable, 5.83 to 97.70 ns | 5.65 to 97.70 ns |
| one way, cable known, mean / rms | +1 / 48 ps | +4 / 115 ps |

The slave puts its own tick, uo[2] through the DTC, at the master's second
from the mean of its offsets so far, as `test_pps.py` scores it: +0 ps mean,
100 rms, 248 worst over 100 seconds. Stock codes through the link layer
(`times` in `host/spw_link.py`) leave 7 to 52 clocks after the second on an
idle link and 174 to 268 with a packet queued, 7.5 and 15.7 bit periods of
wander. `test/test_spwtime.py` runs all three programs on the RTL, looped
back through 23.9 ns, against the model clock for clock: the code leaves 6
clocks after its deadline there too.

What it does not do: the wire is a delay and gaussian jitter, with no LVDS
transceiver skew and D and S alike; one hop, no router; 10 Mbit/s only; the
two clocks run at one rate; the node runs plain transmit and stamp, not the
link layer, which takes all three engines; the stamper checks no parity;
and the host has the three words in before the tick, 250 clocks ahead of
the deadline, enough for a 30 bit word to finish.

### MIL-STD-1553B

MIL-STD-1553B is the command and response bus of most military and many
civil spacecraft: 1 Mbit/s Manchester II, 20 bit words of a three bit time
sync that breaks the Manchester rule on purpose, 16 data bits and odd
parity. `programs/m1553_tx.pasm` (29 words) sends a command or data word
from one host word, the line code unit's CRC set to x + 1 working out the
parity and its differential pair giving TX and TX-bar for a transceiver;
words the host keeps queued go out back to back as one message.
`programs/m1553_rx.pasm` (26 words) tells the two syncs apart from the
sync's first half, restarts its timing on the edge in its middle and checks
parity the same way. Against a separate 1553 encoder and decoder it takes
both syncs, flags a parity error, and holds on a sender 1.5% slow to 1% fast;
transmit loops back into receive between two engines, and both run in
lockstep on the RTL.

#### A remote terminal with no host in the loop

The standard wants a remote terminal's status word 4 to 12 us after a
command, from the mid bit crossing of the last word's parity to the mid
sync crossing of the status, and the host is a few microseconds an SPI
access away. `programs/m1553_rt.pasm` (60 words, one engine paired with the
next one's bank) answers on its own. It receives every word as
`m1553_rx` does and gives it to the host, checks parity and the address
against `RT` in the program, and for a command to it either takes the
command's count of data words and then sends the status (receive), or sends
the status and then the count of data words (transmit), 0 counting 32. The
host keeps one status word staged in the transmit FIFO with its parity and
a gap in half bits, and refreshes it between messages; transmit data follow
as the FIFO has room. A bad parity, another address, broadcast, a short
message or a data word with bad parity get no answer, and broadcast data
still reach the host.

`tools/test_m1553_rt.py` runs it against a bus controller with its own
encoder and decoder, a transceiver that hears the terminal's own output
200 ns late, and a host that takes 4 us an access: receive with 1 and 32
data words, transmit with 3 and 32, the cases with no answer, and messages
back to back with the controller 0.5% fast and slow. Every answer decodes
and the status lands 1.86 us plus half the gap after the parity, 5.36 us
with the default gap of 7: 5.26 to 5.46 us over all 14 answers, within
Notice 1's 7 us. Gaps of 5 to 19 keep a controller 0.5% off inside 4 to 12.
The transceivers' own delays, a few hundred ns, come on top. A command and
its status run in lockstep on the RTL at 12 clocks a half bit.

Mode codes are taken as subaddresses, so a mode command gets the wrong
number of data words; a terminal receiving from another terminal (RT to
RT) does not answer; the address is in the program rather than on strap
pins, and the status word is the host's to fill in.

### CubeSat Space Protocol over CAN

CSP is the network layer most CubeSats run, from libcsp, over CAN, I2C or a
serial link. `host/csp.py` follows libcsp v2.0 (the v2.0 tag: `csp_id.c`,
`csp_crc32.c`, `csp_if_can.c`):

- both headers: CSP 1 in 32 bits (priority, 5 bit source and destination,
  6 bit ports, 8 flag bits) and CSP 2 in 48 (14 bit addresses, 6 flag bits)
- the CRC32 option: CRC-32C over the data, appended big endian
- CSP over CAN in both its forms on 29 bit identifiers. CFP 1: source,
  destination, begin or more, frames remaining and a 10 bit packet id in
  the identifier, then the CSP header and a 16 bit length in the first
  frame. CFP 2: priority, destination, sender, a 2 bit sender count, a 3 bit
  fragment count and begin and end bits, the rest of the CSP 2 header in
  the first 4 bytes. Fragments carry 8 bytes, and a lost one drops the
  packet as libcsp does.
- a node that answers ping on port 1 with the same data and options

On the chip, `can_rx` takes a define, `HDR`, the bits from start of frame
to the DLC: 18 for 11 bit identifiers, 38 for 29 bit ones. `host/can.py`
turns frames into `can_tx`'s words and `can_rx`'s words back into frames.
`tools/can_ref.py` is a CAN node of its own for the far end, sharing no
code with either: its own bit timing on its own clock with a hard sync at
start of frame and a resync on every recessive to dominant edge, stuffing,
CRC-15, ACK, and a frame sent again when nobody acks it.

`tools/test_csp.py` checks the headers against the offsets in `csp_id.c`
worked by hand, CRC-32C against its check value and libcsp's table, and both
framings. On the model at 1 Mbit/s, `can_tx` on engine 0 and `can_rx` on
engine 1 with engine 2's bank, against the node on the same open drain pin:

| | |
| --- | --- |
| CSP 2 ping, one frame each way | 276 us there and back |
| 40 bytes and a CRC32, 6 frames each way, far node 0.4% slow | 1643 us, whole and the CRC good |
| CSP 1 over CFP 1, 20 bytes, 4 frames each way, far node 0.4% fast | whole |

The slow far node found a fault in `can_rx`: its ACK ends a little after
the chip's own, and the program took the bus still low for a start of
frame. It now waits for the bus to go recessive first, one more word, and
the CAN lockstep test on the RTL still passes.

What it does not do:

- `can_tx` neither arbitrates nor checks its bits against the bus, so the
  host has to keep the bus to itself, here a request and then its answer.
  Two nodes starting at once would collide.
- `can_rx` is assembled for one identifier length. Remote, error and
  overload frames are not handled, and the chip acks its own frames.
- no routing table, RDP, HMAC or XTEA, and no CSP over I2C or a serial
  link. CSP 2.1 moves the CRC32 over the header too; libcsp v2.0 accepts
  either, this checks the data only. The CFP 2 sender field is masked to 5
  of its 6 bits, as v2.0 does.

#### A gateway

The two meet in `tools/test_gateway.py`. One chip runs `can_rx` on engine 0
with engine 1's bank and `m1553_tx` on engine 2. A CSP packet to its bridge
port, the data a remote terminal, a subaddress and 8 words with a CRC32,
arrives in 4 CAN frames from the node; the host sends it on as a bus
controller to remote terminal message, a receive command and the 8 words.
A second chip running `m1553_rt` takes the command and every word and
answers with its status on its own, decoded off its pins 185 us after the
last CAN frame, 180 of it the message at 1 Mbit/s. An RMAP write over
SpaceWire would be the other bus, but the link takes all three engines, so
not on the same chip as CAN.

### An I2C bus doctor

I2C is the bus most CubeSats carry, and a target that hangs holding SDA low
takes every device on it down. `programs/i2c_doctor.pasm` (32 words, one
bank) runs on the bus pins between transfers. Its `rise` op holds a line
low, lets go 3 clocks after a `TB` read and stamps the pad crossing its
input threshold on TDC channel 1, so the delay is those 3 clocks, the pads'
own and `R * C * ln(1 / (1 - Vth))`: the bus capacitance, no external
sensing parts.
`host/i2c_doctor.py` takes `R * ln(...)` from the pull-up and a guessed
threshold, or from one reference capacitor added to the bus, which needs
neither, and keeps a window's mean, spread and change on a baseline. The
`clock` op gives nine SCL clocks at the NCO's ticks, waiting out a stretch
up to a timeout and sampling both lines each clock: with SDA let go it is
the UM10204 3.1.16 bus clear, then a stop from the `lines` op; with an
address, a probe that sees a NACK. Lockups, recoveries, stretches, NACKs
and capacitance steps go into a log on the chip's 48 bit timebase.

`tools/test_i2c_doctor.py` runs it on the model against `tools/i2c_bus.py`,
lines that rise as an RC exponential, with the threshold at 0.55 VDD and
0.8 ns of pad delay that the host is not told, threshold noise of 0.2% of
VDD rms and 30 ps of jitter:

| | |
| --- | --- |
| 20 to 400 pF at 2.2k and 4.7k, 180 and 140 ps taps, a 100 pF reference, 16 rises a load | within 1 pF or 1%, whichever is more (worst 0.77 of that, 3 seeds); one rise spreads 0.15 pF at 20 pF, 2.45 at 400 |
| the pull-up alone, threshold guessed at 0.5 VDD | +0.13% when it is 0.5, +15.3% when it is 0.55 |
| rise time, 30% to 70%, at 4.7k | 188, 877 and 1593 ns for 47, 220 and 400 pF, within 1% of RC: fast mode, standard mode, neither |
| a fingertip, +5 pF on a 100 pF bus | a step of 5.07 pF, none in the 3 windows before |
| a target stuck through n more clocks | freed in n for n = 1, 4, 8 and 9; one that never lets go is reported after 9 and the stop |
| a target stretching SCL 100 or 600 clocks | its low time to within a clock; past a 2000 clock timeout, SCL held |

On the RTL (`test/test_i2cdoc.py`, the waveform growing as the bus answers
the chip) a jammed bus is found, cleared in 4 clocks and stopped, and SDA
then rises in 22.547 clocks, within a tap of the model's crossing; a 150
clock stretch reads back as SCL low for 152.007 clocks, the target's 150
and the 2 it takes to react.

What it does not show:

- the pad's threshold and hysteresis are unknown until silicon. The
  reference capacitor takes them out and the pull-up alone does not; the
  pad delay stays in, the 0.26 pF (4.7k) and 0.52 pF (2.2k) mean error at
  20 pF.
- the model's RC is ideal: one lumped capacitance, an exact pull-up, no
  series resistance, leakage or ringing, and an instant fall. On a real pad
  the 19 clock hold has to be long enough to discharge the bus.
- TDC taps are dithered by the modelled noise; the real noise is unknown.
- an SDA rise is taken with SCL high, a start then a stop on an idle bus.
  The host cannot read `TB`, so the log's 48 bit times are 24 bit stamps
  unwrapped within 0.14 s. Timeouts reach 2^20 clocks for a rise and 2^16
  for a clock op, and a target holding SCL cannot be clocked free.

### Time transfer

PTP (IEEE 1588) and spacecraft time distribution rest on a two way
exchange. `programs/tt_ping.pasm` sends an edge on a deadline and stamps
the edge back on TDC channel 1, `programs/tt_echo.pasm` stamps one and
answers a fixed time later. A send is exact, on the pad 3 clocks after the
deadline (`wait time` passes on the clock TB reaches it, `set` runs on the
next, the engine's pin register takes it on the one after and the shared
one on the next), checked on the RTL; a receive is
a stamp to a tap. From the master's t1 and t4 and the slave's t2 and t3,
`host/timing.py` gives the offset ((t2 - t1) - (t4 - t3)) / 2 and the
delay, the sum over 2.

On the model two chips step together, each one's output fed through a
cable into the other's waveform, so the TDC times it as any outside edge.
With the slave 123456 clocks and a fraction of a clock off, over paths of
5 to 105 ns, offset and delay come back within 75 ps single shot and 17
ps averaged over 64 exchanges with 100 ps of jitter. As in PTP, a path
2 ns longer one way puts 1 ns in the offset unseen.

Looped back to one chip it is a cable meter: a run with no cable takes off
the pads, and a cable looped at its far end is the round trip times 0.66 c
over 2. Per tap corrected (`host/tdc_cal.py`) one shot is within half a
tap, 90 ps, at every phase of the clock: 23.47 and 23.71 ns read 23.51 and
23.69, 2.325 and 2.343 m against 2.322 and 2.346. 64 pings with 100 ps of
jitter read 3 and 13 ps out, about a mm.

#### A pulse at the master's second

White Rabbit takes PTP below a nanosecond by putting the slave's edges
where the master's time says rather than on its own clock edges. The DTC
on uo[2] does that in miniature (`tools/test_pps.py`). Two chips on a
cable trade the master's time over `tt_ping` and `tt_echo`, 16 exchanges
averaged, and then both drive a pulse with `programs/pps_out.pasm`, the
master at its second with code 0 and the slave at the same instant on its
own timebase: the whole clocks of the offset by the engine's deadline, the
fraction by the DTC code nearest it from the nine burst stage weights
(`host/pps.py`). Its edge comes back through the loop back on channel 2,
and over the next seconds the slave tries the code on the other side of
the fraction too and keeps whichever measures nearer.

The corners scale the TDC tap to the routed lines' measured means, 92,
139 and 221 ps, and the DTC's inverters with it, a quarter tap as in the
sims, and calibrate the TDC and the DTC again at each. Four cables of 1.25
to 101 ns, six random phases and timebases on each, 100 ps of jitter on
the cable; the slave's pulse less the master's:

| Corner | Tap | DTC unit | weights alone, mean / rms | looped back, mean / rms / worst | unit over root 12 |
| --- | --- | --- | --- | --- | --- |
| fast | 92 ps | 92 ps | +8 / 27 ps | +8 / 27 / 59 ps | 27 ps |
| typical | 139 ps | 140 ps | +60 / 77 ps | +60 / 77 / 156 ps | 40 ps |
| slow | 221 ps | 220 ps | -14 / 49 ps | -14 / 49 / 109 ps | 64 ps |

What limits it:

- the DTC's unit. Codes are a unit apart, so rounding alone is a unit
  over root 12 rms and half a unit worst, which is where the fast corner
  sits.
- calibration. Each burst leaves at one phase of the clock, so each weight
  is read to a tap, and a code with several bits set adds their errors.
  The loop back reads the code actually sent to a tap, but with a four
  inverter unit a tap is a unit, so it never moves the pick and the looped
  figures are the weights' own. Every reading is against code 0's, which
  also leaves at one phase: its error is the mean that is left, 60 ps high
  at the typical corner. On silicon that is a fixed offset a chip, taken
  out once against a reference.
- the time transfer, 16 to 23 ps rms on the offset from 16 exchanges.

The model's seconds are 300 clocks apart on two clocks at the same rate; a
real slave tracks the rate as well, as `host/discipline.py` does for GPS.
The two chips' pads are taken as alike, the exchange and the pulse share
uo[2] and so take turns, and the loop back sees the DTC's output before the
pad.

#### An on-chip sub-nanosecond PLL

With the DTC's auto code on (0x802f bit 10, `dtc_cal` calibrated once at
boot by `host/dtc_cal.py`), engine 0 can phase and frequency lock uo[2] to
a periodic reference on TDC channel 1 with no host SPI traffic in the loop.
`programs/subns_pll.pasm` (29 words, one bank on engine 0, leaving engines 1
and 2 free) takes one startup word from the host, the nominal period in
20.12 fixed point (30 to 1,048,575 clocks, about 57 Hz to 2 MHz at 60 MHz).
Each cycle it fires a 4 clock pulse at its predicted deadline `X` (24.8),
stamps the reference rising edge on channel 1, computes the signed 24.8
phase error `e = stamp - X`, adds `e` directly to the 20.12 period
integrator `Y` (`K_i = 1/16`, no deadzone, sigma-delta dithering sub-LSB
fractional periods), and updates `X` by `e / 2` (`K_p = 1/2`, symmetric sign
check `~e < e`) plus `Y >> 4`. The closed-loop poles sit at 0.848 and 0.590
(overdamped), and each locked rising edge lands 4 clocks plus the DTC lead
(and the TDC's ~0.5 tap rounding bias) after the reference edge.

On the model (`tools/test_subns_pll.py`), locking a 500.37 clock reference
from a +12.63 clock initial phase offset with zero host reads or writes
during acquisition and tracking, re-calibrated per corner:

| Corner | Tap | DTC unit | `dtc_cal` | Lock | Mean | RMS (about mean) | Worst (about mean) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| fast | 92 ps | 92 ps | 181 | 33 cycles | +104 ps | 60.0 ps | 145.6 ps |
| typical | 139 ps | 136 ps | 124 | 34 cycles | +217 ps | 77.7 ps | 183.8 ps |
| slow | 221 ps | 208 ps | 80 | 34 cycles | +196 ps | 91.9 ps | 202.6 ps |

At the typical corner with `dtc_auto` turned off, edges snap to the 16.7 ns
clock grid (4884 ps rms, 16.3 ns worst) against 78.9 ps rms with auto on.
At the 180 ps sim corner the loop locks +50 ppm and -50 ppm offsets at 1000
clocks and a 100.37 clock fractional reference in 32 to 35 cycles (64.5 to
85.2 ps rms about mean), pulls in from +/-150 clocks and +/-500 ppm in 50 to
51 cycles without cycle slips, holds 102 ps rms under 100 ps rms reference
jitter, and tracks across the 24.8 timebase wraparound at 0.28 s. What
limits it: the ~104 to 217 ps mean is the TDC's floor quantization and
`dtc_cal` rounding (a fixed offset per chip), and the 20.12 period register
caps the lowest reference frequency at 57 Hz (a 1 Hz PPS needs host
unwrapping or a divider).

#### Autonomous VCXO GPSDO

With the v3.1 16-bit sigma-delta VCXO DAC on `uo[7]` (`dac_en=1, dac_auto=1`
at 0x801d, latching engine 0's `Y[15:0]` on `irq 7`) and `dtc_auto` on `uo[2]`
(0x802f bit 10), `programs/auto_gpsdo.pasm` (30 words, one bank on engine 0)
disciplines an external VCXO/OCXO and steers a phase-locked output pulse with
zero host SPI traffic during acquisition and tracking. The host pushes two
startup words (the nominal reference period `N_nom` in 24.8 clocks, held in
the CRC register via `lc load`/`lc read`, and the initial midscale DAC code
0x8000). The first PPS edge on TDC channel 0 (`stsel 32`) locks the initial
deadline `X`; each cycle advances `X` by `N_nom`, fires a 4-clock pulse on
`uo[2]` at `T = X`, stamps the next PPS, computes `e = X - stamp`, updates the
PI integrator `Y += e << KI_SHIFT`, latches `(Y + (e << KP_SHIFT))[15:0]` via
`irq 7`, and restores `Y`.

On the model (`tools/test_auto_gpsdo.py`) against a closed-loop VCXO plant
(+/-50 ppm pull over 16 bits, RC low-pass filter of tau = 250 clocks on
`uo[7]`, `N_nom = 1000` clocks):

- Initial +20 ppm and -20 ppm crystal offsets converge autonomously to
  -22.4 ppb and -30.5 ppb mean residual frequency error (0.118-0.121 ppm
  rms), locking `uo[2]` phase to 4.3-6.5 ps rms about mean (129-247 ps worst
  raw).
- At the typical corner (139 ps tap, 136 ps DTC unit, `phase_off = 0.63`
  clocks), full autonomous mode holds -39.9 ppb and 236.7 ps worst raw phase
  error, against +20.05 ppm and 43.1 ns drift open-loop (`dac_auto` off) and
  10.55 ns clock-grid error with `dtc_auto` off.
- Re-calibrated across fast, typical and slow corners (-25 ppm offset), mean
  frequency error stays within -49.8 to +74.8 ppb and worst raw phase within
  156.5 to 308.2 ps; a mid-run +20 to +35 ppm thermal step re-locks to
  -19.8 ppb and 74.6 ps worst phase with zero host traffic.

What limits it: the simulation scales the PPS period to 1000 clocks (16.7 us)
so 130 cycles run in seconds; a real 1 Hz PPS needs a larger `N_nom` (or
divided reference) and loop gains shifted down to match the slower RC filter
and VCXO sensitivity.

### Optical PPM

Deep-space optical links (CCSDS 142.0-B) send one short pulse per symbol in
one of M time slots, trading peak power for photon efficiency. With `dtc_auto`
enabled on engine 0, `programs/optical_ppm.pasm` (19 words) places pulses at
sub-clock slots well under the 16.67 ns clock period with no host SPI writes
per pulse: the host pushes the frame period in 24.8 clocks and streams 32-bit
words of packed symbols (8 symbols a word for 16-PPM, 16 for 4-PPM). One shift
(`out isr, BITS` then `in null, SHIFT`) scales each symbol by `2^SHIFT / 256`
clocks onto the running frame deadline, and both rising and falling edges take
the same `T[7:0]` fraction three clocks apart, giving a constant 50 ns pulse
width that clears the two-clock `dtc_auto` spacing rule.

`programs/optical_ppm_rx.pasm` (26 words) stamps each rising edge on TDC
channel 1, locks frame phase on the initial slot-0 sync pulse, recovers the
slot index on chip and runs a 1-unit (65 ps) decision-directed early-late loop
on the sub-slot remainder. On the model (`tools/test_optical_ppm.py`), at 20
clocks a frame (3.0 Msym/s) across a 234.6 ns channel between two independent
chips with `dtc_cal` calibrated:

- 16-PPM with 2.08 ns (1/8 clock) slots runs at 12.0 Mbit/s, lands within 61 ps
  rms (106 ps worst) of its deadline, decodes 256/256 symbols with 0 errors
  clean and at 200 ps rms jitter (1/256 at 300 ps, 15/256 at 500 ps), and
  tracks +/-100 ppm crystal mismatch (8.5 ns drift across the packet) with 0
  errors. At fast, typical and slow corners (92, 140 and 220 ps DTC units)
  placement is 28, 40 and 102 ps rms with 0/128 errors at 150 ps jitter.
- 4-PPM with 4.17 ns (1/4 clock) slots fits all 4 slots inside one 60 MHz
  clock at 6.0 Mbit/s and decodes 256/256 with 0 errors up to 500 ps rms
  jitter. 16-PPM with 1.04 ns (1/16 clock) slots fits all 16 slots inside one
  clock and decodes 128/128 at 100 ps jitter.
- Turning `dtc_auto` off collapses the sub-clock slots onto the 16.67 ns clock
  grid (4.5 to 4.8 ns edge spread), taking SER to 73% (4-PPM) and 88%
  (16-PPM).

What it does not model is the optical front end (laser pulse shaping, APD/SNSPD
comparator walk) and CCSDS SCPPM coding; the receiver pushes one symbol a word,
so sustained 3 Msym/s readout would exceed the 7.5 MHz SPI read ceiling unless
packed or decimated.

### Cosmic-ray muon telescope and dual-SPAD LIDAR

`programs/muon_tot.pasm` (13 words per engine) combines three v3.1 hardware
features for particle coincidence and dual-SPAD timing: pin 19 configured as
hardware `AND` (0x8017 bit 15 = 1) of detector A (pin 0, TDC channel 1 plus
half-tap interleaved channel 2 via 0x802f bit 11) and detector B (pin 18,
TDC channel 0), and `set edge, 3` for rising-to-falling Time-over-Threshold
(ToT). Single-detector dark counts leave pin 19 low and produce zero FIFO
traffic. Because pin 19 wakes the engines 1 clock after coincidence while TDC
stamps arrive 4 clocks after sampling, executing `set edge, 3` immediately
after `wait 1 gpio 19` flushes any stale dark-count stamp before the live
coincidence rising stamp lands (for `|ToF| <= 1` clock, ~16 ns). Each engine
pushes two 24.8 words per event: `t_rise` and `ToT = t_fall - t_rise`.

On the model (`tools/test_muon_tot.py`) with 40 interspersed single-detector
dark counts and 48 dual-scintillator muons (36 to 120 ns ToT, +/-0.4 to
+/-6.0 ns ToF):

- Hardware dark-count rejection is 100.0% (40/40 isolated and 40/40
  interspersed dark counts rejected, 0 false triggers) and upward/downward
  direction discrimination is 48/48 (100%).
- At the typical corner (140 ps tap, ~70 ps interleaved), combining Ch1+Ch2
  via `host/tdc_cal.py` reduces detector A edge RMS from 36.8 to 21.1 ps,
  ToT RMS from 57.7 to 29.1 ps (1.98x), and dual-detector ToF RMS from 50.9
  to 41.2 ps (at the 180 ps sim corner: edge 58.6 to 27.9 ps, ToT 81.3 to
  34.4 ps, ToF 77.8 to 60.8 ps). Fast (92 ps) and slow (220 ps) corners scale
  proportionally with 40/40 direction accuracy.

What limits it: consecutive rising and falling stamps on the same engine
require pulse widths >= 2 clocks (33.4 ns at 60 MHz), and the 1-cycle flush
window requires `|ToF| <= 1` clock (~16 ns). Analog scintillator/SPAD pulse
walk is not modelled.

For pulses shorter than one clock, `programs/muon_tot_short.pasm` (5 words per
engine, v3.2) splits the two polarities across TDC channels 1 and 2 on the
same input pin with `fjoin_rx` set for 4-deep burst buffering, avoiding
`st_val` overwrite. Tested in model and RTL lockstep on a 4.0 ns pulse that
crosses a 60 MHz clock edge (`test_muon_tot_short_subclock_pulse`,
`muon_tot_short_rtl_lockstep`); a pulse that rises and falls strictly between
two adjacent 60 MHz clock edges does not toggle the input snap flop and is
missed.

### TMR micro-thruster pulse driver

`programs/thruster_pwm.pasm` (10 words) runs in lockstep on all three engines
in TMR mode (0x8018 bit 0 = 1) to fire deterministic minimum-impulse-bit (MIB)
valve pulses on `uo[2]` through `dtc_auto`. For each pulse the host pushes
`T_start` and duration `dt` (>= 3.0 clocks, 50 ns at 60 MHz) in 24.8 clocks;
both leading and trailing edges take their own `T[7:0]` fraction through the
DTC.

On the model (`tools/test_thruster_pwm.py`) at the typical corner (136 ps DTC
unit, `dtc_cal = 124`):

- Across 32 fractional widths from 50 to 500 ns, pulse-width accuracy is
  113.8 ps rms (310.8 ps worst) with `dtc_auto` on, against 6833.8 ps rms
  (13.41 ns worst, 60x worse) with `dtc_auto` off. Across fast, typical and
  slow corners crossing the 24.8 timebase wraparound, width error stays within
  46.5 to 107.7 ps rms.
- Injecting mid-pulse single-engine upsets (corrupted PC, corrupted deadline
  `T`, or flipped pin-register copy on engines 1 or 2) produces 0 spurious
  pulses and 0.0 ps pulse-width glitch on `uo[2]`, names the upset engine in
  `fault`, increments `seu`, and heals cleanly on `resync(0)`. Without TMR,
  the same mid-pulse PC upset truncates a 300.0 ns pulse to 66.7 ns (233.3 ns
  error).

What limits it: the DTC auto fraction reads engine 0's `T[7:0]` directly
(outside the 2-of-3 pad voter), so an upset in engine 0's fractional `T`
register alone can shift sub-clock edge timing while the voter still prevents
spurious valve openings or whole-clock misfires.

### Deep-space PN-code ranging

`programs/pn_range.pasm` (15 words on engine 0) drives a 127-chip maximal-length
m-sequence (`x^7 + x + 1`, `lc_poly = 0x60`) autonomously out of the hardware
line-code LFSR through `uo[2]`'s auto DTC (0x802f bit 10) at fractional chip
periods with zero host FIFO traffic after startup, reporting its initial
deadline `T_0` once for range referencing. `programs/pn_range_rx.pasm` (5 words
on engine 1) stamps both rising and falling return edges on TDC channel 1
(`stsel = 33`, `edge = 3`). On the model (`tools/test_pn_range.py`) at
3.90 Mchip/s (15.37 clocks/chip), `dtc_auto` places chip edges to 79.5 ps rms
(against 4.70 ns on the clock grid with auto off). Internal loopback calibrates
fixed hardware latency to +0.4 ps (0.007 cm two-way). Over 4 code epochs
(258 transitions) through a turnaround channel with heavy Gaussian edge jitter:
46.0 ps rms (0.69 cm two-way / 1.38 cm one-way) at 500 ps jitter, 29.3 ps rms
(0.44 cm two-way) at 1 ns jitter, and 113.9 ps rms (1.71 cm two-way / 3.41 cm
one-way) at 2 ns rms edge jitter (11.6x to 40.6x processing gain over
single-pulse ranging, against sqrt(258) = 16.1). Multi-delay acquisition from
0.41 to 19.43 us (62 m to 2.91 km two-way) at 1 ns jitter holds 0.81 cm rms.
What it does not model is the RF carrier/transponder front end, Doppler chip-rate
scaling, and sustained SPI readout past the 7.5 MHz ceiling at high chip rates.

### Zero-ADC 1200 bps BPSK telemetry

FUNcube and SO-131 style CubeSat beacons carry 1200 bps BPSK on a low IF
(12 to 48 kHz) where a 180-degree carrier reversal shifts rising zero crossings
by half a period. `programs/bpsk_rx.pasm` (30 words on one engine, 18 to 19
clocks an edge) stamps rising edges of a comparator-squared IF on TDC channel 1
(`stsel = 33`, `edge = 1`), computes `dt = stamp - prev` and the signed phase
residual `r = dt - T_nom` on chip, flags `|r| > T_nom / 4` on bit 31 and on a
set pin, and pushes one word an edge. On the model (`tools/test_bpsk_rx.py`),
the on-chip reversal flag alone decodes a clean 128-bit DBPSK payload with
`0xEB90` sync and CRC-16 with 0/160 bit errors (64/64 flips detected). Using
the residual stream with blind 2x-squared CFO recovery and multi-cycle phasor
integration decodes with 0 bit errors across +/-1% carrier frequency offset
(-10,000 to +10,000 ppm) at both 12 kHz (10 cycles/bit) and 48 kHz (40
cycles/bit) IF ratios, holds 0 errors up to 14% of a carrier period rms
zero-crossing jitter (rising to 6.8% BER at 18% and 18.8% at 24% on 12 kHz IF),
and decodes an unscaled 60 MHz / 48 kHz IF / 1200 bps run (751,647 clocks) with
0/12 bit errors. What it does not model is the analog IF filter, AGC, and
Viterbi/Reed-Solomon FEC.

### 1-bit radio-astronomy correlator

With register 0x8017 bit 15 clear, pin 19 is the live hardware XOR of two
input pins (antenna A on pin 0, antenna B on pin 1). `programs/correlator.pasm`
(14 words) waits for a GPS-disciplined `wait time` gate deadline and samples
pin 19 every 3 clocks (20 MS/s at 60 MHz) over identical 3-clock paths for
`XOR = 0` and `XOR = 1`, pushing the integrated `XOR = 1` count. On the model
(`tools/test_correlator.py`), sweeping a two-antenna 1.013 MHz VHF squared IF
from 0 to 180 degrees in 10-degree steps recovers phase via `180 * p_xor` to
1.097 deg rms over a 999-clock gate (333 samples) and 0.198 deg rms (0.400 deg
worst) over a 3000-clock gate (1000 samples); with additive noise before the
comparators it holds 0.90 deg rms at 25 dB SNR and 1.45 deg rms at 15 dB SNR.
On correlated broadband Gaussian noise (`rho` in -0.9 to +0.9, 2000 samples),
Van Vleck's arcsine law `sin((pi/2) * (1 - 2 * p_xor))` recovers `rho` to
0.0216 rms. A single 1-bit XOR correlator measures `|phi|` in 0 to 180 degrees
(quadrature sign needs a 90-degree LO branch) and expects an IF not locked to
an exact subharmonic of 20 MHz.

### Physical ring-oscillator entropy source

`host/trng.py` turns the TDC calibration ring oscillator (`sel = 31` on channel
1 or 2) into an on-demand physical entropy source by sampling raw 8-bit TDC
code LSBs (`code & 1`), restoring channel selection afterward, running online
NIST SP 800-90B / 800-22 style health checks (monobit frequency, runs, lag-1
autocorrelation, repetition count and adaptive proportion), and conditioning
via SHA-256, von Neumann whitening or 4x XOR folding (`random_bytes` and
`csp_nonce` for `host/csp.py`). Because the ring in `tools/iss.py` is
deterministic unless thermal phase jitter is injected, `tools/test_trng.py`
verifies both sides honestly: with 20 ps/cycle Gaussian thermal period jitter
across 160-clock (2.67 us) SPI reads, raw LSBs on channels 1 and 2 and all
three conditioners pass every health check and seed distinct CSP v2 nonces;
the jitter-free model ring (`runs p = 1.26e-40`, `r1 = +0.593`, `z = 13.4`),
a stuck code ring (`rct max = 512`) and a stalled ring all fail and raise
`TrngHealthError`. Real silicon thermal jitter and bias must be characterized
on hardware before trusting raw entropy for flight cryptography.

## Beam test

There is no public heavy-ion or proton beam data for the open
SG13CMOS5L kit, or for SG13G2. IHP has published results for its
separate SG13RH space process, which this chip does not use. A beam
run on this chip would be a first open-PDK data point.

The test runs the same deterministic program twice on one die, for
example m1553_tx or uart. First with TMR mode off on engine 0 alone,
then with TMR mode on with all three engines voted at register
0x8018. The pins are captured by the host or a logic analyser and
compared word by word against the expected stream. The 16-bit upset
counter at 0x801a and the fault register, which names the engine at
0x8018 bits 6:4, log each upset the vote masked. Errors in the plain
run are counted from the stream. Upsets per bit per fluence in the
plain run against residual errors in the TMR run give the hardening
ratio on the same die, in the same beam, at the same time.

Each fault is healed by the resync command at 0x8019 in about 5.4 us
at sck = clk/8. After each run the latch contents, program and
configuration, are read back and compared to count upsets in latches,
which TMR mode does not correct. The host rewrites them under the
two-key write lock at 0x801b. A board-level current-limiting load
switch, for example TI's TPS7H2201-SP, catches latch-up, and supply
current is logged.

Some parts stay outside the vote. The voter, clock, reset and the host
port are single points; the pin registers are kept three times and voted
at the pads. The engine fences
make a double upset from one strike less likely, but that is not
proven. `docs/rha_fmeca.md` lists which of its assumptions each
measurement here would replace.

The path is RADNEXT, the EU-funded transnational access programme
for radiation facilities. Its next standard proposal deadline was
given as 15 February 2027, to be checked on the RADNEXT site. Silicon
from the 2027 shuttle would come back late 2027.
