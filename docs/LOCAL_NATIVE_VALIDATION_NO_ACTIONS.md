# Stage 28: Native validation without GitHub Actions minutes

**As of October 27, 2026:** Private-repository GitHub Actions monthly allowance was reported exhausted. All five Actions workflows were intentionally changed to `workflow_dispatch` only in PR #38. **Do not manually trigger them unless you have checked your budget**; manually dispatched Actions still consume billable Actions minutes.

A real native alternative is available in this branch:

```bash
# In a checkout containing project.godot, on your own computer:
GODOT_BIN=/path/to/official/Godot_v4.7.2-stable_linux.x86_64 \
  bash tools/validate_stage28_local.sh --stage28

# Include existing historical native acceptance gates and Node regressions:
GODOT_BIN=/path/to/official/Godot_v4.7.2-stable_linux.x86_64 \
  bash tools/validate_stage28_local.sh --full

# Just list the tests, with no Godot install or test execution:
bash tools/validate_stage28_local.sh --list
```

This script is **not GitHub Actions**, does not call a remote CI endpoint, does not deploy, and does not charge the Actions minute quota. It requires a real executable installation of the **official Godot 4.7.2** engine; other Godot versions are rejected. It imports the project with the real editor, runs the actual Stage 28 native acceptance in headless Godot, and produces logs in a new temporary folder. Full mode also runs `npm test` and every scripted Godot acceptance listed in the repository's `godot-smoke.yml` workflow. **It does not claim any result until the executable actually runs.**

You may use a local Linux/Mac installation, or open a GitHub Codespace manually if your account has access. **Codespaces compute/storage have separate free allowances and charges**, so check Codespaces billing before choosing that option. For Windows, use an appropriate Bash environment and the official Windows Godot 4.7.2 executable (or WSL and the Linux executable). No billing protections or account settings are changed by this script.

## Realistic acceptance gates

1. Real Godot import and headless native Stage 28 acceptance.
2. Regression against older life/save, stock, room and market-society tests (`--full`).
3. Genuine Godot graphical rendering check of the 3D cooperative notice in the relevant environment, using the rendered visual-review test and a human screenshot review.
4. Native Windows and Linux executable exports and at least one manual playthrough verifying menus, focus, contract receipts, weeks, delivery and closing panels.

A passed native script is evidence for **only** the gates it executes. The current pull request must remain **draft/unmerged** until enough actual verification has been performed. No source-only syntax or bracket check is a substitute for running native Godot. Keep a record of the engine's exact version, machine/OS, log path, failing test and head commit SHA.

### Why the no-workflow approach matters

The previous workflow would start long-running engine import, native checks, rendered UI review and two-platform exports on many pull request edits. That depleted the budget rapidly. Local validation avoids **GitHub Actions minutes** but still consumes the CPU and storage of whichever machine runs it. The repository is private; no public exposure is required.

## Stage 29, stacked on Stage 28

The local native runner now also accepts `--stage29` and `--both`. These run the actual Godot `native_stage29_pricing.gd` acceptance alone or **both** Stage 28 and Stage 29 in sequence. `--full` includes them alongside all pre-existing native smoke checks. The scripts do not trigger Actions. Stage 29 changes on the stacked branch are **not proven** by tests written in source; tests must actually execute on an available Godot 4.7.2 machine before merging either pull request. Even after headless native success, review real in-world 3D text, legibility, inputs and desktop export separately.

## Stages 32 and 33: paid staff and worker agency

This source-only development now includes a genuine 3D stall employee, actual future payroll, unpaid-wage departure, and a worker who may refuse overwork or choose paid rest. New native checks are `res://tests/native_stage32_worker_contracts.gd` and `res://tests/native_stage33_worker_agency.gd`.

```bash
# On your own computer with official Godot 4.7.2 available:
GODOT_BIN=/absolute/path/to/Godot_4.7.2 bash tools/validate_stage28_local.sh --pair32-33
# Stacked checks for the whole market-operations series:
GODOT_BIN=/absolute/path/to/Godot_4.7.2 bash tools/validate_stage28_local.sh --through33
# All repository-native checks and available Node regression tests:
GODOT_BIN=/absolute/path/to/Godot_4.7.2 bash tools/validate_stage28_local.sh --full
```

These commands never trigger GitHub Actions. They **cannot be represented as passing until run with the real engine**. Actual 3D interaction and desktop-export smoke tests remain separate release requirements. Workers must not generate passive income or sell unpaid goods, and source-level bookkeeping should reconcile real employee wages in the separately pending Phase A cash-book PR #36.

## New: one-command official Godot bootstrap (Linux x86_64)

Instead of relying on GitHub Actions or a preinstalled Godot, you can **explicitly run this on your own Linux x86_64 computer** from the repository checkout:

```bash
# Runs the current pair, Stages 32 and 33, including the real Godot import:
bash tools/bootstrap_godot_472_local.sh --pair32-33

# Runs all six stages (28–33), with their independent native tests:
bash tools/bootstrap_godot_472_local.sh --through33

# Runs the older smoke suites plus economic JavaScript tests:
bash tools/bootstrap_godot_472_local.sh --full
```

The bootstrap is **opt-in, never triggered automatically**. On the first invocation it downloads the official 77.9 MB Godot 4.7.2 Linux x86_64 archive from the `godotengine/godot-builds` release, compares its SHA-256 to the **publisher's pinned digest** `cadd3204e728a35d3f13adb7fd0d7902636b79f6b95c40c265eb73b6c35329e4`, caches it under the local user's cache directory, and runs the existing genuine headless Godot importer and native acceptance scripts. Cached archives are reverified before reuse. No GitHub Actions, workflow dispatch, hosted CI, deployment, GitHub spending or cloud instance is created by the bootstrap. It needs local `bash`, `curl`, `unzip` and `sha256sum`, plus an initial network download. After caching, the tests themselves can run without a network.

If your computer runs Windows or macOS, download the official **Godot 4.7.2** build for your OS and use `GODOT_BIN=/full/path/to/engine bash tools/validate_stage28_local.sh --pair32-33` (on a compatible shell), or use WSL with the appropriate Linux editor. This Linux download wrapper deliberately refuses unsupported architectures, rather than executing the wrong binary.

**Current honesty gate:** These native and visual tests have *not* run in the chat environment. The supplied model environment has no installed Godot editor and external binary downloads were unsuccessful. This manual local alternative is ready for execution when a suitable machine is available; its presence does **not** mean that the stages have passed.

## Stage 34–35: paid customer tickets and real buyer restitution

On the Stage 35 branch, the same **opt-in SHA-256-pinned local Godot 4.7.2** bootstrap supports two new modes:

```bash
# Actual native Godot economic/3D acceptance tests for BOTH new stages:
bash tools/bootstrap_godot_472_local.sh --pair34-35

# Native tests for ALL dependent stages 28 through 35 in order:
bash tools/bootstrap_godot_472_local.sh --through35

# Existing Godot editor already installed on your own computer:
GODOT_BIN=/absolute/path/to/godot bash tools/validate_stage28_local.sh --pair34-35
```

Nothing in these commands calls GitHub Actions. They require the user's explicit execution on an appropriate local machine, a first-run download from the official publisher if the binary has not been cached, and subsequent native Godot import/test execution. A local run does not by itself verify GPU rendering, keyboard/gamepad responsiveness or Windows/Linux final exports. These stages **have not been native-tested from this chat environment**.
