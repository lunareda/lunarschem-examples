# 4-to-1 multiplexer: Verilog inside a schematic

A **multiplexer** is a switch for signals: four go in, and you choose which one comes out. Here it is a single
line of Verilog, placed in a schematic as a block and simulated together with voltage sources and a resistor. It is
the smallest example of a **mixed** design, and it needs no chip process.

Full design details: [DESIGN.md](DESIGN.md).

![The testbench in LunarSchem after a run: the Verilog block and its sources above, the inputs and the output below](results/lunarschem-window.png)

| | |
| :--- | :--- |
| **Level** | Beginner |
| **You need** | LunarSchem and [Verilator](https://verilator.org), or an Icarus Verilog that can run inside ngspice ([which one do I have?](#if-the-run-fails)) |
| **You learn** | How to use a Verilog module as a part of a circuit |
| **Time to run** | A few seconds. The first run also builds the block, which can take a minute |

## The idea in one minute

The block has four inputs, `d[0]` to `d[3]`, and one output, `y`. The two select inputs `s[1]` and `s[0]` make a
2-bit number from 0 to 3. That number says which input `y` follows:

| `s[1]` | `s[0]` | `y` follows |
| :---: | :---: | :---: |
| 0 | 0 | `d[0]` |
| 0 | 1 | `d[1]` |
| 1 | 0 | `d[2]` |
| 1 | 1 | `d[3]` |

## Run it

1. In LunarSchem, choose **Open Workspace...** and pick this folder, `mux4x1`.
2. Open `tb/tb_mux4x1_mixed.lsch`. The multiplexer is the block `U1`.
3. Press **Run** (or F5). LunarSchem builds the Verilog block, and ngspice runs the circuit with the block in it.

## What you should see

The testbench stays 40 ns at each value of the select, and each input looks different:

| Time | Select | `y` follows | So `y` is |
| :--- | :---: | :---: | :--- |
| 0 to 40 ns | 0 | `d[0]` | 0 V |
| 40 to 80 ns | 1 | `d[1]` | 1.8 V |
| 80 to 120 ns | 2 | `d[2]` | fast pulses, one every 10 ns |
| 120 to 160 ns | 3 | `d[3]` | slower pulses, one every 20 ns |

## How it works

| File | What it does |
| :--- | :--- |
| `rtl/mux4x1.v` | The multiplexer. `assign y = d[s];` is all of it |
| `test/tb_mux4x1.v` | Tests the Verilog alone, with all 64 combinations of the inputs |
| `designs/mux4x1.lsym` | The block's symbol, made from the Verilog |
| `tb/tb_mux4x1_mixed.lsch` | The circuit around it: six voltage sources and a 1 kΩ resistor |

The sources give voltages and Verilog knows only 0 and 1. LunarSchem puts a converter on each input and on the
output by itself: a voltage above half of the supply counts as 1, and a 1 comes out as 1.8 V.

## Check it from a terminal

In this folder:

```sh
lunarschem-cli hdl test     # the Verilog alone
lunarschem-cli test         # the circuit with the block in it, against its limits
```

```text
PASS tb_mux4x1
1 passed, 0 failed
```

```text
ok   mux
     ok   y_d0: 0 (limits - to 10m)
     ok   y_d1: 1.8 (limits 1.79 to 1.81)
     ok   y_d2_period: 10n (limits 9.99n to 10.01n)
     ok   y_d3_period: 20n (limits 19.99n to 20.01n)
1 passed, 0 failed
```

## Try this

- In `rtl/mux4x1.v`, change `d[s]` to `d[3 - s]`, save, and run the testbench again. The inputs now come out in the
  opposite order: the slow pulses first and 0 V last. Both tests fail and say what they found. Undo the change after.
- Make your own block: open a Verilog file and press **Make Symbol** above the text. Click in a schematic to place it.

## If the run fails

Verilog tests run with any Icarus Verilog. A Verilog block **in a schematic** needs more: Verilator, or an Icarus built
with its library `libvvp`. The Icarus from Homebrew and from Ubuntu comes without it. Install Verilator
([macOS](https://docs.lunareda.org/toolchains/macos/#verilog-and-vhdl) ·
[Windows](https://docs.lunareda.org/toolchains/windows/#verilog-and-vhdl) ·
[Linux](https://docs.lunareda.org/toolchains/linux/#verilog-and-vhdl)), and LunarSchem picks it for the block by itself.

`lunarschem-cli doctor` says for each simulator whether it `runs inside analog simulations`.

On macOS, LunarSchem 0.0.1 finds Verilator only when it is started from a terminal:
`/Applications/LunarSchem.app/Contents/MacOS/lunarschem-desktop`.

## Where to go next

- [pwm-controller](../pwm-controller/) is a larger Verilog design, with a clock.
- [pwm-led-driver](../pwm-led-driver/) puts a Verilog block next to transistors and turns both into a chip layout.
