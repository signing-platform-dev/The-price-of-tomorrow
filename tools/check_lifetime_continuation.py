#!/usr/bin/env python3
"""No-GitHub-Actions-minute structural validation of later-life game canon.

Checks event IDs, optional story preconditions, reachable start backgrounds,
canonical harbor outcomes, coherent time/cash expenses and unique choice flags.
Never substitutes for Godot parsing, playthrough QA or narrative editing.
"""
from __future__ import annotations

import json
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
FILE = ROOT / "data" / "lifetime_continuation.json"
VALID_LOCATIONS = {
    district["id"] for district in json.loads(
        (ROOT / "data" / "world.json").read_text(encoding="utf-8")
    )["districts"]
}
ORIGINS = {"working", "trade", "civil"}
HARBOR_OUTCOMES = set(json.loads(
    (ROOT / "data" / "harbor.json").read_text(encoding="utf-8")
)["outcomes"])


def verify() -> list[str]:
    problems: list[str] = []
    events = json.loads(FILE.read_text(encoding="utf-8"))["events"]
    other = json.loads(
        (ROOT / "data" / "events.json").read_text(encoding="utf-8")
    )["events"]
    seen_ids = {event["id"] for event in other}
    flags: set[str] = set()
    for event in events:
        eid = str(event.get("id", ""))
        if not eid or eid in seen_ids:
            problems.append(f"Duplicate or missing event ID: {eid}")
        seen_ids.add(eid)
        if event.get("arc") != "life" or event.get("location") not in VALID_LOCATIONS:
            problems.append(f"Invalid narrative arc/place: {eid}")
        if int(event.get("age_min", 1000)) > int(event.get("age_max", 0)):
            problems.append(f"Unreachable age window: {eid}")
        if int(event.get("min_week", 999999)) > int(event.get("max_week", 0)):
            problems.append(f"Unreachable week window: {eid}")
        if not isinstance(event.get("title"),str) or len(event["title"].strip()) < 8:
            problems.append(f"Missing canonical title required by LifeState.event_choice: {eid}")
        if not event.get("body") or len(event["body"]) < 90:
            problems.append(f"Insufficient actual authored scene: {eid}")
        backgrounds = set(event.get("backgrounds", []))
        if backgrounds and not backgrounds <= ORIGINS:
            problems.append(f"Unknown origin: {eid}")
        outcomes = set(event.get("harbor_outcomes", []))
        if outcomes and not outcomes <= HARBOR_OUTCOMES:
            problems.append(f"Unknown harbor resolution: {eid}")
        if len(event.get("choices", [])) < 2:
            problems.append(f"Insufficient independent choices: {eid}")
        choice_ids: set[str] = set()
        for choice in event.get("choices", []):
            cid = str(choice.get("id", ""))
            if not cid or cid in choice_ids:
                problems.append(f"Duplicate/missing choice ID: {eid}/{cid}")
            choice_ids.add(cid)
            if not choice.get("followup") or len(choice["followup"]) < 25:
                problems.append(f"Missing distinct aftermath: {eid}/{cid}")
            if int(choice.get("cost", 0)) < 1:
                problems.append(f"No finite opportunity cost: {eid}/{cid}")
            effect = choice.get("effects", {})
            cash = int(effect.get("money", 0))
            requirement = int(choice.get("requirements", {}).get("money", 0))
            if cash < 0 and requirement < -cash:
                problems.append(f"Cash expense not backed by affordability gate: {eid}/{cid}")
            if cash > 0:
                problems.append(f"Unbacked direct cash creation forbidden in this tranche: {eid}/{cid}")
            for name in effect.get("flags", {}):
                if name in flags:
                    problems.append(f"Non-unique consequence flag: {name}")
                flags.add(name)
    all_ids = {event["id"] for event in other} | {event["id"] for event in events}
    for event in events:
        for precondition in event.get("requires_seen", []):
            if precondition not in all_ids:
                problems.append(f"Unknown prerequisite {event['id']} -> {precondition}")
        for flag in event.get("when_any", []):
            if flag not in flags:
                # Existing story flags are legal but not assumed in a new
                # continuation, to avoid silent unreachable conditions.
                problems.append(f"Unknown continuation flag {event['id']} -> {flag}")
    if len(events) != 16:
        problems.append(f"Expected 16 authored optional stories; found {len(events)}")
    if sum(len(event["choices"]) for event in events) != 48:
        problems.append("Expected 48 genuine decisions")
    for origin in ORIGINS:
        if not any(origin in event.get("backgrounds", []) for event in events):
            problems.append(f"Missing tailored background {origin}")
    for resolution in HARBOR_OUTCOMES:
        if not any(resolution in event.get("harbor_outcomes", []) for event in events):
            problems.append(f"Missing differentiated harbor aftermath {resolution}")
    return problems


if __name__ == "__main__":
    problems = verify()
    for problem in problems:
        print("FAIL:", problem, file=sys.stderr)
    if problems:
        raise SystemExit(1)
    print("PASS: 16 lifetime events / 48 real choices, three origins, four harbor outcomes.")
    print("PASS: source links, cash/time constraints, branch IDs and narrative windows.")
    print("No GitHub Actions used. Real Godot and actual player reading remain UNVERIFIED.")
