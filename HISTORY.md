<!-- SPDX-License-Identifier: GPL-3.0-or-later -->

# lunarschem-examples history

This file records the private development of the LunarSchem examples, first FerroSchem
examples, from 20 to 28 December 2026, before the repository went public. It is not updated; the
public git history continues from here. Dates are the dates of the commits in the private
repository (20 commits on `main` by 28 December).

## Overview

Example designs for LunarSchem on the SKY130 PDK, each a workspace with its specification,
testbenches, layouts and verification results. Designs are GPL-3.0-or-later and text and pictures
CC BY 4.0; the SKY130 cells in some layouts are Apache-2.0 (`LICENSE-SKY130`).

## Timeline

### 20 to 22 December: five examples

- 20 December: five verified SKY130 example workspaces. Screenshots retaken on 21 December and
  three schematics tidied on 22 December.

### 24 to 25 December: layouts and Verilog

- 24 December: layouts for the blocks of all five examples, and an example that starts from
  Verilog and ends as a chip layout (`pwm-led-driver`).
- 25 December: `pwm-controller`, a digital design in Verilog alone with two testbenches; corner
  checks that no longer fail for each other; the new names.

### 26 December: LunarSchem

- The examples became LunarSchem's, from LunarEDA, with new window pictures.

### 27 to 28 December: for beginners

- Beginner-friendly readmes, design notes for every example, links to the docs, the PDK named
  `sky130A` everywhere, a buck converter simulation with small steps, the SKY130 licence for the
  PDK cells, and new pictures. 28 December: a readme step to press Esc before the double-click
  after a run.

### 28 December: a smaller mixed example

- `mux4x1`, a 4-to-1 multiplexer in Verilog as a block of a schematic. It needs no PDK.

## Before the public start

The history was tidied before the repository went public. Branches, tags, dates and commit
messages were kept. Commit ids changed, so a commit id quoted in an older file is not in the
public repository.

## State at the public start (28 December 2026)

- Seven example workspaces, and `mux4x1` as the eighth right after, for LunarSchem 0.1.0.
