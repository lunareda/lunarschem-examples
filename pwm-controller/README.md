# Three-channel PWM controller (digital only)

A small design in Verilog alone, without a schematic. It drives a colour LED: one register holds the
colour, and three pulse width modulators make its red, green and blue parts.

| Folder | What is in it |
| :--- | :--- |
| `rtl/pwm.v` | One channel: `out` is high for `duty` of every 16 clock periods |
| `rtl/pwm_rgb.v` | The top module: the colour register and three channels |
| `tb/tb_pwm.v` | Counts the high periods of one channel for all 16 duty values |
| `tb/tb_pwm_rgb.v` | Loads two colours and counts the high periods of every channel |

## Run the tests

Icarus Verilog is needed.

    ferroschem-cli hdl test

In the app: open this folder as a workspace, then press **Run All** under **Tests** in the Digital
panel. **Run** opens the waveforms of the chosen testbench, and **Beside** in the editor shows the source next
to them.

The channel is the same as in [pwm-led-driver](../pwm-led-driver/), which goes on from Verilog to a chip.
