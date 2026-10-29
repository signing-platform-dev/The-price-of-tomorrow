#!/usr/bin/env bash
# OPTIONAL manual execution on a Linux x86_64 computer. Downloads the
# exact official Godot 4.7.2 editor if absent. Uses ZERO GitHub Actions.
# This script never changes remote billing, dispatches Actions, creates a
# Codespace, deploys a build, or silently downloads without being invoked.
set -Eeuo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."
mode="${1:---pair34-35}"
case "$mode" in
  --pair32-33|--pair34-35|--through33|--through35|--through37|--stage32|--stage33|--stage34|--stage35|--stage37|--stage38|--stage39|--stage40|--stage41|--stage42|--stage43|--stage43c|--stage43d|--through38|--through39|--through40|--through41|--full|--list) ;;
  *) printf 'Usage: bash tools/bootstrap_godot_472_local.sh [--stage43d|--stage43c|--stage43|--stage42|--stage41|--through41|--full|--list]\n' >&2; exit 2 ;;
esac
if [[ "$mode" == --list ]]; then
  exec bash tools/validate_stage28_local.sh --list
fi
if [[ "$(uname -s)" != "Linux" || "$(uname -m)" != "x86_64" ]]; then
  printf 'The pinned package is for Linux x86_64 only. For your OS, install official Godot 4.7.2 manually and set GODOT_BIN.\n' >&2
  exit 2
fi
if [[ -n "${GODOT_BIN:-}" ]]; then
  printf 'Using user-selected Godot engine %s (native test runner checks version).\n' "$GODOT_BIN"
  exec bash tools/validate_stage28_local.sh "$mode"
fi
for tool in curl sha256sum unzip; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    printf 'Missing %s. Install this local utility first; no cloud workflow was started.\n' "$tool" >&2
    exit 2
  fi
done

cache="${XDG_CACHE_HOME:-${HOME:-/tmp}/.cache}/the-price-of-tomorrow/godot-4.7.2"
archive="$cache/Godot_v4.7.2-stable_linux.x86_64.zip"
engine="$cache/Godot_v4.7.2-stable_linux.x86_64"
expected_sha="cadd3204e728a35d3f13adb7fd0d7902636b79f6b95c40c265eb73b6c35329e4"
source_url="https://github.com/godotengine/godot-builds/releases/download/4.7.2-stable/Godot_v4.7.2-stable_linux.x86_64.zip"

mkdir -p "$cache"
if [[ ! -f "$archive" ]]; then
  printf 'Manually requested first-run local download of Godot 4.7.2 (~78 MB).\n'
  part="$archive.part.$$"
  trap 'rm -f "$part"' EXIT
  curl --fail --location --show-error --retry 2 --connect-timeout 15 \
    --output "$part" "$source_url"
  # Official GitHub release asset digest from godotengine/godot-builds.
  printf '%s  %s\n' "$expected_sha" "$part" | sha256sum --check --status || {
    printf 'REJECTED: downloaded Godot did not match the pinned official SHA-256.\n' >&2
    exit 1
  }
  mv "$part" "$archive"
  trap - EXIT
fi

# Verify the cached source package on EVERY run, not just first download.
printf '%s  %s\n' "$expected_sha" "$archive" | sha256sum --check --status || {
  printf 'REJECTED: cached engine package failed SHA-256 verification. Remove it and rerun.\n' >&2
  exit 1
}
if [[ ! -x "$engine" ]]; then
  unzip -o -q "$archive" -d "$cache"
  if [[ ! -f "$engine" ]]; then
    printf 'REJECTED: the verified archive contains no expected official Linux editor.\n' >&2
    exit 1
  fi
  chmod u+x "$engine"
fi
printf 'Offline-capable native validation using pinned official Godot 4.7.2.\n'
printf 'No GitHub Actions minutes or hosted workflow jobs are used by this script.\n'
exec env GODOT_BIN="$engine" bash tools/validate_stage28_local.sh "$mode"
