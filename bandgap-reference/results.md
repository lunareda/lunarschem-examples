# Verification results

Written by `scripts/verify.py`; do not edit by hand. Each value is the `.meas` result of
the testbench named, simulated with ngspice from FerroSchem's netlist at every corner.

| Specification | Limit | Typical (tt) | Worst case over corners | Result |
| :--- | :---: | :---: | :---: | :---: |
| Output voltage at the corner supply | 1.16 to 1.2 V | 1.18 V | 1.17 to 1.18 V | pass |
| Temperature coefficient, -40 to 125 °C, typical process | ≤ 30 ppm/°C | 8.02 ppm/°C | 8.02 to 8.02 ppm/°C | pass |
| Temperature coefficient, -40 to 125 °C, other process corners | ≤ 60 ppm/°C | - ppm/°C | 7.86 to 16.8 ppm/°C | pass |
| Line regulation, 1.62 to 1.98 V | -5 to 5 mV/V | 1.32 mV/V | 0.807 to 2.58 mV/V | pass |
| PSRR at 1 kHz | ≥ 40 dB | 59.5 dB | 43.3 to 69.6 dB | pass |
| Supply current | ≤ 50 µA | 26.2 µA | 20.6 to 33.7 µA | pass |
| Start-up circuit released (v(st)) | ≤ 0.1 V | 0.0227 V | 0.0145 to 0.0379 V | pass |
| Start-up, 1 µs supply ramp: final vref (no zero-current state) | ≥ 1.15 V | 1.18 V | 1.17 to 1.18 V | pass |
| Start-up, 1 µs supply ramp: vref within 1 % from 20 µs after the ramp | ≤ 1 % | 6.76e-07 % | 1.62e-07 to 7.1e-07 % | pass |
| Start-up, 1 ms supply ramp: final vref (no zero-current state) | ≥ 1.15 V | 1.18 V | 1.17 to 1.18 V | pass |
| Start-up, 1 ms supply ramp: vref within 1 % from 20 µs after the ramp | ≤ 1 % | 4.61e-06 % | 1.85e-06 to 5.16e-06 % | pass |
| Loop gain at DC | ≥ 50 dB | 71.6 dB | 63.8 to 73.6 dB | pass |
| Loop phase margin | ≥ 45 ° | 53.6 ° | 53.1 to 55.4 ° | pass |
| Error amplifier: DC gain | ≥ 60 dB | 75.1 dB | 67.2 to 76.4 dB | pass |
| Error amplifier: unity-gain frequency (core gates as load) | ≥ 0.5 MHz | 0.958 MHz | 0.668 to 1.29 MHz | pass |
| Error amplifier: systematic input offset | -200 to 200 µV | -22.1 µV | -39.2 to 6.97 µV | pass |

## Every corner

| Specification | tt | ss_hot | ss_cold | ff_hot | ff_cold | sf | fs |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| Output voltage at the corner supply (V) | 1.18 | 1.18 | 1.18 | 1.17 | 1.18 | 1.18 | 1.18 |
| Temperature coefficient, -40 to 125 °C, typical process (ppm/°C) | 8.02 |  |  |  |  |  |  |
| Temperature coefficient, -40 to 125 °C, other process corners (ppm/°C) |  | 12.2 |  | 16.8 |  | 7.86 | 8.08 |
| Line regulation, 1.62 to 1.98 V (mV/V) | 1.32 | 2.51 | 0.834 | 2.58 | 0.807 | 1.27 | 1.41 |
| PSRR at 1 kHz (dB) | 59.5 | 43.3 | 54.1 | 61 | 69.6 | 59.8 | 59.1 |
| Supply current (µA) | 26.2 | 32.6 | 20.6 | 33.7 | 21.3 | 26.2 | 26.1 |
| Start-up circuit released (v(st)) (V) | 0.0227 | 0.0379 | 0.0172 | 0.0319 | 0.0145 | 0.0184 | 0.029 |
| Start-up, 1 µs supply ramp: final vref (no zero-current state) (V) | 1.18 | 1.18 | 1.18 | 1.17 | 1.18 | 1.18 | 1.18 |
| Start-up, 1 µs supply ramp: vref within 1 % from 20 µs after the ramp (%) | 6.76e-07 | 3.96e-07 | 2.73e-07 | 7.1e-07 | 5.48e-07 | 1.62e-07 | 4.53e-07 |
| Start-up, 1 ms supply ramp: final vref (no zero-current state) (V) | 1.18 | 1.18 | 1.18 | 1.17 | 1.18 | 1.18 | 1.18 |
| Start-up, 1 ms supply ramp: vref within 1 % from 20 µs after the ramp (%) | 4.61e-06 | 1.85e-06 | 5.1e-06 | 4.41e-06 | 3.08e-06 | 4.06e-06 | 5.16e-06 |
| Loop gain at DC (dB) | 71.6 | 64.7 | 72.4 | 63.8 | 73.6 | 70.6 | 71.5 |
| Loop phase margin (°) | 53.6 | 53.2 | 55.4 | 53.1 | 54.9 | 53.1 | 54.3 |
| Error amplifier: DC gain (dB) | 75.1 | 69 | 75.2 | 67.2 | 76.4 | 74.6 | 75.1 |
| Error amplifier: unity-gain frequency (core gates as load) (MHz) | 0.958 | 0.747 | 1.29 | 0.668 | 1.12 | 1.09 | 0.813 |
| Error amplifier: systematic input offset (µV) | -22.1 | 6.97 | -23.6 | -17.2 | -39.2 | -24.4 | -21 |

## Corners

| Corner | Models | Temperature (°C) | Parameters |
| :--- | :---: | :---: | :--- |
| tt | tt | 27 | supply = 1.8 |
| ss_hot | ss | 125 | supply = 1.62 |
| ss_cold | ss | -40 | supply = 1.62 |
| ff_hot | ff | 125 | supply = 1.98 |
| ff_cold | ff | -40 | supply = 1.98 |
| sf | sf | 27 | supply = 1.8 |
| fs | fs | 27 | supply = 1.8 |
