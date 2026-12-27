# Low-dropout regulator (LDO)

Batteries and power rails are not steady: they sag, drift and carry noise. A regulator takes that
rough input and makes a clean, fixed supply from it. This one turns anything from 2.2 V to 3.6 V into
**1.8 V**, for loads up to 50 mA. Every phone holds dozens of them.

![The regulator in LunarSchem after a run: the circuit above, the output voltage below](results/lunarschem-window.png)

| | |
| :--- | :--- |
| **Level** | A good second analog example |
| **You need** | LunarSchem, ngspice and the SKY130 PDK ([how to install](../README.md#what-you-need)) |
| **You learn** | How feedback holds a voltage steady, and why regulators need a capacitor at the output |
| **Time to run** | A few seconds |

## Run it

1. In LunarSchem, choose **Open Workspace...** and pick this folder, `ldo-regulator`.
2. Open `tb/tb_ldo_load_step.lsch`. The regulator is the block `X1`, and the load is on its right.
3. Press **Run** (or F5). The waveforms open.
4. Right-click `X1` and choose **Descend into Subcircuit** to look inside, as in the picture.

## What you should see

At 10 µs the load suddenly wakes up: its current jumps from 1 mA to 50 mA.

- `v(vout)` dips by only 9 mV, about half a percent, and settles again within a microsecond.
- It then stays about 8 mV lower than before. That small, steady difference is called **load regulation**.

Without a regulator, a jump like this would pull the supply down much further.

To see the load current as well, open the signal list with the first button of the LunarWave toolbar, and press
**+** next to `i(vprobe)`:

![The output voltage above and the load current below](results/load_step_vout.png)

## How it works

| Part | Job |
| :--- | :--- |
| MPASS | The **pass transistor**, a valve between input and output. It is 512 transistors side by side |
| R1, R2 | A **divider**. It passes on two thirds of the output voltage, as `fb` |
| EA | The **error amplifier**. It compares `fb` with a fixed 1.2 V reference and moves the valve |
| COUT | The **output capacitor**. It covers the first moment of a load jump, before the loop reacts |

If the output drops, `fb` drops below 1.2 V, the amplifier opens the valve further, and the output
comes back. The loop settles where two thirds of the output equals 1.2 V, and that is 1.8 V.

**Dropout** is the smallest difference between input and output that still works. Here it is 95 mV at full
load, hence the name *low-dropout*.

## Try this

Give the regulator too small an output capacitor:

1. Inside `X1`, double-click `COUT` and change its `value` from `1u` to `100n`, a tenth.
2. Go back up to the testbench (the arrow next to **Path**) and press **Run**.

The first dip is now twice as deep, 20 mV, and then the output keeps swinging instead of settling. The loop
was designed for 1 µF, and with less it is no longer stable. Undo the change when you are done.

## Results

Every number is checked at seven **corners**: slow, typical and fast transistors, hot and cold, with a
low and a high input voltage.

| What | Goal | Typical | Worst corner |
| :--- | :---: | :---: | :---: |
| Lowest output voltage, 0 to 50 mA | at least 1.764 V | 1.786 V | 1.783 V |
| Highest output voltage, 0 to 50 mA | at most 1.836 V | 1.801 V | 1.821 V |
| Dropout at 50 mA | at most 200 mV | 95 mV | 131 mV |
| Dip when the load jumps from 1 to 50 mA | at most 100 mV | 9.4 mV | 16.6 mV |
| Current it uses itself, no load | at most 100 µA | 40 µA | 58 µA |

All 23 checks pass. The full list is in [results.md](results.md).

![Output voltage while the input voltage falls: it holds 1.8 V until the input gets too low](results/dropout.png)

This is the dropout test: the input falls slowly, and the output holds 1.8 V until there is no headroom left.

## Check it yourself

In a terminal, in this folder:

```sh
lunarschem-cli test                           # quick check
python3 ../scripts/verify.py ldo-regulator    # every number at every corner
```

## The layout

`layout/ldo.gds` is the drawing a chip factory would use. Open it in LunarSchem to look at it. Nearly all of it is
the pass transistor.

![The layout of the regulator in LunarSchem](results/layout.png)

```sh
lunarschem-cli drc layout/ldo.gds --pdk sky130A --tool magic              # are the drawing rules kept?
lunarschem-cli lvs layout/ldo.gds designs/ldo.lsch --pdk sky130A          # does it match the schematic?
```

These need Magic and Netgen, and take a few minutes because the pass transistor is so large. The
[design notes](DESIGN.md#layout) have the results and the one known message.

## What is in this folder

| Folder | What it holds |
| :--- | :--- |
| `tb/` | Testbenches: open one and press Run ([what each one checks](DESIGN.md#testbenches)) |
| `designs/` | The regulator and its error amplifier |
| `char/` | Measurements of single devices, used to choose the sizes |
| `layout/` | The chip drawings |
| `results/` | The pictures shown here |

## Go deeper

- [DESIGN.md](DESIGN.md) tells the whole design story: every size, every formula, and what is not covered.
- Next example: [bandgap-reference](../bandgap-reference/), which makes the kind of fixed voltage that this
  regulator compares with.
