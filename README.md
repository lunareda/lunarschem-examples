<div align="center">

<img src=".github/readme/logo.svg" width="112" alt="">

# LunarSchem examples

**Eleven designs to open, run and take apart.**

Analog, digital and mixed-signal circuits on the open SkyWater SKY130 process, made in
[LunarSchem](https://github.com/lunareda/lunarschem) and simulated with ngspice.

[![Designs: GPL-3.0-or-later](https://img.shields.io/badge/designs-GPL--3.0--or--later-fabd2f)](LICENSE)
[![Text and pictures: CC BY 4.0](https://img.shields.io/badge/text%20and%20pictures-CC%20BY%204.0-fabd2f)](LICENSE-DOCS)
[![PDK: SKY130](https://img.shields.io/badge/PDK-SKY130-83a598)](#what-you-need)

![The two-stage op-amp open in LunarSchem: the circuit, and its step response in the waveform viewer](two-stage-opamp/results/lunarschem-window.png)

</div>

Everything here uses only free, open-source tools, so anyone can run it at home. You do not need to know much to start:
every example explains its circuit in plain words, tells you what to press and what you should see, and suggests something
to change.

## Which one first?

They are in a good order to go through. All of them pass every check, with one exception that is there to learn from: the
layout of `counter-dac` misses the ideal values, and its README explains why.

| | Example | What it does | Level |
| :---: | :--- | :--- | :--- |
| 1 | [pwm-controller](pwm-controller/) | Mixes colours on an RGB LED. Verilog only, and the quickest to run | Beginner |
| 2 | [mux4x1](mux4x1/) | Picks one of four signals: a Verilog block inside a schematic, run together with it | Beginner |
| 3 | [inverter](inverter/) | Turns 0 into 1 with two transistors: from the schematic to a layout, and back into the simulator | Beginner |
| 4 | [counter-layout](counter-layout/) | Counts from 0 to 9: the Verilog and its chip layout in the same simulation | Beginner |
| 5 | [counter-dac](counter-dac/) | Turns the digit of that counter into a voltage with four resistors, down to the chip layout | Mixed |
| 6 | [ring-oscillator-divider](ring-oscillator-divider/) | Makes a clock of 0.8 GHz from a loop of inverters, and divides it by two | Beginner |
| 7 | [two-stage-opamp](two-stage-opamp/) | An amplifier: 77 dB of gain at 130 µA | First analog circuit |
| 8 | [ldo-regulator](ldo-regulator/) | Makes a steady 1.8 V from a supply that is not steady, up to 50 mA | Analog |
| 9 | [bandgap-reference](bandgap-reference/) | Makes 1.18 V that hardly changes between −40 °C and 125 °C | Analog |
| 10 | [pwm-led-driver](pwm-led-driver/) | Goes from Verilog all the way to a chip layout, with transistors beside it | Mixed |
| 11 | [buck-converter](buck-converter/) | Steps 5 V down to 1.8 V at 1 A with 96 % efficiency, with a complete controller | Large |

## What you need

1. **LunarSchem.** [Install it](https://docs.lunareda.org/install/) on macOS, Windows or Linux. It comes with ngspice, the simulator.
2. **The SKY130 PDK**, the files that describe the chip process. Every example but `pwm-controller` and `mux4x1` needs it. The
   steps for your system are in the table below; give `ciel` this version, the one the examples were checked with:

   ```sh
   ciel enable --pdk-family sky130 354ca965b3ea7bc881dc849e27f00d1e1d7a2376
   ```

   Then point `PDK_ROOT` at the folder that holds `sky130A`. [Set up a PDK](https://docs.lunareda.org/guides/pdks/) has more on this.
3. **More tools, only for some examples.** Pick your system for the install steps:

| Tool | What the examples use it for | Install steps |
| :--- | :--- | :--- |
| SKY130 PDK | Every example but `pwm-controller` and `mux4x1` | [macOS](https://docs.lunareda.org/toolchains/macos/#a-pdk) · [Windows](https://docs.lunareda.org/toolchains/windows/#a-pdk) · [Linux](https://docs.lunareda.org/toolchains/linux/#a-pdk) |
| Icarus Verilog | The Verilog tests of `pwm-controller`, `mux4x1`, `pwm-led-driver` and the two counters | [macOS](https://docs.lunareda.org/toolchains/macos/#verilog-and-vhdl) · [Windows](https://docs.lunareda.org/toolchains/windows/#verilog-and-vhdl) · [Linux](https://docs.lunareda.org/toolchains/linux/#verilog-and-vhdl) |
| Verilator | Running a Verilog block inside a schematic: `mux4x1`, `pwm-led-driver` and the two counters. An Icarus built with its library `libvvp` does it too | [macOS](https://docs.lunareda.org/toolchains/macos/#verilog-and-vhdl) · [Windows](https://docs.lunareda.org/toolchains/windows/#verilog-and-vhdl) · [Linux](https://docs.lunareda.org/toolchains/linux/#verilog-and-vhdl) |
| KLayout, Magic, Netgen | Checking the layouts. Magic also puts a layout into the simulation, as in `inverter` and the two counters | [macOS](https://docs.lunareda.org/toolchains/macos/#layout-tools) · [Windows](https://docs.lunareda.org/toolchains/windows/#layout-tools) · [Linux](https://docs.lunareda.org/toolchains/linux/#layout-tools) |
| Yosys | Optional: drawing the Verilog of `pwm-led-driver` as a schematic | [macOS](https://docs.lunareda.org/toolchains/macos/#yosys) · [Windows](https://docs.lunareda.org/toolchains/windows/#yosys) · [Linux](https://docs.lunareda.org/toolchains/linux/#yosys) |
| LibreLane | Optional: making the digital layouts of `pwm-led-driver` and the two counters again | [macOS](https://docs.lunareda.org/toolchains/macos/#librelane) · [Windows](https://docs.lunareda.org/toolchains/windows/#librelane) · [Linux](https://docs.lunareda.org/toolchains/linux/#librelane) |

`lunarschem-cli doctor` tells you which of these it finds. If it misses one, see
[how LunarSchem finds tools](https://docs.lunareda.org/toolchains/finding-tools/).

## Run your first example

1. In LunarSchem, choose **Open Workspace...** and pick one example's folder, such as `two-stage-opamp`.
2. Open a file from its `tb/` folder. These are **testbenches**: a circuit with everything around it that it needs to run.
3. Press **Run** (or F5). The waveforms open.
4. Right-click the circuit, usually called `X1`, and choose **Descend into Subcircuit** to look inside.

New to LunarSchem? [Your first schematic](https://docs.lunareda.org/start/first-schematic/) draws and simulates an inverter step by step, and
[Read waveforms in LunarWave](https://docs.lunareda.org/guides/lunarwave/) explains the plots.

## How each example is laid out

- **README.md** explains the circuit for newcomers. Start there.
- **DESIGN.md** is the full engineering story: how every part got its size, with the formulas, the measurements and the limits
  of the design.
- **results.md** lists every number that was checked, at every corner. The two PWM examples, `mux4x1` and the two
  counters keep theirs in the README or DESIGN.md.

A **corner** is one combination of slow or fast transistors, temperature and supply voltage. Real chips differ from each
other, so the six analog examples are checked at seven corners.

## Check every number

```sh
python3 scripts/verify.py                    # the six analog examples at every corner
python3 scripts/verify.py ldo-regulator      # one example
python3 scripts/verify.py --corners tt       # typical corner only, much quicker
```

`verify.py` turns each testbench into a netlist with `lunarschem-cli`, sets the corner, runs ngspice and compares every
measured value with the limits in the example's `specs.toml`. All corners of all six examples take an hour or more. Inside
an example, `lunarschem-cli test` runs a quicker check.

## Layouts

Every example except `pwm-controller` and `mux4x1` has a `layout/` folder with the drawings a chip factory would use (`.gds`). Open one in
LunarSchem to view it. **Checks** there, or the commands in each README, run the usual three checks:

| Check | What it asks | Tools |
| :--- | :--- | :--- |
| DRC | Does the drawing keep the factory's rules? | KLayout or Magic |
| LVS | Does the drawing match the schematic? | Netgen with Magic, or KLayout |
| Parasitic extraction | How much do the real wires slow the circuit down? | Magic |

[Draw and check a layout](https://docs.lunareda.org/guides/layout/) explains each check and how to read its results.

## What these examples do not cover

The specifications are checked on the schematics; the layouts were simulated only in the runs each
DESIGN.md names, at the typical corner. The assembled buck converter chip has no layout, only its
blocks. There is no Monte Carlo mismatch analysis; resistor and capacitor process spread is
discussed where it matters. Elements that are off-chip or come from another block (supplies,
references, loads, the buck converter's inductor and capacitor) are ideal testbench elements,
listed in each DESIGN.md.

## How the examples are built

See [CONTRIBUTING.md](CONTRIBUTING.md) for the folder layout, the design flow, and the drawing
and simulation rules every example follows.

## Licences

Designs, testbenches and scripts are licensed under GPL-3.0-or-later ([LICENSE](LICENSE)).
Written text, figures and screenshots are licensed under CC BY 4.0 ([LICENSE-DOCS](LICENSE-DOCS)).
Some layouts include cells from the SkyWater SKY130 PDK, Copyright 2020 The SkyWater PDK Authors,
licensed under the Apache License 2.0 ([LICENSE-SKY130](LICENSE-SKY130)): standard cells from
`sky130_fd_sc_hd` in `pwm-led-driver/layout/`, `ring-oscillator-divider/layout/`, `counter-layout/layout/` and
`counter-dac/layout/`, and a device from
`sky130_fd_pr` in `bandgap-reference/layout/bandgap.gds`. They are copied unchanged from the PDK. The rest
of the PDK is not part of this repository: install it to run the examples.

<div align="center"><br><sub>Part of <a href="https://github.com/lunareda">LunarEDA</a>:
<a href="https://github.com/lunareda/lunarschem">LunarSchem</a> · <a href="https://github.com/lunareda/lunarwave">LunarWave</a> ·
<a href="https://github.com/lunareda/lunarlayout">LunarLayout</a></sub></div>
