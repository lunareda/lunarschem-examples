# Verification results

Written by `scripts/verify.py`; do not edit by hand. Each value is the `.meas` result of
the testbench named, simulated with ngspice from LunarSchem's netlist at every corner.

| Specification | Limit | Typical (tt) | Worst case over corners | Result |
| :--- | :---: | :---: | :---: | :---: |
| Open-loop DC gain | ≥ 60 dB | 76.7 dB | 74.9 to 77.6 dB | pass |
| Unity-gain frequency | ≥ 20 MHz | 38 MHz | 29.2 to 50.1 MHz | pass |
| Phase margin | ≥ 60 deg | 73.7 deg | 71.6 to 77.1 deg | pass |
| Open-loop gain at input common mode 0.8 V | ≥ 60 dB | 77 dB | 75.4 to 78 dB | pass |
| Unity-gain frequency at input common mode 0.8 V | ≥ 20 MHz | 35.4 MHz | 27.3 to 46.1 MHz | pass |
| Open-loop gain at input common mode 1.1 V | ≥ 60 dB | 75.5 dB | 67.8 to 76.7 dB | pass |
| Unity-gain frequency at input common mode 1.1 V | ≥ 20 MHz | 38.9 MHz | 29.7 to 52.1 MHz | pass |
| Open-loop gain at output 0.2 V | ≥ 60 dB | 69.2 dB | 64.6 to 71.5 dB | pass |
| Open-loop gain at output VDD - 0.2 V | ≥ 60 dB | 70.5 dB | 66.8 to 72 dB | pass |
| CMRR at 10 Hz | ≥ 60 dB | 73.9 dB | 69.3 to 77.6 dB | pass |
| PSRR (VDD) at 10 Hz | ≥ 50 dB | 78.9 dB | 71.1 to 80.7 dB | pass |
| Slew rate, rising | ≥ 10 V/us | 28.2 V/us | 25.5 to 30.2 V/us | pass |
| Slew rate, falling | ≥ 10 V/us | 20.3 V/us | 19.2 to 21.4 V/us | pass |
| 1 % settling, 0.2 V rising step | ≤ 200 ns | 18.7 ns | 18.4 to 20.2 ns | pass |
| 1 % settling, 0.2 V falling step | ≤ 200 ns | 29.7 ns | 15.9 to 35.4 ns | pass |
| Overshoot, 0.2 V step | ≤ 5 % | 0.143 % | 0.00815 to 0.337 % | pass |
| Systematic input offset | -2 to 2 mV | -0.0751 mV | -0.114 to -0.0362 mV | pass |
| Supply current (bias included) | ≤ 300 uA | 129.9 uA | 128.7 to 130.9 uA | pass |
| Drawn buffer: 1 % settling, 0.1 V step | ≤ 200 ns | 19.1 ns | 18.6 to 20.8 ns | pass |
| Drawn buffer: overshoot, 0.1 V step | ≤ 5 % | -0.0742 % | -0.114 to -0.00433 % | pass |
| 5T OTA: open-loop DC gain | ≥ 30 dB | 37.4 dB | 34.6 to 37.8 dB | pass |
| 5T OTA: slew rate, rising | ≥ 8 V/us | 11.2 V/us | 9.96 to 12 V/us | pass |
| 5T OTA: slew rate, falling | ≥ 8 V/us | 11.4 V/us | 10.3 to 12 V/us | pass |
| Bias: vbias at IREF = 10 uA | 0.5 to 0.85 V | 0.663 V | 0.593 to 0.722 V | pass |
| Bias: tail copy (3 units) at 0.3 V drain | 2.7 to 3.1 x IREF | 2.88 x IREF | 2.86 to 2.9 x IREF | pass |

## Every corner

| Specification | tt | ss_hot | ss_cold | ff_hot | ff_cold | sf | fs |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| Open-loop DC gain (dB) | 76.7 | 74.9 | 76.3 | 75.4 | 77.3 | 77.6 | 75.6 |
| Unity-gain frequency (MHz) | 38 | 29.2 | 45.4 | 31.6 | 50.1 | 39.3 | 36.5 |
| Phase margin (deg) | 73.7 | 71.6 | 76.9 | 72.1 | 77.1 | 72.2 | 75.5 |
| Open-loop gain at input common mode 0.8 V (dB) | 77 | 75.5 | 77.4 | 75.4 | 77.4 | 78 | 75.9 |
| Unity-gain frequency at input common mode 0.8 V (MHz) | 35.4 | 27.3 | 38.3 | 30.2 | 46.1 | 37.3 | 32.4 |
| Open-loop gain at input common mode 1.1 V (dB) | 75.5 | 72.6 | 67.8 | 74.9 | 76.7 | 76 | 74.7 |
| Unity-gain frequency at input common mode 1.1 V (MHz) | 38.9 | 29.7 | 45.4 | 32 | 52.1 | 39.8 | 37.7 |
| Open-loop gain at output 0.2 V (dB) | 69.2 | 64.6 | 70.8 | 65 | 71.5 | 70 | 68.3 |
| Open-loop gain at output VDD - 0.2 V (dB) | 70.5 | 66.8 | 70.9 | 67.4 | 72 | 71 | 70 |
| CMRR at 10 Hz (dB) | 73.9 | 71 | 73.7 | 74.4 | 75.7 | 77.6 | 69.3 |
| PSRR (VDD) at 10 Hz (dB) | 78.9 | 75.5 | 71.1 | 79.4 | 80.7 | 79.4 | 77.9 |
| Slew rate, rising (V/us) | 28.2 | 25.5 | 30 | 26.1 | 30.2 | 28.3 | 27.9 |
| Slew rate, falling (V/us) | 20.3 | 19.2 | 20.8 | 19.7 | 21.4 | 20.6 | 19.9 |
| 1 % settling, 0.2 V rising step (ns) | 18.7 | 20.2 | 19.3 | 19.7 | 19.2 | 18.4 | 19.4 |
| 1 % settling, 0.2 V falling step (ns) | 29.7 | 35.4 | 26.3 | 32.1 | 15.9 | 28.6 | 31.1 |
| Overshoot, 0.2 V step (%) | 0.143 | 0.337 | 0.00815 | 0.304 | 0.0255 | 0.146 | 0.132 |
| Systematic input offset (mV) | -0.0751 | -0.0955 | -0.114 | -0.0362 | -0.0609 | -0.0675 | -0.0868 |
| Supply current (bias included) (uA) | 129.9 | 129.9 | 128.7 | 130.9 | 129.8 | 130.5 | 129.2 |
| Drawn buffer: 1 % settling, 0.1 V step (ns) | 19.1 | 20.2 | 20.8 | 19.5 | 20.3 | 18.6 | 20.1 |
| Drawn buffer: overshoot, 0.1 V step (%) | -0.0742 | -0.0353 | -0.114 | -0.00433 | -0.0609 | -0.0667 | -0.0859 |
| 5T OTA: open-loop DC gain (dB) | 37.4 | 35.9 | 34.6 | 37.7 | 37.8 | 37.7 | 36.9 |
| 5T OTA: slew rate, rising (V/us) | 11.2 | 9.96 | 10.9 | 11.1 | 12 | 11.3 | 11 |
| 5T OTA: slew rate, falling (V/us) | 11.4 | 10.3 | 11.6 | 10.7 | 12 | 11.7 | 11 |
| Bias: vbias at IREF = 10 uA (V) | 0.663 | 0.642 | 0.722 | 0.593 | 0.678 | 0.632 | 0.696 |
| Bias: tail copy (3 units) at 0.3 V drain (x IREF) | 2.88 | 2.89 | 2.86 | 2.9 | 2.86 | 2.89 | 2.87 |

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
