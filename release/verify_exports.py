#!/usr/bin/env python3
"""Reject fake/empty Godot desktop packages before anyone is given a build."""
import pathlib
import sys

if len(sys.argv) != 3:
    raise SystemExit("Usage: verify_exports.py <linux-directory> <windows-directory>")
linux, windows = (pathlib.Path(p) for p in sys.argv[1:])
targets = [
    (linux / "ThePriceOfTomorrow.x86_64", b"\x7fELF", 8000000),
    (windows / "ThePriceOfTomorrow.exe", b"MZ", 8000000),
    (linux / "ThePriceOfTomorrow.pck", b"GDPC", 200000),
    (windows / "ThePriceOfTomorrow.pck", b"GDPC", 200000),
]
for file, magic, minimum in targets:
    if not file.is_file() or file.stat().st_size < minimum:
        raise SystemExit(f"Missing or implausibly small real export: {file}")
    with file.open("rb") as reader:
        prefix = reader.read(len(magic))
    if prefix != magic:
        raise SystemExit(f"Unexpected binary format: {file} ({prefix.hex()})")
    print(f"VERIFIED {file} {file.stat().st_size:,} bytes")
print("Stage 17 exports have valid Linux/Windows executable + Godot PCK signatures.")
