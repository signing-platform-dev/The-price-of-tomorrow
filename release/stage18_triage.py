#!/usr/bin/env python3
"""Stage 18 offline *self-reported* device evidence triage. Never uploads data.

The script validates volunteer reports and emits only aggregate counts and
opaque local issue references. It does not certify independent testers,
human enjoyment, real hardware capabilities or production release readiness.
"""
import argparse
import collections
import hashlib
import json
import pathlib
import re
import sys

AREAS = ("startup", "controls", "camera", "economy", "npcs", "civic",
         "learning", "saving", "accessibility", "performance", "other")
SEVERITIES = ("blocking", "high", "medium", "low")
TASKS = ("new_life", "navigate", "two_npcs", "buy_sell", "advance_week",
         "work_or_study", "civic", "save_reload", "graphics_accessibility")
RATINGS = ("discoverability", "economy_clarity", "npc_credibility",
           "consequence_clarity", "comfort", "continue_playing")
PROFILES = ("Low", "Balanced", "High")
MAX_BYTES = 128 * 1024
CONTACT_PATTERN = re.compile(r"\b[^\s@]+@[^\s@]+\.[A-Za-z]{2,}\b|https?://\S+", re.I)

class InvalidReport(ValueError):
    pass

def number(value, label, minimum, maximum):
    if isinstance(value, bool) or not isinstance(value, (int, float)) or not minimum <= value <= maximum:
        raise InvalidReport(f"{label}: expected a number from {minimum} to {maximum}")
    return value

def limited(value, label, maximum=300):
    if not isinstance(value, str) or len(value) > maximum or CONTACT_PATTERN.search(value):
        raise InvalidReport(f"{label}: invalid, overlong or contains contact/link data")
    return value

def validate(payload):
    if not isinstance(payload, dict) or payload.get("schema") != 1:
        raise InvalidReport("not a Stage 18 schema-1 report")
    if payload.get("source") != "stage18_offline_volunteer_form":
        raise InvalidReport("not produced by Stage 18 offline form")
    if payload.get("attestation") != {"ran_on_physical_pc": True, "human_review": True}:
        raise InvalidReport("real-device, human self-attestation missing")
    device = payload.get("device")
    if not isinstance(device, dict) or device.get("platform") not in ("windows", "linux"):
        raise InvalidReport("unsupported device platform")
    if device.get("profile") not in PROFILES:
        raise InvalidReport("invalid graphics preset")
    if device.get("input") not in ("keyboard_mouse", "gamepad", "mixed", "other"):
        raise InvalidReport("invalid control category")
    number(device.get("minutes"), "minutes", 5, 240)
    limited(device.get("os", ""), "os", 80)
    limited(device.get("hardware_optional", ""), "hardware", 150)
    limited(payload.get("source_commit", ""), "source_commit", 40)
    if payload.get("source_commit") and not re.fullmatch(r"[0-9a-fA-F]{40}", payload["source_commit"]):
        raise InvalidReport("source_commit is not a Git SHA")
    ratings = payload.get("ratings")
    if not isinstance(ratings, dict) or set(ratings) != set(RATINGS):
        raise InvalidReport("ratings keys must match supported dimensions")
    for key, value in ratings.items():
        if value is not None:
            if type(value) is not int:
                raise InvalidReport(f"{key}: rating must be an integer or unanswered")
            number(value, key, 1, 5)
    tasks = payload.get("completed_tasks")
    if not isinstance(tasks, list) or len(tasks) != len(set(map(str, tasks))) or any(task not in TASKS for task in tasks):
        raise InvalidReport("unrecognized or duplicate task")
    issues = payload.get("issues")
    if not isinstance(issues, list) or len(issues) > 12:
        raise InvalidReport("issue list too large")
    for i, issue in enumerate(issues):
        if not isinstance(issue, dict) or set(issue) != {"severity", "area", "steps", "observed", "expected"}:
            raise InvalidReport(f"issue {i}: wrong fields")
        if issue["severity"] not in SEVERITIES or issue["area"] not in AREAS:
            raise InvalidReport(f"issue {i}: invalid severity/area")
        for field in ("steps", "observed", "expected"):
            if not limited(issue[field], f"issue {i} {field}", 500).strip():
                raise InvalidReport(f"issue {i}: missing {field}")
    metrics = payload.get("fps", {})
    if not isinstance(metrics, dict) or set(metrics) != {"p10", "median"}:
        raise InvalidReport("fps must contain p10 and median")
    for field, value in metrics.items():
        if value is not None:
            number(value, field, 1, 300)
    if metrics["p10"] is not None and metrics["median"] is not None and metrics["p10"] > metrics["median"]:
        raise InvalidReport("p10 cannot exceed median")
    return payload

def load_reports(paths):
    reports, seen = [], set()
    for path in paths:
        if not path.is_file() or path.stat().st_size > MAX_BYTES:
            raise InvalidReport("missing or oversized report")
        raw = path.read_bytes()
        digest = hashlib.sha256(raw).hexdigest()[:16]
        if digest in seen:
            continue
        seen.add(digest)
        try:
            report = validate(json.loads(raw))
        except (UnicodeError, json.JSONDecodeError, ValueError, TypeError, KeyError) as exc:
            raise InvalidReport(f"invalid local report (identifier {digest}): {exc}") from exc
        reports.append((digest, report))
    return reports

def summarize(reports):
    platforms = collections.Counter()
    tasks = collections.Counter()
    severities = collections.Counter()
    areas = collections.Counter()
    rating_values = {key: [] for key in RATINGS}
    cases = []
    for digest, report in reports:
        platforms[report["device"]["platform"]] += 1
        tasks.update(report["completed_tasks"])
        for key in RATINGS:
            score = report["ratings"][key]
            if score is not None:
                rating_values[key].append(score)
        for i, issue in enumerate(report["issues"]):
            severities[issue["severity"]] += 1
            areas[issue["area"]] += 1
            # No free-text reproduction, machine identifiers, or filenames.
            cases.append({"local_reference": f"{digest}:{i+1}",
                          "severity": issue["severity"], "area": issue["area"]})
    cases.sort(key=lambda issue: (SEVERITIES.index(issue["severity"]), issue["area"], issue["local_reference"]))
    return {
        "schema": 1, "assessment": "self-attested human PC reports, not independently verified",
        "report_count": len(reports), "platform_counts": dict(platforms),
        "completed_task_counts": dict(tasks),
        "rating_summaries": {
            key: {"responses": len(values), "mean": round(sum(values)/len(values), 2) if values else None}
            for key, values in rating_values.items()},
        "issue_severity_counts": dict(severities), "issue_area_counts": dict(areas),
        "prioritized_cases": cases, "blocking_or_high_open": sum(severities[s] for s in SEVERITIES[:2]),
        "gates_unverified": [
            "human identity and independent session/device verification",
            "representative Windows runtime and Linux hardware coverage",
            "artistic approval, licensing, accessibility and long-life balance"
        ], "commercial_release_signoff": "PENDING HUMAN REVIEW — never automatic"
    }

def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("reports", nargs="+", type=pathlib.Path,
                        help="Stage 18 downloaded local feedback JSON files or directories")
    parser.add_argument("--out", type=pathlib.Path, help="optional LOCAL summary JSON (no free text)")
    args = parser.parse_args(argv)
    paths = []
    for path in args.reports:
        paths.extend(sorted(path.glob("*.json")) if path.is_dir() else [path])
    if not paths:
        parser.error("no local volunteer JSON reports found")
    try:
        summary = summarize(load_reports(paths))
    except (InvalidReport, OSError) as exc:
        print(f"INVALID PLAYTEST INPUT: {exc}", file=sys.stderr)
        return 2
    result = json.dumps(summary, indent=2, sort_keys=True) + "\n"
    if args.out:
        args.out.write_text(result, encoding="utf-8")
        print(f"Wrote private local aggregate: {args.out}")
    else:
        print(result, end="")
    return 0

if __name__ == "__main__":
    sys.exit(main())
