# Verification results

Written by `scripts/verify.py`; do not edit by hand. Each value is the `.meas` result of
the testbench named, simulated with ngspice from LunarSchem's netlist at every corner.

| Specification | Limit | Typical (tt) | Worst case over corners | Result |
| :--- | :---: | :---: | :---: | :---: |
| Output voltage at 1.0 A | 1.75 to 1.85 V | 1.8 V | 1.79 to 1.8 V | pass |
| Output ripple at 1.0 A (peak to peak) | ≤ 18 mV | 2.97 mV | 2.68 to 3.32 mV | pass |
| Output voltage at 0.5 A | 1.75 to 1.85 V | 1.8 V | 1.79 to 1.8 V | pass |
| Output voltage at 0.1 A | 1.75 to 1.85 V | 1.8 V | 1.8 to 1.8 V | pass |
| Efficiency at 0.5 A | ≥ 88 % | 95.9 % | 94.8 to 96.5 % | pass |
| Load step 0.25 to 0.75 A: undershoot | ≤ 3 % | 1.33 % | 1.17 to 1.47 % | pass |
| Load step: output 20 us after the step | 1.78 to 1.82 V | 1.79 V | 1.79 to 1.79 V | pass |
| Start-up: final output voltage | 1.75 to 1.85 V | 1.8 V | 1.8 to 1.8 V | pass |
| Start-up: overshoot | ≤ 3 % | 0.11 % | 0.0732 to 0.441 % | pass |
| Loop crossover frequency at 1.0 A | 30 to 120 kHz | 68.6 kHz | 62.4 to 74.6 kHz | pass |
| Phase margin at 1.0 A | ≥ 45 deg | 60.6 deg | 58.4 to 61 deg | pass |
| Gain margin at 1.0 A | ≥ 10 dB | 22.3 dB | 19.2 to 25.5 dB | pass |
| Phase margin at 0.1 A | ≥ 45 deg | 59.1 deg | 57 to 59.4 deg | pass |
| Error amplifier DC gain | ≥ 50 dB | 58.5 dB | 53 to 62.3 dB | pass |
| Error amplifier unity-gain bandwidth | ≥ 3 MHz | 8.3 MHz | 4.14 to 16.1 MHz | pass |
| Error amplifier phase margin (5 pF load) | ≥ 60 deg | 87 deg | 76.5 to 88.5 deg | pass |
| PWM comparator delay, ramp crossing to HS off | ≤ 30 ns | 4.39 ns | -0.173 to 7.54 ns | pass |
| PWM comparator delay, ramp reset to HS on | ≤ 30 ns | 4.96 ns | 4.05 to 6.16 ns | pass |
| Dead time, HS off to LS on (1 A) | 3 to 30 ns | 11.5 ns | 10.3 to 15 ns | pass |
| Dead time, LS off to HS on (1 A) | 3 to 30 ns | 15.7 ns | 11.6 to 26.3 ns | pass |
| Low-side gate bounce when sw rises | ≤ 0.6 V | 0.273 V | 0.155 to 0.48 V | pass |
| High-side switch MP on-resistance at 125 degC | ≤ 130 mOhm | 98.7 mOhm | 82.8 to 120.4 mOhm | pass |
| Low-side switch MN on-resistance at 125 degC | ≤ 90 mOhm | 56.4 mOhm | 40.9 to 80.1 mOhm | pass |

## Every corner

| Specification | tt | ss_hot | ss_cold | ff_hot | ff_cold | sf | fs |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| Output voltage at 1.0 A (V) | 1.8 | 1.79 | 1.8 | 1.8 | 1.8 | 1.8 | 1.8 |
| Output ripple at 1.0 A (peak to peak) (mV) | 2.97 | 3.06 | 2.68 | 3.32 | 2.98 | 2.95 | 3.07 |
| Output voltage at 0.5 A (V) | 1.8 | 1.79 | 1.8 | 1.8 | 1.8 | 1.8 | 1.8 |
| Output voltage at 0.1 A (V) | 1.8 | 1.8 | 1.8 | 1.8 | 1.8 | 1.8 | 1.8 |
| Efficiency at 0.5 A (%) | 95.9 | 94.8 | 95.7 | 96.1 | 96.5 | 95.9 | 95.8 |
| Load step 0.25 to 0.75 A: undershoot (%) | 1.33 | 1.23 | 1.17 | 1.47 | 1.33 | 1.34 | 1.32 |
| Load step: output 20 us after the step (V) | 1.79 | 1.79 | 1.79 | 1.79 | 1.79 | 1.79 | 1.79 |
| Start-up: final output voltage (V) | 1.8 | 1.8 | 1.8 | 1.8 | 1.8 | 1.8 | 1.8 |
| Start-up: overshoot (%) | 0.11 | 0.409 | 0.0732 | 0.441 | 0.0787 | 0.103 | 0.122 |
| Loop crossover frequency at 1.0 A (kHz) | 68.6 | 62.7 | 74.6 | 62.4 | 74 | 68.7 | 68.6 |
| Phase margin at 1.0 A (deg) | 60.6 | 60.1 | 58.4 | 61 | 59.6 | 60.4 | 60.6 |
| Gain margin at 1.0 A (dB) | 22.3 | 21.5 | 19.2 | 25.5 | 22.5 | 21.9 | 22.6 |
| Phase margin at 0.1 A (deg) | 59.1 | 58.5 | 57 | 59.4 | 58.2 | 58.9 | 59.1 |
| Error amplifier DC gain (dB) | 58.5 | 53 | 60 | 54.7 | 62.3 | 59.8 | 56.8 |
| Error amplifier unity-gain bandwidth (MHz) | 8.3 | 4.14 | 8.13 | 7.2 | 16.1 | 8.23 | 8.07 |
| Error amplifier phase margin (5 pF load) (deg) | 87 | 76.5 | 88.5 | 84.7 | 84.1 | 87.4 | 86.7 |
| PWM comparator delay, ramp crossing to HS off (ns) | 4.39 | 3.37 | 7.54 | -0.173 | 4.08 | 5.94 | 2.48 |
| PWM comparator delay, ramp reset to HS on (ns) | 4.96 | 5.5 | 6.16 | 4.05 | 4.45 | 5.47 | 4.51 |
| Dead time, HS off to LS on (1 A) (ns) | 11.5 | 15 | 12.8 | 10.5 | 10.3 | 12.4 | 10.9 |
| Dead time, LS off to HS on (1 A) (ns) | 15.7 | 26.3 | 17.7 | 14.9 | 11.6 | 16.7 | 15.6 |
| Low-side gate bounce when sw rises (V) | 0.273 | 0.295 | 0.268 | 0.276 | 0.247 | 0.155 | 0.48 |
| High-side switch MP on-resistance at 125 degC (mOhm) | 98.7 | 120.4 |  |  | 82.8 | 113.1 | 87.2 |
| Low-side switch MN on-resistance at 125 degC (mOhm) | 56.4 | 79.7 |  |  | 40.9 | 42.7 | 80.1 |

## Corners

| Corner | Models | Temperature (°C) | Parameters |
| :--- | :---: | :---: | :--- |
| tt | tt | 27 | supply = 5.0 |
| ss_hot | ss | 125 | supply = 4.5 |
| ss_cold | ss | -40 | supply = 4.5 |
| ff_hot | ff | 125 | supply = 5.5 |
| ff_cold | ff | -40 | supply = 5.5 |
| sf | sf | 27 | supply = 5.0 |
| fs | fs | 27 | supply = 5.0 |
