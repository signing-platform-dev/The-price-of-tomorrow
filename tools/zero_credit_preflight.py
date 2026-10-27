#!/usr/bin/env python3
"""Zero-GitHub-Actions-minute source preflight (Python stdlib only).

Run locally before opting into any hosted CI. It is deliberately NOT a
replacement for actual Godot execution, rendering, exports or human QA.
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parent.parent
CI = ROOT / ".github" / "workflows"
STAGED_TESTS = tuple(
    f"tests/native_stage{i}_{suffix}.gd" for i, suffix in (
        (28, "forward_contract"), (29, "pricing"), (30, "fifo_stock_cost"),
        (31, "physical_stocktake"), (32, "worker_contracts"),
        (33, "worker_agency"), (34, "customer_receipts"),
        (35, "customer_remedies"),
    )
)
STAGED_CLASSES = (
    "godot/scripts/market_supplier_commitment.gd",
    "godot/scripts/market_stock_cost.gd",
    "godot/scripts/stall_workforce.gd",
    "godot/scripts/market_customer_receipts.gd",
)


def workflow_events(source: str) -> list[str]:
    """Inspect the actual top-level YAML 'on' block without extra dependencies."""
    lines = source.splitlines()
    triggers: list[str] = []
    in_on = False
    saw_on = False
    for line in lines:
        if re.match(r"^(['\"]?on['\"]?)\s*:", line):
            saw_on = True
            in_on = True
            inline = line.split(":", 1)[1].split("#", 1)[0].strip()
            if inline:
                triggers.extend(re.findall(r"[A-Za-z_][A-Za-z_0-9-]*", inline))
            continue
        if in_on:
            if line and not line[0].isspace() and not line.lstrip().startswith("#"):
                in_on = False
                continue
            match = re.match(r"^\s{2}([A-Za-z_][A-Za-z_0-9-]*)\s*:", line)
            if match:
                triggers.append(match.group(1))
    if not saw_on:
        return ["MISSING_ON"]
    return triggers


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--staged", action="store_true", help="require the complete 28–35 draft source stack")
    args = parser.parse_args()
    errors: list[str] = []
    observed: list[str] = []

    if not (ROOT / "project.godot").is_file():
        errors.append("Missing Godot project.godot")
    workflows = sorted(CI.glob("*.yml")) + sorted(CI.glob("*.yaml"))
    if not workflows:
        errors.append("No workflow files found")
    for path in workflows:
        triggers = workflow_events(path.read_text(encoding="utf-8"))
        # Only explicit workflow_dispatch is allowed during the credit safeguard.
        if triggers != ["workflow_dispatch"]:
            errors.append(f"{path.relative_to(ROOT)} has triggers {triggers!r}; must be manual only")
        observed.append(f"manual workflow: {path.name}")

    for path in sorted((ROOT / "data").glob("*.json")):
        try:
            json.loads(path.read_text(encoding="utf-8"))
        except (ValueError, UnicodeError) as exc:
            errors.append(f"Invalid JSON {path.relative_to(ROOT)}: {exc}")
    scripts = sorted((ROOT / "tools").glob("*.sh"))
    for script in scripts:
        try:
            check = subprocess.run(["bash", "-n", str(script)], capture_output=True, text=True, check=False)
        except FileNotFoundError:
            errors.append("bash not installed, unable to check shell scripts")
            break
        if check.returncode:
            errors.append(f"Shell syntax error {script.relative_to(ROOT)}: {check.stderr.strip()}")

    # Avoid false positives inside JSON prose and documentation examples.
    source_paths = (
        list((ROOT / "godot" / "scripts").glob("*.gd")) +
        list((ROOT / "tests").glob("*.gd")) +
        list((ROOT / "web").glob("*.js"))
    )
    for path in source_paths:
        for n, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
            if re.match(r"^(<<<<<<< |=======\s*$|>>>>>>> )", line):
                errors.append(f"Git conflict marker {path.relative_to(ROOT)}:{n}")

    smoke = CI / "godot-smoke.yml"
    if smoke.exists():
        targets = set(re.findall(r"res://tests/[\w./-]+\.gd", smoke.read_text(encoding="utf-8")))
        for target in sorted(targets):
            if not (ROOT / target.removeprefix("res://")).is_file():
                errors.append(f"Godot workflow references missing test: {target}")
        observed.append(f"{len(targets)} declared native acceptance scripts have source files")

    if args.staged:
        for rel in (*STAGED_TESTS, *STAGED_CLASSES):
            if not (ROOT / rel).is_file():
                errors.append(f"Missing staged dependency file: {rel}")
        observed.append("Stage 28–35 source dependency presence checked (NOT native-tested)")

    for item in observed:
        print("CHECK:", item)
    if errors:
        for err in errors:
            print("FAIL:", err, file=sys.stderr)
        print("Preflight FAILED. No Actions were triggered.", file=sys.stderr)
        return 1
    print("PASS: zero-credit structural preflight. No workflow was dispatched.")
    print("NOT VERIFIED: Godot engine, renderer, exports, game logic, real-device QA.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
