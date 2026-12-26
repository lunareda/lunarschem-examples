# Synchronous buck converter, 5 V to 1.8 V at 1 A (SKY130)

A closed-loop, voltage-mode synchronous step-down converter in the SkyWater SKY130 process. A
60 mm PMOS high-side switch and a 40 mm NMOS low-side switch (5 V devices) drive an off-chip
2.2 µH inductor and 47 µF capacitor at 1 MHz. The PWM controller is built from transistors: an
error amplifier with on-chip type III compensation (poly resistors and MIM capacitors), a PWM
comparator, a break-before-make dead-time generator that senses the gates, and tapered gate
drivers. The reference voltage and the 1 MHz ramp are ideal testbench sources.

![Buck converter: power stage, output filter, divider and PWM controller](results/schematic.png)

In the LunarSchem desktop app, after pressing Run on `tb/tb_buck_steady.lsch` and descending into `X1`:

![tb/tb_buck_steady.lsch after Run in LunarSchem, with the circuit above and the waveform viewer below](results/lunarschem-window.png)

The PWM controller (`designs/pwm_controller.lsch`) one level down:

![PWM controller: error amplifier, PWM comparator, dead-time generator and gate drivers](results/controller.png)

## Target specification

The converter supplies a 1.8 V rail from a 5 V input. All numbers are checked at every corner
in `lunarschem.toml`: tt, ss and ff at −40 °C and 125 °C, sf and fs at 27 °C; `supply` is the
input voltage, 5.0 V nominal, 4.5 V at the ss corners and 5.5 V at the ff corners (a 5 V rail
± 10 %).

| Parameter | Target | Reason |
| :--- | :--- | :--- |
| Input voltage | 4.5 V to 5.5 V | 5 V rail ± 10 % |
| Output voltage | 1.8 V ± 3 % (1.746 V to 1.854 V) at 0.1 A, 0.5 A and 1 A | 1.8 V logic supply |
| Load current | 0.1 A to 1.0 A, continuous conduction | the synchronous switch keeps the inductor current continuous at every load |
| Switching frequency | 1 MHz | small inductor and capacitor, above the audio band |
| Output ripple | ≤ 18 mV peak to peak (1 %) at 1 A | |
| Efficiency at 0.5 A | ≥ 88 % at every corner | tightened from 80 % at tt once the loss budget below showed the margin |
| Load step 0.25 A → 0.75 A in 0.5 µs | undershoot ≤ 3 %; within 1 % of 1.8 V 20 µs after the step | tightened from 5 % and 50 µs |
| Start-up (100 µs soft-start ramp of the reference) | overshoot ≤ 3 %, final value ± 3 % | |
| Loop | crossover 30 kHz to 120 kHz, phase margin ≥ 45° at 0.1 A and 1 A, gain margin ≥ 10 dB | |
| Dead time, both edges | 3 ns to 30 ns at 1 A | > 0: no shoot-through; ≤ 30 ns: body-diode loss (0.7 V × I × 2 × 30 ns × 1 MHz) below 2.5 % of the output power |
| Low-side gate bounce when the switch node rises | ≤ 0.6 V | below the low-side threshold, 0.68 V at ss and 125 °C |
| Switch on-resistance at 125 °C | MP ≤ 130 mΩ, MN ≤ 90 mΩ | conduction-loss budget at 1 A |

## Design

### Architecture and off-chip parts

Voltage-mode control with a trailing-edge PWM: the ramp rises from 0.5 V to
0.5 V + VIN/5 in 980 ns and falls in 20 ns; while the ramp is below the error-amplifier output
`vc`, the high-side switch MP is on. Making the ramp amplitude proportional to the input voltage
(input-voltage feed-forward) keeps the modulator gain VIN/Vramp = 5 at every input voltage, so
the loop gain does not move with VIN. The reference is 0.6 V and the divider R1/R2 (1 MΩ and
0.5 MΩ, xhigh poly) sets VOUT = 0.6 V × (1 + R1/R2) = 1.8 V.

Everything is in the 5 V domain (`g5v0d10v5` devices, L ≥ 0.5 µm) and runs from `vin`: the
switches, the drivers, the logic and the analog blocks. The analog inputs sit at 0 V to 1.6 V
(reference, feedback node, ramp and `vc`), which PMOS input pairs handle from a 4.5 V supply, and
a single domain needs no level shifter. The 5 V inverters are fast enough for 1 MHz (0.2 ns to
0.4 ns per fan-out-of-8 stage, below).

Inductor and capacitor at 5 V in, 1.8 V out (duty cycle D = 0.36), 1 MHz:

- ripple current ΔI = (VIN − VOUT)·D / (L·f) = 3.2 V × 0.36 / (2.2 µH × 1 MHz) = 0.52 A peak to
  peak (0.55 A at 5.5 V); the valley stays positive above 0.27 A, and below that the
  synchronous switch carries the negative part (forced continuous conduction);
- output ripple ≈ ΔI/(8·f·C) + ΔI·ESR = 1.5 mV + 2.8 mV ≈ 4 mV at 5.5 V with 47 µF and 5 mΩ,
  well below the 18 mV limit;
- LC resonance f0 = 1/(2π√(LC)) = 15.6 kHz; ESR zero 1/(2π·ESR·C) = 680 kHz.

The inductor (`designs/inductor.lsch`: 2.2 µH with 30 mΩ winding resistance) and the capacitor
(`designs/capacitor.lsch`: 47 µF with 5 mΩ ESR) are drawn with their own symbols so the top
schematic matches the reference drawing. They and `RLOAD` are ideal elements.

### 1. Device characterization (`char/`)

| Bench | What it measures | Result (tt, 27 °C unless noted) |
| :--- | :--- | :--- |
| `char_ron.lsch` | on-resistance at full gate drive (\|Vgs\| = VIN), Vds = 0.1 V, −40 °C to 125 °C, for a 20 µm unit and for the full switches | NMOS 1690 Ω·µm (2256 at 125 °C), PMOS 4685 Ω·µm (5921 at 125 °C); MN 42 mΩ / 56 mΩ, MP 78 mΩ / 99 mΩ at 27 / 125 °C; worst case (ss, 4.5 V, 125 °C) MN 80 mΩ, MP 120 mΩ |
| `char_gate_charge.lsch` | gate charge from 0 V to full drive at a load current of one 20 µm unit at 0.5 A | NMOS 9.8 fC/µm, PMOS 8.4 fC/µm |
| `char_inverter_delay.lsch` | 5 V inverter (Wp = 2 Wn, L = 0.5 µm) driving 8 times its size | 0.22 ns / 0.25 ns (fall / rise); 0.34 ns / 0.39 ns at ss, 125 °C |
| `char_mos_analog.lsch` | threshold (Id = 100 nA·W/L) and gm/Id at 5 µA for the amplifier devices | Vth: NMOS 0.78 V, PMOS 1.02 V (0.68 V / 0.89 V at ss, 125 °C); gm/Id: NMOS 1.5/2 at 5 µA 4.9 V⁻¹, PMOS 4 × 5/1 at 5 µA 14.4 V⁻¹ |
| `char_poly_resistor.lsch` | xhigh poly, W = 0.35 µm, 100 squares, −40 °C to 125 °C | 2004 Ω/square, −1380 ppm/K |
| `char_mim_cap.lsch` | MIM capacitor 25 µm × 25 µm at 1 MHz | 1.27 pF, 2.03 fF/µm² |

The PMOS needs 2.8 times the width of the NMOS for the same on-resistance.

### 2. Power switches

At 0.5 A the RMS current is I²rms = I² + ΔI²/12 = 0.273 A². For each switch the loss is a
conduction part that falls with width and a gate-drive part that grows with it:

P(W) = I²rms · D · (Ron·W)/W + Qg/W · W · VIN · f · 1.2

(the factor 1.2 is the charge of the tapered driver stages). With the numbers above the
minimum, W = √(I²rms·D·Ron·W / (1.2·Qg/W·VIN·f)), is at 96 mm for the PMOS (D = 0.36) and
71 mm for the NMOS (1 − D = 0.64). That model leaves out the body-diode conduction in the dead
time and the switch-node capacitance, which also grow with width, so the widths were chosen with
the full converter (`tb_efficiency.lsch`, 0.5 A, tt, with `mult` of MP and MN changed in
`designs/buck.lsch`):

| MP width | MN width | Loss at 0.5 A | Efficiency |
| :---: | :---: | :---: | :---: |
| 40 mm | 20 mm | 47.4 mW | 95.0 % |
| 40 mm | 40 mm | 40.8 mW | 95.7 % |
| 60 mm | 20 mm | 44.4 mW | 95.3 % |
| **60 mm** | **40 mm** | **38.0 mW** | **95.9 %** |
| 60 mm | 60 mm | 36.3 mW | 96.1 % |
| 80 mm | 40 mm | 37.2 mW | 96.0 % |

The loss curve is flat past 60 mm / 40 mm: 50 % more area saves less than 2 mW. MP is
3000 × 20 µm (Ron 78 mΩ) and MN 2000 × 20 µm (42 mΩ). Their gate charges are 0.50 nC and
0.39 nC, so driving both gates costs 0.9 nC × 5 V × 1 MHz = 4.5 mW. The loss budget at 0.5 A,
tt: MP conduction 7.7 mW, MN conduction 7.3 mW, inductor winding 8.2 mW, gate drive 4.5 mW,
body diodes in the two dead times about 9 mW; the rest is switching and controller bias,
matching the 38 mW above.

### 3. Gate drivers (`gate_driver_hs.lsch`, `gate_driver_ls.lsch`)

Four inverters each, each stage 5 to 8 times wider than the one before (a fan-out-of-8 stage
takes 0.2 ns to 0.4 ns, so the chain adds about 1 ns); the last stage drives a gate 12 to 14
times its own width. The last stages are sized for the gate charge: the high-side driver ends
in a 3.6 mm PMOS (turns MP off, fast) and a 0.6 mm NMOS (turns MP on, deliberately slower), the
low-side driver in a 1.6 mm PMOS and a 1.6 mm NMOS. The slower high-side turn-on limits the
switch-node slew rate; the strong low-side pull-down holds MN's gate down while the switch node
rises: the switch-node edge couples through MN's gate-drain capacitance into MN's gate. With a
1.8 mm NMOS in the high-side driver and 0.8 mm in the low-side driver, that bounce reached
0.73 V at tt; 0.6 mm in the high-side driver brought it to 0.50 V at tt but still 0.77 V at the
fs corner, above the threshold. The sizes above keep it below 0.47 V at every corner
(`tb_deadtime.lsch`, `ls_bounce`).

### 4. Dead-time generator (`deadtime.lsch`)

Break-before-make with gate sensing. A switch may turn on only after the other switch's gate
has been seen off:

- `hs_in = NAND(pwm, ls_off_delayed)`: MP turns on when `pwm` is high and MN's gate is low;
- `ls_in = NOR(pwm, hs_on_delayed)`: MN turns on when `pwm` is low and MP's gate is high.

The sense inverters are skewed so that "off" means well below threshold: MSLN (3/0.5) against
MSLP (0.42/4) switches at 0.90 V on MN's gate, MSHP (5/0.5) against MSHN (0.42/4) at
VIN − 1.24 V on MP's gate (tt, 5 V). Each sense output passes an RC delay, RD = 90 kΩ (xhigh poly,
15.75 µm) and CD = 0.11 pF (MIM 7 × 7 µm), τ = 9.8 ns, which adds about 0.7 τ ≈ 7 ns to each
dead time on top of the sensing and the driver delay. Without the RC the dead time was below
1 ns. Turning a switch off does not wait for anything: `pwm` reaches the NAND and the NOR
directly. Result at 1 A (a MOSFET counts as off below |Vgs| = 0.5 V): 11 ns and 16 ns at tt,
10 ns to 26 ns over all corners.

### 5. PWM comparator (`pwm_comparator.lsch`)

PMOS input pair (2 × 5/0.5 µm each, inputs 0.5 V to 1.6 V) with an NMOS mirror load, a
common-source gain stage and two inverters. A poly resistor (65 µm, 371 kΩ) sets the bias,
about 10 µA, mirrored twice into the 20 µA tail and the 20 µA second stage. Delay from the
ramp crossing `vc` to the output edge, with the 1 V/µs ramp: 4 ns to 8 ns, against a 30 ns
limit; the residual offset makes one corner switch 0.2 ns before the crossing. At 1 MHz a
delay of a few ns is a duty-cycle offset that the integrator removes.

### 6. Error amplifier (`error_amp.lsch`)

Two-stage Miller amplifier: PMOS input pair M1/M2 (4 × 5/1 µm each) for the 0.6 V input
common-mode level, NMOS mirror M3/M4 (1.5/2), NMOS gain stage M6 (4 × 1.5/2) with a PMOS current
source M7. The bias RB = 743 kΩ (130 µm of xhigh poly) gives about 5 µA in MB; the tail M5 is
2 × MB (10 µA) and M7 is 4 × MB (20 µA). M6 is 4 times M4 so that, with M7 carrying twice the
tail, the gate of M6 sits at the mirror voltage (no systematic offset).

- gm1 = gm/Id · Id = 14.4 V⁻¹ × 5 µA = 72 µS;
- CC = 30 × 30 µm MIM = 1.85 pF gives GBW ≈ gm1/(2π·CC) = 6.2 MHz (simulated 8.3 MHz at tt,
  4.1 MHz worst case), more than ten times the 0.5 MHz highest pole of the compensator;
- RZ = 40 kΩ in series with CC moves the right-half-plane zero to the left half plane.

Simulated with a 5 pF load: 58.5 dB DC gain (53 dB worst case), phase margin 87° (77° worst
case).

### 7. Type III compensation (`compensator.lsch`)

The network sits around the error amplifier: R1 (the upper divider resistor, in the top
schematic) and R3 + C3 from `vout` to the inverting input `fb`, R4 + C1 and C2 from `vc` back to
`fb`. The compensator's transfer function is

Gc(s) = (1 + s·R4·C1)(1 + s·(R1 + R3)·C3) / [ s·R1·(C1 + C2) · (1 + s·R4·C1C2/(C1 + C2)) · (1 + s·R3·C3) ]

Placement, for a crossover near fsw/15:

| Element | Value | Corner frequency |
| :--- | :--- | :--- |
| R4, C1 (R4 139 µm poly, C1 20 × 25 × 25 µm MIM) | 794 kΩ, 25.3 pF | zero fz1 = 1/(2π·R4·C1) = 7.9 kHz, half of f0 |
| R1 + R3, C3 (C3 8 × 25 × 25 µm MIM) | 1.05 MΩ, 10.1 pF | zero fz2 = 1/(2π·(R1+R3)·C3) = 15 kHz, at f0 |
| R3, C3 (R3 9.3 µm poly) | 53 kΩ, 10.1 pF | pole fp1 = 1/(2π·R3·C3) = 300 kHz |
| R4, C2 (C2 14 × 14 µm MIM) | 794 kΩ, 0.41 pF | pole fp2 = 1/(2π·R4·C2) = 490 kHz, fsw/2 |

Above f0 the power stage with its modulator falls as 5·(f0/f)², and between fz2 and fp1 the
compensator rises as 2π·f·R4·C3, so the crossover is at
fc ≈ 5·f0²·2π·R4·C3 = 5 × (15.6 kHz)² × 2π × 794 kΩ × 10.1 pF ≈ 61 kHz.

The loop gain is measured in `tb_loop_gain.lsch` (1 A) and `tb_loop_gain_light.lsch` (0.1 A):
the transistor-level compensator and the poly divider drive an averaged model of the PWM and the
power stage (a behavioral source V = 5·(vc − 0.5 V) for the modulator with the feed-forward
ramp, 55 mΩ average switch resistance, the inductor and capacitor models and the load). The loop
is opened for AC with a 1 kH inductor that keeps it closed at DC, and a 1 F capacitor injects the
test signal, so T = −v(vout)/v(vs) with v(vs) = 1. At tt: crossover 68.6 kHz, phase margin 61°
at 1 A and 59° at 0.1 A, gain margin 22 dB. The averaged model is valid well below fsw/2
(sampling effects add about 360°·fc·Tdelay, under 1° for the 5 ns comparator delay). The
load-step response below agrees: a single dip and a recovery without ringing.

![Loop gain at 1 A, tt: magnitude and phase of −T](results/loop_gain.png)

### 8. Full circuit

`designs/buck.lsch` connects MP, MN, L1, COUT, RLOAD, R1, R2 and the controller exactly as in
the reference drawing. The closed-loop benches start near steady state: `.ic` holds `vout` at
1.8 V, the gates off and `vc` at its steady value while the operating point is computed, and
sets the switch node 30 mΩ × (valley current) above `vout`, which starts the inductor at the
valley of its ripple. The output starts within a few mV of its final value instead of going
through a 140 µs start-up.

Steady state at 1 A (`tb_buck_steady.lsch`, the bench for the screenshot; it simulates 16 µs and
keeps the last 6 µs): switch node, inductor current and output.

![Steady state at 1 A: sw, inductor current, vout](results/steady_state.png)

Load step 0.25 A → 0.75 A at 40 µs (`tb_load_step.lsch`): the output dips 25 mV (1.4 %), as
ΔI/(2π·fc·C) = 0.5 A / (2π × 68.6 kHz × 47 µF) = 25 mV predicts, and is back within 0.5 % of
1.8 V 20 µs after the step (1.5 % undershoot and 1.790 V after 20 µs in the worst corner).

![Load step: vout](results/load_step.png)

Start-up with the reference ramped from 0 to 0.6 V in 100 µs (`tb_startup.lsch`); the
compensation capacitors start discharged. The output starts rising once `vc` reaches the ramp
valley (about 18 µs), tracks the reference and settles with less than 0.5 % overshoot; the
inductor peaks at 2.1 A while it charges the output capacitor.

![Start-up: vout, inductor current and reference](results/startup.png)

## Open and run it in LunarSchem

1. Install the SKY130 PDK (`sky130A`, open_pdks) and point `PDK_ROOT` at the folder that
   holds it.
2. Open the `buck-converter` folder as a workspace (File > Open Workspace). The workspace file
   `lunarschem.toml` sets the PDK, the library path `designs` and the corners.
3. Open `tb/tb_buck_steady.lsch` and press Run. The waveform panel shows `v(x1.sw)`,
   `i(l.x1.xl1.l1)` (the inductor current) and `v(vout)`. Descend into `X1` to see the
   converter. The run takes about 20 s.
4. The other benches work the same way; the measured values (`.meas`) appear in the
   simulation log.

From the command line, in this folder:

```sh
lunarschem-cli check                                   # workspace settings
lunarschem-cli test                                    # quick signal limits at tt (about 1 minute)
python3 ../scripts/verify.py buck-converter --jobs 2   # every spec at every corner
```

The full verification runs 75 simulations (10 benches at 7 corners, one bench at 5); the
closed-loop transients take 15 s to 90 s each, so it needs about 15 minutes with two jobs on an
otherwise idle 4-core machine.

## Verification

Summary of `python3 ../scripts/verify.py buck-converter` (all checks pass):

| Specification | Limit | Typical (tt) | Worst case over corners | Result |
| :--- | :---: | :---: | :---: | :---: |
| Output voltage at 1.0 A | 1.75 to 1.85 V | 1.8 V | 1.79 to 1.8 V | pass |
| Output ripple at 1.0 A (peak to peak) | ≤ 18 mV | 2.94 mV | 2.62 to 3.44 mV | pass |
| Output voltage at 0.5 A | 1.75 to 1.85 V | 1.8 V | 1.79 to 1.8 V | pass |
| Output voltage at 0.1 A | 1.75 to 1.85 V | 1.8 V | 1.8 to 1.8 V | pass |
| Efficiency at 0.5 A | ≥ 88 % | 95.9 % | 94.7 to 96.5 % | pass |
| Load step 0.25 to 0.75 A: undershoot | ≤ 3 % | 1.39 % | 1.2 to 1.52 % | pass |
| Load step: output 20 us after the step | 1.78 to 1.82 V | 1.79 V | 1.79 to 1.79 V | pass |
| Start-up: final output voltage | 1.75 to 1.85 V | 1.8 V | 1.8 to 1.8 V | pass |
| Start-up: overshoot | ≤ 3 % | 0.102 % | 0.0805 to 0.452 % | pass |
| Loop crossover frequency at 1.0 A | 30 to 120 kHz | 68.6 kHz | 62.4 to 74.6 kHz | pass |
| Phase margin at 1.0 A | ≥ 45 deg | 60.6 deg | 58.4 to 61 deg | pass |
| Gain margin at 1.0 A | ≥ 10 dB | 22.3 dB | 19.2 to 25.5 dB | pass |
| Phase margin at 0.1 A | ≥ 45 deg | 59.1 deg | 57 to 59.4 deg | pass |
| Error amplifier DC gain | ≥ 50 dB | 58.5 dB | 53 to 62.3 dB | pass |
| Error amplifier unity-gain bandwidth | ≥ 3 MHz | 8.3 MHz | 4.14 to 16.1 MHz | pass |
| Error amplifier phase margin (5 pF load) | ≥ 60 deg | 87 deg | 76.5 to 88.5 deg | pass |
| PWM comparator delay, ramp crossing to HS off | ≤ 30 ns | 4.39 ns | -0.171 to 7.55 ns | pass |
| PWM comparator delay, ramp reset to HS on | ≤ 30 ns | 4.96 ns | 4.05 to 6.15 ns | pass |
| Dead time, HS off to LS on (1 A) | 3 to 30 ns | 11.5 ns | 10.3 to 14.9 ns | pass |
| Dead time, LS off to HS on (1 A) | 3 to 30 ns | 15.7 ns | 11.6 to 26.3 ns | pass |
| Low-side gate bounce when sw rises | ≤ 0.6 V | 0.277 V | 0.159 to 0.464 V | pass |
| High-side switch MP on-resistance at 125 degC | ≤ 130 mOhm | 98.7 mOhm | 82.8 to 120.4 mOhm | pass |
| Low-side switch MN on-resistance at 125 degC | ≤ 90 mOhm | 56.4 mOhm | 40.9 to 80.1 mOhm | pass |

Each value is a `.meas` result simulated with ngspice from LunarSchem's netlist; every corner is
listed in [results.md](results.md).

## Layout

`layout/` holds the blocks of the controller, drawn in the SKY130 (`sky130A`) layers:
`gate_driver_hs`, `gate_driver_ls`, `deadtime`, `pwm_comparator`, `error_amp`, `compensator`,
`nand2_hv` and `nor2_hv`. The assembled chip (`pwm_controller` and `buck` with its power switches)
is not drawn, and the inductor and output capacitor are off-chip parts.

From a terminal, in this folder:

```sh
lunarschem-cli drc layout/pwm_comparator.gds --pdk sky130A
lunarschem-cli lvs layout/pwm_comparator.gds designs/pwm_comparator.lsch --pdk sky130A
lunarschem-cli pex layout/pwm_comparator.gds --pdk sky130A --testbench tb/tb_comparator.lsch --plot post.png
```

KLayout's DRC is clean and LVS matches (Netgen and KLayout) for every layout here. Magic's DRC
reports only `rpm.1` ("Width of RPM/URPM < 1.27um") on `deadtime`, `pwm_comparator`, `error_amp`
and `compensator`, on the 0.35 µm wide poly resistors; KLayout's SKY130 rules accept the same
shapes.

The last command extracts the wiring capacitance (55 capacitors, 112 fF together, for
`pwm_comparator`) and runs the testbench twice, as drawn and with the layout. At tt the comparator
switches off about 10 ns to 20 ns later with the layout.

## Files

| Folder | Files |
| :--- | :--- |
| `designs/` | `buck` (top, as in the reference drawing), `pwm_controller`, `compensator`, `error_amp`, `pwm_comparator`, `deadtime`, `nand2_hv`, `nor2_hv`, `gate_driver_hs`, `gate_driver_ls`, and the off-chip `inductor` and `capacitor` models; each a `.lsch` with its `.lsym` |
| `char/` | `char_ron`, `char_gate_charge`, `char_inverter_delay`, `char_mos_analog`, `char_poly_resistor`, `char_mim_cap` |
| `tb/` | `tb_error_amp_ac`, `tb_comparator`, `tb_deadtime` (dead-time generator, drivers and switches with a 1 A load current), `tb_power_stage_ol` (open-loop power stage at fixed duty), `tb_loop_gain`, `tb_loop_gain_light`, `tb_buck_steady`, `tb_efficiency`, `tb_light_load`, `tb_load_step`, `tb_startup` |
| `layout/` | the eight blocks named under Layout (`.gds`) |
| `results/` | plots made with `lunarschem-cli sim --plot` and the schematic renderings |

## Limitations

- Ideal elements: the input supply, the 0.6 V reference (a bandgap is a separate example), the
  1 MHz ramp with its input-voltage feed-forward (an oscillator is not part of this design),
  the inductor, the output capacitor, the load and the load-step current source. The loop-gain
  benches use an averaged model of the modulator and power stage (behavioral source, ideal
  resistor), and the dead-time bench replaces the inductor by a 1 A current source.
- Only blocks have a layout, and the specification is checked on the schematic: no parasitic
  resistance, capacitance or inductance of the wiring, the package or the board. Without loop
  inductance the switch-node edges are far faster (0.1 ns to 0.4 ns) than in silicon, and there is
  no ringing on the switch node or the gates.
- No Monte Carlo mismatch. The SKY130 process corners used here move the MOSFETs only; the poly
  resistors and MIM capacitors keep their typical values at every corner, so the compensation
  time constants and the dead-time RC are not varied by these runs. A separate run of
  `tb_loop_gain.lsch` at tt with every poly resistor 20 % longer or shorter and every MIM
  capacitor 10 % wider or narrower moved the crossover to 54 kHz to 85 kHz and the phase margin
  to 52° to 61° (gain margin at least 15.7 dB).
- No reverse recovery of the body diodes in the models, so the turn-on loss of the high-side
  switch is underestimated.
- No current limit, under-voltage lockout, soft-start circuit (the start-up bench ramps the
  ideal reference) or light-load pulse skipping: the converter always runs in forced continuous
  conduction.
- The closed-loop benches start from initial conditions near steady state, with the control
  voltage of the tt corner. Where the steady control voltage differs most, at ss and 125 °C
  (0.913 V against 0.893 V), the output is still settling in the measured window: 1.786 V at 1 A
  in `tb_buck_steady.lsch` against 1.799 V after 100 µs. The accuracy figures above are
  therefore slightly pessimistic at that corner.
