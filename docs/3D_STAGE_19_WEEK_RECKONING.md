# 3D Stage 19 — Choosing to spend a week: a consequence-first world interaction

**Implemented gameplay milestone:** The 3D **Advance week** HUD control now opens an explicit, full-screen, keyboard/gamepad-accessible decision card. It does **not** advance a finite life until the player confirms. This is an actual modification of the interactive Godot game, not an offline spreadsheet, QA-only checklist, or a cinematic render.

## Player experience

- **Before committing:** The card shows the current week, age, NC cash and remaining time, a **read-only** approximate next household bill (calculated from existing `data/simulation.json` rules, dependent costs, inflation and current price index), the estimated cash balance **after that bill alone**, and estimated weekly interest **added to existing debt**, when applicable.
- **Uncertainty is explicit:** the same weekly scheduler also applies ongoing business effects, NPC-driven market shifts, delayed civic resolutions, consequences and random events. When the upcoming week crosses a 13-week economic-cycle boundary, the modal warns that even projected household inflation can change before collection. Forecasts are never represented as exact payouts, deterministic future choices, or a morality score.
- **Not yet:** Cancels the overlay with no resource debit, no advance, no RNG consumption, no save mutation and no repeated-current-week side effects. Escape/B closes it too. The full-screen dark scrim prevents activating hidden world buttons.
- **Confirm:** Executes the *existing* authoritative `LifeState.end_week()` through the integrated actual 3D week flow, including household charges, debt interest, independently scheduled people, the Life Threads arc and City Echoes.
- **After committing:** A second view displays the **actual** recorded household expense and authoritative before/after cash, debt, age and available time with the canonical weekly outcome text. This receipt distinguishes the cash net change from the household charge (which might not explain wages, benefits, surprises or losses). Confirm disappears immediately so repeated taps cannot advance another week.
- **Mortality:** The already-implemented finite-life ending, if triggered by a weekly life calculation, still exits to the normal dashboard/legacy end state. Stage 19 never extends a life or rewrites death.

## Architecture and acceptance

- `godot/scripts/week_reckoning.gd`: two source-of-truth adapters. `preview()` reads only the canonical living state and config and has **no save/RNG paths**; `receipt()` reflects actual committed state.
- `godot/scripts/week_reckoning_panel.gd`: a source-authored, dark adult UI with high-contrast controls, closed-loop modal focus, scrollable long-form consequence text and a click-blocking backdrop.
- `godot/scripts/free_roam.gd`: actual physical 3D HUD route is now `week_button → _request_week_advance → _confirm_week_advance → _advance_week`. Existing internal `_advance_week()` remains callable for already established scripted native simulations; the live player button **cannot** bypass the review modal.
- `tests/native_stage19_week_reckoning.gd`: boots real Old Market and tests the HUD button, read-only double-preview/no RNG mutation, safe cancel, active-event refusal, debt/household estimate, true single-week commit, factual modal receipt, double-click disarm, durable finances and year-boundary age warning.
- Both `.github/workflows/godot-smoke.yml` and `.github/workflows/desktop-playtest.yml` now require Stage 19 acceptance, preserving all prior Stage 1–18 tests. The existing Mesa/Xvfb visual-capture pipeline also captures **actual 1280×800 Godot frames** of the upcoming-week panel and post-commit settlement view; these are rendered game UI, not generated promotional images. The packaged desktop builds are still **closed volunteer builds**, not signed consumer releases.

## What Stage 19 does *not* prove

It is a consequential interaction and legibility improvement, **not** the promised full adult 3D art pass, evidence of player satisfaction, or target-device performance validation. Stage 18's real Windows/Linux physical-device and human feedback gates remain open. The design contract is still finite lives, no permanent career selection, opportunity costs, complex independent NPCs, uncertain delayed outcomes and no simplistic moral scoring.
