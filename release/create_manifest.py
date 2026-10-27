#!/usr/bin/env python3
"""Record binary SHA256 and provenance; no personal playtest information."""
import datetime
import hashlib
import json
import pathlib
import subprocess
import sys

commit = subprocess.check_output(["git", "rev-parse", "HEAD"], text=True).strip()
for directory in (pathlib.Path(path) for path in sys.argv[1:]):
    files = []
    for file in sorted(directory.iterdir()):
        if file.is_file():
            files.append({
                "name": file.name, "bytes": file.stat().st_size,
                "sha256": hashlib.sha256(file.read_bytes()).hexdigest()
            })
    report = {
        "schema": 1, "title": "The Price of Tomorrow",
        "purpose": "closed volunteer playtest, NOT a release-ready game",
        "engine": "Godot 4.7.2 stable with official release templates",
        "source_commit": commit,
        "platform": "Windows x86_64" if directory.name == "windows" else "Linux x86_64",
        "created_utc": datetime.datetime.now(datetime.timezone.utc).isoformat(),
        "files": files,
        "validated_by": "official Godot native CI and Linux clean-folder smoke",
        "not_validated": [
            "Windows runtime on actual physical Windows hardware",
            "real-user engagement, device frame rate and accessibility",
            "final professional/cultural character and city art approval"
        ],
    }
    (directory / "PLAYTEST_BUILD_MANIFEST.json").write_text(
        json.dumps(report, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8"
    )
    print("Wrote", directory / "PLAYTEST_BUILD_MANIFEST.json")
