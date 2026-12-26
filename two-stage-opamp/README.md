# Two-stage Miller op-amp in SKY130

A two-stage CMOS operational amplifier built from the SKY130 1.8 V transistors (`nfet_01v8`,
`pfet_01v8`). The first stage is an NMOS differential pair with a PMOS current-mirror load, the
second a PMOS common-source stage with an NMOS current sink, and the two are compensated by a
Miller capacitor with a series nulling resistor. It drives 2 pF with 77 dB of gain, 38 MHz
unity-gain frequency and 74° phase margin from 130 µA at 1.8 V, and meets its specification at
every process, supply and temperature corner.

![Two-stage op-amp, drawn as a unity-gain buffer driving CL](results/schematic.png)

In the LunarSchem desktop app, after pressing Run on `tb/tb_opamp_buffer_step.lsch` and descending into `X1`:

![tb/tb_opamp_buffer_step.lsch after Run in LunarSchem, with the circuit above and the waveform viewer below](results/lunarschem-window.png)

The drawing above is `designs/opamp_buffer.lsch`: the op-amp wired as a unity-gain buffer, with
`vout` fed back to the gate of M1 and the 2 pF load CL drawn in. The same circuit with the
inverting input brought out as a port (`vinn`) and no load is `designs/opamp.lsch`, which the
open-loop testbenches use. Both have the same devices and sizes.

## Specification

Targets were set from the application (a buffer or feedback amplifier driving an on-chip 2 pF load
at 1.8 V) before the design. Every number is checked at all seven corners in `lunarschem.toml`:
tt, ss and ff at −40 °C and 125 °C with the supply 10 % low (ss) or high (ff), sf and fs.
The reference current is 10 µA and the input common mode 0.9 V unless a row says otherwise.

| Parameter | Target | How it is checked |
| :--- | :---: | :--- |
| Load | 2 pF | CL in every testbench |
| Open-loop DC gain | ≥ 60 dB | `tb_opamp_ac`: loop closed at DC by a 1 GH inductor, opened for AC |
| Unity-gain frequency | ≥ 20 MHz | same |
| Phase margin | ≥ 60° | same |
| Input common-mode range | 0.8 V to 1.1 V | `tb_opamp_icmr`: gain ≥ 60 dB and UGF ≥ 20 MHz at both ends |
| Output swing | 0.2 V to VDD − 0.2 V | `tb_opamp_swing`: open-loop gain ≥ 60 dB with the output held at each end |
| CMRR at 10 Hz | ≥ 60 dB | `tb_opamp_cmrr` |
| PSRR (VDD) at 10 Hz | ≥ 50 dB | `tb_opamp_psrr` |
| Slew rate | ≥ 10 V/µs | `tb_opamp_step`, 20 % to 80 % of a 0.3 V buffer step |
| 1 % settling, 0.2 V buffer step | ≤ 200 ns | `tb_opamp_step`, rising and falling |
| Overshoot, 0.2 V buffer step | ≤ 5 % | `tb_opamp_step` |
| Systematic input offset | ≤ ±2 mV | `tb_opamp_dc` |
| Supply current, bias included | ≤ 300 µA | `tb_opamp_dc` |

The input common-mode range started as 0.6 V to 1.2 V. The device characterization below showed
that an `nfet_01v8` input pair over a `pfet_01v8` mirror cannot reach that at the low supply
corners: the lower end needs Vgs(M1) + Vds,sat(M5), about 0.8 V, and at 1.62 V and −40 °C the
upper end, VDD − Vsg(M3) + Vth(M1), falls to about 1.1 V because the PMOS threshold rises to
1.15 V. The range was therefore set to 0.8 V to 1.1 V, which the design holds at every corner,
and the other testbenches use 0.9 V. The output-swing limits follow the supply, so at the
1.62 V corners the upper end is 1.42 V.

## Design, step by step

### 1. Device characterization (`char/`)

`char_nfet_gmid` and `char_pfet_gmid` sweep a 5 µm wide transistor at L = 0.5 µm and 1 µm with
|Vds| = 0.6 V. Each length has three copies: one at the bias point, one with 5 mV more gate drive
and one with 50 mV more drain voltage, so the testbench computes gm/Id = ln(I_B/I_A)/5 mV and
gds/Id = ln(I_C/I_A)/50 mV with behavioural sources and plots gm/Id, the intrinsic gain gm·ro and
the current density Id/W straight from a DC sweep.

| nfet_01v8, tt, 27 °C | L = 0.5 µm | L = 1 µm |
| :--- | :---: | :---: |
| Vth (Id = 100 nA · W/L) | 0.571 V | 0.542 V |
| gm/Id = 15: Vgs, Id/W, gm·ro | 0.709 V, 2.83 µA/µm, 108 | 0.681 V, 1.47 µA/µm, 153 |
| gm/Id = 12: Vgs, Id/W, gm·ro | 0.758 V, 5.49 µA/µm, 94 | 0.728 V, 2.81 µA/µm, 141 |
| Vth over corners (ff 125 °C to ss −40 °C) | 0.47 to 0.65 V | 0.44 to 0.62 V |

| pfet_01v8, tt, 27 °C | L = 0.5 µm | L = 1 µm |
| :--- | :---: | :---: |
| Vth (Id = 100 nA · W/L) | 0.960 V | 0.994 V |
| gm/Id = 15: Vsg, Id/W, gm·ro | 1.02 V, 0.51 µA/µm, 116 | 1.05 V, 0.26 µA/µm, 378 |
| gm/Id = 12: Vsg, Id/W, gm·ro | 1.08 V, 1.27 µA/µm, 100 | 1.12 V, 0.66 µA/µm, 301 |
| Vth over corners (ff 125 °C to ss −40 °C) | 0.73 to 1.12 V | 0.78 to 1.15 V |

![NMOS gm/Id versus Vgs](results/char_nfet_gmid.png)
![PMOS gm/Id versus Vsg](results/char_pfet_gmid.png)

What this sets for the design:

- The PMOS threshold is close to 1 V and moves by 0.4 V over the corners. Its gm/Id stays near 17
  over Vsg = 0.85 V to 1.0 V, so the PMOS devices are run there (weak to moderate inversion),
  which keeps Vsg as low as possible for the input range and still gives gm/Id ≈ 16.
- NMOS at L = 1 µm gives gm·ro ≈ 150 at gm/Id = 15, against 108 at L = 0.5 µm, so the input pair
  and the current sources use L = 1 µm. The PMOS devices use L = 0.5 µm: gm·ro ≈ 115 is enough,
  and the shorter device has a third of the gate capacitance per unit of gm.

`char_nfet_output` and `char_pfet_output` give the output curves of the bias unit (8/1 µm NMOS)
and of the mirror PMOS (40/0.5 µm, nf = 4). The NMOS unit at Vgs = 0.65 V carries 7.6 µA with
1.25 MΩ output resistance between 0.3 V and 1.0 V drain voltage (an Early voltage of about
10 V); the PMOS at Vsg = 1.0 V carries 13 µA with 0.57 MΩ (about 7 V).

![Bias-unit NMOS output curves](results/char_nfet_output.png)

`char_passives` measures the compensation parts with 1 A AC currents: the high-resistance poly
resistor (W = 0.35 µm, L = 2.15 µm) is 3.09 kΩ and the 22 µm × 22 µm MIM capacitor 0.98 pF at
tt.

### 2. Bias generator (`designs/bias.lsch`)

A diode-connected NMOS, MB, takes the reference current from the testbench (IREF = 10 µA, an
ideal current source from VDD) and sets `vbias`. MB is the unit device, W/L = 8/1 µm: at 10 µA
that is 1.25 µA/µm, gm/Id ≈ 16, so the copies have a small saturation voltage (Vds,sat ≈ 0.10 V)
and M7 can pull the output down to 0.2 V. The tail M5 is three units (30 µA) and the sink M7
nine units (90 µA), so every current tracks IREF and, through MB, the process.
`tb_bias` sweeps IREF and checks vbias (0.66 V at tt, 0.59 V to 0.72 V over the corners) and a
copy of the tail held at 0.3 V drain, the lowest the tail sees: it carries 2.88 × IREF, the
missing 4 % being channel-length modulation between 0.3 V and the 0.66 V of MB.

### 3. First stage as a 5-transistor OTA (`designs/ota5t.lsch`)

![Five-transistor OTA, drawn as a buffer](results/ota5t_schematic.png)

The first stage was sized and tested on its own, as a 5-transistor OTA wired as a unity-gain
buffer into 2 pF (M2's gate tied to `vout`, as drawn above):

- Tail current from the slew rate: SR = I5 / CL. I5 = 30 µA gives 15 V/µs into 2 pF; in the
  two-stage amplifier the same current charges CC = 1 pF, 30 V/µs.
- Input pair from the gain-bandwidth: GBW = gm1 / (2π·C). With 15 µA per side and gm/Id ≈ 16,
  gm1 ≈ 230 µS. W/L = 12/1 µm (nf = 2) puts 1.25 µA/µm through each device: weak to moderate
  inversion, Vgs ≈ 0.71 V, and gm·ro ≈ 150 from the table.
- Mirror load M3/M4: W/L = 40/0.5 µm (nf = 4), 0.37 µA/µm, Vsg = 1.00 V at tt.
- DC gain A0 = gm1 / (gds2 + gds4) = 232 µS / (1.43 µS + 1.46 µS) = 80, 38 dB.

`tb_ota5t_buffer` steps the input from 0.8 V to 1.1 V and back: the output slews at 11 V/µs and
then settles. That is a little below I5/CL = 14 V/µs, because the drain capacitance of M2 and M4
adds to CL and the 20 % to 80 % window takes in the start of the linear settling.
`tb_ota5t_dc` sweeps the buffer at DC; its slope between 0.95 V and 1.05 V is 0.987, so the open-loop
gain is 37.4 dB (34.6 dB to 37.8 dB over the corners). A 1.3 % gain error as a buffer is not
enough, which is why a second stage follows.

![5T OTA buffer step response](results/ota5t_buffer.png)

### 4. Two-stage amplifier (`designs/opamp.lsch`)

The first stage is kept as it is, and a second stage and Miller compensation are added:

- Compensation capacitor CC = 1 pF (MIM, 22 µm × 22 µm, 0.98 pF measured), half of CL, so the
  output pole does not need a very large gm6. GBW = gm1 / (2π·CC) = 232 µS / (2π · 0.98 pF)
  = 38 MHz. At 125 °C gm/Id drops by about a quarter, and the design keeps 29 MHz there.
- Second stage: the output pole sits near p2 ≈ gm6·CC / [C1·C2 + CC·(C1 + C2)], with C1 the gate
  capacitance of M6 (0.53 pF) and C2 ≈ CL. M6 = 6 × M4 (W/L = 40/0.5, nf = 4, mult = 6) and
  M7 = 9 units (90 µA) give gm6 = 1.45 mS at gm/Id ≈ 16, so p2 ≈ 57 MHz, 1.5 times the GBW.
- Zero systematic offset: (W/L)6 / (W/L)4 = 2·(W/L)7 / (W/L)5 = 2 · 9 / 3 = 6. Then
  Vsg(M6) = Vsg(M4) when the inputs are equal; the measured offset is below 0.12 mV.
- Nulling resistor RZ: with RZ = 1/gm6 (690 Ω) the right-half-plane zero of the Miller loop
  would only be cancelled. RZ = 3.1 kΩ (high-resistance poly, L = 2.15 µm) moves it into the
  left half-plane at 1 / [2π·CC·(RZ − 1/gm6)] ≈ 68 MHz, near p2, where it returns about 30° of
  phase at the unity-gain frequency. The pole RZ·C1 sits above 90 MHz.
- Gain: A2 = gm6 / (gds6 + gds7) = 1.45 mS / (9.9 µS + 7.2 µS) = 85, 38.6 dB, so
  A0 = 38.1 dB + 38.6 dB = 76.7 dB, the same as the simulated 76.7 dB.
- Supply current: 10 µA (bias) + 28 µA (tail) + 92 µA (second stage) = 130 µA, 0.23 mW.

Operating point at tt (from the `.op` of `tb_opamp_ac`):

| Device | W/L (µm) | Id (µA) | gm/Id (1/V) | Vgs (V) | Vds,sat (V) |
| :--- | :---: | :---: | :---: | :---: | :---: |
| M1, M2 | 12/1, nf 2 | 14.0 | 16.5 | 0.707 | 0.10 |
| M3, M4 | 40/0.5, nf 4 | 14.0 | 16.0 | 1.000 | 0.085 |
| M5 | 3 × 8/1 | 28.1 | 16.3 | 0.663 | 0.10 |
| M6 | 6 × 40/0.5, nf 4 | 91.8 | 15.8 | 1.006 | 0.088 |
| M7 | 9 × 8/1 | 91.8 | 16.3 | 0.663 | 0.10 |

![Open-loop gain and phase at tt](results/opamp_ac.png)

The input-range edges were found by moving the common mode of the open-loop bench. At 0.8 V and
ss −40 °C the tail node sits at 69 mV, M5 leaves saturation and the tail current falls from
28 µA to 23 µA, but the gain is still 77 dB and the UGF 36 MHz. At 1.1 V and the same corner
M1 has 0.16 V across it against a 0.09 V saturation voltage; above that the gain drops quickly
(68 dB at 1.1 V, under 60 dB near 1.15 V). A DC sweep of the buffer (`tb_opamp_dc`) follows the
input from 0.4 V to 1.6 V, because the loop gain hides a starved input stage, so the input range
is checked with gain and bandwidth instead of with the DC error.

![Buffer steps: 0.2 V for settling, 0.3 V for slew rate](results/opamp_step.png)
![PSRR: output per volt on VDD, buffer connection](results/opamp_psrr.png)

## Results

The table is [results.md](results.md), written by `scripts/verify.py` (typical is tt; the worst case spans
all seven corners). Everything passes.

| Specification | Limit | Typical (tt) | Worst case over corners | Result |
| :--- | :---: | :---: | :---: | :---: |
| Open-loop DC gain | ≥ 60 dB | 76.7 dB | 74.9 to 77.6 dB | pass |
| Unity-gain frequency | ≥ 20 MHz | 38 MHz | 29.2 to 50.1 MHz | pass |
| Phase margin | ≥ 60 deg | 73.7 deg | 71.6 to 77.1 deg | pass |
| Open-loop gain at input common mode 0.8 V | ≥ 60 dB | 77 dB | 75.4 to 78 dB | pass |
| Unity-gain frequency at input common mode 0.8 V | ≥ 20 MHz | 35.4 MHz | 27.3 to 46.1 MHz | pass |
| Open-loop gain at input common mode 1.1 V | ≥ 60 dB | 75.5 dB | 67.8 to 76.7 dB | pass |
| Unity-gain frequency at input common mode 1.1 V | ≥ 20 MHz | 38.9 MHz | 29.7 to 52.1 MHz | pass |
| Open-loop gain at output 0.2 V | ≥ 60 dB | 69.2 dB | 64.6 to 71.5 dB | pass |
| Open-loop gain at output VDD - 0.2 V | ≥ 60 dB | 70.5 dB | 66.8 to 72 dB | pass |
| CMRR at 10 Hz | ≥ 60 dB | 73.9 dB | 69.3 to 77.6 dB | pass |
| PSRR (VDD) at 10 Hz | ≥ 50 dB | 78.9 dB | 71.1 to 80.7 dB | pass |
| Slew rate, rising | ≥ 10 V/us | 28.2 V/us | 25.5 to 30.2 V/us | pass |
| Slew rate, falling | ≥ 10 V/us | 20.3 V/us | 19.2 to 21.4 V/us | pass |
| 1 % settling, 0.2 V rising step | ≤ 200 ns | 18.7 ns | 18.4 to 20.2 ns | pass |
| 1 % settling, 0.2 V falling step | ≤ 200 ns | 29.7 ns | 15.9 to 35.4 ns | pass |
| Overshoot, 0.2 V step | ≤ 5 % | 0.143 % | 0.00815 to 0.337 % | pass |
| Systematic input offset | -2 to 2 mV | -0.0751 mV | -0.114 to -0.0362 mV | pass |
| Supply current (bias included) | ≤ 300 uA | 129.9 uA | 128.7 to 130.9 uA | pass |
| Drawn buffer: 1 % settling, 0.1 V step | ≤ 200 ns | 19.1 ns | 18.6 to 20.8 ns | pass |
| Drawn buffer: overshoot, 0.1 V step | ≤ 5 % | -0.0742 % | -0.114 to -0.00433 % | pass |
| 5T OTA: open-loop DC gain | ≥ 30 dB | 37.4 dB | 34.6 to 37.8 dB | pass |
| 5T OTA: slew rate, rising | ≥ 8 V/us | 11.2 V/us | 9.96 to 12 V/us | pass |
| 5T OTA: slew rate, falling | ≥ 8 V/us | 11.4 V/us | 10.3 to 12 V/us | pass |
| Bias: vbias at IREF = 10 uA | 0.5 to 0.85 V | 0.663 V | 0.593 to 0.722 V | pass |
| Bias: tail copy (3 units) at 0.3 V drain | 2.7 to 3.1 x IREF | 2.88 x IREF | 2.86 to 2.9 x IREF | pass |

The settling time is far inside its 200 ns target; the target came from a slower application
and was kept rather than tightened after the fact. "Overshoot" is the peak above the final
target value, so a small negative number means the output settles without overshoot and the
remaining difference is the offset. The 5T OTA slew-rate limit is set from
I5 / (CL + parasitics) = 30 µA / 2.3 pF ≈ 13 V/µs, not from the op-amp target, because the
single stage drives the 2 pF load directly.

![Drawn buffer: 0.8 V to 0.9 V step](results/opamp_buffer_step.png)

## Layout

`layout/` holds `bias`, `ota5t`, `opamp` and `opamp_buffer`, drawn in the SKY130 (`sky130A`) layers.

From a terminal, in this folder:

```sh
lunarschem-cli drc layout/opamp.gds --pdk sky130A   # KLayout; Magic with --tool magic
lunarschem-cli lvs layout/opamp.gds designs/opamp.lsch --pdk sky130A
lunarschem-cli pex layout/opamp.gds --pdk sky130A --testbench tb/tb_opamp_ac.lsch --plot post.png
```

KLayout's DRC is clean and LVS matches (Netgen and KLayout) for every layout here. Magic's DRC
reports only `rpm.1` ("Width of RPM/URPM < 1.27um") on `opamp` and `opamp_buffer`, on the 0.35 µm
wide poly resistors; KLayout's SKY130 rules accept the same shapes.

The last command extracts the wiring capacitance (39 capacitors, 231 fF together, for `opamp`) and
runs the testbench twice, as drawn and with the layout. At tt the gain and phase curves of the two
runs lie on top of each other up to about 100 MHz, past the unity-gain frequency.

## Files

| Folder | Files |
| :--- | :--- |
| `char/` | `char_nfet_gmid`, `char_pfet_gmid` (gm/Id, gm·ro, Id/W), `char_nfet_output`, `char_pfet_output` (output curves), `char_passives` (RZ and CC) |
| `designs/` | `bias` (MB), `ota5t` (5T OTA buffer), `opamp` (two-stage op-amp, ports vin, vinn, vout, vbias), `opamp_buffer` (the same op-amp as a unity-gain buffer with CL, drawn like the reference); each with a `.lsym` symbol |
| `tb/` | `tb_bias`, `tb_ota5t_buffer`, `tb_ota5t_dc`, `tb_opamp_ac`, `tb_opamp_icmr`, `tb_opamp_swing`, `tb_opamp_cmrr`, `tb_opamp_psrr`, `tb_opamp_step`, `tb_opamp_dc`, `tb_opamp_buffer_step` |
| `layout/` | `bias`, `ota5t`, `opamp`, `opamp_buffer` (`.gds`) |
| `results/` | the plots in this file, made with `lunarschem-cli sim --plot`, and the schematic pictures |

## Running it

Open this folder in LunarSchem as a workspace (it reads `lunarschem.toml` and finds the SKY130
PDK through `$PDK_ROOT`). Open a testbench, for example `tb/tb_opamp_buffer_step.lsch`, and
press Run; the waveform viewer shows `vin` and `vout`, and descending into `X1` shows the
transistor-level circuit. The analyses and measurements are dot commands in each testbench's
SPICE block, so Run needs no other setup.

From a terminal, inside this folder:

```sh
lunarschem-cli check                                   # workspace settings
lunarschem-cli test                                    # the [testbenches.*] limits
lunarschem-cli sim tb/tb_opamp_ac.lsch --plot ac.png --signal 'v(vout)'
python3 ../scripts/verify.py two-stage-opamp --jobs 2  # the full specification, all corners
```

## Limitations

- The specification is checked on the schematic. With the wiring capacitance of the layout only
  the runs named under Layout were made, at tt, and wiring resistance is not included.
- No mismatch: there is no Monte Carlo run, so the offset in the table is the systematic part
  only; the random offset from device mismatch is not simulated.
- Ideal testbench elements: the supply VSUP, the 10 µA reference current IREF (so the bias
  current does not change with the corners), the input sources, the 2 pF load CL in the
  open-loop benches, and the loop-breaking 1 GH inductors, 1 F capacitors and 100 kΩ
  resistors. The drawn buffer (`opamp_buffer`) and the 5T OTA carry their load as SKY130 MIM
  capacitors instead.
- The PSRR test drives VDD with the reference current ideal, so it shows the amplifier's own
  supply rejection, not that of a complete bias circuit.
- The input common-mode range is 0.8 V to 1.1 V, narrower than the first target, for the
  reasons given under Specification.
