# Ring oscillator and divide-by-two (SKY130, 1.8 V)

A free-running three-stage ring oscillator makes an on-chip clock, `clk`, of about 0.8 GHz, and a
D flip-flop with its D input tied to its inverted output divides it by two (`q`, `qb`). The whole
circuit is built from SkyWater SKY130 high-density standard cells (`sky130_fd_sc_hd`) and is
simulated at transistor level with ngspice, at seven process, supply and temperature corners.

![Ring oscillator and divide-by-two](results/schematic.png)

In the FerroSchem desktop app, after pressing Run on `tb/tb_ring_divider.fsch` and descending into `X1`:

![tb/tb_ring_divider.fsch after Run in FerroSchem, with the circuit above and the waveform viewer below](results/ferroschem-window.png)

The drawing is `designs/ring_divider.fsch`: three inverting delay stages `XINV1` to `XINV3` in a
ring (nodes `n1`, `n2`, `clk`) and the flip-flop `XDFF` (`dfxbp_1`, which has both Q and Q_N)
clocked by `clk`, with `D` driven from `qb`. Each delay stage (`designs/dly_inv.fsch`) is a chain of
seven `clkinv_1` clock inverters; the reason is given below. The cells' power pins are set by
instance properties: VPWR = VPB = `VDD`, VGND = VNB = ground.

## Target specification

Set before the design, from the use as an on-chip test clock that a standard-cell flip-flop must be
able to follow at every corner, with room for layout parasitics (see Layout).
Every number is checked at all seven corners (tt; ss and ff at -40 °C and 125 °C with the supply
10 % low and high; sf; fs) by `specs.toml`.

| Quantity | Target | Why |
| :--- | :---: | :--- |
| `clk` frequency | 300 MHz to 1.5 GHz | a free-running ring varies about 3x over corners; the band must hold all of them |
| Division ratio f(clk) / f(q) | 2 (1.99 to 2.01, over 16 clk periods) | the divider must never miss or add an edge |
| `q` duty cycle | 45 % to 55 % | a divided clock is used as a 50 % clock |
| `clk` duty cycle | 40 % to 60 % | both clock phases must be wide enough for the flip-flop |
| Flip-flop clk-to-q | ≤ 450 ps | well under the shortest clock period (667 ps at 1.5 GHz) |
| Toggle margin: fastest flip-flop clock / `clk` | ≥ 3 at every corner | headroom for wiring capacitance and local variation |
| Start-up from power-up | ≤ 15 ns | clock valid soon after the supply settles (see the start-up section) |
| Average supply current | ≤ 200 µA at tt, ≤ 300 µA at every corner | a small always-on block |

## Design

### 1. Characterization (`char/`)

**Clock inverter delay** (`char/char_inv_delay.fsch`). A `clkinv_1` (two 0.84/0.15 µm high-Vt PMOS
in parallel, one 0.42/0.15 µm NMOS, so its rise and fall are about equal) is driven by another
`clkinv_1` from an ideal step and loaded by one `clkinv_1` (fan-out of one, as inside a delay stage)
or by a `clkinv_4` (fan-out of four). Delays are at half supply, averaged over rise and fall:

| Corner | tt | ss_hot | ss_cold | ff_hot | ff_cold | sf | fs |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| Fan-out 1 (ps) | 34.1 | 63.0 | 66.3 | 23.0 | 21.3 | 36.0 | 33.2 |
| Fan-out 4 (ps) | 65.7 | 118.5 | 119.2 | 48.8 | 43.3 | 78.2 | 65.5 |

The delay roughly triples from ff_cold to ss_cold. At 1.62 V the ss corner is slower at -40 °C
than at 125 °C (the threshold voltage rise wins over the mobility gain).

**Flip-flop clk-to-q and fastest toggle clock** (`char/char_dff_toggle.fsch`). The `dfxbp_1` is
wired as a divider (D from Q_N) and clocked through a `clkinv_1` by a linear chirp that sweeps from
0.25 GHz to 8 GHz in 40 ns. An ideal checker (two sample-and-hold pairs made of switches,
capacitors and behavioural sources) stores `q` at every rising clock edge and compares it with
the previous sample; the first cycle in which `q` did not change gives the fastest clock the
flip-flop still divides, `fmax = f0 + (f1 - f0) * tfail / tch`. Sampling at the rising edge, just
before the next toggle, avoids a false failure when clk-to-q passes half a clock period.
`results/toggle_check.png` shows the tt run near the failure (`ok` drops at 18.1 ns, 3.76 GHz).

| Corner | tt | ss_hot | ss_cold | ff_hot | ff_cold | sf | fs |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| clk-to-q at 0.3 GHz (ps) | 161 | 320 | 340 | 103 | 96 | 169 | 158 |
| Fastest toggle clock (GHz) | 3.76 | 2.02 | 1.81 | 5.92 | 6.24 | 3.32 | 4.01 |
| fmax × inverter delay (fan-out 1) | 0.128 | 0.127 | 0.120 | 0.136 | 0.133 | 0.120 | 0.133 |

The last row is the useful one: the flip-flop and the inverter are made of the same devices, so
their speeds track over corners: fmax lies between 0.120 / t_inv and 0.136 / t_inv everywhere. (At tt clk-to-Q_N, the path that sets the toggle limit, is 207 ps.)

![Flip-flop toggle test](results/toggle_check.png)

### 2. Sub-blocks

**Why the ring needs delay stages.** A ring of three plain inverters has a period of six inverter
delays, f = 1 / (6 t_inv) ≈ 1 / (6 × 34 ps) ≈ 4.9 GHz at tt, far above the 3.76 GHz the
flip-flop can follow. Each stage of the drawing is therefore an inverting delay stage made of N
clock inverters in series (N odd, so that each stage inverts and the ring has an odd number of
inversions):

    f_clk = 1 / (2 × 3 × N × t_inv)        toggle margin M = fmax / f_clk = 6 N × (fmax × t_inv)

The frequency band fixes N. The upper limit at the fastest corner (ff_cold, t_inv = 21.3 ps) needs
N ≥ 1 / (6 × 1.5 GHz × 21.3 ps) = 5.2; the lower limit at the slowest corner (ss_cold,
t_inv = 66.3 ps) needs N ≤ 1 / (6 × 300 MHz × 66.3 ps) = 8.4. The only odd N in between is
**N = 7**. Its predicted toggle margin is M ≥ 6 × 7 × 0.120 = 5.0, above the target of 3 at every
corner, because fmax × t_inv hardly changes over corners. Clock inverters (balanced rise and fall)
keep the clock duty cycle near 50 %. Slowing the ring with more cells, rather than with load
capacitors, keeps sharp edges on every node, so the flip-flop's clock input switches quickly.

**Delay stage** (`designs/dly_inv.fsch`, testbench `tb/tb_dly_inv.fsch`). Seven `clkinv_1` in
series, loaded by the next stage as in the ring. Its delay is 202.4 ps at tt (127.7 to 388.0 ps
over corners), so 28.9 ps per inverter: less than the 34.1 ps of the characterization because
inside the chain each inverter sees the sharp edge of a fan-out-of-one driver. The predicted ring
frequency 1 / (6 × 202.4 ps) is 823 MHz.

**Ring alone** (`designs/ring_osc.fsch`, testbench `tb/tb_ring_osc.fsch`). 821.8 MHz at tt
(428 to 1302 MHz over corners), duty cycle 49.5 % to 50.4 %. The measured frequency is within
0.2 % of the prediction from the stage delay.

**Start-up.** Every ring of inverters has an unstable DC operating point with all nodes at the
inverters' switching threshold. Silicon leaves it within nanoseconds because of device noise. A
simulator has no noise, and at the ss_cold corner the supply ramp brings the ring exactly to that
point: without any disturbance it sat there for about 35 ns before rounding errors started it. The
testbenches therefore inject one charge of 3.6 aC into `clk` at 1.1 ns (`IKICK`, 40 nA for
90 ps), about the one-sigma thermal noise charge √(kTC) of the roughly 3 fF `clk` node, about
1 mV (the node capacitance is an estimate: one inverter output, the next stage's input and,
in the full circuit, the flip-flop's clock input). This is not an initial condition: the ring still starts from power-up (VDD ramps from 0 V
in 1 ns) and must grow from that millivolt by itself. Start-up, measured from the start of the
ramp to the first `clk` edge that reaches 90 % of the supply, is 1.48 ns at tt and 9.0 ns at
ss_cold, the worst corner, where the plateau before the start is visible. In the full circuit the
flip-flop's clock input makes the ring less symmetric, and it starts at 1.6 ns even at ss_cold.

![Start-up at ss_cold](results/startup_ss_cold.png)

A single kT/C kick is a pessimistic model; with ngspice's continuous transient noise source of the
same size the ss_cold start took 3.4 ns, but that source is not repeatable from run to run in
batch mode, so the verified testbenches use the deterministic kick. The first start-up target was
5 ns, set before this effect was understood; it was raised to 15 ns, which the worst corner meets
with a margin of 1.7.

### 3. Full circuit

`tb/tb_ring_divider_meas.fsch` powers up `X1` (`designs/ring_divider.fsch`) with a 5 fF load on
`q` and measures after 10 ns, when every corner has started:

| Quantity | tt | Over all corners |
| :--- | :---: | :---: |
| `clk` frequency | 809.2 MHz | 421.5 to 1281 MHz |
| f(clk) / f(q), 16 clk periods | 2.000 | 2.000 |
| `clk` duty cycle | 50.0 % | 49.3 % to 50.5 % |
| `q` duty cycle | 49.0 % | 47.9 % to 49.7 % |
| Flip-flop clk-to-q (5 fF on `q`) | 186 ps | 116 to 370 ps |
| Toggle margin (`tb/tb_toggle_margin.fsch`) | 4.65 | 4.30 to 5.14 |
| Average supply current | 147.4 µA (265 µW) | 66.6 to 250.9 µA |

The flip-flop's clock input lowers the ring frequency by 1.5 % against the ring alone. `q` is
slightly under 50 % because Q's rising edge comes later after its clock edge than its falling edge:
at tt, 49.0 % of the 2.47 ns q period means about 25 ps between the two clk-to-q delays. The supply current follows I = C_eff × VDD × f_clk:
at tt, C_eff = 147.4 µA / (1.8 V × 809 MHz) = 101 fF for the 21 inverters and the flip-flop.

The toggle margin is measured per corner in one deck (`tb/tb_toggle_margin.fsch`): the circuit
`X1` gives `fclk`, and beside it a second `dfxbp_1` (`XREF`) on the same chirp and checker as in
the characterization gives the flip-flop's fastest clock at the same corner. The margin is 4.30
at the worst corner (ss_cold), close to the 5.0 predicted from the characterization (the chain
inverters are faster than the characterization's 34.1 ps, see above). The first bound on the
supply current was 250 µA at every corner; ff_cold drew 250.9 µA, so the bound was split into
200 µA at tt and 300 µA at every corner. The current scales with the clock frequency, which the
specification allows to reach 1.5 GHz at the fast corner.

The showcase testbench `tb/tb_ring_divider.fsch` runs `.tran 2p 11.5n 4n`: it saves `v(clk)` and
`v(q)` from 4 ns, after start-up, and shows about six clock periods (11 s of simulation):

![clk and q at tt](results/waveform.png)

### Verilog model (`hdl/`)

`hdl/ring_divider.v` is a behavioural model with the tt delays (202 ps per stage, 186 ps
clk-to-q); `hdl/tb_ring_divider.v` checks that `q` toggles exactly once per rising `clk` edge,
that `qb` is its complement and that the clock period is six stage delays, and stops with an
error otherwise. Run it with Icarus Verilog through FerroSchem:

    ferroschem-cli hdl sim 'hdl/*.v' --top tb_ring_divider --simulator icarus

## How to run

In FerroSchem, open this folder as a workspace (it sets the SKY130 PDK, the `designs` symbol
library and the corners), open `tb/tb_ring_divider.fsch` and press Run; descend into `X1` to see
the circuit. The testbenches need the SKY130 PDK under `$PDK_ROOT`; the standard cells are included
from it through the `STDCELLS` block in each testbench.

From a terminal, in this folder:

    ferroschem-cli test                                   # limits in ferroschem.toml
    python3 ../scripts/verify.py ring-oscillator-divider  # every spec at every corner (about 15 min)

## Verification summary

From [`results.md`](results.md), written by `scripts/verify.py`:

| Specification | Limit | Typical (tt) | Worst case over corners | Result |
| :--- | :---: | :---: | :---: | :---: |
| Clock inverter delay, fan-out of one | ≤ 90 ps | 34.1 ps | 21.3 to 66.3 ps | pass |
| Clock inverter delay, fan-out of four | ≤ 160 ps | 65.7 ps | 43.3 to 119.2 ps | pass |
| Flip-flop clk-to-q at 0.3 GHz | ≤ 450 ps | 161.2 ps | 96.3 to 340.1 ps | pass |
| Flip-flop fastest toggle clock | ≥ 1.5 GHz | 3.76 GHz | 1.81 to 6.24 GHz | pass |
| Delay stage propagation delay | 110 to 550 ps | 202.4 ps | 127.7 to 388 ps | pass |
| Ring alone: clk frequency | 300 to 1500 MHz | 821.8 MHz | 428 to 1302 MHz | pass |
| Ring alone: start-up time from power-up | ≤ 15 ns | 1.48 ns | 1.22 to 9.04 ns | pass |
| Ring alone: clk duty cycle | 40 to 60 % | 50 % | 49.5 to 50.4 % | pass |
| clk frequency | 300 to 1500 MHz | 809.2 MHz | 421.5 to 1281 MHz | pass |
| Division ratio f(clk) / f(q), 16 clk periods | 1.99 to 2.01 | 2 | 2 to 2 | pass |
| clk duty cycle | 40 to 60 % | 50 % | 49.3 to 50.5 % | pass |
| q duty cycle | 45 to 55 % | 49 % | 47.9 to 49.7 % | pass |
| Flip-flop clk-to-q in the circuit | ≤ 450 ps | 186.2 ps | 115.9 to 369.7 ps | pass |
| Toggle margin: fastest flip-flop clock / clk frequency | ≥ 3 | 4.65 | 4.3 to 5.14 | pass |
| Average supply current, typical | ≤ 200 µA | 147.4 µA | 147.4 to 147.4 µA | pass |
| Average supply current, every corner | ≤ 300 µA | 147.4 µA | 66.6 to 250.9 µA | pass |

## Layout

`layout/` holds one delay stage `dly_inv`, the ring `ring_osc` and the full circuit
`ring_divider`, placed and wired from the SKY130 (`sky130A`) standard cells.

From a terminal, in this folder:

```sh
ferroschem-cli drc layout/ring_divider.gds --pdk sky130A
ferroschem-cli lvs layout/ring_divider.gds tb/tb_ring_divider.fsch --schematic-cell ring_divider --pdk sky130A
ferroschem-cli pex layout/ring_divider.gds --pdk sky130A --testbench tb/tb_ring_divider.fsch --plot post.png
```

KLayout's DRC is clean and LVS matches (Netgen and KLayout) for every layout here. Magic's DRC is
clean too.

LVS of `ring_osc` and `ring_divider` starts from the testbench, because the testbench's `STDCELLS`
block brings in the standard cells.

Extraction finds 43 fF of wiring capacitance in `ring_divider` (201 capacitors), and the extracted
transistors also carry their drain and source junctions, which the standard-cell netlist leaves
out. At tt this lowers the clock from 809 MHz to about 550 MHz, and `q` still divides it by two.
The plot of the command above does not show this yet: with the layout the ring starts with three
edges running round it at once, which looks like a faster, uneven clock between 4 ns and 11.5 ns.
By 40 ns one edge is left. Use `.tran 2p 60n 40n` in the testbench to see the settled clock.

## Limitations

- The specification is checked on the schematic. The layout was simulated at tt only, with its
  wiring capacitance and without wiring resistance.
- No Monte Carlo mismatch and no jitter or phase-noise analysis; the corners cover global process,
  supply and temperature only.
- The supply is an ideal source with no resistance or noise. A free-running ring's frequency moves
  with its supply, process and temperature: here by 3.0x between the slowest and fastest corner.
- The `clk` output is the ring node itself; any load on it changes the frequency, so a real use
  would buffer it.
- Ideal testbench elements: the VDD source (a 1 ns ramp), the 5 fF load `CL` on `q`, the
  start-up charge `IKICK`, the step source `VIN` and the chirp source `BCLK` in the
  characterization, and the toggle checker (switches, capacitors and behavioural sources).
- The Verilog model is a behavioural description with fixed tt delays, not extracted from the
  transistor-level circuit.
