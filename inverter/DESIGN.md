# Design notes: the CMOS inverter

This is the full engineering story: what each part is for, and how every number was checked.
New here? Start with the [README](README.md), which explains the circuit in plain words.

A static CMOS inverter on SKY130 (`sky130A`) for a 1.8 V supply, with its layout. It is a teaching example: small enough to
check by eye, with every step from the schematic to the simulation of the layout.

## Specification

Checked at seven corners (tt; ss and ff at -40 °C and 125 °C with the supply 10 % low and high; sf; fs) by `specs.toml`.
The limits are wide on purpose: they catch a broken circuit, not a slow one.

| Quantity | Limit | Typical | Over the corners |
| :--- | :---: | :---: | :---: |
| Output low level | ≤ 1 mV | 0.013 µV | up to 0.027 µV |
| Output high level, below the supply | ≤ 1 mV | 0.012 µV | up to 1.2 µV |
| Delay, output falling | ≤ 200 ps | 53 ps | 38.7 to 76.2 ps |
| Delay, output rising | ≤ 900 ps | 177.4 ps | 120.1 to 326.5 ps |
| Energy of one full cycle | ≤ 150 fJ | 44.4 fJ | 35.7 to 53.8 fJ |
| Input voltage where the output switches | 30 to 60 % of the supply | 39.9 % | 35.8 to 44.1 % |

## The circuit (`designs/inverter.lsch`)

| Part | Device | W / L | Body |
| :--- | :--- | :---: | :--- |
| M1 | `nfet_01v8` | 1 µm / 0.15 µm | `vss` |
| M2 | `pfet_01v8` | 2 µm / 0.5 µm | `vdd` |

The gate of M2 is longer than the shortest one allowed. That makes the PMOS the weaker of the two, and it shows in the
numbers: the output rises 3.3 times slower than it falls, and the output switches at 40 % of the supply instead of near the
middle. With `L` = 0.15 µm for M2, the delays are 49 ps and 58 ps and the switching point is at 48 %.

The body of M1 is the pin `vss`, not the global ground. The layout ties the substrate to `vss`, so any other name there
is a difference in LVS.

## The testbenches

| File | What it does |
| :--- | :--- |
| `tb/tb_inverter.lsch` | A pulse with edges of 100 ps and a period of 10 ns, and a load of 10 fF. Measures the levels, both delays and the energy |
| `tb/tb_inverter_dc.lsch` | Sweeps the input slowly from 0 V to the supply. Measures where output and input are equal |

The delays run from the input at half the supply to the output at half the supply, at the second pulse. The energy is the
charge from the supply over one period, times the supply voltage. Charging 10 fF to 1.8 V alone takes 32 fJ; the rest goes
into the transistors' own capacitance and the short moment in which both conduct.

## Layout

`layout/inverter.gds` has the two transistors, a substrate tie and a well tie, with all wires on `li1`. The pins `vin`, `vout`,
`vdd` and `vss` are labels on `li1.label` (67/5), each with a box on `li1.pin` (67/16).

```sh
lunarschem-cli drc layout/inverter.gds --pdk sky130A
lunarschem-cli drc layout/inverter.gds --pdk sky130A --tool magic
lunarschem-cli lvs layout/inverter.gds designs/inverter.lsch --pdk sky130A
lunarschem-cli lvs layout/inverter.gds designs/inverter.lsch --pdk sky130A --tool klayout
lunarschem-cli sim tb/tb_inverter.lsch --circuit both --layout inverter=layout/inverter.gds --plot both.svg
```

DRC is clean with KLayout and Magic, and LVS matches with Netgen and KLayout.

How a pin is marked decides whether the layout can be simulated. Tried on this layout, with Magic's extraction:

| In the layout | LVS | Pins in the extracted netlist |
| :--- | :---: | :--- |
| Label on `li1.label` only | match, with a note | none |
| Label on `li1.label` and a box on `li1.pin` | match | all four |
| Label on `li1.pin` only | match | all four |

Extraction finds 1.9 fF of wiring capacitance in 6 capacitors. At tt:

| | Schematic | With the layout's wires |
| :--- | :---: | :---: |
| Delay, output falling | 53 ps | 55 ps |
| Delay, output rising | 177 ps | 187 ps |

## Limitations

- The specification is checked on the schematic. The layout was simulated at tt only, with its wiring capacitance and
  without wiring resistance.
- No Monte Carlo mismatch.
- Ideal testbench elements: the supply `V1`, the input source `V2` and the 10 fF load `C1`.
