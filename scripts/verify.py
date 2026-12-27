#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Check every example against its specifications, across process, voltage and temperature.

For each workspace given (all of them when none is), this reads `specs.toml`, nets each
testbench with LunarSchem (`lunarschem-cli netlist`), sets the corner the way LunarSchem's own
corner runs do (model library section, `.temp`, and the `supply` and other `.param` values from
`[corners.*]` in `lunarschem.toml`), runs ngspice in batch mode and reads the `.meas` results.
It writes `results.md` and `results.json` in each workspace and exits non-zero when a check
fails.

    python3 scripts/verify.py                     # every workspace, every corner
    python3 scripts/verify.py ldo-regulator       # one workspace
    python3 scripts/verify.py --corners tt        # nominal corner only (quick)
    python3 scripts/verify.py --jobs 8            # run more simulations at once

Needs Python 3.11 or newer, `lunarschem-cli` and `ngspice` on PATH (or LUNARSCHEM_CLI and
NGSPICE set), and the SKY130 PDK under $PDK_ROOT.
"""

from __future__ import annotations

import argparse
import concurrent.futures
import json
import math
import os
import re
import shutil
import subprocess
import sys
import tempfile
import tomllib
from dataclasses import dataclass, field
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MEAS_LINE = re.compile(r"^\s*([A-Za-z_][\w.]*)\s*=\s*([-+0-9.eE]+|nan|inf|-inf)\b", re.M)
MEAS_FAIL = re.compile(r"^\s*([A-Za-z_][\w.]*)\s*=\s*failed", re.M | re.I)
LIB_LINE = re.compile(r"^(\.lib\s+\S*sky130\.lib\.spice\s+)\S+\s*$", re.M | re.I)


@dataclass
class Corner:
    name: str
    lib: str | None = None
    temperature: str | None = None
    params: dict[str, str] = field(default_factory=dict)


@dataclass
class Spec:
    name: str
    testbench: str
    measure: str
    unit: str = ""
    min: float | None = None
    max: float | None = None
    scale: float = 1.0
    corners: list[str] = field(default_factory=list)
    note: str = ""


def tool(env: str, name: str) -> str:
    path = os.environ.get(env) or shutil.which(name)
    if not path:
        sys.exit(f"verify: `{name}` not found; put it on PATH or set {env}")
    return path


def load_toml(path: Path) -> dict:
    with path.open("rb") as f:
        return tomllib.load(f)


def load_corners(ws: Path) -> dict[str, Corner]:
    """Corners from the repository's lunarschem.toml, then the workspace's own (which win)."""
    corners: dict[str, Corner] = {}
    for cfg in (ROOT / "lunarschem.toml", ws / "lunarschem.toml"):
        if not cfg.exists():
            continue
        for name, c in load_toml(cfg).get("corners", {}).items():
            params = {k: str(v) for k, v in c.get("vars", {}).items()}
            if "supply" in c:
                params["supply"] = str(c["supply"])
            corners[name] = Corner(name, c.get("lib"), str(c.get("temperature", "")) or None, params)
    return corners


def load_specs(ws: Path, corners: dict[str, Corner]) -> list[Spec]:
    data = load_toml(ws / "specs.toml")
    specs = []
    for raw in data.get("spec", []):
        names = raw.get("corners", "all")
        if names == "all":
            names = list(corners)
        unknown = [n for n in names if n not in corners]
        if unknown:
            sys.exit(f"verify: {ws.name}/specs.toml: unknown corner(s) {unknown}")
        specs.append(
            Spec(
                name=raw["name"],
                testbench=raw["testbench"],
                measure=raw["measure"],
                unit=raw.get("unit", ""),
                min=raw.get("min"),
                max=raw.get("max"),
                scale=float(raw.get("scale", 1.0)),
                corners=names,
                note=raw.get("note", ""),
            )
        )
    return specs


def set_param(deck: str, name: str, value: str) -> str:
    pattern = re.compile(rf"(^\.param\b[^\n]*?\b{re.escape(name)}\s*=\s*)([^\s]+)", re.M | re.I)
    if not pattern.search(deck):
        raise ValueError(f"the testbench has no `.param {name}=...` for the corner to set")
    return pattern.sub(lambda m: m.group(1) + value, deck, count=1)


def sim_options(ws: Path) -> str:
    """The workspace's integration settings as an `.options` line, as LunarSchem adds them to a run."""
    sim = load_toml(ws / "lunarschem.toml").get("sim", {})
    return "".join(f".options {key}={sim[key]}\n" for key in ("method", "trtol") if key in sim)


def corner_deck(netlist: str, corner: Corner, options: str = "") -> str:
    deck = netlist
    if options:
        deck = re.sub(r"^\.end\s*$", f"{options}.end", deck, flags=re.M | re.I)
    if corner.lib:
        deck, n = LIB_LINE.subn(lambda m: m.group(1) + corner.lib, deck)
        if n == 0:
            raise ValueError("the testbench has no SKY130 `.lib` line (place the corner symbol)")
    for name, value in corner.params.items():
        deck = set_param(deck, name, value)
    deck = re.sub(r"^\.temp\b.*$", "", deck, flags=re.M | re.I)
    if corner.temperature is not None:
        deck = re.sub(r"^\.end\s*$", f".temp {corner.temperature}\n.end", deck, flags=re.M | re.I)
    return deck


MEAS_NAME = re.compile(r"^\.meas(?:ure)?\s+\w+\s+([A-Za-z_][\w.]*)", re.M | re.I)


def ngspice_env(ngspice: str) -> dict:
    """LunarSchem's ngspice start-up script finds its code models through LUNARSCHEM_NGSPICE_LIB."""
    env = dict(os.environ)
    if "LUNARSCHEM_NGSPICE_LIB" not in env:
        prefix = Path(ngspice).resolve().parent.parent
        for lib in (prefix / "lib" / "ngspice", prefix / "lib64" / "ngspice"):
            if lib.is_dir():
                env["LUNARSCHEM_NGSPICE_LIB"] = str(lib)
                break
    return env


def run_ngspice(ngspice: str, deck: str, spinit: Path | None, timeout: int) -> tuple[dict, str]:
    wanted = {n.lower() for n in MEAS_NAME.findall(deck)}
    with tempfile.TemporaryDirectory(prefix="verify-") as tmp:
        if spinit and spinit.exists():
            shutil.copy(spinit, Path(tmp) / ".spiceinit")
        (Path(tmp) / "deck.cir").write_text(deck)
        proc = subprocess.run(
            [ngspice, "-b", "deck.cir"],
            cwd=tmp,
            capture_output=True,
            text=True,
            timeout=timeout,
            env=ngspice_env(ngspice),
        )
    out = proc.stdout + proc.stderr
    values: dict[str, float] = {}
    for name, value in MEAS_LINE.findall(out):
        if name.lower() not in wanted:
            continue
        try:
            values[name.lower()] = float(value)
        except ValueError:
            pass
    for name in MEAS_FAIL.findall(out):
        if name.lower() in wanted:
            values[name.lower()] = math.nan
    return values, out


def fmt(v: float | None) -> str:
    if v is None:
        return "-"
    if math.isnan(v):
        return "failed"
    a = abs(v)
    if a != 0 and (a >= 1e5 or a < 1e-3):
        return f"{v:.3g}"
    return f"{v:.4g}" if a >= 100 else f"{v:.3g}"


def check(spec: Spec, value: float | None) -> bool:
    if value is None or math.isnan(value):
        return False
    if spec.min is not None and value < spec.min:
        return False
    if spec.max is not None and value > spec.max:
        return False
    return True


def limit_text(spec: Spec) -> str:
    if spec.min is not None and spec.max is not None:
        return f"{fmt(spec.min)} to {fmt(spec.max)}"
    if spec.min is not None:
        return f"≥ {fmt(spec.min)}"
    if spec.max is not None:
        return f"≤ {fmt(spec.max)}"
    return "-"


def verify_workspace(ws: Path, only: list[str] | None, jobs: int, timeout: int) -> bool:
    cli = tool("LUNARSCHEM_CLI", "lunarschem-cli")
    ngspice = tool("NGSPICE", "ngspice")
    pdk_root = os.environ.get("PDK_ROOT")
    if not pdk_root:
        sys.exit("verify: set PDK_ROOT to the folder that holds sky130A")
    spinit = Path(pdk_root) / "sky130A" / "libs.tech" / "ngspice" / "spinit"
    corners = load_corners(ws)
    specs = load_specs(ws, corners)
    options = sim_options(ws)
    if only:
        for s in specs:
            s.corners = [c for c in s.corners if c in only]
        # A limit for other corners only is not checked, so it does not fail either.
        specs = [s for s in specs if s.corners]
        if not specs:
            sys.exit(f"verify: {ws.name}: no check for the corners {', '.join(only)}")

    netlists: dict[str, str] = {}
    for tb in sorted({s.testbench for s in specs}):
        proc = subprocess.run(
            [cli, "netlist", tb], cwd=ws, capture_output=True, text=True, timeout=120
        )
        if proc.returncode != 0:
            sys.exit(f"verify: {ws.name}/{tb}: netlist failed:\n{proc.stderr}")
        netlists[tb] = proc.stdout

    runs = sorted({(s.testbench, c) for s in specs for c in s.corners})
    results: dict[tuple[str, str], dict] = {}
    logs: dict[tuple[str, str], str] = {}

    def one(key: tuple[str, str]):
        tb, cname = key
        deck = corner_deck(netlists[tb], corners[cname], options)
        return key, *run_ngspice(ngspice, deck, spinit, timeout)

    with concurrent.futures.ThreadPoolExecutor(max_workers=jobs) as pool:
        for key, values, log in pool.map(one, runs):
            results[key] = values
            logs[key] = log
            print(f"  {ws.name}: {key[0]} [{key[1]}] {len(values)} measurement(s)", flush=True)

    rows = []
    all_pass = True
    for s in specs:
        per = {}
        for c in s.corners:
            v = results.get((s.testbench, c), {}).get(s.measure.lower())
            per[c] = None if v is None else v * s.scale
        ok = all(check(s, v) for v in per.values()) and bool(per)
        all_pass &= ok
        finite = [v for v in per.values() if v is not None and not math.isnan(v)]
        rows.append(
            {
                "spec": s.name,
                "unit": s.unit,
                "limit": limit_text(s),
                "min": min(finite) if finite else None,
                "max": max(finite) if finite else None,
                "typical": per.get("tt"),
                "corners": per,
                "pass": ok,
                "testbench": s.testbench,
                "note": s.note,
            }
        )
        if not ok:
            for c, v in per.items():
                if not check(s, v):
                    tail = "\n".join(logs.get((s.testbench, c), "").splitlines()[-15:])
                    print(f"  FAIL {s.name} [{c}] = {fmt(v)}\n{tail}", file=sys.stderr)

    used = [c for c in corners if any(c in s.corners for s in specs)]
    write_report(ws, rows, used, corners, all_pass)
    print(f"{ws.name}: {'all checks pass' if all_pass else 'SOME CHECKS FAIL'}")
    return all_pass


def write_report(ws: Path, rows: list[dict], used: list[str], corners: dict, ok: bool) -> None:
    (ws / "results.json").write_text(json.dumps({"pass": ok, "checks": rows}, indent=2) + "\n")
    lines = [
        "# Verification results",
        "",
        "Written by `scripts/verify.py`; do not edit by hand. Each value is the `.meas` result of",
        "the testbench named, simulated with ngspice from LunarSchem's netlist at every corner.",
        "",
        "| Specification | Limit | Typical (tt) | Worst case over corners | Result |",
        "| :--- | :---: | :---: | :---: | :---: |",
    ]
    for r in rows:
        unit = f" {r['unit']}" if r["unit"] else ""
        span = f"{fmt(r['min'])} to {fmt(r['max'])}{unit}" if r["min"] is not None else "-"
        lines.append(
            f"| {r['spec']} | {r['limit']}{unit} | {fmt(r['typical'])}{unit} | {span} | "
            f"{'pass' if r['pass'] else '**FAIL**'} |"
        )
    lines += ["", "## Every corner", ""]
    lines.append("| Specification | " + " | ".join(used) + " |")
    lines.append("| :--- |" + " :---: |" * len(used))
    for r in rows:
        cells = [fmt(r["corners"][c]) if c in r["corners"] else "" for c in used]
        lines.append(f"| {r['spec']} ({r['unit'] or '-'}) | " + " | ".join(cells) + " |")
    lines += ["", "## Corners", "", "| Corner | Models | Temperature (°C) | Parameters |", "| :--- | :---: | :---: | :--- |"]
    for c in used:
        k = corners[c]
        params = ", ".join(f"{n} = {v}" for n, v in k.params.items()) or "-"
        lines.append(f"| {c} | {k.lib or '-'} | {k.temperature or '-'} | {params} |")
    (ws / "results.md").write_text("\n".join(lines) + "\n")


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("workspaces", nargs="*", help="workspace folders (default: all with specs.toml)")
    ap.add_argument("--corners", help="comma-separated corner names to run (default: all)")
    ap.add_argument("--jobs", type=int, default=os.cpu_count() or 2)
    ap.add_argument("--timeout", type=int, default=900, help="seconds per simulation")
    args = ap.parse_args()
    names = args.workspaces or sorted(p.parent.name for p in ROOT.glob("*/specs.toml"))
    only = args.corners.split(",") if args.corners else None
    ok = True
    for name in names:
        ws = (ROOT / name).resolve()
        if not (ws / "specs.toml").exists():
            sys.exit(f"verify: {name} has no specs.toml")
        ok &= verify_workspace(ws, only, args.jobs, args.timeout)
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
