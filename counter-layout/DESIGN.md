# Design notes: the counter and its layout

This is the full engineering story: what each file is for, and how every number was checked.
New here? Start with the [README](README.md), which explains the example in plain words.

A digit counter in Verilog with an output for a seven-segment display, its layout in SKY130 (`sky130A`) made by LibreLane,
and one testbench that simulates both. It is a teaching example for the simulation of a digital layout at transistor level.

## Specification

Checked at tt, 27 °C and 1.8 V by `lunarschem-cli test`. The clock has a period of 20 ns.

| Quantity | Limit | Verilog | Layout |
| :--- | :---: | :---: | :---: |
| `delay`: clock edge to `digit[0]` | ≤ 3 ns | 2.065 ns | 0.933 ns |
| `digit0_period`: period of `digit[0]` | 39.9 to 40.1 ns | 40 ns | 40.0005 ns |
| `eight`: first counting edge to `digit[3]` high | 140 to 145 ns | 142.065 ns | 140.921 ns |
| `carry_width`: length of `carry` | 19 to 21 ns | 20 ns | 19.955 ns |

`eight` is seven clock periods plus the delay: the first counted edge gives 1, the eighth gives 8.

The 2.065 ns of the Verilog run come from the converters between the digital and the analog simulator, not from the counter.
At ss, the delay of the layout is 1.424 ns; the Verilog run stays at 2.065 ns.

## The counter (`rtl/digit_counter.v`)

| Pin | Direction | Meaning |
| :--- | :--- | :--- |
| `clk` | in | Counts at the rising edge |
| `rst_n` | in | Low sets the digit to 0 at once, without a clock edge |
| `en` | in | High counts, low holds |
| `up` | in | High counts up, low counts down |
| `digit[3:0]` | out | The digit, 0 to 9 |
| `seg[6:0]` | out | The segments g f e d c b a, high is on |
| `carry` | out | High while the next step wraps around |

`test/tb_digit_counter.v` checks the Verilog alone.

## The schematic around it

**Both** exchanges a subcircuit for a layout whose cell has the same name. A Verilog block placed directly in a testbench is
not a subcircuit, so the block sits in `designs/digit_counter.lsch`: the symbol `digit_counter_rtl.lsym`, one pin for each
signal, and the supply pins `VPWR` and `VGND`. The testbench places the symbol of that schematic, `digit_counter.lsym`.

The supply pins have the names of the layout's supply pins. In the Verilog run nothing is connected to them inside.

## Layout

`lunarschem-cli hdl layout` makes `layout/digit_counter/` with the settings of `[digital.layout]` in `lunarschem.toml`.

| Quantity | Value |
| :--- | :---: |
| Standard cells | 114, from `sky130_fd_sc_hd` |
| Size | 70 µm × 70 µm |
| Setup slack at 20 ns | 9.96 ns |
| Fastest clock, from timing analysis | 295 MHz |
| Routing, DRC, LVS and antenna checks | 0 violations |

```sh
lunarschem-cli drc layout/digit_counter/digit_counter.gds --pdk sky130A
lunarschem-cli drc layout/digit_counter/digit_counter.gds --pdk sky130A --tool magic
lunarschem-cli test --circuit both
```

DRC is clean with KLayout and Magic. Extraction finds 1,232 transistors and 3,313 capacitors with 0.96 pF together.

## Limitations

- The layout was simulated at tt and, for `delay`, at ss, with its wiring capacitance and without wiring resistance.
- The outputs drive no load besides the simulator.
- Ideal testbench elements: the supply `VDD` and the sources `VCLK`, `VRST` and `VUP`.
