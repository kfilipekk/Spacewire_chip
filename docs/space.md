# A satellite pass without an ADC

`programs/freq_count.pasm` is a reciprocal frequency counter. It stamps one
rising edge on a TDC channel, counts N more cycles on the same pin, and
stamps the last. The frequency is N over the time between the two stamps.
Nothing needs an ADC: a comparator turns the receiver's IF into a square
wave, and only the edges matter.

The resolution is one tap over the gate. A tap is about 180 ps, so a 1000
cycle gate on a 1 MHz IF (1 ms) resolves 0.18 ppm, 0.18 Hz.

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
clock against GPS, and the host scales the readings by it.

```sh
. scripts/env.sh && python3 tools/plot_doppler.py
```
