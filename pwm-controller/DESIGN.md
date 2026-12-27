# Design notes: the three-channel PWM controller

This is the full engineering story: how each module works, why it is built that way, and how it was checked.
New here? Start with the [README](README.md), which explains the design in plain words.

A digital block that makes three pulse-width-modulated (PWM) signals for the red, green and blue parts of a
colour LED. One 12-bit register holds the colour, 4 bits for each part, and three equal channels turn those
numbers into pulses. It is written in plain Verilog, with one clock and one reset, so it runs in any Verilog
simulator and can be turned into logic gates as it is.

## Specification

| Parameter | Value | Where it is checked |
| :--- | :--- | :--- |
| Channels | 3: red, green and blue | `tb/tb_pwm_rgb.v` |
| Steps per channel | 16: `out` is high for 0 to 15 of every 16 clock periods | `tb/tb_pwm.v`, every value |
| Colours | 4096 | `tb/tb_pwm_rgb.v`, two of them |
| PWM period | 16 clock periods: 320 ns with the 20 ns clock of the testbenches | both |
| Change of colour | at any time, and no pulse is cut short | see [Limits](#limits) |

## The channel (`rtl/pwm.v`)

| Port | Direction | Width | What it is |
| :--- | :---: | :---: | :--- |
| `clk` | in | 1 | Clock, rising edge |
| `rst_n` | in | 1 | Reset, active low, takes effect without a clock |
| `duty` | in | 4 | How many of every 16 clock periods `out` is high |
| `out` | out | 1 | The PWM signal |

There are no parameters: the width of 4 bits is written into the code.

The channel has two registers of 4 bits and one of 1 bit, and all of them change on the rising edge of `clk`:

- **`count`** adds one on every clock edge. After 15 it overflows to 0 by itself, so the period is 16 without
  any extra logic.
- **`level`** is the channel's own copy of `duty`. It is taken only when `count` is 15, at the end of a period.
- **`out`** is `count < level`, stored in a register.

**Why `level`?** Without it, a `duty` that changes in the middle of a period would change that period too: the
pulse could end early, or a second one could start. With the copy, every period has one whole pulse of the old
or of the new width.

**Why is `out` a register?** The comparison settles through several gates, and its result can jump back and
forth for a moment after each clock edge. The register takes the value once it is steady, so `out` has no such
spikes. The price is a delay of one clock period, the same for every channel.

**Why 0 to 15 and not 16?** Four bits hold 16 values. `out` can therefore be off all the time, but not on all
the time: the largest value gives 15/16, or 93.75 %. A fifth bit for one more step was not worth it here.

## The top module (`rtl/pwm_rgb.v`)

| Port | Direction | Width | What it is |
| :--- | :---: | :---: | :--- |
| `clk`, `rst_n` | in | 1 | Clock and reset, shared by everything |
| `load` | in | 1 | While it is high, a clock edge takes `colour` |
| `colour` | in | 12 | Red in bits 11 to 8, green in 7 to 4, blue in 3 to 0 |
| `red`, `green`, `blue` | out | 1 | The three PWM signals |

One hexadecimal digit is one channel, so the number can be read as it stands: `C84` is red 12, green 8, blue 4.

A 12-bit register, also called `level`, holds the colour. `colour` therefore has to be right only for the one
clock edge at which `load` is high.

The three channels are the same module, used three times. Their counters start together at the reset and stay
together, so the three pulses start at the same clock edge. One shared counter would save 8 flip-flops; a
counter in each channel keeps the channel complete, so that it can be tested and used on its own.
[pwm-led-driver](../pwm-led-driver/) does that: its digital block is this channel.

**From a new colour to its first pulse** takes 3 to 18 clock periods: one to load the register, up to 16 until
the running period ends and the channel takes the new value, and one for the output register.

**After a reset** all registers are 0, so the three outputs are off until a colour is loaded.

## How it was checked

Both testbenches check themselves. They count the clock periods in which an output is high, over one whole PWM
period, and call `$error` when the count is wrong.

| Testbench | What it does | Result |
| :--- | :--- | :---: |
| `tb/tb_pwm.v` | Gives one channel all 16 values of `duty` in turn | pass |
| `tb/tb_pwm_rgb.v` | Loads the colours `C84` and `3A7` and checks all three channels | pass |

They count on the falling clock edge, halfway between two changes of the outputs. After each new value they
wait 32 clock periods, more than the 18 that a change can take, and count the next 16.

The two colours give the six numbers 12, 8, 4, 3, 10 and 7. They all differ, so a swapped or a shared channel
fails the test.

From a terminal, in this folder:

```sh
lunarschem-cli hdl test
```

In the app: open `rtl/pwm_rgb.v`, then press **Run All** next to **Tests** in the Digital panel.

`tb_pwm_rgb` tries two of the 4096 colours. All of them were tried once in a separate run, with the same
count, and none was wrong.

## Size

Yosys turns `pwm_rgb` into 109 SKY130 standard cells (`sky130_fd_sc_hd`), with 1515 µm² together. 39 of them
are flip-flops: 12 for the colour, and 9 in each channel. This is a count of gates before any layout, not a
finished block.

`lunarschem.toml` has the settings for a layout: the top module, the clock port and a clock period of 20 ns.
None was made for this example. [pwm-led-driver](../pwm-led-driver/) goes that way, with one channel.

## Files

| Folder | Files |
| :--- | :--- |
| `rtl/` | `pwm.v` (one channel), `pwm_rgb.v` (the top module) |
| `tb/` | `tb_pwm.v`, `tb_pwm_rgb.v` |
| `results/` | the picture of the LunarSchem window in the README |
| `lunarschem.toml` | the workspace: sources, the testbench that **Run** starts, and the layout settings |

## Limits

- 16 steps are few for an LED: at the dark end the eye sees each one. More bits in `duty`, `count` and `level`
  give finer steps and a longer period.
- The testbenches count the periods but do not check that a change of colour leaves the running pulse whole.
  That follows from `level` changing only at the end of a period.
- `load` and `colour` must come from the same clock. There is no synchroniser for signals from another one.
- The outputs are logic signals. A real LED needs a transistor or a driver chip after them.
- The simulation has no delays of gates or wires, so it shows that the logic is right, not how fast it runs.
