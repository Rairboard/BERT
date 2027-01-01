# Noisy Digital Link and BER Tester

A simulated digital communication link, written in Python and Verilog, that
measures how often bits are received wrong at different signal strengths.

## How it works

1. An LFSR generates pseudo-random data bits.
2. Each bit is sent as +A (for 1) or -A (for 0).
3. Noise is added. It approximates a Gaussian distribution by summing twelve 4-bit uniform
   numbers and subtracting 90.
4. The receiver decides 1 if the result is above 0, otherwise 0.
5. Counters record the total bits and the errors. BER = errors / bits.

The Verilog design has been tested in simulation only, not on a physical FPGA.

## Files

| File | Purpose |
|---|---|
| `link_sim.py` | Python reference model and BER plot |
| `lfsr.v` | 32-bit linear-feedback shift register with a seed (starting state) parameter |
| `noise.v` | Noise generator, produce one noise value every 48 clock cycles|
| `link.v` | Transmitter, channel, receiver and error counter |
| `lfsr_tb.v` | Prints the first LFSR bits to compare with Python |
| `noise_tb.v` | Measures the mean and standard deviation of the noise |
| `link_tb.v` | Runs the link and prints the BER at specific A level|

## How to run

Requires Python 3 with NumPy and Matplotlib, and Icarus Verilog.

```bash
python3 link_sim.py
iverilog -o sim lfsr.v noise.v link.v link_tb.v && vvp sim
```

To change the signal level, edit `A` in `link_tb.v`. To collect more bits,
increase `N`.

## Results

Noise generator over 10,000 values: mean 0.016, standard deviation 15.93
(expected 0 and about 15.97).

| A | Eb/N0 (dB) | Bits | Verilog BER | Theory BER |
|---|---|---|---|---|
| 16 | -3.0 | 10,000 | 1.61e-01 | 1.58e-01 |
| 23 | 0.2 | 10,000 | 7.57e-02 | 7.49e-02 |
| 32 | 3.0 | 10,000 | 2.33e-02 | 2.25e-02 |
| 45 | 6.0 | 100,000 | 2.09e-03 | 2.42e-03 |

![BER plot](ber.png)

A stronger signal gives fewer errors, and the results follow theory closely.
At 6 dB the measured BER is somewhat lower. The noise is a sum of uniform
numbers, so it can never exceed 90 in size and produces large values less often
than a true Gaussian would. Random variation may also account for part of the
gap.

## FPGA synthesis

Synthesized with Yosys and placed and routed with nextpnr for the
iCE40HX1K (TQ144). Not yet tested on a physical board.

- Logic cells: 195 / 1280 (15%)
- Estimated max clock: 119.77 MHz (target 12 MHz)