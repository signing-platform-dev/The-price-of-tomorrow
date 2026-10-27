## FINAL ENGINE/RENDER/EXPORT CHECKPOINT — 27 October 2026

The latest combined Stage 38 source passed **all 40 declared Godot native acceptance scripts**, native startup/import and actual Mesa visual screenshot QA ([full run 40591298034](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40591298034)). The same source also passed official Linux and Windows x86_64 export, binary format/manifest checks, Linux **exported** executable launch from a clean folder and offline feedback-package integrity ([desktop run 40591829653](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40591829653)). Stage 28's original migration test compared serialized integer and floating-point JSON output verbatim; that test was corrected to compare exact numeric owned quantities, not weaken the conservation requirement. Stage 32 now reports genuine unpaid worker wage claims before lost-stall tenancy when attempting to rehire. Both corrections were rerun in the 40-test passing suite.

All Stages 28–35 and 36/37/38 source was merged to **main** through the original stacked PRs after QA. The independent cashbook draft PR #36 was closed as superseded, avoiding obsolete conflicting logic. Remaining commercial gates: real hardware gameplay, professional asset/character signoff and complete lifetime/story content. All five permanent Actions workflows remain manual-only.


# Stage 37 — source-reconciled 3D market cash book (draft, native verification pending)

**Branch relationship:** this implementation is intentionally stacked on the completed *source code* of Stage 35 (`stage35-real-customer-remedies`). It does not merge or deploy untested work to `main`.

## Actual implementation
- Restores the eight-week read-only financial cashbook from the independent Phase A PR #36 on top of Stages 28–35, without discarding later pricing, stock-cost, employee or buyer-remedy logic.
- Exactly matches canonical `finance.ledger` cash descriptions. Distinguishes original gross sales, paid stock, registration/rent, cooperative dues, real supplier deposits/prepayments/settlement/extension fees, paid compensation, and **actual documented buyer refunds** as their own signed cash outflow.
- Shows unpaid real rent, supplier balances and employee wage claims as obligations but **never** records them as cash already spent; no stock-basis revaluation as profit, no free inventory, no changed RNG, cash, weekly time or social outcomes.
- Adds a scannable, scrollable in-world market book with a capped-80-entry disclaimer and explicit **NOT profit** warnings. Original buyer paid-ticket share is never rewritten by a refund.
- Adds `tests/native_stage37_market_cashbook.gd`: original PR #36 state-preserving financial source tests, migrated-save safety, actual supplier and worker payments, a synthetic signed customer refund trace, and live desk content. Corrects the original PR #36 test's mismatched full `totals` dictionary equality (it forgot supplier/payroll categories even though they were legitimately returned).
- Adds the stage gate to the existing **manual-dispatch-only** Godot workflow, changes Godot retrieval to the SHA-256-verified official release used by the existing local bootstrap, and caches the downloaded engine to avoid repeated waste.

## Zero GitHub Actions minute verification — required before a paid run

```bash
# In a checkout of THIS integration branch on your own device:
python3 tools/zero_credit_preflight.py --staged
npm test
python3 -m unittest discover -s tests -p 'test_*.py'
# When the actual 4.7.2 executable is available locally:
bash tools/bootstrap_godot_472_local.sh --through37
# Optional: run only the new accounting reconciliation test
bash tools/bootstrap_godot_472_local.sh --stage37
# Full historical native regression (separate, longer gate):
bash tools/bootstrap_godot_472_local.sh --full
```

The first three commands consume **zero** GitHub Actions minutes. The last command likewise uses **zero Actions minutes** when run on a local Linux computer; the first run requires an optional source-verified Godot binary download. `--full` includes Stage 37 because it enumerates actual native scripts from the checked-in `godot-smoke.yml`.

If real local Godot cannot be installed, choose the already-existing `Godot 4.7.2 native acceptance gate` workflow and **manually dispatch** it on branch `stage37-cashbook-merged-stages35` with the `suite: market` input. This runs the real importer, startup smoke and Stage 28–35 + Stage 37 tests but **skips all 30 previously accepted legacy suites**. Reserve `suite: full` for a later integration/release checkpoint. Both choices still incur organization Actions minutes; no dispatch was triggered by these commits. When all dependent PRs are ready, use one carefully scoped manual Actions run, or arrange a user-approved different computer/runner. The protected organization minutes are not spent merely by committing or opening this draft PR. Do not merge solely on successful syntax/preflight checks.

## Native test checkpoint — 27 October 2026

Official Godot 4.7.2 imported the integrated Stage 38 checkout without parser/compiler errors, and `res://tests/native_stage37_market_cashbook.gd` reported **STAGE37 PASS**. The same real run passed Stage 35 customer remedies and Stage 38 housing plus Node regressions. Evidence: [GitHub Actions run 40578722398](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40578722398).

Earlier targeted runs exposed an actual **duplicate `kind` declaration** in `MarketCustomerReceipts.availability`, which caused Godot to reject the entire customer receipts class despite `--editor --import --quit` returning exit 0. That defect is now fixed in Stage 35, Stage 37 and Stage 38 branches. A one-off fail-fast verification workflow caught the errors and was removed after a passing run; all normal CI workflows remain manual-only.

This validation covers only these selected native/source suites, **not** complete historical native regression, rendered visual QA, desktop binaries or user playtesting. Draft PRs remain unmerged awaiting complete acceptance.

## Remaining acceptance
- [x] Official Godot 4.7.2 headless parser/import and **targeted** Stage 35 + Stage 37 cashbook acceptance pass on combined Stage 38 branch, including the patched customer-receipt compiler blocker.
- [ ] Run the **complete** Stage 28–37 and Stage 1–27 native regression suites (only targeted tests were executed so far).
- [ ] Render actual 3D stall desk and inspect legibility of accounting lines, market notices, buyer refund interactions and navigation.
- [ ] Export native Linux/Windows smoke builds and test at least one complete market loop.
- [ ] Validate final edge cases: cancelled prepaid supplier orders, wages following closure, refunded complaints after ending a tenancy, partial ledger retention and legacy unknown stock costs.
- [ ] Incorporate any safe independent changes from PR #36, then close its redundant branch only after evidence; do not discard it prematurely.
- [ ] Sequence merging of PRs #37 → #39 → #40 → #41 → #42 → #43 → #44 → #45 → integration PR only after passing actual verification.

**Important:** No paid CI was dispatched and no Godot native/graphical tests were performed within this chat execution environment. This is a genuine source integration and new acceptance suite, not an assertion that the commercial V1 is ready.
