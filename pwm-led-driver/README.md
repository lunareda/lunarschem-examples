# PWM LED driver: from Verilog to a chip

This example takes you through the whole journey. You start with a few lines of **Verilog**, turn them into a real
**chip layout**, put the result in a schematic next to transistors, and simulate both together.

![The chip in LunarSchem after a run: the Verilog block and its transistor driver above, clock and LED signal below](results/lunarschem-window.png)

| | |
| :--- | :--- |
| **Level** | Try [pwm-controller](../pwm-controller/) first |
| **You need** | LunarSchem, ngspice, [Icarus Verilog](https://github.com/steveicarus/iverilog) and the SKY130 PDK ([how to install](../README.md#what-you-need)) |
| **You learn** | How digital code and transistors end up on the same chip |
| **Time to run** | A few seconds |

## The idea in one minute

The digital block dims an LED by blinking it very fast (**PWM**). A 4-bit number called `duty` says for how many of
every 16 clock ticks the output is on. A logic gate is too weak to drive much, so four transistors behind it make
the signal stronger.

## Run it

1. In LunarSchem, choose **Open Workspace...** and pick this folder, `pwm-led-driver`.
2. Open `tb/tb_pwm_driver.lsch`. The chip is the block `X1`.
3. Press **Run** (or F5). Icarus Verilog runs the digital part and ngspice the transistors, together.
4. Right-click `X1` and choose **Descend into Subcircuit** to look inside, as in the picture.

## What you should see

- `v(clk)` is the clock, one tick every 20 ns.
- `v(led)` is the output. Here `duty` is 5, so it is on for 5 of every 16 ticks: 100 ns on, 220 ns off.

![The clock and the LED signal](results/waveform.png)

## How it works

| Part | Job |
| :--- | :--- |
| U1 | The digital block `pwm`. Its behaviour comes from the Verilog file `rtl/pwm.v` |
| M1, M2 | A small inverter |
| M3, M4 | A second inverter, six times wider, that drives the output |

Two inverters in a row give back the same signal, only stronger. The output can drive a small on-chip load of
200 fF. A real LED needs far more current, from a power transistor after this stage.

## The journey, step by step

Every step also works from a terminal, in this folder. The results of the last two steps are already here, so you
can skip any of them.

**1. Test the Verilog.** Open `rtl/pwm.v` and press **Run** above the text. The waveforms open, and the **Digital**
panel below them has **Run All** next to **Tests**. Or, in a terminal:

```sh
lunarschem-cli hdl test
```

**2. See what you wrote.** Press **Schematic** above the Verilog text. LunarSchem draws the code as registers and
operators. This step needs [Yosys](https://github.com/YosysHQ/oss-cad-suite-build):

![The schematic that LunarSchem draws from the Verilog](results/drawn-from-source.png)

**3. Simulate the chip.** Press **Run** as above, or check it at all seven corners:

```sh
lunarschem-cli test
```

**4. Make the digital layout.** Press **Make Layout** in the Digital panel, or:

```sh
lunarschem-cli hdl layout
```

This step needs [LibreLane](https://librelane.readthedocs.io). It picks 86 standard cells that behave like the
Verilog, places them and draws the wires.

**5. Put the chip together.** `layout/pwm_driver.gds` holds the digital block and the four transistors, wired up:

![The layout of the chip in LunarSchem: the digital block, and the four transistors at the lower left](results/layout.png)

```sh
lunarschem-cli drc layout/pwm_driver.gds --tool magic      # are the drawing rules kept?
lunarschem-cli lvs layout/pwm_driver.gds designs/pwm_driver.lsch --lib designs --lib $PDK_ROOT/sky130A/libs.tech/xschem
```

The second command checks that the layout matches the schematic. These need Magic and Netgen.

## Try this

Change the brightness:

1. In the testbench, double-click the label `0,VPWR,0,VPWR` at the `duty` input. It is the number 5 in binary,
   0101, with `VPWR` for 1. Change it to `VPWR,0,VPWR,0`, which is 1010, or 10.
2. Press **Run**.

`v(led)` is now on for 10 of 16 ticks, twice as long. Undo the change when you are done.

## Results

Checked at seven **corners**: slow, typical and fast transistors, hot and cold, with a low and a high supply.

| What | Goal | Typical | Over the corners |
| :--- | :---: | :---: | :---: |
| Share of time `led` is on (5/16 = 0.3125) | 0.307 to 0.318 | 0.3125 | 0.3124 to 0.3126 |
| Length of one PWM period | 319 to 321 ns | 320 ns | 320 ns |
| Time to switch on | at most 500 ps | 195 ps | 136 to 372 ps |
| Time to switch off | at most 500 ps | 138 ps | 97 to 226 ps |

The layout keeps every drawing rule and matches the schematic.

## What is in this folder

| Folder | What it holds |
| :--- | :--- |
| `rtl/` | The Verilog |
| `test/` | Its test |
| `tb/` | The testbench of the whole chip: open it and press Run |
| `designs/` | The chip's schematic, and the symbol of the digital block |
| `layout/` | The chip drawings. `layout/pwm/` is what step 4 makes |
| `results/` | The pictures shown here |

## Go deeper

- [DESIGN.md](DESIGN.md) has the numbers of every step, how the symbol is made, and what is not covered.
- Next example: [buck-converter](../buck-converter/), a complete power converter and the largest design here.
