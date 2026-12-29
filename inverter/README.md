# CMOS inverter: from two transistors to a layout

The smallest logic gate there is: 0 goes in and 1 comes out, 1 goes in and 0 comes out. It takes just **two
transistors**, so it is a good first circuit to follow all the way: draw it, simulate it, look at its layout, and then
simulate the layout.

Full design details: [DESIGN.md](DESIGN.md).

![The inverter in LunarSchem after a run: its two transistors on the left, the input and the output on the right](results/lunarschem-window.png)

| | |
| :--- | :--- |
| **Level** | Beginner |
| **You need** | LunarSchem, ngspice and the SKY130 PDK ([how to install](../README.md#what-you-need)). Magic and Netgen for the layout |
| **You learn** | How an inverter works, and how the wires of a layout slow a circuit down |
| **Time to run** | A few seconds |

## The idea in one minute

A transistor is a switch, and its **gate** turns it on or off. There are two kinds:

- The **PMOS**, M2, is on when its gate is low. It joins the output to the supply.
- The **NMOS**, M1, is on when its gate is high. It joins the output to ground.

Both gates are the input. So one of the two switches is always on and the other is off, and the output is always the
opposite of the input.

## Run it

1. In LunarSchem, choose **Open Workspace...** and pick this folder, `inverter`.
2. Open `tb/tb_inverter.lsch`.
3. Press **Run** (or F5). The waveforms open.
4. Right-click `X1` and choose **Descend into Subcircuit** to look inside, as in the picture.

## What you should see

- `v(vout)` is high while `v(vin)` is low, and the other way round.
- The output goes down fast, in 53 ps, and comes up more slowly, in 177 ps. This **delay** is the time from the middle of
  the input's edge to the middle of the output's edge.
- At each edge of the input, the output first jumps a little the wrong way. The input pushes it through the small
  capacitance between gate and output, before the transistors react.

## Simulate the layout

`layout/inverter.gds` is the drawing a chip factory would use. The PMOS is at the top and the NMOS at the bottom. The
two purple wires between them, on the layer `li1`, are the input `vin` and the output `vout`.

![The layout of the inverter in LunarSchem, with the names of its four pins](results/layout.png)

Every wire is also a small capacitor, and it takes time to fill. To see how much:

1. Go back to `tb/tb_inverter.lsch`. If you are inside the inverter, go up first.
2. Press the arrow beside **Run** and choose **Both**.
3. Press **F5**. The circuit runs twice: as drawn, and with the wires of the layout.
4. Choose **Color by: Corner** above the plot, and zoom in on a rising edge of `v(vout)`.

![A rising edge of the output: the run with the layout is a little later than the run of the schematic](results/layout_delay.png)

The layout is a little later: 187 ps instead of 177 ps.

### How the layout gets its pins

The simulation has to know which wire is `vin` and which is `vout`. That is the job of the **pins**, and here each one is
two things:

- a **label** with the name, on the layer `li1.label` (67/5),
- a small **box** at the same place, on the layer `li1.pin` (67/16). It makes the name a pin.

A label placed directly on `li1.pin` does the same without a box. With labels on `li1.label` alone, LVS still matches, but
the simulation with the layout stops with *the pins of `inverter` do not fit*.

## Try this

The PMOS has a longer gate than the NMOS, 0.5 µm against 0.15 µm, and that is why the output comes up slowly:

1. Open `designs/inverter.lsch`, select M2 and change its `L` to `0.15` in the **Inspector**. Save.
2. Set **Run** back to **Schematic** in its menu, and run `tb/tb_inverter.lsch` again.

The output now comes up in 58 ps instead of 177 ps. The layout still has the old transistor, and LVS notices: it reports
`l: layout 0.5, schematic 0.15`. Change `L` back to `0.5` when you are done.

## Results

Every number is checked at seven **corners**: slow, typical and fast transistors, hot and cold, with a low and a high
supply.

| What | Goal | Typical | Over the corners |
| :--- | :---: | :---: | :---: |
| Delay, output falling | at most 200 ps | 53 ps | 39 to 76 ps |
| Delay, output rising | at most 900 ps | 177 ps | 120 to 327 ps |
| Input voltage where the output switches | 30 to 60 % of the supply | 40 % | 36 to 44 % |
| Energy of one full cycle | at most 150 fJ | 44 fJ | 36 to 54 fJ |

All 6 checks pass. The full list is in [results.md](results.md).

## Check it yourself

In a terminal, in this folder:

```sh
lunarschem-cli test                                                         # quick check
python3 ../scripts/verify.py inverter                                       # every number at every corner
lunarschem-cli drc layout/inverter.gds --pdk sky130A                        # are the drawing rules kept?
lunarschem-cli lvs layout/inverter.gds designs/inverter.lsch --pdk sky130A  # does it match the schematic?
```

The last two need KLayout, Magic and Netgen.

## What is in this folder

| Folder | What it holds |
| :--- | :--- |
| `tb/` | Testbenches: open one and press Run |
| `designs/` | The inverter and its symbol |
| `layout/` | The chip drawing |
| `results/` | The pictures shown here |

## Go deeper

- Draw an inverter yourself: [Your first schematic](https://docs.lunareda.org/start/first-schematic/).
- Next example: [ring-oscillator-divider](../ring-oscillator-divider/), which makes a clock from a loop of inverters.
