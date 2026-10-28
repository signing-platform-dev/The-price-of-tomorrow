## Real engine acceptance and merge — 28 October 2026

The first native run found a genuine source defect: all sixteen authored scenes lacked the canonical `title` field and Godot raised `Invalid access to property 'title'` on `LifeState.event_choice`. The defect was fixed for every scene and the Python validator now explicitly requires all titles.

A subsequent bounded official Godot 4.7.2 run succeeded: https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40606372033 . It passed the stdlib story integrity check, npm suite, strict real Godot parser/import, and native **STAGE38 PASS**, **STAGE39 PASS** and **STAGE40 PASS** on the combined code. The temporary automation trigger was removed and its test-only PR closed without merge. Stage 39's 16 stories/48 choices are **now merged to `main` through PR #58**; that does not mean the full commercial storyline is complete. Stage 40's world-space boards remain separate PR #61 pending rendered/human QA.

# Stage 39 — The lives that continue after the harbor decision
**Source implementation, not a complete commercial narrative.**
27 October 2026 — This work is intentionally stacked on the draft Stage 38 named-family-NPC memory PR. All changed source is in GitHub; no GitHub Actions workflows were dispatched.

## Authored new playable material

Added `data/lifetime_continuation.json` with **16 new choice-driven scenes and 48 distinct written options**. All scenes use the existing canonical event resolver, `cost`-based finite time, real `requirements.money` for expenses, actual saved event `seen_events`, persistent choice flags, named NPC relationships, and the existing four named life acts. No direct positive cash, free inventory, fake guaranteed jobs, morality points or sequel cliffhanger is created.

The three starting households receive **different histories**, without being assigned a permanent profession: Mira's clinic wages for the working family, a water-damaged consignment for the trader family, and the missing council-minute amendment for the civil-servant family. These scenes feed separate second-act dilemmas at ages 32–45 and third-act reckonings at ages 53–68. All paths remain playable in any career and depend on what the player actually encountered earlier.

All four **actual** harbor verdicts now create different early-adult consequences at weeks 80–240: an oversight panel that omits informal tenants, a lawful suspension that still withholds workers' pay, the completed road's contested transport benefits, or a revised corridor dividing the same ward. These are different events, not four cosmetic dialogue labels. Their flags can open two later cross-thread cases about evidence of informal tenancy and the competing archives of the road. A late-life letter/box event at ages 74–100 has three non-scored resolutions.

## Game integration

`LifeState._init` loads the new anthology into the same existing event list. The existing `available_events` now respects optional `backgrounds` and `harbor_outcomes` arrays without altering old events. It already honors location, age, week, prerequisites, `when_any` and previous events; those gates jointly prevent false routes and duplicate replay. The existing story choice method preserves consequences, flags, relationships, time and ordinary save/load; the new scenes are `arc: "life"`.

The Chronicle tab now hides stories for other households, false harbor endings, and later sequences whose prerequisites the player did not experience. The legacy archive adds **conditionally witnessed** voices only for actual lifetime events, including family payroll, trader invoices, the council record, newspaper archives, or the final letter. It never fabricates an unplayed story.

## Budget-safe verification

The connected GitHub source was checked **without Actions minutes** for JSON parse, all 16 IDs being distinct from the existing 81 events, 48 unique choice flags, valid branch preconditions, matching starting households and four existing resolution keys, cash expense affordability, Chronicle filtering, and manual-only workflows. No errors were found in these static checks.

Two new commands/tests are available for actual checkout:
```bash
# Python standard library, zero GitHub Actions minutes:
python3 tools/check_lifetime_continuation.py
# On local Godot 4.7.2 Linux setup, zero Actions minutes:
# bootstrap the official engine once and execute the new native test.
bash tools/bootstrap_godot_472_local.sh --full
```
The manual-only native workflow also runs `tests/native_stage39_lifetime_continuation.gd`, checking all three initial households, four divergent harbor outcomes, read-only story availability, delayed consequences at later ages, persisted choices, no invented cash, and finite-life witness records.

**NOT YET VERIFIED:** the latest Stage 38 Mira-memory additions and Stage 39 GDScript have NOT been run in the real Godot engine. A future **single bundled native checkpoint**, rather than testing every source commit, must pass before either PR is merged. Prior 40/40 native, Mesa, and exported desktop checks covered the previous **main**, not this new source.

## Remaining whole Stage 39 acceptance

This is a genuinely implemented narrative increment, not the complete 8–12 hour game. Remaining: story editing and localization, much larger branching cast interactions, NPC schedules across full lifespan, central crisis direct 3D playable scenes, route-length measurement, time-skip fairness and closure, contradictory endings with cultural/editorial review, and human playthrough testing across origins and careers. Stage 39 stays OPEN until that work passes its gate.
