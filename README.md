# FerroSchem examples

Seven designs, analog, digital and mixed-signal, made in [FerroSchem](https://ferromicro.org) on
the open-source SkyWater SKY130 process, simulated with ngspice. The first five start from device
characterization, build their sub-blocks, put the full circuit together, and check it against a
written specification at seven process, supply and temperature corners. The sixth starts from
Verilog and goes all the way to a chip layout, and the seventh is Verilog alone.

| Example | What it is | Headline results (typical, all corners pass) |
| :--- | :--- | :--- |
| [two-stage-opamp](two-stage-opamp/) | Two-stage Miller op-amp, 1.8 V, 2 pF load, with a 5-transistor OTA as its first step | 77 dB gain, 38 MHz unity-gain frequency, 74° phase margin, 130 µA |
| [bandgap-reference](bandgap-reference/) | Bandgap voltage reference with its own error amplifier and start-up circuit | 1.180 V, 8 ppm/°C from −40 to 125 °C, 26 µA |
| [buck-converter](buck-converter/) | Synchronous step-down converter, 5 V to 1.8 V at 1 A, 1 MHz, transistor-level controller | 96 % efficiency at 0.5 A, 3 mV ripple, 61° loop phase margin |
| [ldo-regulator](ldo-regulator/) | Low-dropout regulator, 2.2-3.6 V in, 1.8 V out, 0 to 50 mA | 95 mV dropout at 50 mA, 9 mV dip on a 1-50 mA step, 40 µA quiescent |
| [ring-oscillator-divider](ring-oscillator-divider/) | Ring oscillator clocking a divide-by-two flip-flop, from SKY130 standard cells | 0.81 GHz clock, divides by exactly two at every corner |
| [pwm-led-driver](pwm-led-driver/) | Pulse width modulator in Verilog, made into a standard-cell layout and placed beside a transistor output stage | 5/16 duty within 0.1 % at every corner, chip layout DRC clean and LVS matched |
| [pwm-controller](pwm-controller/) | Three pulse width modulators for a colour LED, in Verilog alone | Both testbenches pass |

![The two-stage op-amp open in FerroSchem: the circuit, and its step response in the waveform viewer](two-stage-opamp/results/ferroschem-window.png)

## What you need

- FerroSchem (desktop app, web app or `ferroschem-cli`), from [ferromicro.org](https://ferromicro.org).
- ngspice. The FerroSchem desktop installers include it.
- The SKY130 PDK (`sky130A`), with `$PDK_ROOT` pointing at the folder that holds it. The examples
  were checked with open_pdks snapshot `354ca965b3ea7bc881dc849e27f00d1e1d7a2376`, which the
  `ciel` PDK manager installs with
  `ciel enable --pdk-family sky130 354ca965b3ea7bc881dc849e27f00d1e1d7a2376`. The ring oscillator
  also needs the `sky130_fd_sc_hd` standard-cell library, which that command includes.
- For `pwm-led-driver`: Icarus Verilog for its testbench and the mixed run, and
  [LibreLane](https://librelane.readthedocs.io) to make its digital layout again. The finished
  layout is in the folder, so LibreLane is optional.

## Open an example

1. Open an example's folder in FerroSchem as a workspace (Open Workspace... on the Start page,
   or `ferroschem-desktop <folder>`).
2. Open a testbench in its `tb/` folder and press Run. The waveforms open below the schematic.
3. Right-click the circuit instance (`X1`) and choose Descend into Subcircuit to see the circuit
   and probe its nets.

Each example's README explains the design step by step, with the numbers from its
characterization runs, and links its verification results.

## Layouts

Each example has a `layout/` folder with GDS layouts of its blocks. Open one in FerroSchem to view
it, and use Checks there for DRC, LVS and parasitic extraction, or run `ferroschem-cli drc`, `lvs`
and `pex`: each README has the commands and the results. These need Magic, Netgen or KLayout:

| Check | Tools |
| :--- | :--- |
| DRC | KLayout or Magic |
| LVS | Netgen with Magic, or KLayout |
| Parasitic extraction | Magic |

## Check every specification

```sh
python3 scripts/verify.py                    # every example at every corner
python3 scripts/verify.py ldo-regulator      # one example
python3 scripts/verify.py --corners tt       # nominal corner only, quicker
```

`verify.py` nets each testbench with `ferroschem-cli`, sets the corner the way FerroSchem's own
corner runs do (model section, temperature and supply from `ferroschem.toml`), runs ngspice and
compares every `.meas` result with the limits in the example's `specs.toml`. It writes
`results.md` in each example. Inside an example, `ferroschem-cli test` runs the quicker signal
checks listed under `[testbenches]` in its `ferroschem.toml`.

## What these examples do not cover

The specifications are checked on the schematics; the layouts were simulated only in the runs each
README names, at the typical corner. The assembled buck converter chip has no layout, only its
blocks. There is no Monte Carlo mismatch analysis; resistor and capacitor process spread is
discussed where it matters. Elements that are off-chip or come from another block (supplies,
references, loads, the buck converter's inductor and capacitor) are ideal testbench elements,
listed in each README.

## How the examples are built

See [CONTRIBUTING.md](CONTRIBUTING.md) for the folder layout, the design flow, and the drawing
and simulation rules every example follows.

## Licences

Designs, testbenches and scripts are licensed under GPL-3.0-or-later ([LICENSE](LICENSE)).
Written text, figures and screenshots are licensed under CC BY 4.0 ([LICENSE-DOCS](LICENSE-DOCS)).
The SKY130 PDK is not part of this repository; it is published under the Apache-2.0 licence.
