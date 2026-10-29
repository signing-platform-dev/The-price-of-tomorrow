#!/usr/bin/env bash
# Explicit opt-in LOCAL source-Godot + REAL Mesa/OpenGL screenshot acceptance.
# No GitHub Actions/Codespaces/deployment jobs or remote billing are triggered.
set -Eeuo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."
if [[ ! -f project.godot || ! -f tests/visual_stage42_dialogue_qa.gd ]]; then
  echo "Use a complete checkout of the Stage42 development branch." >&2
  exit 2
fi
engine="${GODOT_BIN:-}"
if [[ -z "$engine" ]]; then
  for command_name in godot4.7.2 godot4 godot; do
    if command -v "$command_name" >/dev/null 2>&1; then
      engine="$(command -v "$command_name")"
      break
    fi
  done
fi
if [[ -z "$engine" || ! -x "$engine" ]]; then
  echo "Exact official Godot 4.7.2 binary is required: set GODOT_BIN." >&2
  exit 2
fi
version="$("$engine" --version | head -n 1)"
case "$version" in
  4.7.2*) ;;
  *) echo "Wrong Godot engine: $version (require 4.7.2)" >&2; exit 2 ;;
esac

output_dir="artifacts/stage42_dialogue"
mkdir -p "$output_dir"
# Only delete output frames produced by this opt-in visual test, never assets.
rm -f "$output_dir"/market_1280x800_*.png \
      "$output_dir"/market_900x620_*.png \
      "$output_dir"/civic_1280x800_*.png \
      "$output_dir"/civic_900x620_*.png

echo "Official local Godot $version; importing assets without Actions minutes."
"$engine" --headless --path . --editor --import --quit
echo "Capturing actual Godot framebuffer (requires functioning OpenGL/Mesa)."
if [[ -z "${DISPLAY:-}" ]]; then
  if ! command -v xvfb-run >/dev/null 2>&1; then
    echo "No DISPLAY and no xvfb-run. Install Xvfb/Mesa or run on a graphical desktop." >&2
    exit 2
  fi
  LIBGL_ALWAYS_SOFTWARE=1 GALLIUM_DRIVER=llvmpipe \
    xvfb-run -a "$engine" --path . --script res://tests/visual_stage42_dialogue_qa.gd
else
  LIBGL_ALWAYS_SOFTWARE=1 GALLIUM_DRIVER=llvmpipe \
    "$engine" --path . --script res://tests/visual_stage42_dialogue_qa.gd
fi

count=0
for hub in market civic; do
  for size in 1280x800 900x620; do
    for shot in before conversation after; do
      frame="$output_dir/${hub}_${size}_${shot}.png"
      if [[ ! -s "$frame" ]]; then
        echo "Missing/empty genuine Godot evidence: $frame" >&2
        exit 1
      fi
      count=$((count + 1))
    done
  done
done
printf 'STAGE42 LOCAL REAL-PIXEL PASS: %s native frames in %s\n' "$count" "$output_dir"
echo "This does not replace human screen, performance, controller or campaign QA."
