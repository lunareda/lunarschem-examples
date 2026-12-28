# Design notes: the 4-to-1 multiplexer

This is the full engineering story: what the block is, how it is joined to the circuit around it, and how it was checked.
New here? Start with the [README](README.md), which explains the design in plain words.

A multiplexer with four inputs of one bit, written in Verilog and simulated in two ways: alone, and as a block of a
schematic. It has no transistors and no layout, and it uses no PDK, so nothing here depends on a chip process.

## Specification

| Parameter | Value | Where it is checked |
| :--- | :--- | :--- |
| Function | `y` is bit `s` of `d` | `test/tb_mux4x1.v`, all 64 combinations |
| Low output | below 10 mV with 1 kΩ to ground | `y_d0` in `tb/tb_mux4x1_mixed.lsch` |
| High output | 1.79 V to 1.81 V with 1 kΩ to ground | `y_d1` |
| Signals come through unchanged | periods of 10 ns and 20 ns, within 0.01 ns | `y_d2_period`, `y_d3_period` |

## The block (`rtl/mux4x1.v`)

| Port | Direction | Width | What it is |
| :--- | :---: | :---: | :--- |
| `d` | in | 4 | The four inputs, `d[3]` down to `d[0]` |
| `s` | in | 2 | The select: which bit of `d` goes to `y` |
| `y` | out | 1 | The chosen input |

`assign y = d[s];` picks a bit of a vector with a number that can change. A `case` statement with four branches gives the
same circuit; this form cannot leave out a branch.

There is no clock and no memory. `y` changes whenever the select or the chosen input does.

## The symbol (`designs/mux4x1.lsym`)

**Make Symbol** in the app, or this command in this folder, makes the symbol from the Verilog:

```sh
lunarschem-cli hdl symbol --module mux4x1 --out designs/mux4x1.lsym --force
```

It names the module and its source file. The pins `d[3:0]` and `s[1:0]` are **buses**: one pin stands for four or two
wires. A wire with the label `d[3:0]` joins the four nets `d[3]`, `d[2]`, `d[1]` and `d[0]`, in this order, and each source
drives one of them by its own name.

## The testbench (`tb/tb_mux4x1_mixed.lsch`)

The supply is 1.8 V, as `.param supply`. No part takes current from it: it only sets the height of the pulses.

| Source | Net | Signal |
| :--- | :--- | :--- |
| Vd0 | `d[0]` | 0 V all the time |
| Vd1 | `d[1]` | 1.8 V all the time |
| Vd2 | `d[2]` | Pulses with a period of 10 ns |
| Vd3 | `d[3]` | Pulses with a period of 20 ns |
| Vs0 | `s[0]` | Changes every 40 ns |
| Vs1 | `s[1]` | Changes every 80 ns |

The two select sources count 0, 1, 2, 3 in 160 ns. The four inputs all look different, so two inputs that are swapped, or
select bits in the wrong order, change what `y` shows in at least one of the four parts and break a limit.

R1, 1 kΩ from `y` to ground, takes 1.8 mA at a high output. The output converter is an ideal voltage source, so `y` does
not drop. A real gate would.

**The converters.** ngspice keeps voltages and logic values apart. LunarSchem adds an `adc_bridge` for each of the six
input bits, which switches at half of the supply, 0.9 V, and a `dac_bridge` for `y`, with edges of 100 ps. They are listed as
comments in the netlist (`lunarschem-cli netlist tb/tb_mux4x1_mixed.lsch`).

**The delay.** `y` follows a change of the select 2.07 ns later (`delay` in the results). It is not a property of the
Verilog, which has no delays: it is the sum of the delays that ngspice's converters and its model for Verilog blocks have. The
measurements leave out the first 4 ns after each change of the select for that reason.

## How it was checked

| Check | What it does | Result |
| :--- | :--- | :---: |
| `lunarschem-cli hdl test` | All 16 values of `d` with all 4 of `s`, against a `case` statement | pass |
| `lunarschem-cli test` | The circuit with the block, against the limits in `lunarschem.toml` | pass |
| `lunarschem-cli erc tb/tb_mux4x1_mixed.lsch` | Electrical rules of the schematic | no errors or warnings |

The circuit was run with the block built by Verilator 5.020 and by Icarus Verilog 13.0 with `libvvp`, both with ngspice 47.
The measurements are the same with both:

| Measurement | Value |
| :--- | :--- |
| `y_d0`, highest value while the select is 0 | 0 V |
| `y_d1`, lowest value while the select is 1 | 1.8 V |
| `y_d2_period` | 10 ns |
| `y_d3_period` | 20 ns |
| `delay`, from `s[0]` to `y` | 2.07 ns |

As a test of the tests, `d[s]` was changed to `d[3 - s]`: both fail.

## Files

| Folder | Files |
| :--- | :--- |
| `rtl/` | `mux4x1.v` (the multiplexer) |
| `test/` | `tb_mux4x1.v` (the test of the Verilog alone) |
| `designs/` | `mux4x1.lsym` (the symbol) |
| `tb/` | `tb_mux4x1_mixed.lsch` (the circuit with the block in it) |
| `results/` | the picture of the LunarSchem window in the README |
| `lunarschem.toml` | the workspace: sources, the testbench that **Run** starts for the Verilog, and the limits |

## Limits

- The run shows that the logic and the connections are right, not how fast or how strong a real multiplexer is. For that,
  the block has to become transistors: [pwm-led-driver](../pwm-led-driver/) goes that way.
- Around a change of the select, a real multiplexer can show a short wrong value at `y`. This model has none.
- An input between 0 V and 1.8 V counts as 0 or 1, with nothing in between.
