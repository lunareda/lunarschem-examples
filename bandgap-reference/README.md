# Bandgap voltage reference

Almost everything in electronics changes with temperature. This circuit makes a voltage that stays
the same: **1.18 V**, whether the chip is at −40 °C or at 125 °C. Nearly every chip has one, because
other circuits need something fixed to measure against.

![The bandgap reference in LunarSchem after a run: the circuit above, the voltages over temperature below](results/lunarschem-window.png)

| | |
| :--- | :--- |
| **Level** | Some analog basics help |
| **You need** | LunarSchem, ngspice and the SKY130 PDK ([how to install](../README.md#what-you-need)) |
| **You learn** | How two voltages that drift in opposite directions add up to one that does not |
| **Time to run** | A few seconds |

## The idea in one minute

- The voltage across a bipolar transistor (`Veb`) **falls** as it gets hotter.
- The *difference* between two such voltages, at different current densities, **rises** as it gets
  hotter.

Add the first to the right amount of the second, and the two drifts cancel.

## Run it

1. In LunarSchem, choose **Open Workspace...** and pick this folder, `bandgap-reference`.
2. Open `tb/tb_bandgap_temp.lsch`. It sweeps the temperature from −40 °C to 125 °C.
3. Press **Run** (or F5). The waveforms open, with temperature along the bottom.
4. Right-click `X1` and choose **Descend into Subcircuit** to look inside, as in the picture.

## What you should see

- `v(vptat)` rises, from 0.30 V to 0.55 V. This is the scaled difference. PTAT means *proportional to
  absolute temperature*.
- `v(x1.e3)` falls, from 0.88 V to 0.63 V. This is the transistor voltage. It lies inside the circuit, so add it
  yourself: open the signal list with the first button of the LunarWave toolbar, type `x1.e3` in the filter and
  click the name that is left.
- `v(vref)` is their sum, and it stays flat at 1.18 V. Over the whole range it moves by only 1.5 mV.

![The three voltages over temperature: one falls, one rises, and their sum is flat](results/vref_temp.png)

## How it works

| Part | Job |
| :--- | :--- |
| Q1, Q2 | Two bipolar transistors. Q2 is eight times larger, so its voltage is a little lower than that of Q1 |
| R1 | The difference between Q1 and Q2 appears across it and sets the current |
| A1 | An amplifier that adjusts the current until both branches are at the same voltage |
| M1, M2, M3 | Three equal current sources, so that every branch has the same current |
| R2, Q3 | The output branch: the scaled difference (R2) on top of a transistor voltage (Q3) |
| RS, MS1, MS2 | The **start-up** parts. Without them the circuit could stay off for ever, with no current at all |

The ratio of R2 to R1 decides how much of the rising part is added.

## Try this

Spoil the balance and see the output tilt:

1. Inside `X1`, double-click the resistor `R2` and change its length `L` from 192.5 to 170.
2. Go back up to the testbench (the arrow next to **Path**) and press **Run**.

There is now too little of the rising part. `v(vref)` drops to 1.13 V at room temperature and falls by
28 mV from cold to hot, instead of moving by 1.5 mV. Undo the change when you are done.

## Results

Every number is checked at seven **corners**: slow, typical and fast transistors, hot and cold, with a
low and a high supply.

| What | Goal | Typical | Over the corners |
| :--- | :---: | :---: | :---: |
| Output voltage | 1.16 to 1.20 V | 1.18 V | 1.17 to 1.18 V |
| Drift with temperature | at most 30 ppm/°C (60 at the other corners) | 8 ppm/°C | up to 16.8 ppm/°C |
| Change when the supply moves by 1 V | at most 5 mV | 1.3 mV | up to 2.6 mV |
| Supply current | at most 50 µA | 26 µA | up to 34 µA |

8 ppm/°C means 8 millionths of the output for each degree. All 16 checks pass. The full list is in
[results.md](results.md).

## Check it yourself

In a terminal, in this folder:

```sh
lunarschem-cli test                               # quick check
python3 ../scripts/verify.py bandgap-reference    # every number at every corner
```

## The layout

`layout/bandgap.gds` is the drawing a chip factory would use. Open it in LunarSchem to look at it.

![The layout of the bandgap reference in LunarSchem](results/layout.png)

```sh
lunarschem-cli drc layout/bandgap.gds --pdk sky130A                          # are the drawing rules kept?
lunarschem-cli lvs layout/bandgap.gds designs/bandgap.lsch --pdk sky130A     # does it match the schematic?
```

These need KLayout, Magic and Netgen. The [design notes](DESIGN.md#layout) have the results and the one known message.

## What is in this folder

| Folder | What it holds |
| :--- | :--- |
| `tb/` | Testbenches: open one and press Run |
| `designs/` | The reference and its amplifier |
| `char/` | Measurements of single devices, used to choose the sizes |
| `layout/` | The chip drawings |
| `results/` | The pictures shown here |

## Go deeper

- [DESIGN.md](DESIGN.md) tells the whole design story: every size, every formula, and what is not covered.
- Next example: [pwm-led-driver](../pwm-led-driver/), which starts as Verilog and ends as a chip layout.
