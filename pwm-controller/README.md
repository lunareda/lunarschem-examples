# Three-channel PWM controller

Mix any colour on an RGB LED by blinking its red, green and blue parts very fast. This example is
**Verilog only**: no schematic, no transistors, no chip process to install. It is the quickest one
to run.

Full design details: [DESIGN.md](DESIGN.md).

![Both tests passed in LunarSchem, with the colour channels in the waveform viewer](results/lunarschem-window.png)

| | |
| :--- | :--- |
| **Level** | Beginner |
| **You need** | LunarSchem and [Icarus Verilog](https://github.com/steveicarus/iverilog) |
| **You learn** | What PWM is, how a Verilog module is tested, how to read digital waveforms |
| **Time to run** | A few seconds |

## The idea in one minute

An LED has no "half on". To make it look half as bright, switch it on for half of the time, faster
than the eye can follow. This is **pulse width modulation**, or PWM. The share of time it is on is
called the **duty**.

Here time is cut into groups of 16 clock ticks. A 4-bit number from 0 to 15 says for how many of
those 16 ticks the output is on:

| Number | On for | Looks |
| :---: | :---: | :--- |
| 0 | 0 of 16 ticks | off |
| 4 | 4 of 16 ticks | dim |
| 12 | 12 of 16 ticks | bright |

Three such channels, one for each colour, make a colour. The 12-bit number `C84` (hexadecimal)
means red 12, green 8 and blue 4: orange.

## Run it

1. In LunarSchem, choose **Open Workspace...** and pick this folder, `pwm-controller`.
2. Open `rtl/pwm_rgb.v` from the file list. The Verilog text appears.
3. Press **Run** above the text. The waveforms open, and the **Digital** panel below them.
4. In that panel, press **Run All** next to **Tests**. Both tests get a tick.

From a terminal, in this folder:

```sh
lunarschem-cli hdl test
```

```text
PASS tb_pwm
PASS tb_pwm_rgb
2 passed, 0 failed
```

## What you should see

The top three lines are `red`, `green` and `blue`: pulses that start together and end at different
times. The longer the pulse, the brighter that colour. The line `colour` shows the number that is
loaded, `C84` first and `3A7` after 1 µs. With `3A7`, red gets short pulses and green and blue
longer ones.

## How it works

| File | What it does |
| :--- | :--- |
| `rtl/pwm.v` | One channel. A counter runs from 0 to 15, and `out` is on while the count is below the duty |
| `rtl/pwm_rgb.v` | The top module: a register that holds the colour, and three channels |
| `tb/tb_pwm.v` | Tests one channel: tries all 16 duty values and counts the ticks where `out` is on |
| `tb/tb_pwm_rgb.v` | Tests all three: loads two colours and counts the ticks of every channel |

A channel takes a new duty only when its counter starts again, so no pulse is ever cut short.

## Try this

- In `tb/tb_pwm_rgb.v`, change `check(12'hC84)` to `check(12'hF0F)` and run again. Red and blue are
  now on almost all the time and green never: magenta. The test still passes, because it works out
  the expected widths from the number.
- Break it on purpose: in `rtl/pwm.v`, change `count < level` to `count <= level` and run the tests.
  Every pulse is one tick too long, and both tests fail and say by how much. Undo the change after.

## Where to go next

- [ring-oscillator-divider](../ring-oscillator-divider/) shows what logic gates are made of: transistors.
- [pwm-led-driver](../pwm-led-driver/) takes the same channel and turns it into a real chip layout.
