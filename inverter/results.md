# Verification results

Written by `scripts/verify.py`; do not edit by hand. Each value is the `.meas` result of
the testbench named, simulated with ngspice from LunarSchem's netlist at every corner.

| Specification | Limit | Typical (tt) | Worst case over corners | Result |
| :--- | :---: | :---: | :---: | :---: |
| Output low level | ≤ 1000 µV | 0.0131 µV | 0.00316 to 0.0273 µV | pass |
| Output high level, below the supply | ≤ 1000 µV | 0.0117 µV | 0.00907 to 1.19 µV | pass |
| Delay, output falling | ≤ 200 ps | 53 ps | 38.7 to 76.2 ps | pass |
| Delay, output rising | ≤ 900 ps | 177.4 ps | 120.1 to 326.5 ps | pass |
| Energy of one full cycle, 10 fF load | ≤ 150 fJ | 44.4 fJ | 35.7 to 53.8 fJ | pass |
| Input voltage where the output switches, share of the supply | 30 to 60 % | 39.9 % | 35.8 to 44.1 % | pass |

## Every corner

| Specification | tt | ss_hot | ss_cold | ff_hot | ff_cold | sf | fs |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| Output low level (µV) | 0.0131 | 0.0273 | 0.00434 | 0.0192 | 0.00925 | 0.00316 | 0.00656 |
| Output high level, below the supply (µV) | 0.0117 | 0.138 | 0.0117 | 1.19 | 0.00907 | 0.037 | 0.0115 |
| Delay, output falling (ps) | 53 | 76.2 | 64.9 | 45.5 | 38.7 | 44.8 | 62.4 |
| Delay, output rising (ps) | 177.4 | 256.3 | 326.5 | 120.1 | 125.4 | 214 | 153.2 |
| Energy of one full cycle, 10 fF load (fJ) | 44.4 | 37.1 | 35.7 | 53.8 | 52.3 | 44.2 | 44.7 |
| Input voltage where the output switches, share of the supply (%) | 39.9 | 43.3 | 39.4 | 39.1 | 37.4 | 35.8 | 44.1 |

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
