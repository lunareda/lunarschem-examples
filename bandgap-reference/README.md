# Bandgap voltage reference (SKY130)

A 1.18 V bandgap voltage reference for a 1.8 V supply in the SkyWater SKY130 process. Three
matched PMOS currents feed a 1× PNP, an 8× PNP with a resistor, and a 1× PNP with a resistor; an
error amplifier forces the first two emitter nodes to the same voltage, which makes the current
proportional to absolute temperature (PTAT), and the third branch adds that PTAT voltage to a
base-emitter voltage. A resistor and two NMOS transistors start the circuit from its zero-current
state.

![Bandgap schematic](results/schematic.png)

In the FerroSchem desktop app, after pressing Run on `tb/tb_bandgap_temp.fsch` and descending into `X1`:

![tb/tb_bandgap_temp.fsch after Run in FerroSchem, with the circuit above and the waveform viewer below](results/ferroschem-window.png)

## Specification

The targets were set from the application (a reference for an on-chip ADC or regulator, used
without trimming) before the circuit was sized.

| Parameter | Target | Testbench |
| :--- | :--- | :--- |
| Output voltage | 1.18 V ± 2 % at every corner, untrimmed | `tb/tb_bandgap_dc.fsch` |
| Temperature coefficient, −40 to 125 °C (box method) | ≤ 30 ppm/°C typical, ≤ 60 ppm/°C other process corners | `tb/tb_bandgap_temp.fsch` |
| Line regulation, 1.62 to 1.98 V | ≤ 5 mV/V | `tb/tb_bandgap_dc.fsch` |
| PSRR at 1 kHz | ≥ 40 dB | `tb/tb_bandgap_psrr.fsch` |
| Start-up after a 1 µs and a 1 ms supply ramp | within 1 % of the final value 20 µs after the ramp, never stuck at zero current | `tb/tb_bandgap_startup.fsch`, `tb/tb_bandgap_startup_slow.fsch` |
| Start-up circuit released in operation | v(st) ≤ 0.1 V | `tb/tb_bandgap_dc.fsch` |
| Loop stability | phase margin ≥ 45°, loop gain ≥ 50 dB | `tb/tb_bandgap_loop.fsch` |
| Supply current | ≤ 50 µA | `tb/tb_bandgap_dc.fsch` |
| Error amplifier | gain ≥ 60 dB, unity-gain frequency ≥ 0.5 MHz with the core as load, systematic offset within ±200 µV | `tb/tb_bgr_amp_ac.fsch`, `tb/tb_bgr_amp_dc.fsch` |

The output target was centred on 1.18 V rather than the textbook 1.2 V after the PNP
characterization: the zero-tempco point of this PNP model lies there (see the design story). Supply corners are the repository's: 1.62 V at
the slow corners, 1.98 V at the fast ones, 1.8 V otherwise.

## How the circuit works

M1, M2 and M3 share the gate voltage vg and carry the same current I. A1 compares node a (emitter
of Q1, 1×) with node b (top of R1, above Q2, 8×) and drives vg so that the two are equal. Then the
voltage across R1 is the difference of two base-emitter voltages at a current-density ratio of 8:

    I · R1 = ΔVeb = Veb(Q1) − Veb(Q2) ≈ n · Vt · ln 8          (Vt = kT/q)

so I is proportional to absolute temperature. M3 copies I into R2 and Q3:

    vref = Veb(Q3) + I · R2 = Veb(Q3) + (R2 / R1) · ΔVeb

Veb falls with temperature by about 1.5 mV/K and ΔVeb rises; the ratio R2/R1 sets the two slopes
equal and opposite.

**Feedback polarity.** If I rises, node b rises by I·(R1 + 1/gm) but node a only by I/gm (Q1 and
Q2 run at the same current, so their gm = I/Vt is the same). So v(b) − v(a) grows; it drives
the non-inverting input of A1, vg rises and the PMOS currents fall: negative feedback. The path through node a
alone is positive, but the net feedback factor is gm(M2)·R1 = 55 µS · 14.2 kΩ = 0.78 and stays
positive at every frequency because R1 > Vt/I.

**Start-up.** With I = 0, vg sits at VDD, every other node of the core at zero, A1 has no bias (its bias is copied
from the core, below) and nothing moves: a second stable state. RS pulls st to VDD, MS2 pulls vg
to ground and the PMOS turn on; once vref passes the threshold of MS1 (about 0.6 V) MS1 pulls st
down to 15 to 38 mV and MS2 turns off. A copy of the start-up testbench with the gate of MS2
grounded stays at vref = 0.09 V for the whole 60 µs, so the start-up branch is needed.

## Design story

### 1. Characterization (`char/`)

All numbers are at the tt corner and 27 °C unless stated; open each testbench and press Run to
reproduce them.

**PNP** (`char/char_pnp_veb.fsch`): `pnp_05v5` with the 0.68 µm × 0.68 µm emitter, 4 µA into a 1×
and an 8× device, temperature swept.

| | −40 °C | 27 °C | 125 °C | slope |
| :--- | :---: | :---: | :---: | :---: |
| Veb, 1× at 4 µA | 0.884 V | 0.783 V | 0.621 V | −1.59 mV/K |
| ΔVeb, 1× − 8× | 45.6 mV | 59.3 mV | 79.9 mV | +0.208 mV/K |

ΔVeb is above the ideal Vt·ln 8 = 53.8 mV because the model's emission coefficient is 1.028 and
the 1× device has 219 Ω of emitter resistance. The PDK also has a 3.4 µm × 3.4 µm `pnp_05v5`;
a first version of this design used it and could not get below about 40 ppm/°C, because its model
has a much larger temperature curvature (saturation-current temperature exponent 5 against 1.1).
The small device also has about 80 mV more Veb, which the amplifier's input stage needs at
125 °C (section 2). The ss and ff models move Veb by +5 and −6 mV.

![PNP emitter voltages](results/char_pnp_veb.png)

**Poly resistors** (`char/char_poly_res.fsch`), 1 V across each:

| Resistor | Device | Value at 27 °C | Temperature coefficient |
| :--- | :--- | :---: | :---: |
| R1 | `res_high_po_0p69`, L = 28 µm | 14.16 kΩ | +552 ppm/°C |
| R2 | `res_high_po_0p69`, L = 192.5 µm | 95.03 kΩ | about the same |
| RS | `res_xhigh_po_0p35`, L = 105 µm | 600 kΩ | −1247 ppm/°C |

Only the ratio R2/R1 enters vref; it moves from 6.708 at −40 °C to 6.722 at 125 °C (0.2 %),
because the contact heads have a different temperature coefficient from the body. The core uses
the high-sheet poly (`res_high_po`) and not the extra-high one: with the extra-high resistor in
the core, the temperature sweep converged to a wrong operating point at one temperature in an
early run, while the linear high-sheet model converged everywhere. RS only pulls a node up, so it
uses the compact extra-high resistor.

**PMOS mirror** (`char/char_pmos_mirror.fsch`): a diode at 4 µA mirrored into a drain swept from
0 to 1.8 V. M1 and M2 have their drains at about 0.78 V (Vsd ≈ 1.0 V), M3 at vref (Vsd = 0.62 V
at 1.8 V, 0.44 V at 1.62 V). The output current at a drain of 1.37 V against 0.78 V:

| Device (W/L in µm, all `pfet_01v8_lvt`) | Vsg at 4 µA | Current error, Vsd 0.43 V vs 1.02 V |
| :--- | :---: | :---: |
| 4 × 32 / 8 (used) | 0.551 V | −1.5 % |
| 4 × 8 / 2 (same W/L) | 0.544 V | −5.7 % |

The difference between M3 and M2 goes straight into vref through R2 (vref moves by 0.40 V times
the current error), so line regulation and PSRR set the length. The low-threshold device is
needed for headroom: the same diode in the standard `pfet_01v8` needs Vsg = 1.10 V (1.23 V at ss,
−40 °C), which would put vg at 0.39 V with a 1.62 V supply, below what the amplifier's input pair
needs; the low-threshold device needs 0.77 V there, leaving vg at 0.85 V.

**Amplifier transistors** (`char/char_nfet_amp.fsch`), diode-connected at their bias:

| Device | −40 °C | 27 °C | 125 °C | at ss, 125 °C |
| :--- | :---: | :---: | :---: | :---: |
| input pair `nfet_01v8_lvt` 2 × 20 / 2, Vgs at 3 µA | 0.475 V | 0.425 V | 0.360 V | 0.377 V |
| bias diode `nfet_01v8` 8 / 2, Vgs at 4 µA | | 0.628 V | 0.573 V | 0.597 V |

The amplifier's input common mode is Veb(Q1): 0.88 V at −40 °C down to 0.63 V at 125 °C (the
core current is higher there). In the circuit the tail node then sits at 0.21 V in the worst
case (ss, 125 °C), above the 0.14 V saturation voltage of the tail transistor M5; at ss and
−40 °C it sits at 0.34 V and the output vg at 0.86 V, so M2 keeps 0.53 V across it.

### 2. Error amplifier A1 (`designs/bgr_amp.fsch`)

![Error amplifier](results/bgr_amp.png)

A five-transistor stage: NMOS input pair M1/M2 (low threshold, for the low common mode), PMOS
mirror load M3/M4, tail M5. Its output idles at VDD − Vsg(M4), which is exactly the vg the core
needs when M3/M4 run at the core's current density. They do: M7 (gate on the output, the same
device as M1 to M3 of the core) copies the core current, the M6/M5 mirror (8 µm : 12 µm) makes
the tail 1.5 times that, and each load (3 units against 4 units in a core branch) carries 0.75 of
the core current. The systematic offset is therefore small at every supply and temperature:
−22 µV at tt, −39 to +7 µV over the corners (`tb/tb_bgr_amp_dc.fsch`), and A1 needs no bias
reference of its own. The price is that A1 is off in the zero-current state, which the start-up
circuit handles.

Gain needed: an input error ε adds to ΔVeb and appears at the output multiplied by
R2/R1 = 6.7. The matched load already makes A1's idle output follow the vg the core needs, so
the gain only has to cover what does not track. As a target that does not rely on the tracking:
over −40 to 125 °C vg moves by 0.24 V, so with a gain A the input error changes by 0.24 V / A;
A = 1000 (60 dB) keeps the change at the output below 1.6 mV, 8 ppm/°C.

Gain obtained: a plain five-transistor stage gives gm2/(gds2 + gds4) =
75.4 µS / 0.77 µS = 98 (40 dB) at this bias. Because the tail current follows the output through
M7, the common-mode path of the stage is a second, positive feedback loop with a gain just below
one, and the low-frequency gain measured with the core gates as load is 75 dB at tt and 67 to
76 dB over the corners (`tb/tb_bgr_amp_ac.fsch`). Unity-gain frequency: 0.96 MHz at tt. Since
A1's DC operating point depends on its own output, the amplifier testbenches hold the output at
the gate voltage of a 4 µA core PMOS (vrep) with a servo that acts at DC only (E1 through LS, CS);
the input common mode comes from a PNP at the core current.

### 3. Core (`designs/bandgap.fsch`)

* **Current.** I = 4.2 µA per branch at 27 °C. Budget: 3 branches (12.6 µA), A1 (M7 4.2 µA plus
  tail 6.3 µA), start-up resistor (3 µA): 26 µA, and 34 µA at 125 °C where the PTAT current is
  higher, inside the 50 µA target.
* **R1** = ΔVeb / I = 59.3 mV / 4.2 µA = 14.1 kΩ: `res_high_po_0p69`, L = 28 µm (14.16 kΩ).
* **R2.** First order, R2/R1 = −(dVeb/dT) / (dΔVeb/dT) = 1.59 / 0.208 = 7.6. In the circuit Q3
  runs at the PTAT current, not at a fixed 4 µA, so its Veb falls more slowly: the temperature
  testbench shows v(e3) going from 0.880 V to 0.634 V (−1.49 mV/K) and the PTAT voltage across R2
  from 0.300 V to 0.546 V (+1.49 mV/K). Sweeping the length of R2 in `tb/tb_bandgap_temp.fsch`
  gives the smallest box tempco at L = 192.5 µm (95.0 kΩ, R2/R1 = 6.71): 8 ppm/°C, with
  vref = 1.180 V. ±2.5 µm changes the tempco to 17 to 21 ppm/°C.
* **PMOS.** `pfet_01v8_lvt`, 4 × 32 µm / 8 µm per branch, each in two 16 µm fingers (`nf=2`). A
  first version with 2 × 24 / 6 met every target at tt but gave 37 dB PSRR at the ss corner, 125
  °C, 1.62 V, where M3 has only 0.44 V across it; the longer and wider device gives 43 dB there.
* **PNPs.** Q1 and Q3 one device each, Q2 eight in parallel (m = 8). The collectors are the
  substrate, so base and collector both go to ground.
* **Start-up.** RS = 600 kΩ pulls st up (3 µA); MS1 (1 / 1) and MS2 (1 / 0.5) are small NMOS.
* **Compensation.** None is added. The dominant pole is at vg: A1's output resistance times the
  gates of M1 to M3 and M7. The loop gain is 72 dB, the unity-gain frequency 0.79 MHz and the
  phase margin 54° at tt (`tb/tb_bandgap_loop.fsch`); the next poles are at the mirror node d1
  of A1 and at nodes a and b.

### 4. Full circuit

Temperature sweep at tt (`tb/tb_bandgap_temp.fsch`, the testbench opened for the screenshots):
vref changes by 1.5 mV over −40 to 125 °C (8.0 ppm/°C); v(x1.e3) is the emitter of Q3 and vptat
the voltage across R2.

![vref, Veb of Q3 and the PTAT voltage versus temperature](results/vref_temp.png)
![vref versus temperature, zoomed](results/vref_temp_zoom.png)

Start-up with a 1 µs ramp (`tb/tb_bandgap_startup.fsch`): vref overshoots to 1.42 to 1.55 V
(1.48 V at tt) while the start-up branch still pulls vg down, and is within 1 % of its final
value 2.3 to 3.1 µs after the ramp starts at every corner. With a 1 ms ramp
(`tb/tb_bandgap_startup_slow.fsch`) vref reaches 1.1 V when the supply passes about 1.2 V and is
settled when the ramp ends.

![Start-up](results/startup.png)

Loop gain (−v(vgo) with 1 V injected at vg; the phase shown is that of v(vgo), so it equals the
phase margin where the magnitude crosses 0 dB):

![Loop gain](results/loop_gain.png)

Supply rejection (`tb/tb_bandgap_psrr.fsch`, magnitude of vref for 1 V on the supply): −59.5 dB
from DC to 10 kHz at tt, −24 dB at 1 MHz.

![PSRR](results/psrr.png)

Supply sweep (`tb/tb_bandgap_dc.fsch`): 1.32 mV/V from 1.62 to 1.98 V at tt.

![vref versus supply](results/line.png)

## Open and run it

In FerroSchem: open this folder (`bandgap-reference`) as a workspace, open
`tb/tb_bandgap_temp.fsch` and press Run; the waveform panel shows vref, the emitter of Q3 and the
PTAT voltage over temperature. Descend into X1 to see the circuit. Every other testbench runs the
same way.

From a terminal, with the SKY130 PDK under `$PDK_ROOT`:

```sh
cd bandgap-reference
ferroschem-cli test                                   # limits in ferroschem.toml
python3 ../scripts/verify.py bandgap-reference --jobs 2   # every specification at every corner
```

## Verification summary

From [results.md](results.md), written by `scripts/verify.py`: every specification at the seven
corners of `ferroschem.toml` (tt; ss and ff at 125 °C and −40 °C with the supply at 1.62 V and
1.98 V; sf and fs). The temperature-sweep testbench sets its own temperature, so the tempco runs
once per process corner: tt, sf and fs at 1.8 V, ss at 1.62 V (the `ss_hot` corner) and ff at
1.98 V (`ff_hot`).

| Specification | Limit | Typical (tt) | Worst case over corners | Result |
| :--- | :---: | :---: | :---: | :---: |
| Output voltage at the corner supply | 1.16 to 1.2 V | 1.18 V | 1.17 to 1.18 V | pass |
| Temperature coefficient, -40 to 125 °C, typical process | ≤ 30 ppm/°C | 8.03 ppm/°C | 8.03 to 8.03 ppm/°C | pass |
| Temperature coefficient, -40 to 125 °C, other process corners | ≤ 60 ppm/°C | - ppm/°C | 7.86 to 16.8 ppm/°C | pass |
| Line regulation, 1.62 to 1.98 V | -5 to 5 mV/V | 1.32 mV/V | 0.806 to 2.58 mV/V | pass |
| PSRR at 1 kHz | ≥ 40 dB | 59.5 dB | 43.3 to 69.6 dB | pass |
| Supply current | ≤ 50 µA | 26.2 µA | 20.6 to 33.7 µA | pass |
| Start-up circuit released (v(st)) | ≤ 0.1 V | 0.0227 V | 0.0145 to 0.0379 V | pass |
| Start-up, 1 µs supply ramp: final vref (no zero-current state) | ≥ 1.15 V | 1.18 V | 1.17 to 1.18 V | pass |
| Start-up, 1 µs supply ramp: vref within 1 % from 20 µs after the ramp | ≤ 1 % | 3.44e-07 % | 8.49e-08 to 7.05e-07 % | pass |
| Start-up, 1 ms supply ramp: final vref (no zero-current state) | ≥ 1.15 V | 1.18 V | 1.17 to 1.18 V | pass |
| Start-up, 1 ms supply ramp: vref within 1 % from 20 µs after the ramp | ≤ 1 % | 1.52e-06 % | 1.52e-06 to 4.64e-06 % | pass |
| Loop gain at DC | ≥ 50 dB | 72.3 dB | 60.4 to 73 dB | pass |
| Loop phase margin | ≥ 45 ° | 53.9 ° | 53.3 to 55.6 ° | pass |
| Error amplifier: DC gain | ≥ 60 dB | 75.1 dB | 67.2 to 76.4 dB | pass |
| Error amplifier: unity-gain frequency (core gates as load) | ≥ 0.5 MHz | 0.96 MHz | 0.669 to 1.29 MHz | pass |
| Error amplifier: systematic input offset | -200 to 200 µV | -22.1 µV | -39.2 to 6.99 µV | pass |

The output voltage spans 1.174 V (ff, 125 °C) to 1.184 V (ss, 125 °C), 1.180 V at tt, so
the untrimmed spread over these corners is −0.5 % to +0.3 %.

## Layout

`layout/` holds the error amplifier `bgr_amp` and the full reference `bandgap`, drawn in the
SKY130 (`sky130A`) layers.

From a terminal, in this folder:

```sh
ferroschem-cli drc layout/bandgap.gds --pdk sky130A
ferroschem-cli lvs layout/bandgap.gds designs/bandgap.fsch --pdk sky130A
ferroschem-cli pex layout/bandgap.gds --pdk sky130A --testbench tb/tb_bandgap_startup.fsch --plot post.png
```

KLayout's DRC is clean and LVS matches (Netgen and KLayout) for every layout here. Magic's DRC
reports only `rpm.1` ("Width of RPM/URPM < 1.27um") on `bandgap`, on the 0.35 µm wide poly
resistors; KLayout's SKY130 rules accept the same shapes.

The last command extracts the wiring capacitance (58 capacitors, 1.49 pF together) and runs the
testbench twice, as drawn and with the layout. At tt both start up within a few microseconds and
settle at the same vref.

## Ideal elements and limitations

* Ideal elements, all in testbenches: the supply source VSUP; the current sources of the
  characterization benches and of the amplifier benches (IQ, IR); the DC servo E1, LS, CS of the
  amplifier benches; the loop-break elements LB, CB, VINJ; the behavioural source BPTAT that
  forms vref − v(e3) for the plot; the 1 pF load CL on vref; the 0 V ammeters VM2, VM8.
* The loop has to be opened inside the circuit, so `tb/tb_bandgap_loop.fsch` redraws the core
  with the same devices and sizes and opens it between A1's output (vgo) and the PMOS gates
  (vg); MD1 to MD4 give vgo the load of those gates. Its operating point matches the closed-loop
  circuit (vref 1.1799 V in both at tt).
* The specification is checked on the schematic; with the wiring capacitance of the layout only the
  start-up run was made, at tt.
* No Monte Carlo mismatch. Mismatch of the input pair of A1, of Q1/Q2 and of R1/R2 adds to ΔVeb
  and is multiplied by about 6.7 at the output: 1 mV of amplifier offset moves vref by 6.7 mV. A
  product would trim R2 or use a chopped or offset-cancelled amplifier.
* The process corners of the model library use typical resistors, so the resistor spread is not
  in the corners. vref depends on the ratio R2/R1 only; the supply current scales with 1/R1.
* No curvature correction: the remaining 8 to 17 ppm/°C is mostly the PNP model's curvature.
* vref overshoots to 1.42 to 1.55 V during a fast power-up ramp.
* The start-up check is "within 1 % of the final value from 21 µs on" rather than a crossing
  time, because an ngspice measurement cannot use the final value as its threshold.
