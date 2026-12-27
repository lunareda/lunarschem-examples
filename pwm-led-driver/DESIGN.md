# Design notes: the PWM LED driver

This is the full engineering story: why each part has its size, and how every number was checked.
New here? Start with the [README](README.md), which explains the circuit in plain words.

A small mixed-signal chip that starts from Verilog. The digital block `pwm` is written in Verilog,
tested, turned into a layout of SKY130 standard cells, and then used like any other part: it sits
in a schematic beside a two-stage transistor driver, is simulated together with it, and is placed
and wired in the chip's layout, which passes DRC and LVS.

![The chip: the PWM block and its output stage](results/schematic.png)

`led` is high for `duty` of every 16 clock periods. The driver is a tapered pair of inverters
(M1 and M2, then M3 and M4, six times wider), so `led` has the polarity of the block's `out`. It is
sized for a small on-chip load of 200 fF, not for the current of a real LED; that needs a power
transistor or an output pad after it.

## Files

| Folder | What is in it |
| :--- | :--- |
| `rtl/pwm.v` | The digital block |
| `test/tb_pwm.v` | Its testbench, which counts the high periods for all 16 duty values |
| `layout/pwm/` | The block's finished layout and netlists, written by `lunarschem-cli hdl layout` |
| `designs/pwm.lsym` | The block's symbol, made from the Verilog and the finished layout |
| `designs/pwm_driver.lsch` | The chip's schematic |
| `tb/tb_pwm_driver.lsch` | The mixed testbench of the chip |
| `layout/pwm_driver.gds` | The chip's layout |

## From Verilog to a chip

Every step works in the LunarSchem app too, with this folder open as a workspace. The commands are
run in this folder, with `$PDK_ROOT` pointing at the folder that holds `sky130A`.

### 1. Test the Verilog

    lunarschem-cli hdl test

In the app: open `rtl/pwm.v` and press **Run** above the text, then **Run All** next to **Tests** in the Digital
panel. **Schematic** above the text draws the block as registers and operators, which is a quick way to see
whether the Verilog says what was meant. It needs Yosys:

![The schematic drawn from pwm.v](results/drawn-from-source.png)

### 2. Make the block's layout

    lunarschem-cli hdl layout

LibreLane does the work, with Yosys for the synthesis and OpenROAD for placing and routing. It takes
about a minute. The settings are in `lunarschem.toml`: the top module, the clock port and a clock
period of 20 ns.

| Result | |
| :--- | :--- |
| Size | 70 µm × 70 µm |
| Standard cells | 86, with 609 µm² |
| Setup slack at 50 MHz | 14.1 ns |
| Hold slack | 0.11 ns |
| Routing, DRC (Magic and KLayout), LVS and antenna errors | 0 |

In the app: **Make Layout** in the Digital panel.

### 3. Make its symbol

    lunarschem-cli hdl symbol --module pwm --out designs/pwm.lsym --force

Because the layout exists, the symbol has the supply pins `VPWR` and `VGND` as well. In the app:
**Make Symbol**. The symbol is then placed and wired like any other part.

### 4. Simulate the chip

    lunarschem-cli test

ngspice simulates the transistors and Icarus Verilog runs `pwm.v`, in one run on one time axis. With
`duty` = 5, `led` must be high for 5/16 = 0.3125 of the time:

![Clock and led](results/waveform.png)

| Quantity | Limit | Typical (tt) | Over all corners |
| :--- | :---: | :---: | :---: |
| Average of `led` / supply | 0.307 to 0.318 | 0.3125 | 0.3124 to 0.3126 |
| Period | 319 to 321 ns | 320 ns | 320 ns |
| Rise time, 10 % to 90 % | ≤ 500 ps | 195 ps | 136 to 372 ps |
| Fall time, 90 % to 10 % | ≤ 500 ps | 138 ps | 97 to 226 ps |

The corners are the seven in `lunarschem.toml`. They change the transistors of the driver. The
Verilog has no delays, so the block's own delay is not in these numbers; its timing is what step 2
checked.

### 5. Draw the chip's layout

![The chip: the block above, the output stage at the lower left](results/layout.png)

In the app: open `designs/pwm_driver.lsch`, choose **File > New Layout**, turn on **Schematic** and press
**Place missing devices**. That places the block's finished layout and the four transistors, and shows the
wires that are still missing. The rest is wiring and the pin labels.

    lunarschem-cli drc layout/pwm_driver.gds --tool magic
    lunarschem-cli drc layout/pwm_driver.gds --tool klayout
    lunarschem-cli lvs layout/pwm_driver.gds designs/pwm_driver.lsch --lib designs --lib $PDK_ROOT/sky130A/libs.tech/xschem

| Check | Result |
| :--- | :--- |
| DRC, Magic | clean |
| DRC, KLayout | clean |
| LVS, Netgen | match: 5 devices, 11 nets, and the 86 cells inside the block |

LVS compares the inside of the block too, against the netlist in `layout/pwm/pwm.spice`. KLayout's LVS
is not used here: it leaves out cells without devices, such as fill and well taps, so it reports a
difference for every chip with a finished digital block in it.

## What this example does not cover

- The chip has no pads, and the block's clock comes from the testbench.
- The wiring of the chip was not extracted; the simulation is of the schematic.
