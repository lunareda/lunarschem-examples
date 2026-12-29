# Counter from its layout: Verilog, then the real chip

A counter that goes from 0 to 9, written in Verilog. LunarSchem made a chip layout from it, and that layout is in this
folder. Here you run both in the **same testbench**: first the Verilog, then the transistors and wires of the layout.

Full design details: [DESIGN.md](DESIGN.md).

![One clock edge in LunarSchem after a run of both: the layout, dashed, changes digit[0] before the Verilog does](results/lunarschem-window.png)

| | |
| :--- | :--- |
| **Level** | Beginner |
| **You need** | LunarSchem, ngspice, the SKY130 PDK, Icarus Verilog or Verilator, and Magic ([how to install](../README.md#what-you-need)) |
| **You learn** | How to simulate the layout of a Verilog block, and what changes when real transistors do the work |
| **Time to run** | About 20 seconds for both runs |

## The idea in one minute

Verilog says **what** the counter does: at each clock edge, add one, and after 9 start again. It says nothing about
transistors. A tool turns it into standard cells and wires. That is the layout: 114 cells with 1,232 transistors.

The Verilog has no real delay. The layout has one: each transistor needs time to charge the wires behind it. Putting the
layout into the simulator shows that delay, and shows that the counter still counts right.

## Run it

1. In LunarSchem, choose **Open Workspace...** and pick this folder, `counter-layout`.
2. Open `tb/tb_counter.lsch`.
3. Press the arrow beside **Run** and choose **Both**. The menu lists `digit_counter` under **Cells to take from their
   layout**.
4. Press **F5**. The circuit runs twice, and the waveforms of both open together.

## What you should see

- `v(digit[0])` changes at every rising edge of `v(clk)`, because every second digit is odd. Both runs do the same: the
  solid lines are the Verilog, the dashed ones the layout.
- `v(carry)` is high for one clock period, while the digit is 9.
- Zoom in on one edge of `v(digit[0])`, as in the picture. The two runs do not change at the same moment.

| | Verilog | Layout |
| :--- | :---: | :---: |
| From the clock edge to `digit[0]` | 2.07 ns | 0.93 ns |

**The layout is the faster one!** That is not a mistake. The 2.07 ns are not a property of the counter: they come from the
converters that carry signals between the Verilog and the circuit. Only the 0.93 ns of the layout says something about the
chip.

## How it works

The testbench has to use the same symbol for both runs. So the counter sits inside a small schematic of its own:

| File | What it is |
| :--- | :--- |
| `designs/digit_counter_rtl.lsym` | The Verilog block, made with **Make Symbol** |
| `designs/digit_counter.lsch` | A schematic that holds only this block and one pin for each of its signals |
| `designs/digit_counter.lsym` | The symbol of that schematic. The testbench uses this one |
| `layout/digit_counter/digit_counter.gds` | The layout |

The schematic and the layout's cell have the **same name**, `digit_counter`. That is how LunarSchem knows that one can
stand in for the other.

`VPWR` and `VGND`, the supply pins, do nothing in the Verilog. The transistors of the layout need them.

## Try this

See how late the counter is on a slow chip. Open `tb/tb_counter.lsch`, select **Corner: tt**, change `corner` to `ss` in the **Inspector**,
and run **Both** again. `delay` of the layout grows from 0.93 ns to 1.42 ns. The Verilog run stays at 2.07 ns: it has no
transistors that could get slower. Set it back to `tt` when you are done.

## Check it yourself

In a terminal, in this folder:

```sh
lunarschem-cli hdl test                      # the Verilog alone
lunarschem-cli test                          # the Verilog in the circuit
lunarschem-cli test --circuit both           # and with the layout
lunarschem-cli drc layout/digit_counter/digit_counter.gds --pdk sky130A    # are the drawing rules kept?
lunarschem-cli hdl layout                    # make the layout again
```

DRC needs KLayout. The last one needs LibreLane and takes about a minute.

## What is in this folder

| Folder | What it holds |
| :--- | :--- |
| `rtl/` | The Verilog of the counter |
| `test/` | A test of the Verilog alone |
| `designs/` | The schematic around the counter, and both symbols |
| `layout/` | The chip drawing and the files made with it |
| `tb/` | The testbench: open it and press Run |
| `results/` | The pictures shown here |

## Go deeper

- [Simulate a block with its layout's wires](https://docs.lunareda.org/guides/digital/) explains every step with a block of
  your own.
- Next example: [counter-dac](../counter-dac/), which turns the digit of this counter into a voltage.
