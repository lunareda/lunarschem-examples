# Low-dropout regulator: 1.8 V, 50 mA, SKY130

A linear regulator that makes a 1.8 V rail from a 2.2 V to 3.6 V input (a 3.3 V rail or a
single lithium cell) for loads up to 50 mA. A PMOS pass device sits between the input and the
output, and an error amplifier compares a fraction of the output with a 1.2 V reference (the
output of the bandgap example) and drives the pass device's gate. It is built from the 5 V
devices of SKY130 (`pfet_g5v0d10v5`, `nfet_g5v0d10v5`), because the input is above the 1.8 V
rating of the core transistors, and it is stable with a 1 µF output capacitor at every load
from 0 to 50 mA.

![LDO schematic](results/schematic.png)

In the LunarSchem desktop app, after pressing Run on `tb/tb_ldo_load_step.lsch` and descending into `X1`:

![tb/tb_ldo_load_step.lsch after Run in LunarSchem, with the circuit above and the waveform viewer below](results/lunarschem-window.png)

`designs/ldo.lsch`: the error amplifier `EA`, the pass device `MPASS`, the output divider `R1`,
`R2` and the output capacitor `COUT`. The load is part of each testbench.

## Target specification

The targets come from the application (a 1.8 V supply for digital and analog blocks, fed from a
3.3 V rail) and were fixed before the design started.

| Parameter | Target | Why |
| :--- | :---: | :--- |
| Input voltage | 2.2 V to 3.6 V | 3.3 V ± 10 %, and down to 400 mV of headroom (twice the dropout target) |
| Output voltage | 1.8 V ± 2 % | over load, input, process and temperature (1.764 V to 1.836 V) |
| Load current | 0 to 50 mA | the regulator must also be stable and accurate with no load |
| Dropout at 50 mA | ≤ 200 mV | keeps regulation down to VIN = 2.0 V |
| Load regulation | ≤ 0.5 mV/mA | 25 mV from 1 mA to 50 mA, inside the ± 2 % budget |
| Line regulation | ≤ 5 mV/V | 7 mV over the whole input range |
| Load step 1 mA to 50 mA in 1 µs, COUT = 1 µF | undershoot ≤ 100 mV, settled within 20 µs | digital load switching on |
| PSRR at 1 kHz, 50 mA | ≥ 40 dB | ripple on the input rail |
| Loop phase margin | ≥ 45° at 1 mA and at 50 mA | COUT = 1 µF with 10 mΩ to 50 mΩ ESR |
| Quiescent current, no load | ≤ 100 µA | standby consumption |

The checked specification is `specs.toml` (23 limits). Besides the targets above it also checks
the phase margin with no load, the DC loop gain, the ground current at full load, start-up and
the error amplifier on its own.

## How the design was done

### 1. Device characterization (`char/`)

All numbers at the tt corner, 27 °C, unless stated.

| Testbench | What it measures | Result |
| :--- | :--- | :--- |
| `char_pass_ron.lsch` | on-resistance of one pass-device unit, `pfet_g5v0d10v5` W = 20 µm, L = 0.5 µm, at \|Vds\| = 0.1 V | 1400 Ω at \|Vgs\| = 1.4 V, 952 Ω at 1.6 V, 736 Ω at 1.8 V, 607 Ω at 2.0 V (1239 Ω at 1.6 V in the ss corner at 125 °C) |
| `char_pass_idvd.lsch` | output curves of the same unit, \|Vgs\| = 1.4 V to 2.0 V | saturation from \|Vds\| ≈ 0.3 V to 0.5 V; at \|Vgs\| = 1.8 V the unit carries 0.65 mA at \|Vds\| = 1.5 V |
| `char_pass_cgate.lsch` | gate capacitance of the whole pass device (512 units) at a mid-load bias, from the corner frequency of a 10 kΩ gate resistor | 13.0 pF |
| `char_nfet_gmid.lsch` | gm/Id of `nfet_g5v0d10v5` 5 µm / 1 µm (input pair, mirrors), from two devices 1 mV apart | Vgs = 0.81 V at 1 µA; gm/Id = 18.2 /V at 1 µA, 15.2 /V at 3 µA, 10.0 /V at 10 µA |
| `char_pfet_gmid.lsch` | gm/Id of `pfet_g5v0d10v5` 5 µm / 1 µm (gate-driver input M6) | \|Vgs\| = 1.06 V at 1 µA; gm/Id = 15.5 /V at 1 µA, 11.2 /V at 3 µA, 6.3 /V at 10 µA |
| `char_res_divider.lsch` | the output divider (0.35 µm wide `res_xhigh_po`) from -40 °C to 125 °C | R1 (5 µm) = 29.2 kΩ, R2 (10.3 µm) = 59.4 kΩ: 2.00 kΩ per square plus about 0.6 kΩ for the two contacts; -1370 ppm/K; the ratio R2/(R1+R2) moves by only -760 ppm over 165 K |

The 5 V devices have high thresholds (about 0.8 V for the NMOS and 1.06 V for the PMOS at
1 µA), which shapes the whole design: at VIN = 2.2 V a PMOS input pair biased at the 1.2 V
reference would need 1.2 V + 1.06 V plus headroom for its tail source, more than the supply, so
the error amplifier uses an NMOS input pair.

![Pass-device output curves](results/char_pass_idvd.png)

![gm/Id of the NMOS](results/char_nfet_gmid.png)

### 2. Pass device

At dropout the pass device is a resistor. For 200 mV at 50 mA it needs R_on ≤ 4 Ω. The error
amplifier can pull the gate down to about 0.4 V, so at VIN = 2.0 V about 1.6 V of gate drive
is available: N ≥ R_unit / R_on = 952 Ω / 4 Ω = 238 units. The design uses N = 512 units
(W = 10.24 mm, L = 0.5 µm), twice that, for three reasons: the unit is 30 % more resistive in
the ss corner at 125 °C (1239 Ω), at VIN = 2.2 V the device must stay out of deep triode for
the PSRR target (the loop gain falls as the pass device leaves saturation), and the gate must
not be pulled all the way down. The cost is the 13 pF gate capacitance.

### 3. Compensation: the output pole dominates

With COUT = 1 µF and only 10 mΩ to 50 mΩ of ESR, the ESR zero is at 3 MHz to 16 MHz and does
not help. The output pole moves from below 1 Hz (no load) to about 5 kHz (50 mA), so it cannot be a
non-dominant pole; it has to be the dominant one, and every other pole, above all the one at
the large pass-device gate, must stay above the loop's unity-gain frequency at every load. For
a loop transconductance Gm (output voltage of the first stage to pass-device current) and the
divider ratio β = R2/(R1+R2) = 2/3:

    f_u ≈ β · A1 · Gm / (2π · COUT)

where A1 is the gain of the error amplifier's first stage. Gm grows with the load current, so
f_u grows from 1.7 kHz (no load) to 86 kHz (1 mA) and 2.3 MHz (50 mA).

The gate is therefore driven by a diode-connected PMOS, M9, that is a 1:N mirror master of
MPASS (N = 512, same unit). The gate node then has a low impedance 1/gm9 and its pole is
gm9/Cgate. In weak inversion gm9 = I_pass/(N · n · Vt) and Gm = I_pass/(n · Vt), so both the
gate pole and f_u are proportional to the load current, and their ratio does not depend on the
load:

    f_gate / f_u = COUT / (β · A1 · N · Cgate) = 1 µF / (0.667 · 60 · 512 · 13 pF) ≈ 3.8

which gives about 75° of phase margin at no load and at 1 mA (simulated 75.7° and 75.1°). At
50 mA the devices leave weak inversion and the first-stage output pole starts to count, and the
margin drops to 64° (worst corner 58°).

### 4. Error amplifier (`designs/ldo_ea.lsch`)

![Error amplifier](results/schematic_ea.png)

- **Bias**: a beta-multiplier current reference, MB1 to MB4 with RB (K = 4, RB = 4 µm of
  0.35 µm poly, 24 kΩ), so that the bias does not follow VIN. With a plain resistor from VIN
  the bias current doubled over the input range and the PSRR at 50 mA was about 7 dB lower. In weak
  inversion I = n · Vt · ln(K) / RB = 1.3 · 25.9 mV · 1.39 / 24 kΩ = 1.9 µA; the simulation
  gives 3.3 µA because the devices sit in moderate inversion. The current rises with
  temperature (proportional to absolute temperature, plus the resistor's negative temperature
  coefficient). A start-up circuit (MS2 weak pull-up, MS3 senses nb1, MS1 pulls nb2 down)
  removes the zero-current state; MS2 costs 0.6 µA.
- **First stage**: NMOS pair M1/M2 (2 × 5 µm / 1 µm each) with a 12.7 µA tail (M5, 4 × the
  bias), so each side carries 6.3 µA, 3.2 µA per 5 µm finger, where gm/Id ≈ 15 /V:
  gm1 ≈ 95 µS. The PMOS load M3/M4 (5 µm / 0.5 µm) is short on purpose: it keeps the first-stage
  gain near 35 dB (59 V/V measured) so that the high-impedance node n1 has its pole above the
  2.3 MHz unity-gain frequency at full load. A longer load gave more gain and 20° less phase
  margin at 50 mA. The feedback `fb` goes to M1, the side of the diode M3: a rising `fb` raises
  n1, turns M6 off and lets the gate rise, so the EA's + input is `fb` and its − input is
  `vref`, the polarity a PMOS pass device needs.
- **Gate driver**: M6 (PMOS, 2 × 5 µm / 1 µm) turns n1 into a current, the NMOS mirror M7/M8
  (1:12, L = 2 µm) sinks K = 12 times that from the gate, and M9 (20 µm / 0.5 µm, the mirror
  master of MPASS) closes the loop. At 50 mA (tt) M6 carries 7.5 µA and M9 91 µA, so the
  ground current at full load is 139 µA (0.28 % of the load). K sets how far down the driver
  can pull the gate at the lowest input: K = 8 left the PSRR at VIN = 2.2 V and 125 °C at
  40.5 dB, K = 12 gives 43 dB and still 58° of phase margin. A larger K also multiplies the
  leakage of M8 at 125 °C into pass-device current that the 20 µA divider has to absorb, so K
  is not made larger.

The amplifier on its own (`tb/tb_ldo_ea_ac.lsch`, loaded with the 13 pF gate capacitance) has
38 dB of gain and a 62 MHz unity-gain frequency; with its input 100 mV below the reference it
pulls the gate to 0.48 V (2.8 V of source-gate drive at VIN = 3.3 V, 1.86 V at VIN = 2.2 V and
125 °C).

### 5. Output divider

VOUT = Vref · (1 + R1/R2) with R1:R2 = 1:2. The divider carries 20 µA
(R1 + R2 = 88.6 kΩ). A first version used 10 µA; at 125 °C in the ff corner the leakage of the
gate driver, multiplied by the mirror ratios, then exceeded the divider current, and the output
rose 2.3 % above 1.8 V with no load. The resistors are 0.35 µm wide high-resistance poly,
R1 = 5 µm and R2 = 10.3 µm. With 0.6 kΩ of contact resistance per resistor the ratio is not
exactly the length ratio; R2 was set to 10.3 µm (instead of 10.2 µm) so that the spread of VOUT
over loads and corners (the error amplifier's offset raises VOUT at no load and at 125 °C) is
centred on 1.8 V.

### 6. Full circuit

Quiescent current at no load is 40 µA: divider 20 µA, bias reference 6.6 µA, tail 12.7 µA,
start-up pull-up 0.6 µA. The output stays between 1.782 V and 1.821 V (-1.0 % to +1.2 %) over
0 to 50 mA, 2.2 V to 3.6 V and all corners. The load step is the showcase testbench
`tb/tb_ldo_load_step.lsch` (1 mA to 50 mA in 100 ns at 10 µs, ten times faster than the 1 µs
target): the output dips 9.4 mV, recovers within a microsecond to its new value 8.4 mV lower
(the load regulation), and does not ring.

![Load step](results/load_step_vout.png)

![Loop gain at 50 mA](results/loop_gain_50ma.png)

The loop gain at 50 mA (`tb/tb_ldo_loop_50ma.lsch`): 52 dB at DC, the output pole near 5 kHz,
unity gain at 2.3 MHz with 64° of margin; the phase reaches -180° only near 11 MHz, about 20 dB
below unity gain.

![PSRR at 50 mA](results/psrr.png)

![Dropout at 50 mA](results/dropout.png)

![Load regulation](results/load_reg.png)

## Open and run it

In LunarSchem, open the folder `ldo-regulator` as a workspace (it has its own
`lunarschem.toml`), open `tb/tb_ldo_load_step.lsch` and press Run. The waveform viewer shows
`v(vout)` and the load current `i(vprobe)`; descend into `X1` to see the regulator. Every other
testbench runs the same way. From a shell, with `PDK_ROOT` pointing at the folder that holds
`sky130A`:

    cd ldo-regulator
    lunarschem-cli test                                # quick checks in lunarschem.toml
    python3 ../scripts/verify.py ldo-regulator --jobs 2   # the whole specification, 7 corners

| Testbench | Analysis | Checks |
| :--- | :--- | :--- |
| `tb/tb_ldo_load_step.lsch` | transient, 40 µs (showcase) | undershoot, settling |
| `tb/tb_ldo_load_reg.lsch` | slow load ramp 0, 1 mA, 50 mA | output range, load regulation, quiescent and ground current |
| `tb/tb_ldo_line_reg.lsch` | slow VIN ramp 2.2 V to 3.6 V at 50 mA | line regulation, output range |
| `tb/tb_ldo_dropout.lsch` | slow VIN ramp down at 50 mA | dropout |
| `tb/tb_ldo_psrr.lsch` | AC from VIN to VOUT at 50 mA | PSRR |
| `tb/tb_ldo_loop_0ma.lsch`, `_1ma`, `_50ma` | AC, loop broken at the EA's + input | loop gain, unity-gain frequency, phase margin |
| `tb/tb_ldo_startup.lsch` | VIN ramp from 0 V in 100 µs | start-up time and overshoot |
| `tb/tb_ldo_ea_dc.lsch`, `tb/tb_ldo_ea_ac.lsch` | error amplifier alone | gate-drive range, gain, unity-gain frequency |

## Verification summary

Every limit at the seven corners of `lunarschem.toml` (tt, ss and ff at -40 °C and 125 °C, sf,
fs; VIN = 3.3 V, 2.2 V at the ss corners and 3.6 V at the ff corners). The table is copied from
[results.md](results.md), which `scripts/verify.py` writes with the value at every corner.

| Specification | Limit | Typical (tt) | Worst case over corners | Result |
| :--- | :---: | :---: | :---: | :---: |
| Output voltage, highest, load 0 to 50 mA | ≤ 1.836 V | 1.801 V | 1.795 to 1.821 V | pass |
| Output voltage, lowest, load 0 to 50 mA | ≥ 1.764 V | 1.786 V | 1.783 to 1.788 V | pass |
| Load regulation, 1 mA to 50 mA | ≤ 0.5 mV/mA | 0.173 mV/mA | 0.126 to 0.339 mV/mA | pass |
| Line regulation, VIN 2.2 V to 3.6 V, 50 mA | ≤ 5 mV/V | 1.97 mV/V | 1.65 to 2.74 mV/V | pass |
| Output voltage, lowest, VIN 2.2 V to 3.6 V, 50 mA | ≥ 1.764 V | 1.783 V | 1.782 to 1.786 V | pass |
| Dropout voltage at 50 mA | ≤ 200 mV | 95.1 mV | 69.3 to 130.6 mV | pass |
| Quiescent current, no load | ≤ 100 µA | 40.2 µA | 29.4 to 57.5 µA | pass |
| Ground current at 50 mA | ≤ 500 µA | 138.9 µA | 123.1 to 190.8 µA | pass |
| PSRR at 1 kHz, 50 mA | ≥ 40 dB | 58.2 dB | 43.1 to 60.4 dB | pass |
| PSRR at 100 kHz, 50 mA | ≥ 30 dB | 58.2 dB | 43.1 to 60.4 dB | pass |
| Load step 1 mA to 50 mA in 100 ns: undershoot | ≤ 100 mV | 9.35 mV | 7.16 to 16.6 mV | pass |
| Load step: deviation from final value, 21 µs to 30 µs after the step | ≤ 1 mV | < 0.001 mV | < 0.001 mV | pass |
| Loop phase margin, no load | ≥ 45° | 75.7° | 68.7° to 84.3° | pass |
| Loop phase margin, 1 mA | ≥ 45° | 75.1° | 70.5° to 83.0° | pass |
| Loop phase margin, 50 mA | ≥ 45° | 64.3° | 57.6° to 78.2° | pass |
| Loop gain at DC, 50 mA | ≥ 40 dB | 52.1 dB | 41.0 to 54.6 dB | pass |
| Loop unity-gain frequency, 50 mA | ≥ 0.5 MHz | 2.31 MHz | 1.04 to 3.09 MHz | pass |
| Start-up time to 98 % of 1.8 V (VIN ramp 0 V to supply in 100 µs) | ≤ 150 µs | 56.8 µs | 51.3 to 84.9 µs | pass |
| Start-up overshoot: peak output voltage | ≤ 1.836 V | 1.79 V | 1.79 to 1.80 V | pass |
| Error amplifier gain at 10 Hz (13 pF gate load) | ≥ 30 dB | 37.9 dB | 33.9 to 38.8 dB | pass |
| Error amplifier unity-gain frequency (13 pF gate load) | ≥ 10 MHz | 62.2 MHz | 37.6 to 76.1 MHz | pass |
| Error amplifier gate drive, largest source-gate voltage | ≥ 1.6 V | 2.82 V | 1.86 to 3.15 V | pass |
| Error amplifier gate drive, smallest source-gate voltage | ≤ 0.9 V | 0.458 V | 0.188 to 0.743 V | pass |

The weakest points are the PSRR and the DC loop gain at VIN = 2.2 V and 125 °C (43 dB and
41 dB): with 400 mV of headroom the pass device is close to triode there. At 3.3 V and 3.6 V the
PSRR is at least 55.8 dB in every corner.

## Layout

`layout/` holds the error amplifier `ldo_ea` and the regulator `ldo`, drawn in the SKY130
(`sky130A`) layers. The 1 µF output capacitor COUT is an external part, so it is not drawn, and
`lvs_ignore=open` on it in `designs/ldo.lsch` leaves it out of LVS.

From a terminal, in this folder:

```sh
lunarschem-cli drc layout/ldo.gds --pdk sky130A --tool magic
lunarschem-cli drc layout/ldo.gds --pdk sky130A --tool klayout --timeout 3600
lunarschem-cli lvs layout/ldo.gds designs/ldo.lsch --pdk sky130A
lunarschem-cli pex layout/ldo.gds --pdk sky130A -o ldo_extracted.spice
```

KLayout's DRC is clean and LVS matches (Netgen and KLayout) for every layout here. Magic's DRC
reports only `rpm.1` ("Width of RPM/URPM < 1.27um") on both, on the 0.35 µm wide poly resistors;
KLayout's SKY130 rules accept the same shapes.

KLayout's DRC of `ldo` takes about 40 minutes because of the large pass device, longer than the
default limit of 10 minutes, hence `--timeout`.

The extracted `ldo` (90 capacitors, 5.4 pF together) has no output capacitor, and without one the
regulator oscillates. To simulate it with `--testbench`, first add `CEXT vout 0 1u` to the code
block of a copy of the testbench. With it, `tb/tb_ldo_startup.lsch` starts up and settles at the
same output voltage as the schematic at tt.

## Ideal elements and limitations

- Ideal testbench elements: the input source VIN, the 1.2 V reference VREF (in a real chip it
  is the bandgap example's output, with its own noise and output impedance), the loads (current
  sources and resistors), the 0 V probe VPROBE, the loop-break inductor, capacitor and
  sign-inverting source of the loop-gain testbenches, the slow servo and the 13 pF load of the
  amplifier's AC testbench.
- COUT (1 µF) is drawn in `designs/ldo.lsch`, as in the reference drawing, but it is an
  off-chip part and an ideal capacitor. The closed-loop testbenches use it without ESR (the worst
  case for stability); the loop-gain testbenches use 10 mΩ, the low end of the 10 mΩ to 50 mΩ
  range. Its zero (16 MHz at 10 mΩ, 3.2 MHz at 50 mΩ) lies above the loop's unity-gain
  frequency, so more ESR only adds phase margin.
- The loop-gain testbenches cannot break the loop inside the `X1` instance, so they draw the
  regulator again from the same parts (EA, MPASS 512 × 20 µm / 0.5 µm, R1 5 µm, R2 10.3 µm).
  These sizes must be kept equal to `designs/ldo.lsch` when the design changes.
- The specification is checked on the schematic; with the layout only the start-up run was made,
  at tt. No Monte Carlo mismatch: input-pair mismatch adds offset to VOUT (VOUT moves by 1.5 times
  the input offset); the ± 2 % window has at least 15 mV of margin left for it. The amplifier and
  pass device are not checked for safe-operating-area or ESD.
- In dropout the gate driver saturates and the ground current rises to about 0.4 mA at 50 mA
  (tt); a current limit and thermal shutdown are not part of this design.
- The poly-resistor model has a voltage coefficient that lets the simulator find false operating
  points (hundreds of volts on the divider) from a poor starting guess. The testbenches therefore
  start from `.nodeset` values, use resistive loads where an analysis starts at full load, and
  measure load, line and dropout behaviour with slow transient ramps instead of DC sweeps.
- Characterization benches run at the tt corner only; the per-corner numbers in this README come
  from running them at other corners by hand.

## Files

    lunarschem.toml        workspace: PDK, symbol search path, corners, quick testbench checks
    specs.toml             the specification (23 limits)
    char/                  characterization: pass-device on-resistance, output curves and gate
                           capacitance; gm/Id of the NMOS and PMOS; the poly divider over temperature
    designs/ldo.lsch       the regulator (EA, MPASS, R1, R2, COUT) and its symbol ldo.lsym
    designs/ldo_ea.lsch    the error amplifier and its symbol ldo_ea.lsym
    layout/                ldo.gds and ldo_ea.gds
    tb/                    testbenches (table above)
    results/               plots made with LunarSchem
    results.md, results.json   written by scripts/verify.py
