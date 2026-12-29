# Counter and DAC: a digit becomes a voltage

A Verilog counter and four resistors make a small **digital-to-analog converter** (DAC). The counter goes from 0 to 9, and
the output climbs like a staircase, one step for each digit. You run it three ways: with ideal resistors, with real
resistors of the chip process, and with the complete chip layout.

Full design details: [DESIGN.md](DESIGN.md).

![The converter in LunarSchem: the counter and its four resistors above, the staircases below. The dashed line is the layout](results/lunarschem-window.png)

| | |
| :--- | :--- |
| **Level** | Mixed |
| **You need** | LunarSchem, ngspice, the SKY130 PDK and Icarus Verilog or Verilator ([how to install](../README.md#what-you-need)). Magic and Netgen for the layout |
| **You learn** | How digital and analog parts work together, and what only a layout can tell you |
| **Time to run** | A few seconds; about 30 seconds with the layout |

## The idea in one minute

The counter gives its digit as four wires, `digit[3]` to `digit[0]`. They stand for 8, 4, 2 and 1. Each wire is at 1.8 V or
at 0 V, and each one drives the same output through a resistor:

| Wire | Stands for | Resistor |
| :--- | :---: | :---: |
| `digit[3]` | 8 | 10 kΩ |
| `digit[2]` | 4 | 20 kΩ |
| `digit[1]` | 2 | 40 kΩ |
| `digit[0]` | 1 | 80 kΩ |

Half the resistance pulls twice as hard. So `digit[3]` moves the output 8 times as far as `digit[0]`, and the output is
always the digit times 0.12 V.

## Run it

1. In LunarSchem, choose **Open Workspace...** and pick this folder, `counter-dac`.
2. Open `tb/tb_dac_ideal.lsch`. This is the whole idea on one sheet, with ideal resistors.
3. Press **Run** (or F5). The waveforms open.
4. Now do the same with `tb/tb_counter_dac.lsch`. Here the counter and the resistors are one chip, `X1`. Right-click it and
   choose **Descend into Subcircuit** to look inside.

## What you should see

- `v(vout)` climbs in steps of 0.12 V, from 0 V up to 1.07 V at digit 9, and drops back to 0 V.
- At 300 ns `v(up)` goes low, and from then on the staircase goes down.
- Each step is rounded. The resistors have to charge the capacitor `CL` of 1 pF first.

## Now with the layout

`layout/counter_dac.gds` is the drawing a chip factory would use: the counter, the four resistors to its right, and the wires
between them.

![The layout of the chip in LunarSchem: the counter, and the four resistors at its right](results/layout.png)

1. Go back to `tb/tb_counter_dac.lsch`. If you are inside `X1`, go up first.
2. Press the arrow beside **Run** and choose **Both**.
3. Press **F5**. The circuit runs twice: as drawn, and with the transistors and wires of the layout.

The staircase of the layout is not straight any more:

| Digit | Ideal | Schematic | Layout |
| :---: | :---: | :---: | :---: |
| 3 | 0.360 V | 0.353 V | 0.355 V |
| 4 | 0.480 V | 0.473 V | 0.456 V |
| 7 | 0.840 V | 0.834 V | 0.827 V |
| 8 | 0.960 V | 0.953 V | **0.884 V** |
| 9 | 1.080 V | 1.074 V | 1.013 V |

From 7 to 8 the output should rise by 0.12 V, but it rises by only 0.06 V.

**Why?** In Verilog a wire is simply 1.8 V, however much current it gives. In the layout each wire comes from a small
transistor, and that transistor has a resistance too: about 2 kΩ. It adds to the resistor behind it. For the 80 kΩ resistor
that hardly matters. For the 10 kΩ one it is a lot, and digit 8 uses only that one.

Neither the Verilog nor the schematic can show this. It takes the real transistors of the layout.

## Try this

Check that explanation with one change:

1. Open `tb/tb_dac_ideal.lsch`, select R1 and change its value from `10k` to `12k` in the **Inspector**.
2. Run it.

Digit 8 now gives 0.881 V, almost the 0.884 V of the layout. Change it back to `10k` when you are done.

How would you repair the chip? Make all four resistors larger, so that 2 kΩ matters less, or give the counter stronger
output transistors. Larger resistors make the steps slower.

## Check it yourself

In a terminal, in this folder:

```sh
lunarschem-cli hdl test                                                              # the Verilog alone
lunarschem-cli test                                                                  # both testbenches
lunarschem-cli test chip --circuit both                                              # and with the layout
lunarschem-cli drc layout/counter_dac.gds --pdk sky130A                              # are the drawing rules kept?
lunarschem-cli lvs layout/counter_dac.gds designs/counter_dac.lsch --pdk sky130A     # does it match the schematic?
```

The third one reports **FAIL** from digit 4 on. That is right: the limits are the ideal staircase, and the layout misses
it. The last two need KLayout, Magic and Netgen.

## What is in this folder

| Folder | What it holds |
| :--- | :--- |
| `tb/` | Testbenches: open one and press Run |
| `designs/` | The chip and the symbols |
| `rtl/`, `test/` | The Verilog of the counter, and its test |
| `layout/` | The chip drawing, and the counter's own layout in `digit_counter/` |
| `results/` | The pictures shown here |

## Go deeper

- The counter alone, from Verilog to layout: [counter-layout](../counter-layout/).
- Next example: [ring-oscillator-divider](../ring-oscillator-divider/), which makes a clock from a loop of inverters.
