# GitHub Actions minute-budget guard — October 27, 2026

**Status:** The owner received a GitHub email stating that 2,000 of 2,000 included Actions minutes had been used and the allowance resets November 1, 2026. This repository is private. The old workflow design automatically launched **four separate** jobs on nearly every 3D pull-request edit, even when the edit was only a comment or a one-line code correction. Additional jobs can incur billable usage or fail to start under a restrictive billing budget. A job that fails without executing its steps is **not evidence that the game's tests failed**.

## Automatic CI is frozen, not deleted

All five GitHub Actions workflows now accept **only** `workflow_dispatch`:

- `test.yml`: Node/narrative/regression and JSON/preview checks.
- `godot-smoke.yml`: native Godot 4.7.2 import, game startup and historical acceptance tests.
- `visual-review.yml`: actual Mesa/virtual-display rendered visual evidence.
- `desktop-playtest.yml`: Godot headless acceptance, verified Linux and Windows desktop exports and playtest package artifacts.
- `stage18-feedback.yml`: privacy-safe offline feedback form validation.

No `push`, `pull_request`, cron, or external status event now starts one of these workflows automatically. Each is separately manually runnable, so one deliberate validation need not launch every costly workflow. Deduplication/cancellation is configured per workflow and branch. Default retention for large 3D/export artifacts is reduced from 14 to 3 days to avoid unnecessary storage.

**Important:** A manual dispatch still consumes paid GitHub Actions minutes. The hard `$0` Actions spending budget and **Stop usage when budget limit is reached** setting, if desired, must be configured by the repository owner on GitHub's Billing and Licensing page. Code and workflows **cannot** change billing settings or guarantee no charges from workflows in other repositories.

## Local/offline validation without Actions minutes

When a suitable local Godot 4.7.2 installation is available, run the checks in your checkout:

```bash
npm test
npm run build:preview
godot --headless --path . --editor --import --quit
godot --headless --path . --script res://tests/native_stage28_forward_contract.gd
# For full historical coverage, inspect .github/workflows/godot-smoke.yml
```

Rendering must be separately tested in a graphical environment, and desktop export cannot be claimed passing without actually producing and smoke-testing both packages. An assistant editing files through the GitHub API does **not** execute local Godot by committing them.

## Before Stage 28 or Phase A is merged

1. Review the new source and preserve existing canonical `LifeState` economics; do not auto-merge economic code solely because it exists on GitHub.
2. If no independent test runner is available, keep the PR open and honestly label **native regression pending**.
3. After the allowance resets and budget is confirmed, dispatch **core first**, then **native smoke** on the PR branch, with rendering/export as separate deliberate gates. Review actual conclusions and logs.
4. Re-enable low-cost, path-filtered PR checks only when future consumption is understood. Keep 3D rendering and full Windows/Linux export manual by default.
5. The independent **cashbook Phase A PR #36** also changes these same workflows; rebase or reconcile against this guard to avoid accidentally restoring automatic Actions on merge.

This is a temporary quota-protection policy, not a substitute for test evidence or a release gate. **Never merge a knowingly broken or untested high-risk economic transition into a final release.**
