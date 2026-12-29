# Design notes: the counter with a DAC

This is the full engineering story: how every part got its size, and how every number was checked.
New here? Start with the [README](README.md), which explains the circuit in plain words.

A binary-weighted resistor DAC on SKY130 (`sky130A`) for a 1.8 V supply, driven directly by the outputs of a Verilog counter,
with a complete layout. It is a teaching example for mixed-signal work: the same chip is simulated with ideal parts, with the
resistors of the PDK, and with the transistors and wires of its layout.

## Specification

Checked at tt, 27 °C and 1.8 V by `lunarschem-cli test`. The clock has a period of 20 ns, and every value is read 18 ns after
its clock edge. The limits are the ideal value ± 12 mV, a tenth of a step.

| Digit | Ideal | Schematic | Layout | Layout, step from the digit before |
| :---: | :---: | :---: | :---: | :---: |
| 0 | 0 V | 0 V | 0 V | |
| 1 | 0.120 V | 0.114 V | 0.116 V | 0.116 V |
| 2 | 0.240 V | 0.233 V | 0.233 V | 0.117 V |
| 3 | 0.360 V | 0.353 V | 0.355 V | 0.122 V |
| 4 | 0.480 V | 0.473 V | 0.456 V | 0.101 V |
| 5 | 0.600 V | 0.593 V | 0.580 V | 0.124 V |
| 6 | 0.720 V | 0.714 V | 0.702 V | 0.121 V |
| 7 | 0.840 V | 0.834 V | 0.827 V | 0.125 V |
| 8 | 0.960 V | 0.953 V | 0.884 V | 0.057 V |
| 9 | 1.080 V | 1.074 V | 1.013 V | 0.129 V |

The schematic is inside the limits at every digit. **The layout is not, from digit 4 on.** That is a true property of this
design and the reason for the example. The staircase still rises at every step.

The schematic is about 7 mV low because the output has not settled completely when it is read.

## The converter (`designs/counter_dac.lsch`)

The output is the average of the four wires, each weighted by the conductance of its resistor:
`vout = 1.8 V × digit × (1/80 kΩ) / (15/80 kΩ) = digit × 0.12 V`.

| Part | Wire | Value | Device | W / L |
| :--- | :--- | :---: | :--- | :---: |
| R1 | `digit[3]` | 10 kΩ | `res_xhigh_po_0p35` | 0.35 µm / 1.645 µm |
| R2 | `digit[2]` | 20 kΩ | `res_xhigh_po_0p35` | 0.35 µm / 3.395 µm |
| R3 | `digit[1]` | 40 kΩ | `res_xhigh_po_0p35` | 0.35 µm / 6.9 µm |
| R4 | `digit[0]` | 80 kΩ | `res_xhigh_po_0p35` | 0.35 µm / 13.905 µm |

At this width the resistor measures about 623 Ω for its two ends plus 5.71 kΩ for each µm of length. The lengths come from
that line, so doubling the resistance is a little more than doubling the length.

The four resistors in parallel are 5.33 kΩ. With the load of 1 pF this gives a time constant of 5.3 ns.

ERC reports no errors, and two warnings: `seg` and `carry` of the counter are not used.

## Why the layout is lower

Each output of the counter is a `sky130_fd_sc_hd__buf_2` cell. In the Verilog run the outputs are ideal voltages. In the
layout they are transistors. Four of these cells with the four resistors alone, without any wires, give at digit 8:

| | Value |
| :--- | :---: |
| `digit[3]`, driven high | 1.651 V instead of 1.8 V |
| Resistance of its output, from drop and current | 1.96 kΩ |
| `vout` | 0.888 V |

The complete layout gives 0.884 V. So the output resistance explains nearly the whole difference to the 0.953 V of the
schematic. It adds 20 % to R1 but only 2 % to R4, and that is why the step from 7 to 8 suffers most: there R1 takes over from
the other three.

With 12 kΩ in place of 10 kΩ for R1, the ideal testbench gives 0.881 V at digit 8.

Ways to improve it, not done here: larger resistors (the settling time grows with them), stronger output cells, or an R-2R
ladder made of equal parts.

## The testbenches

| File | What it does |
| :--- | :--- |
| `tb/tb_dac_ideal.lsch` | The Verilog counter with four ideal resistors on one sheet. Measures digits 7 to 9 |
| `tb/tb_counter_dac.lsch` | The chip with a load of 1 pF. Measures every digit |

Both count up from 0, and down after 300 ns.

## Layout

`layout/counter_dac.gds` holds the layout of the counter, unchanged from `layout/digit_counter/`, and the four resistors at
its right. `digit[1]` and `digit[2]` leave the counter on that side. `digit[0]` leaves on the left and `digit[3]` at the
bottom, so both go around below the block. The wires are on `met2` and `met3`, and `vout` is on `met1`. The pins are labels,
each with a box on the pin layer.

```sh
lunarschem-cli drc layout/counter_dac.gds --pdk sky130A --tool klayout
lunarschem-cli drc layout/counter_dac.gds --pdk sky130A --tool magic
lunarschem-cli lvs layout/counter_dac.gds designs/counter_dac.lsch --pdk sky130A
lunarschem-cli lvs layout/counter_dac.gds designs/counter_dac.lsch --pdk sky130A --tool klayout
lunarschem-cli test chip --circuit both
```

KLayout's DRC is clean. Magic's DRC reports only `rpm.1` ("Width of RPM/URPM < 1.27um"), seven times, on the 0.35 µm wide
poly resistors; KLayout's SKY130 rules accept the same shapes. LVS matches with Netgen and with KLayout.

Extraction finds 1,236 devices and 3,326 capacitors with 0.99 pF together.

`lunarschem-cli hdl layout` makes the counter's own layout again, not the chip around it.

## Limitations

- All numbers are at tt, 27 °C and 1.8 V. The output follows the supply directly, because the supply is the reference.
- The layout was simulated with its wiring capacitance and without wiring resistance.
- No Monte Carlo mismatch. The resistors are single pieces of different lengths, not made of equal units, so they match less
  well than they could.
- Ideal testbench elements: the supply `VDD`, the sources and the 1 pF load.
