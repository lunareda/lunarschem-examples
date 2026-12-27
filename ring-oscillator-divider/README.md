# Ring oscillator and divide-by-two

Every digital chip needs a clock, a signal that ticks. This circuit makes one from nothing but inverters: about
**800 million ticks a second**. A flip-flop then divides it by two. It is built from ready-made logic gates,
called **standard cells**.

![The oscillator in LunarSchem after a run: the ring and the flip-flop above, the clock and the divided clock below](results/lunarschem-window.png)

| | |
| :--- | :--- |
| **Level** | Beginner |
| **You need** | LunarSchem, ngspice and the SKY130 PDK ([how to install](../README.md#what-you-need)) |
| **You learn** | How a loop of inverters oscillates, and how a flip-flop divides a clock |
| **Time to run** | About 10 seconds |

## The idea in one minute

An inverter turns 0 into 1 and 1 into 0. Connect three of them in a circle and there is no answer that fits: a 0
goes round and comes back as a 1, which goes round and comes back as a 0. The circuit chases itself for ever,
and that is the clock.

A plain ring of three would be too fast for the flip-flop, so each of the three stages is a chain of seven small
inverters. More inverters, slower clock.

## Run it

1. In LunarSchem, choose **Open Workspace...** and pick this folder, `ring-oscillator-divider`.
2. Open `tb/tb_ring_divider.lsch`.
3. Press **Run** (or F5). The waveforms open.
4. Right-click `X1` and choose **Descend into Subcircuit** to look inside, as in the picture.

## What you should see

- `v(clk)` swings between 0 V and 1.8 V, about six times in the 7.5 ns shown.
- `v(q)` changes once for every rising edge of `clk`, so it swings half as often.

![The clock and the divided clock](results/waveform.png)

## How it works

| Part | Job |
| :--- | :--- |
| XINV1, XINV2, XINV3 | The three **delay stages** of the ring, seven inverters each |
| XDFF | The **flip-flop**. At each rising edge of `clk` it copies its input D to its output `q` |

The input D is connected to `qb`, the opposite of `q`. So at every clock edge the flip-flop takes the opposite of
what it holds: 0, 1, 0, 1. One full swing of `q` takes two clock ticks, and that is a division by two.

## Try this

Lower the supply voltage:

1. In the testbench, double-click the `SPICE` block and change `supply=1.8` to `supply=1.5`.
2. Press **Run**.

The clock slows down from 809 MHz to 563 MHz, because the inverters have less voltage to push with. `q` still
divides it by exactly two. Undo the change when you are done.

## Results

Every number is checked at seven **corners**: slow, typical and fast transistors, hot and cold, with a low and a
high supply.

| What | Goal | Typical | Over the corners |
| :--- | :---: | :---: | :---: |
| Clock frequency | 300 to 1500 MHz | 809 MHz | 422 to 1281 MHz |
| Division | 2 | 2.000 | 2.000 |
| Share of time `q` is high | 45 to 55 % | 49 % | 47.9 to 49.7 % |
| Start-up time of the ring | at most 15 ns | 1.5 ns | up to 9 ns |
| Supply current | at most 200 µA typical, 300 µA at any corner | 147 µA | up to 251 µA |

The frequency changes by a factor of three between the corners. That is normal for a ring oscillator, and it is
why precise clocks use a crystal. All 16 checks pass. The full list is in [results.md](results.md).

## Check it yourself

In a terminal, in this folder:

```sh
lunarschem-cli test                                     # quick check
python3 ../scripts/verify.py ring-oscillator-divider    # every number at every corner, 15 minutes or more
```

`hdl/` has the same circuit as a small Verilog model. To run it, with Icarus Verilog installed:

```sh
lunarschem-cli hdl sim 'hdl/*.v' --top tb_ring_divider --simulator icarus
```

## The layout

`layout/ring_divider.gds` is the drawing a chip factory would use: rows of standard cells and the wires between them.

![The layout of the oscillator and divider in LunarSchem](results/layout.png)

```sh
lunarschem-cli drc layout/ring_divider.gds --pdk sky130A                                                      # are the drawing rules kept?
lunarschem-cli lvs layout/ring_divider.gds tb/tb_ring_divider.lsch --schematic-cell ring_divider --pdk sky130A # does it match the schematic?
```

These need KLayout, Magic and Netgen. The [design notes](DESIGN.md#layout) have the results.

## What is in this folder

| Folder | What it holds |
| :--- | :--- |
| `tb/` | Testbenches: open one and press Run |
| `designs/` | The delay stage, the ring and the full circuit |
| `char/` | Measurements of a single inverter and flip-flop |
| `hdl/` | A Verilog model of the circuit and its test |
| `layout/` | The chip drawings |
| `results/` | The pictures shown here |

## Go deeper

- [DESIGN.md](DESIGN.md) tells the whole design story: why seven inverters, how start-up works, and what is not covered.
- Next example: [two-stage-opamp](../two-stage-opamp/), your first analog circuit.
