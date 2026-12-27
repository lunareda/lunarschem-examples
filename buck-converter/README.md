# Buck converter

A buck converter steps a voltage down and wastes almost nothing on the way: here from **5 V to 1.8 V**, up to
1 A, with about **96 %** of the energy reaching the load. A linear regulator doing the same job would
turn almost two thirds of it into heat. Buck converters feed the processors in phones and laptops.

![The converter in LunarSchem after a run: the circuit above, the switching waveforms below](results/lunarschem-window.png)

| | |
| :--- | :--- |
| **Level** | The largest example here. Look at [ldo-regulator](../ldo-regulator/) first |
| **You need** | LunarSchem, ngspice and the SKY130 PDK ([how to install](../README.md#what-you-need)) |
| **You learn** | How switching, an inductor and a feedback loop make one voltage from another |
| **Time to run** | About 20 seconds |

## The idea in one minute

Connect 5 V to a wire for 36 % of the time and 0 V for the rest. The average is 5 V × 0.36 = 1.8 V. Do this a
million times a second, and let an inductor and a capacitor smooth out the bumps. What is left is a steady 1.8 V.

The two switches are either fully on or fully off, so they waste very little.

## Run it

1. In LunarSchem, choose **Open Workspace...** and pick this folder, `buck-converter`.
2. Open `tb/tb_buck_steady.lsch`. The converter is the block `X1`.
3. Press **Run** (or F5). It takes about 20 seconds, then the waveforms open.
4. Right-click `X1` and choose **Descend into Subcircuit** to look inside, as in the picture.

## What you should see

The viewer starts with the output, `v(vout)`. It looks bumpy, but read the scale: the bumps are only 3 mV high, on
an output of 1.8 V. They are what is left of the switching, and are called **ripple**.

To see where they come from, open the signal list with the first button of the LunarWave toolbar. Type a name in the
filter and press **+** beside the signal that is left:

- `x1.sw`, the switch node, jumps between 5 V and 0 V once every microsecond.
- `xl1.l1`, the inductor current, is a triangle around 1 A: it rises while the switch node is high and
  falls while it is low.

![The output, the switch node and the inductor current over six switching periods](results/steady_state.png)

## How it works

| Part | Job |
| :--- | :--- |
| MP | The **high-side switch**. When it is on, the inductor is connected to 5 V |
| MN | The **low-side switch**. When it is on, the inductor is connected to ground |
| L1, COUT | The **filter** that smooths the pulses. These two parts sit outside the chip |
| RLOAD | The load, 1.8 Ω, which draws 1 A |
| R1, R2 | A **divider** that passes on a third of the output voltage |
| XCTRL | The **controller**. It compares that third with 0.6 V and makes the on-time longer or shorter |

Descend into `XCTRL` to see the controller: an error amplifier, a comparator, a circuit that makes sure both
switches are never on together (the **dead time**), and two drivers for the large switches.

## Try this

Halve the load:

1. In the testbench, double-click the `SPICE` block and change `rload=1.8` to `rload=3.6`.
2. Press **Run**.

The inductor current moves down to about half, and the output stays at 1.8 V: the controller has adapted.
Undo the change when you are done.

## Results

Every number is checked at seven **corners**: slow, typical and fast transistors, hot and cold, with a 4.5 V to
5.5 V input.

| What | Goal | Typical | Worst corner |
| :--- | :---: | :---: | :---: |
| Output voltage at 1 A | 1.746 to 1.854 V | 1.80 V | 1.79 V |
| Ripple at 1 A | at most 18 mV | 2.9 mV | 3.4 mV |
| Efficiency at 0.5 A | at least 88 % | 95.9 % | 94.7 % |
| Dip when the load jumps from 0.25 to 0.75 A | at most 3 % | 1.4 % | 1.5 % |
| Dead time | 3 to 30 ns | 11.5 and 15.7 ns | 10.3 to 26.3 ns |

All 23 checks pass. The full list is in [results.md](results.md).

![The output when the load suddenly triples: a short dip and a smooth recovery](results/load_step.png)

When the load jumps at 40 µs, the output dips by 25 mV and comes back smoothly.

## Check it yourself

In a terminal, in this folder:

```sh
lunarschem-cli test                            # quick check, about a minute
python3 ../scripts/verify.py buck-converter    # every number at every corner, 15 minutes or more
```

## The layout

`layout/` holds the drawings of the controller's blocks. The power switches and the assembled chip are not
drawn. This is the driver of the low-side switch: big transistors that switch a much bigger one.

![The layout of the low-side gate driver in LunarSchem](results/layout.png)

```sh
lunarschem-cli drc layout/gate_driver_ls.gds --pdk sky130A                                # are the drawing rules kept?
lunarschem-cli lvs layout/gate_driver_ls.gds designs/gate_driver_ls.lsch --pdk sky130A    # does it match the schematic?
```

These need KLayout, Magic and Netgen. The [design notes](DESIGN.md#layout) have the results for every
block and the one known message.

## What is in this folder

| Folder | What it holds |
| :--- | :--- |
| `tb/` | Testbenches: open one and press Run |
| `designs/` | The converter, its controller and the smaller blocks |
| `char/` | Measurements of single devices, used to choose the sizes |
| `layout/` | The chip drawings |
| `results/` | The pictures shown here |

## Go deeper

- [DESIGN.md](DESIGN.md) tells the whole design story: every size, every formula, and what is not covered.
