#!/usr/bin/env python3
"""Reproducible, pinned upstream MIT model fetch. Run ONLY on opt-in QA workers.
Never modify production NPCs or commit huge raw TGA source textures."""
import hashlib
import json
import pathlib
import sys
import urllib.parse
import urllib.request

base = pathlib.Path(__file__).resolve().parent.parent
spec = json.loads((base / "tools/stage43e_sources.json").read_text())
out = base / ".cache/stage43e_raw"
out.mkdir(parents=True, exist_ok=True)
for avatar in spec["avatars"]:
    target = out / avatar["id"]
    for item in avatar["files"]:
        dest = target / item["name"]
        dest.parent.mkdir(parents=True, exist_ok=True)
        path = f'{avatar["source_path"]}/{item["name"]}'
        url = "https://raw.githubusercontent.com/microsoft/Microsoft-Rocketbox/" + (
            spec["upstream_ref"] + "/" + "/".join(urllib.parse.quote(p) for p in path.split("/")))
        if not dest.is_file() or dest.stat().st_size != item["size"]:
            print("Fetching vetted MIT model source", avatar["id"], item["name"], flush=True)
            with urllib.request.urlopen(urllib.request.Request(url,
                    headers={"User-Agent": "ThePriceOfTomorrow-ArtQA/1.0"}), timeout=120) as response:
                with dest.open("wb") as fp:
                    while True:
                        chunk = response.read(1024*1024)
                        if not chunk:
                            break
                        fp.write(chunk)
        data = dest.read_bytes()
        got = hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()
        if got != item["sha"] or len(data) != item["size"]:
            raise SystemExit(f'REJECTED upstream byte mismatch: {path} got {got}, size {len(data)}')
        print("Verified exact public Git blob", item["name"], got, flush=True)
print("Verified ALL pinned upstream avatar sources. No external unlicensed assets.")
