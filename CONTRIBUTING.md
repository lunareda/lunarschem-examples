# How the examples are built

Every example follows the same steps and the same rules, so that each one reads like the others
and every claim in its README can be checked by running it.

## Folder layout

Each circuit is a LunarSchem workspace of its own:

```
<circuit>/
  lunarschem.toml   workspace settings: PDK, library search path, corners, testbenches
  specs.toml        the specification, one [[spec]] per number that is checked
  README.md         for newcomers: what the circuit does, how to run it, what to see and what to try
  DESIGN.md         the full design story: sizes, formulas, characterization, results and limits
  char/             device characterization testbenches (step 1)
  designs/          the circuit and its sub-blocks: schematics (.lsch) and symbols (.lsym)
  layout/           layouts (.gds) of the circuit and its sub-blocks, named like the schematics
  tb/               testbenches for the sub-blocks and the full circuit
  results/          pictures of the LunarSchem window for the README and DESIGN.md
  results.md        the verification results written by scripts/verify.py (and results.json)
```

An example that starts from Verilog has `rtl/` and `test/` in place of `char/`, and the finished
layout of each digital block in `layout/<module>/`. Its limits are `[testbenches]` in
`lunarschem.toml`, checked by `lunarschem-cli test`, which runs the Verilog together with the circuit;
`scripts/verify.py` runs ngspice alone and cannot.

## Design flow

1. **Characterize the devices.** Sweep the transistors (and resistors, capacitors or bipolar
   devices) the design uses: threshold voltage, gm/Id, intrinsic gain, output curves, on
   resistance, temperature behaviour, as the circuit needs. The numbers chosen in step 2 come
   from these runs.
2. **Design the sub-blocks.** Size each block from the characterization data and the
   specification, and simulate it on its own testbench.
3. **Design the full circuit** from the sub-blocks, simulate it, and check every specification.
4. **Verify across corners.** `scripts/verify.py` runs every specification at every process,
   supply and temperature corner in `lunarschem.toml` and writes `results.md`.
5. **Draw the layout.** One `.gds` per block in `layout/`, with the schematic's cell and pin names.
   DRC (KLayout and Magic) and LVS (Netgen and KLayout) are run on each, and DESIGN.md names every
   message that is left and why. Parts that are not on the chip get `lvs_ignore=open` in the
   schematic. Extract the wiring and simulate at least one testbench with it.

## README and DESIGN.md

- The README is for someone who has never seen the circuit. Short sentences, everyday words, and each technical word is
  explained where it first appears. It says what to press, what appears, and one thing to change, with the result.
- DESIGN.md keeps the detail. Nothing is left out of it to make it shorter.
- Every command, name in the app and number in both comes from a run, never from memory.
- Pictures are taken from the real LunarSchem window with its default look, at twice the normal size so that they stay sharp.

## Simulation rules

- PDK: SkyWater SKY130 (`sky130A`), found through `$PDK_ROOT`. Every testbench places the
  `sky130_fd_pr/corner.sym` instance, which brings in the model library.
- The supply of a testbench is `.param supply=<nominal>` in its code block, and every source
  that should follow the supply corner uses `{supply}`. Corners set `supply` (see
  `[corners.*]`).
- Analyses are dot commands (`.tran`, `.ac`, `.dc`, `.op`, `.noise`) so that the Run button in
  LunarSchem finds them. Results that are checked are `.meas` statements with lower-case names.
- A testbench that LunarSchem's waveform viewer shows after Run saves the nets worth plotting
  with `.save`, so the first plot is the useful one.

## Drawing rules

Schematics are drawn to be read:

- Positive supply at the top, ground at the bottom. PMOS devices above NMOS devices.
- Signal flows left to right: inputs on the left, outputs on the right.
- Matched devices (differential pairs, current mirrors) are drawn mirror-symmetric.
- Wires are horizontal and vertical only, on the 10-unit grid, never run through a symbol or
  over another wire, and join only where a dot shows a real connection.
- Three-terminal MOSFET symbols are used where the body goes to its rail (`body` = `0` for
  NMOS, `VDD` or the supply net for PMOS); four-terminal symbols only where the body is wired.
- Net names are lower case (`vin`, `vout`, `vref`), device names follow the circuit's
  description (M1, M2, Q1, R1, CC, ...). Labels never overlap symbols, wires or other text.
- Check each schematic with `lunarschem-cli erc` and look at it with `lunarschem-cli render`.

## Words

Describe features and methods, not products. The only tools named are the open-source ones the
examples use: LunarSchem, ngspice, Icarus Verilog, LibreLane, OpenROAD, Yosys, Magic, Netgen and
KLayout, and the SKY130 PDK.

## Licences

Designs, scripts and testbenches: GPL-3.0-or-later (`LICENSE`). Written text and figures:
CC BY 4.0 (`LICENSE-DOCS`). The SKY130 PDK is not included; it is Apache-2.0 and installed
separately.
