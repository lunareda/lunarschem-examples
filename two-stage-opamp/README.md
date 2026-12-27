# Two-stage op-amp

An operational amplifier (op-amp) is the most used building block in analog electronics. This one
is made of seven transistors, one resistor and one capacitor. Here it is wired as a **buffer**: the
output copies the input, but can drive a load that the input could not.

![The op-amp in LunarSchem after a run: the circuit above, the input step and the output that follows it below](results/lunarschem-window.png)

| | |
| :--- | :--- |
| **Level** | A good first analog example |
| **You need** | LunarSchem, ngspice and the SKY130 PDK ([how to install](../README.md#what-you-need)) |
| **You learn** | How a two-stage amplifier works, what gain and stability mean, how a capacitor keeps it calm |
| **Time to run** | A few seconds |

## Run it

1. In LunarSchem, choose **Open Workspace...** and pick this folder, `two-stage-opamp`.
2. Open `tb/tb_opamp_buffer_step.lsch`. This is a **testbench**: the op-amp is the triangle `X1`,
   and around it are a supply, a bias current and an input signal.
3. Press **Run** (or F5). The waveforms open.
4. Right-click `X1` and choose **Descend into Subcircuit** to look inside, as in the picture.

## What you should see

- `v(vin)`, the input, jumps from 0.8 V to 0.9 V at 50 ns.
- `v(vout)`, the output, follows. It is within 1 % of its final value 19 ns after the jump, and it
  does not shoot past it.

That is what a good buffer does: it copies quickly and without ringing.

## How it works

Follow the circuit from left to right.

| Part | Job |
| :--- | :--- |
| M1, M2 | The **input pair**. It compares two voltages: the input `vin` and the output `vout` |
| M3, M4 | The **current mirror**. It turns the difference into one signal |
| M5 | The **tail**. It sets how much current the input pair shares, about 28 µA |
| M6 | The **second stage**. It amplifies the signal again and drives the output |
| M7 | A constant current that pulls the output down against M6 |
| CC, RZ | The **compensation**. They slow the amplifier a little so that it stays stable |
| CL | The load, 2 pF, standing for whatever the op-amp drives |

If `vout` is lower than `vin`, the input pair notices, M6 pushes more current into the output, and
`vout` rises until the two are equal. This is **negative feedback**.

## Try this

Make the compensation capacitor too small and watch the op-amp ring:

1. Inside `X1`, double-click the capacitor `CC` and change both `W` and `L` from 22 to 11. It is now
   a quarter of its size.
2. Go back up to the testbench (the arrow next to **Path**) and press **Run**.

The output now shoots past the target by about half of the step and swings before it settles, after
69 ns instead of 19 ns. That is why the capacitor is there. Undo the change when you are done.

## Results

Every number is checked at seven **corners**: slow, typical and fast transistors, hot and cold, with a
low and a high supply. A real chip has to work in all of them.

| What | Goal | Typical | Worst corner |
| :--- | :---: | :---: | :---: |
| Gain: how much a small difference is amplified | at least 60 dB | 76.7 dB (about 6800 times) | 74.9 dB |
| Speed: the frequency where the gain has dropped to 1 | at least 20 MHz | 38 MHz | 29.2 MHz |
| Phase margin: how far it is from ringing | at least 60° | 73.7° | 71.6° |
| Settling time after a 0.2 V step up | at most 200 ns | 18.7 ns | 20.2 ns |
| Current from the supply | at most 300 µA | 130 µA | 131 µA |

All 25 checks pass. The full list is in [results.md](results.md).

![Gain (solid) and phase (dashed) of the op-amp against frequency](results/opamp_ac.png)

The solid line is the gain. It is flat at low frequency, then falls, and crosses 0 dB (a gain of 1)
at 38 MHz.

## Check it yourself

In a terminal, in this folder:

```sh
lunarschem-cli test                              # quick check
python3 ../scripts/verify.py two-stage-opamp     # every number at every corner
```

## The layout

`layout/opamp_buffer.gds` is the drawing a chip factory would use. Open it in LunarSchem to look at it.

![The layout of the op-amp in LunarSchem](results/layout.png)

```sh
lunarschem-cli drc layout/opamp.gds --pdk sky130A                          # are the drawing rules kept?
lunarschem-cli lvs layout/opamp.gds designs/opamp.lsch --pdk sky130A       # does it match the schematic?
```

These need KLayout, Magic and Netgen. The [design notes](DESIGN.md#layout) have the results and the one known message.

## What is in this folder

| Folder | What it holds |
| :--- | :--- |
| `tb/` | Testbenches: open one and press Run |
| `designs/` | The op-amp and its smaller blocks |
| `char/` | Measurements of single transistors, used to choose the sizes |
| `layout/` | The chip drawings |
| `results/` | The pictures shown here |

## Go deeper

- [DESIGN.md](DESIGN.md) tells the whole design story: every size, every formula, and what is not covered.
- Next example: [ldo-regulator](../ldo-regulator/), which uses an amplifier like this one to hold a supply
  voltage steady.
