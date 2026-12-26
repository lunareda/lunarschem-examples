# Verification results

Written by `scripts/verify.py`; do not edit by hand. Each value is the `.meas` result of
the testbench named, simulated with ngspice from LunarSchem's netlist at every corner.

| Specification | Limit | Typical (tt) | Worst case over corners | Result |
| :--- | :---: | :---: | :---: | :---: |
| Clock inverter delay, fan-out of one | ≤ 90 ps | 34.1 ps | 21.3 to 66.3 ps | pass |
| Clock inverter delay, fan-out of four | ≤ 160 ps | 65.7 ps | 43.3 to 119.2 ps | pass |
| Flip-flop clk-to-q at 0.3 GHz | ≤ 450 ps | 161.2 ps | 96.3 to 340.1 ps | pass |
| Flip-flop fastest toggle clock | ≥ 1.5 GHz | 3.76 GHz | 1.81 to 6.24 GHz | pass |
| Delay stage propagation delay | 110 to 550 ps | 202.4 ps | 127.7 to 388 ps | pass |
| Ring alone: clk frequency | 300 to 1500 MHz | 821.8 MHz | 428 to 1302 MHz | pass |
| Ring alone: start-up time from power-up | ≤ 15 ns | 1.48 ns | 1.22 to 9.04 ns | pass |
| Ring alone: clk duty cycle | 40 to 60 % | 50 % | 49.5 to 50.4 % | pass |
| clk frequency | 300 to 1500 MHz | 809.2 MHz | 421.5 to 1281 MHz | pass |
| Division ratio f(clk) / f(q), 16 clk periods | 1.99 to 2.01 | 2 | 2 to 2 | pass |
| clk duty cycle | 40 to 60 % | 50 % | 49.3 to 50.5 % | pass |
| q duty cycle | 45 to 55 % | 49 % | 47.9 to 49.7 % | pass |
| Flip-flop clk-to-q in the circuit | ≤ 450 ps | 186.2 ps | 115.9 to 369.7 ps | pass |
| Toggle margin: fastest flip-flop clock / clk frequency | ≥ 3 | 4.65 | 4.3 to 5.14 | pass |
| Average supply current, typical | ≤ 200 µA | 147.4 µA | 147.4 to 147.4 µA | pass |
| Average supply current, every corner | ≤ 300 µA | 147.4 µA | 66.6 to 250.9 µA | pass |

## Every corner

| Specification | tt | ss_hot | ss_cold | ff_hot | ff_cold | sf | fs |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| Clock inverter delay, fan-out of one (ps) | 34.1 | 63 | 66.3 | 23 | 21.3 | 36 | 33.2 |
| Clock inverter delay, fan-out of four (ps) | 65.7 | 118.5 | 119.2 | 48.8 | 43.3 | 78.2 | 65.5 |
| Flip-flop clk-to-q at 0.3 GHz (ps) | 161.2 | 320.3 | 340.1 | 103.1 | 96.3 | 169.1 | 157.8 |
| Flip-flop fastest toggle clock (GHz) | 3.76 | 2.02 | 1.81 | 5.92 | 6.24 | 3.32 | 4.01 |
| Delay stage propagation delay (ps) | 202.4 | 372.6 | 388 | 141.4 | 127.7 | 220.5 | 202.3 |
| Ring alone: clk frequency (MHz) | 821.8 | 446.2 | 428 | 1177 | 1302 | 753.2 | 822.1 |
| Ring alone: start-up time from power-up (ns) | 1.48 | 1.9 | 9.04 | 1.24 | 1.22 | 1.5 | 1.47 |
| Ring alone: clk duty cycle (%) | 50 | 50.1 | 49.8 | 50.3 | 49.9 | 49.5 | 50.4 |
| clk frequency (MHz) | 809.2 | 439.6 | 421.5 | 1159 | 1281 | 741.4 | 809.6 |
| Division ratio f(clk) / f(q), 16 clk periods (-) | 2 | 2 | 2 | 2 | 2 | 2 | 2 |
| clk duty cycle (%) | 50 | 50.1 | 49.7 | 50.4 | 49.9 | 49.3 | 50.5 |
| q duty cycle (%) | 49 | 48.6 | 47.9 | 49.7 | 49.4 | 49 | 49.6 |
| Flip-flop clk-to-q in the circuit (ps) | 186.2 | 357.1 | 369.7 | 130 | 115.9 | 228.9 | 187.9 |
| Toggle margin: fastest flip-flop clock / clk frequency (-) | 4.65 | 4.59 | 4.3 | 5.14 | 4.87 | 4.48 | 4.96 |
| Average supply current, typical (µA) | 147.4 |  |  |  |  |  |  |
| Average supply current, every corner (µA) | 147.4 | 73.8 | 66.6 | 241.4 | 250.9 | 139.8 | 138.3 |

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
