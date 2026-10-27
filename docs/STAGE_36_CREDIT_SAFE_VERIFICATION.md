## Verified completion checkpoint — 27 October 2026

The requested real-machine checks have now been run in an organization's tightly guarded temporary Actions jobs, **not** silently marked passed. The 40 declared native acceptance scripts passed on official Godot 4.7.2; software Mesa captured genuine 3D render evidence; the official Windows/Linux desktop exporter and a clean-folder Linux runtime passed. See [full native + Mesa success](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40591298034) and [Windows/Linux export success](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40591829653). The temporary PR-trigger workflows and verification PRs have been removed/closed without merge. Permanent workflows remain manual-only. Stage 36 technical acceptance is complete for native and CI infrastructure; actual Windows physical-device gameplay, art/cultural signoff and commercial V1 acceptance are separate later stages. This verification covered the Stage 38 source eventually merged to main; [GitHub compare shows only documentation additions/notes between tested source and final main](https://github.com/signing-platform-dev/The-price-of-tomorrow/compare/stage38-household-housing-obligations...main).


# Stage 36 — Credit-safe test recovery (27 October 2026)

The repository now lives under `signing-platform-dev`. The personal-account Actions budget was exhausted; at transfer the organization screenshot showed 1,645 of 2,000 monthly minutes unused. **That is a snapshot, not a promise of the current balance.**

## Testing order: cheapest meaningful evidence first

**Zero GitHub Actions minutes:** On a checkout of the appropriate branch, run:

```bash
python3 tools/zero_credit_preflight.py
npm test
python3 -m unittest discover -s tests -p 'test_*.py'
# On the Stage 35 branch, after this preflight script is available there:
python3 tools/zero_credit_preflight.py --staged
bash tools/bootstrap_godot_472_local.sh --through35
```

The last command explicitly downloads and SHA-256-verifies a cached official Godot 4.7.2 Linux x86_64 build **only if explicitly run on a suitable machine**. The preflight and npm tests need neither Godot nor hosted runners. **No one has executed native Godot from this chat environment.**

**Organization minutes only at gates:** If local Godot 4.7.2 and a real PC are unavailable, run ONE targeted manual native workflow dispatch on the final combined PR branch, review failures, repair in batches, then rerun the narrowly failing suite. Do not test each intermediate stacked PR separately and do not run full native + rendered + desktop exports on every commit. Do not restore automatic push/PR triggers. The existing workflows are `workflow_dispatch` only.

### Recommended gates
1. Structural preflight, Node economics and save tests, pure-Python tests: local (0 Actions minutes).
2. Real native parser/import and Stage 28–35 Godot acceptance: prefer local/Codespaces with separate compute costs checked, or ONE manual hosted run near a stable candidate.
3. Real rendered 3D smoke, windows/linux packages: run only once the native gate passes on integrated code. Target-PC human review still mandatory.

### Significant unresolved dependencies
- PRs #37, #39, #40, #41, #42, #43, #44 and #45 are a STACK, not eight tested independent releases.
- PR #36 market cash books was authored independently and overlaps `stall_economy.gd` and `stall_ledger_panel.gd`. Reconcile source-true market deposits, completed cash refunds, wages and retained-stock valuation on the Stage 35 aggregate branch. Do not automatically merge PR #36 over newer work.
- Some CI commands reference a legacy Godot download path. Use SHA-256 verified official `godotengine/godot-builds` package for local acceptance and align hosted tests before a paid dispatch.

The source preflight verifies structural wiring, workflow triggers, basic syntax and referenced test presence only. It does **not** certify simulation correctness, GUI rendering, exports or player acceptance.
