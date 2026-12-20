# Verification results

Written by `scripts/verify.py`; do not edit by hand. Each value is the `.meas` result of
the testbench named, simulated with ngspice from FerroSchem's netlist at every corner.

| Specification | Limit | Typical (tt) | Worst case over corners | Result |
| :--- | :---: | :---: | :---: | :---: |
| Output voltage, highest, load 0 to 50 mA | ≤ 1.84 V | 1.8 V | 1.79 to 1.82 V | pass |
| Output voltage, lowest, load 0 to 50 mA | ≥ 1.76 V | 1.79 V | 1.78 to 1.79 V | pass |
| Load regulation, 1 mA to 50 mA | ≤ 0.5 mV/mA | 0.173 mV/mA | 0.126 to 0.339 mV/mA | pass |
| Line regulation, VIN 2.2 V to 3.6 V, 50 mA | ≤ 5 mV/V | 1.97 mV/V | 1.65 to 2.74 mV/V | pass |
| Output voltage, lowest, VIN 2.2 V to 3.6 V, 50 mA | ≥ 1.76 V | 1.78 V | 1.78 to 1.79 V | pass |
| Dropout voltage at 50 mA | ≤ 200 mV | 95.1 mV | 69.3 to 130.6 mV | pass |
| Quiescent current, no load | ≤ 100 uA | 40.2 uA | 29.4 to 57.5 uA | pass |
| Ground current at 50 mA | ≤ 500 uA | 138.9 uA | 123.1 to 190.8 uA | pass |
| PSRR at 1 kHz, 50 mA | ≥ 40 dB | 58.2 dB | 43.1 to 60.4 dB | pass |
| PSRR at 100 kHz, 50 mA | ≥ 30 dB | 58.2 dB | 43.1 to 60.4 dB | pass |
| Load step 1 mA to 50 mA in 100 ns: undershoot | ≤ 100 mV | 9.35 mV | 7.16 to 16.6 mV | pass |
| Load step: deviation from final value, 21 us to 30 us after the step | ≤ 1 mV | 2.6e-07 mV | 6.12e-08 to 3.15e-07 mV | pass |
| Loop phase margin, no load | ≥ 45 deg | 75.7 deg | 68.7 to 84.3 deg | pass |
| Loop phase margin, 1 mA | ≥ 45 deg | 75.1 deg | 70.5 to 83 deg | pass |
| Loop phase margin, 50 mA | ≥ 45 deg | 64.3 deg | 57.6 to 78.2 deg | pass |
| Loop gain at DC, 50 mA | ≥ 40 dB | 52.1 dB | 41 to 54.6 dB | pass |
| Loop unity-gain frequency, 50 mA | ≥ 0.5 MHz | 2.31 MHz | 1.04 to 3.09 MHz | pass |
| Start-up time to 98 % of 1.8 V (VIN ramp 0 V to supply in 100 us) | ≤ 150 us | 56.8 us | 51.3 to 84.9 us | pass |
| Start-up overshoot: peak output voltage | ≤ 1.84 V | 1.79 V | 1.79 to 1.8 V | pass |
| Error amplifier gain at 10 Hz (13 pF gate load) | ≥ 30 dB | 37.9 dB | 33.9 to 38.8 dB | pass |
| Error amplifier unity-gain frequency (13 pF gate load) | ≥ 10 MHz | 62.2 MHz | 37.6 to 76.1 MHz | pass |
| Error amplifier gate drive, largest source-gate voltage | ≥ 1.6 V | 2.82 V | 1.86 to 3.15 V | pass |
| Error amplifier gate drive, smallest source-gate voltage | ≤ 0.9 V | 0.458 V | 0.188 to 0.743 V | pass |

## Every corner

| Specification | tt | ss_hot | ss_cold | ff_hot | ff_cold | sf | fs |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| Output voltage, highest, load 0 to 50 mA (V) | 1.8 | 1.82 | 1.79 | 1.82 | 1.8 | 1.8 | 1.8 |
| Output voltage, lowest, load 0 to 50 mA (V) | 1.79 | 1.79 | 1.78 | 1.79 | 1.78 | 1.79 | 1.78 |
| Load regulation, 1 mA to 50 mA (mV/mA) | 0.173 | 0.339 | 0.146 | 0.323 | 0.126 | 0.154 | 0.2 |
| Line regulation, VIN 2.2 V to 3.6 V, 50 mA (mV/V) | 1.97 | 2.54 | 1.65 | 2.74 | 1.68 | 2.1 | 2.19 |
| Output voltage, lowest, VIN 2.2 V to 3.6 V, 50 mA (V) | 1.78 | 1.79 | 1.78 | 1.78 | 1.78 | 1.78 | 1.78 |
| Dropout voltage at 50 mA (mV) | 95.1 | 130.6 | 99.8 | 99.5 | 69.3 | 128.6 | 81 |
| Quiescent current, no load (uA) | 40.2 | 53.5 | 29.4 | 57.5 | 32.6 | 39.9 | 40.4 |
| Ground current at 50 mA (uA) | 138.9 | 190.8 | 173.6 | 144.2 | 123.1 | 141.8 | 135 |
| PSRR at 1 kHz, 50 mA (dB) | 58.2 | 43.1 | 47 | 55.8 | 60.4 | 58.8 | 56.7 |
| PSRR at 100 kHz, 50 mA (dB) | 58.2 | 43.1 | 47 | 55.7 | 60.4 | 58.8 | 56.7 |
| Load step 1 mA to 50 mA in 100 ns: undershoot (mV) | 9.35 | 16.6 | 7.93 | 15.9 | 7.16 | 8.84 | 10.2 |
| Load step: deviation from final value, 21 us to 30 us after the step (mV) | 2.6e-07 | 6.12e-08 | 9.45e-08 | 1.69e-07 | 2.92e-07 | 3.15e-07 | 2.11e-07 |
| Loop phase margin, no load (deg) | 75.7 | 84.3 | 80.6 | 82.3 | 68.7 | 74.1 | 77.3 |
| Loop phase margin, 1 mA (deg) | 75.1 | 83 | 79.4 | 79.7 | 70.5 | 72.7 | 77.2 |
| Loop phase margin, 50 mA (deg) | 64.3 | 78.2 | 62.9 | 75.8 | 60.7 | 57.6 | 70.6 |
| Loop gain at DC, 50 mA (dB) | 52.1 | 41 | 48.3 | 48.2 | 54.6 | 53.1 | 50.8 |
| Loop unity-gain frequency, 50 mA (MHz) | 2.31 | 1.04 | 2.18 | 1.5 | 3.09 | 2.42 | 2.11 |
| Start-up time to 98 % of 1.8 V (VIN ramp 0 V to supply in 100 us) (us) | 56.8 | 83.5 | 84.9 | 51.3 | 51.3 | 59.3 | 55.6 |
| Start-up overshoot: peak output voltage (V) | 1.79 | 1.8 | 1.79 | 1.8 | 1.79 | 1.79 | 1.79 |
| Error amplifier gain at 10 Hz (13 pF gate load) (dB) | 37.9 | 33.9 | 36.7 | 35.8 | 38.8 | 38.4 | 36.9 |
| Error amplifier unity-gain frequency (13 pF gate load) (MHz) | 62.2 | 51.1 | 37.6 | 76.1 | 73.1 | 48.1 | 73.3 |
| Error amplifier gate drive, largest source-gate voltage (V) | 2.82 | 1.86 | 1.99 | 2.9 | 3.15 | 2.9 | 2.73 |
| Error amplifier gate drive, smallest source-gate voltage (V) | 0.458 | 0.33 | 0.743 | 0.188 | 0.595 | 0.59 | 0.33 |

## Corners

| Corner | Models | Temperature (°C) | Parameters |
| :--- | :---: | :---: | :--- |
| tt | tt | 27 | supply = 3.3 |
| ss_hot | ss | 125 | supply = 2.2 |
| ss_cold | ss | -40 | supply = 2.2 |
| ff_hot | ff | 125 | supply = 3.6 |
| ff_cold | ff | -40 | supply = 3.6 |
| sf | sf | 27 | supply = 3.3 |
| fs | fs | 27 | supply = 3.3 |
