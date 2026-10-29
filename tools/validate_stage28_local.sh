#!/usr/bin/env bash
# Native Godot validation WITHOUT GitHub Actions. Run on a local Linux/Mac
# machine or an explicitly opened Codespace (Codespaces has separate quotas).
# Nothing in this script starts a workflow, publishes artifacts or deploys.
set -Eeuo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

mode="${1:---stage28}"
case "$mode" in
  --stage28|--stage29|--stage30|--stage31|--stage32|--stage33|--stage34|--stage35|--stage37|--stage38|--stage39|--stage40|--stage41|--stage42|--stage43|--stage43c|--stage43d|--both|--through31|--pair32-33|--pair34-35|--through33|--through34|--through35|--through37|--through38|--through39|--through40|--through41|--full|--list) ;;
  *) printf 'Usage: %s [--pair34-35|--through37|--through35|--stage34|--stage35|--pair32-33|--through33|--full|--list]\n' "$0" >&2; exit 2 ;;
esac

smoke=.github/workflows/godot-smoke.yml
if [[ ! -f "$smoke" || ! -f project.godot ]]; then
  printf 'Run from an intact The Price of Tomorrow repository checkout.\n' >&2
  exit 2
fi
stage28_test=res://tests/native_stage28_forward_contract.gd
stage29_test=res://tests/native_stage29_pricing.gd
stage30_test=res://tests/native_stage30_fifo_stock_cost.gd
stage31_test=res://tests/native_stage31_physical_stocktake.gd
stage32_test=res://tests/native_stage32_worker_contracts.gd
stage33_test=res://tests/native_stage33_worker_agency.gd
stage34_test=res://tests/native_stage34_customer_receipts.gd
stage35_test=res://tests/native_stage35_customer_remedies.gd
stage37_test=res://tests/native_stage37_market_cashbook.gd
stage38_test=res://tests/native_stage38_housing.gd
stage39_test=res://tests/native_stage39_lifetime_continuation.gd
stage40_test=res://tests/native_stage40_world_story_board.gd
stage40_home_test=res://tests/native_stage40_walkable_home.gd
stage40_industry_test=res://tests/native_stage40_harbor_press.gd
stage41_test=res://tests/native_stage41_readable_transit.gd
stage41_roof_test=res://tests/native_stage41_rooflines.gd
stage41_camera_test=res://tests/native_stage41_camera_modes.gd
stage41_follow_test=res://tests/native_stage41_close_follow.gd
stage41_conversation_test=res://tests/native_stage41_spatial_conversations.gd
stage41_performance_test=res://tests/native_stage41_conversation_performance.gd
stage41_face_test=res://tests/native_stage41_facial_performance.gd
stage42_screen_test=res://tests/native_stage42_conversation_readability.gd
stage42_choices_test=res://tests/native_stage42_choice_legibility.gd
stage42_responsive_test=res://tests/native_stage42_responsive_dialogue.gd
stage43_facade_test=res://tests/native_stage43_facade_realism.gd
stage43b_human_test=res://tests/native_stage43b_human_presence.gd
stage43c_anatomy_test=res://tests/native_stage43c_anatomical_character.gd
stage43d_realstaff_test=res://tests/native_stage43d_real_skinned_staff.gd
if [[ ! -f "${stage28_test#res://}" || ! -f "${stage29_test#res://}" || ! -f "${stage30_test#res://}" || ! -f "${stage31_test#res://}" || ! -f "${stage32_test#res://}" || ! -f "${stage33_test#res://}" || ! -f "${stage34_test#res://}" || ! -f "${stage35_test#res://}" || ! -f "${stage37_test#res://}" || ! -f "${stage38_test#res://}" || ! -f "${stage39_test#res://}" || ! -f "${stage40_test#res://}" || ! -f "${stage40_home_test#res://}" || ! -f "${stage40_industry_test#res://}" || ! -f "${stage41_test#res://}" || ! -f "${stage41_roof_test#res://}" || ! -f "${stage41_camera_test#res://}" || ! -f "${stage41_follow_test#res://}" || ! -f "${stage41_conversation_test#res://}" || ! -f "${stage41_performance_test#res://}" || ! -f "${stage41_face_test#res://}" || ! -f "${stage42_screen_test#res://}" || ! -f "${stage42_choices_test#res://}" || ! -f "${stage42_responsive_test#res://}" || ! -f "${stage43_facade_test#res://}" || ! -f "${stage43b_human_test#res://}" || ! -f "${stage43c_anatomy_test#res://}" || ! -f "${stage43d_realstaff_test#res://}" ]]; then
  printf 'Missing one or more Stage 28–43D native acceptance sources.\n' >&2
  exit 2
fi

if [[ "$mode" == --list ]]; then
  printf 'QUICK native acceptance: %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s\n' "$stage28_test" "$stage29_test" "$stage30_test" "$stage31_test" "$stage32_test" "$stage33_test" "$stage34_test" "$stage35_test" "$stage37_test" "$stage38_test" "$stage39_test" "$stage40_test" "$stage40_home_test" "$stage40_industry_test" "$stage41_test" "$stage41_roof_test" "$stage41_camera_test" "$stage41_follow_test" "$stage41_conversation_test" "$stage41_performance_test" "$stage41_face_test" "$stage42_screen_test" "$stage42_choices_test" "$stage42_responsive_test" "$stage43_facade_test" "$stage43b_human_test" "$stage43c_anatomy_test" "$stage43d_realstaff_test"
  printf 'FULL native smoke test list from the repository workflow:\n'
  grep -oE 'res://tests/[[:alnum:]_./-]+\.gd' "$smoke" | sort -u
  exit 0
fi

engine="${GODOT_BIN:-}"
if [[ -z "$engine" ]]; then
  for cmd in godot4.7.2 godot4 godot; do
    if command -v "$cmd" >/dev/null 2>&1; then
      engine="$(command -v "$cmd")"
      break
    fi
  done
fi
if [[ -z "$engine" || ! -x "$engine" ]]; then
  printf 'Godot 4.7.2 not found. Install the official engine and supply:\n' >&2
  printf '  GODOT_BIN=/absolute/path/to/Godot_v4.7.2-stable_linux.x86_64 bash tools/validate_stage28_local.sh\n' >&2
  printf 'No GitHub Actions workflow was started.\n' >&2
  exit 2
fi
version="$("$engine" --version | head -n 1)"
case "$version" in
  4.7.2*) ;;
  *) printf 'Expected Godot 4.7.2; found %s. Native results would not match the stage gate.\n' "$version" >&2; exit 2 ;;
esac

log_dir="$(mktemp -d "${TMPDIR:-/tmp}/tpt-stage28-native.XXXXXXXX")"
printf 'Validating with %s (%s)\nLogs: %s\n' "$engine" "$version" "$log_dir"
failed=0
passed=0
run() {
  local name="$1"; shift
  printf '\n=== RUN %s ===\n' "$name"
  if "$@" >"$log_dir/$name.log" 2>&1; then
    printf 'PASS %s\n' "$name"
    passed=$((passed+1))
  else
    printf 'FAIL %s (details in %s/%s.log)\n' "$name" "$log_dir" "$name" >&2
    tail -n 35 "$log_dir/$name.log" >&2 || true
    failed=$((failed+1))
  fi
}

# Parse/import all project scripts and assets before any tests. This alone
# is NOT proof that the scene's runtime transitions work.
run editor-import "$engine" --headless --path . --editor --import --quit

if [[ "$mode" == --full ]]; then
  if command -v npm >/dev/null 2>&1; then
    run node-economic-regression npm test
  else
    printf 'SKIPPED npm regression: npm is not installed.\n' >&2
    failed=$((failed+1))
  fi
  while IFS= read -r script; do
    [[ -f "${script#res://}" ]] || { printf 'Missing %s\n' "$script" >&2; failed=$((failed+1)); continue; }
    label="native-$(basename "$script" .gd)"
    run "$label" "$engine" --headless --path . --script "$script"
  done < <(grep -oE 'res://tests/[[:alnum:]_./-]+\.gd' "$smoke" | sort -u)
else
  if [[ "$mode" == --stage28 || "$mode" == --both || "$mode" == --through31 || "$mode" == --through33 || "$mode" == --through34 || "$mode" == --through35 || "$mode" == --through37 || "$mode" == --through38 || "$mode" == --through39 || "$mode" == --through40 || "$mode" == --through41 ]]; then
    run native-stage28 "$engine" --headless --path . --script "$stage28_test"
  fi
  if [[ "$mode" == --stage29 || "$mode" == --both || "$mode" == --through31 || "$mode" == --through33 || "$mode" == --through34 || "$mode" == --through35 || "$mode" == --through37 || "$mode" == --through38 || "$mode" == --through39 || "$mode" == --through40 || "$mode" == --through41 ]]; then
    run native-stage29 "$engine" --headless --path . --script "$stage29_test"
  fi
  if [[ "$mode" == --stage30 || "$mode" == --through31 || "$mode" == --through33 || "$mode" == --through34 || "$mode" == --through35 || "$mode" == --through37 || "$mode" == --through38 || "$mode" == --through39 || "$mode" == --through40 || "$mode" == --through41 ]]; then
    run native-stage30 "$engine" --headless --path . --script "$stage30_test"
  fi
  if [[ "$mode" == --stage31 || "$mode" == --through31 || "$mode" == --through33 || "$mode" == --through34 || "$mode" == --through35 || "$mode" == --through37 || "$mode" == --through38 || "$mode" == --through39 || "$mode" == --through40 || "$mode" == --through41 ]]; then
    run native-stage31 "$engine" --headless --path . --script "$stage31_test"
  fi
  if [[ "$mode" == --stage32 || "$mode" == --pair32-33 || "$mode" == --through33 || "$mode" == --through34 || "$mode" == --through35 || "$mode" == --through37 || "$mode" == --through38 || "$mode" == --through39 || "$mode" == --through40 || "$mode" == --through41 ]]; then
    run native-stage32 "$engine" --headless --path . --script "$stage32_test"
  fi
  if [[ "$mode" == --stage33 || "$mode" == --pair32-33 || "$mode" == --through33 || "$mode" == --through34 || "$mode" == --through35 || "$mode" == --through37 || "$mode" == --through38 || "$mode" == --through39 || "$mode" == --through40 || "$mode" == --through41 ]]; then
    run native-stage33 "$engine" --headless --path . --script "$stage33_test"
  fi
  if [[ "$mode" == --stage34 || "$mode" == --pair34-35 || "$mode" == --through34 || "$mode" == --through35 || "$mode" == --through37 || "$mode" == --through38 || "$mode" == --through39 || "$mode" == --through40 || "$mode" == --through41 ]]; then
    run native-stage34 "$engine" --headless --path . --script "$stage34_test"
  fi
  if [[ "$mode" == --stage35 || "$mode" == --pair34-35 || "$mode" == --through35 || "$mode" == --through37 || "$mode" == --through38 || "$mode" == --through39 || "$mode" == --through40 || "$mode" == --through41 ]]; then
    run native-stage35 "$engine" --headless --path . --script "$stage35_test"
  fi
  if [[ "$mode" == --stage37 || "$mode" == --through37 || "$mode" == --through38 || "$mode" == --through39 || "$mode" == --through40 || "$mode" == --through41 ]]; then
    run native-stage37 "$engine" --headless --path . --script "$stage37_test"
  fi
  if [[ "$mode" == --stage38 || "$mode" == --through38 || "$mode" == --through39 || "$mode" == --through40 || "$mode" == --through41 ]]; then
    run native-stage38 "$engine" --headless --path . --script "$stage38_test"
  fi
  if [[ "$mode" == --stage39 || "$mode" == --through39 || "$mode" == --through40 || "$mode" == --through41 ]]; then
    run native-stage39 "$engine" --headless --path . --script "$stage39_test"
  fi
  if [[ "$mode" == --stage40 || "$mode" == --through40 || "$mode" == --through41 ]]; then
    run native-stage40 "$engine" --headless --path . --script "$stage40_test"
    run native-stage40-home "$engine" --headless --path . --script "$stage40_home_test"
    run native-stage40-industry "$engine" --headless --path . --script "$stage40_industry_test"
  fi
  if [[ "$mode" == --stage41 || "$mode" == --through41 || "$mode" == --stage42 ]]; then
    run native-stage41 "$engine" --headless --path . --script "$stage41_test"
    run native-stage41-roofline "$engine" --headless --path . --script "$stage41_roof_test"
    run native-stage41-camera "$engine" --headless --path . --script "$stage41_camera_test"
    run native-stage41-follow "$engine" --headless --path . --script "$stage41_follow_test"
    run native-stage41-conversation "$engine" --headless --path . --script "$stage41_conversation_test"
    run native-stage41-performance "$engine" --headless --path . --script "$stage41_performance_test"
    run native-stage41-face "$engine" --headless --path . --script "$stage41_face_test"
  fi
  if [[ "$mode" == --stage42 ]]; then
    run native-stage42-screen "$engine" --headless --path . --script "$stage42_screen_test"
    run native-stage42-choices "$engine" --headless --path . --script "$stage42_choices_test"
    run native-stage42-responsive "$engine" --headless --path . --script "$stage42_responsive_test"
  fi
  if [[ "$mode" == --stage43 ]]; then
    # Stage43 art must preserve the Stage41 roof silhouettes and the
    # Stage42 world/dialogue UI state; no full economic suite needed here.
    run native-stage41-roofline "$engine" --headless --path . --script "$stage41_roof_test"
    run native-stage42-screen "$engine" --headless --path . --script "$stage42_screen_test"
    run native-stage43-facade "$engine" --headless --path . --script "$stage43_facade_test"
  fi
  if [[ "$mode" == --stage43c ]]; then
    run native-stage41-face "$engine" --headless --path . --script "$stage41_face_test"
    run native-stage41-performance "$engine" --headless --path . --script "$stage41_performance_test"
    run native-stage43b-human "$engine" --headless --path . --script "$stage43b_human_test"
    run native-stage43c-anatomy "$engine" --headless --path . --script "$stage43c_anatomy_test"
  fi
  if [[ "$mode" == --stage43d ]]; then
    run native-stage11-real-glb "$engine" --headless --path . --script res://tests/native_stage11_skinned_humanoid.gd
    run native-stage13-skinned-clothes "$engine" --headless --path . --script res://tests/native_stage13_skinned_clothes.gd
    run native-stage41-faces "$engine" --headless --path . --script "$stage41_face_test"
    run native-stage43b-street "$engine" --headless --path . --script "$stage43b_human_test"
    run native-stage43d-workers "$engine" --headless --path . --script "$stage43d_realstaff_test"
  fi
fi

printf '\nNative suite: %d passed, %d failed. Logs: %s\n' "$passed" "$failed" "$log_dir"
if [[ "$failed" -ne 0 ]]; then
  printf 'NOT VERIFIED — do not merge unverified development changes.\n' >&2
  exit 1
fi
printf 'Native checks passed on this machine. Rendered visual and desktop export QA are SEPARATE gates.\n'
