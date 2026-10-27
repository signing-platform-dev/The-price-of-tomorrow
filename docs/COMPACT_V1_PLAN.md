# The Price of Tomorrow — compact execution plan after Stage 26

**Checkpoint, 27 October 2026:** Stage 26 is merged. All four required pull-request checks passed (narrative/simulation, native Godot 4.7.2, real Mesa rendered review, reproducible Windows/Linux desktop package). The story-rich 8–12-hour commercial 1.0 is **not finished**. Evidence: PR #34, merge `a6b0353`. This plan supersedes **future micro-stage numbering**, but preserves every gameplay constraint and already merged system. The original `docs/ROADMAP.md` remains a historical design record.

## Phase A — Consequential playable life and economy (begun; NOT done)

Bundle related work into one coherent, testable package rather than one tiny stage per interaction:
- A truthful in-world eight-week market book (Stage 27 increment), stock-versus-receipts/paid rent/arrears accounting, accessible price information and warning about inventory, household bills and debt; do not invent free rewards.
- Meaningful supplier/counterparty choices, merchant operating setbacks, family/time trade-offs and delayed NPC effects all **backed by the same canonical state**. Expand real character commitments rather than build disconnected minigames.
- One complete economic and civic loop playable in 3D and observed over meaningful weeks, with genuine loss and irreversible consequences.

**Acceptance:** cancellable action previews, correct source ledger, state migration, finite-time/cash conservation, coherent contact/NPC follow-up, no duplicate commits, Godot engine, rendered and desktop export tests green. At least one actual human 30–60-minute playtest still needed for subjective approval.

## Phase B — Entire authored lifetime, story and city

- Connect Becoming / Choosing / Consequences / Reckoning into a meaningful lifetime arc, including multiple biographies, family care, health/mortality, career pivots, politics, civic failure, and conflicting legacy outcomes.
- Author, edit and integrate major crisis routes (at least three genuine approaches and two meaningfully different resolutions); give individual consequences to the nine existing leads and selectively expand the cast toward the original ~20-person target.
- Turn three navigable 3D hubs into a credible connected society and add only city locations needed for substantive playable choices. Maintain novel/game canon alignment without publishing novel spoilers.
- Expand and cross-check narrative event/decision coverage, save migration and contradictory route tests against the original 120–180 event/30–50 choice **targets**, refined by playtesting; not an artificial completion number.

**Acceptance:** all three starting-background routes can finish a life, real different endings and relationships persist after reload, a full-life test matrix and edited dialogue pass, and the desired ~8–12-hour first-life scope is tested with people.

## Phase C — Cohesive commercial visuals and player experience

- Professionally art-direct a recognizable, mature fictional African city: rights-cleared architecture, fitting garments, diverse adult faces/hair, animation, atmosphere and audio. Today's CC0/low-poly visuals are explicitly **temporary**.
- Improve readable cinematic oblique camera, proper indoor navigation, prompts, inventory/menu responsiveness, keyboard/gamepad UI and quality settings. Benchmark on **real target Windows/Linux PCs**, not just Mesa runners; consider mobile only against an agreed target, not as a substitute for PC acceptance.
- Run cultural, narrative, accessibility and economic authenticity reviews; retain artist provenance/licensing for every imported asset.

**Acceptance:** accepted visual reference screens for each major 3D hub, verifiable asset rights, stable real-device performance, full keyboard/controller testing and review signoffs. Professional asset creation and physical test access may require user resources/approval.

## Phase D — Closed alpha, beta and complete 1.0 release

- Reproducible playtest builds and independent closed tests, 30–60-min sessions plus full-life endurance, contradictions/economic edge-case repair, UX/accessibility/graphics defect triage.
- Validate first-life playtime, meaningful choices and ending completeness; preserve offline single-player and one finite life.
- Packaging, release-readiness, legal rights, store materials, regression CI and distributable commercial candidate for signed-off desktop platforms.

**Acceptance:** no release-blocking crashes, rights or narrative holes, representative player experience accepted, production packaging verified. Only then label Version 1.0. User's broken computer is not a blocker to producing code/CI in GitHub, but **does** constrain independent physical-device playtesting.

## Delivery discipline

Each phase contains multiple previously tiny stages and can involve many substantial tasks before a progress message. Do not confuse elapsed time with completion. Code/build/test/merge in safe working branches. Never report CI success before seeing it. Pause for human decisions only when genuinely necessary (e.g., canon approval, licensed art procurement, target-PC tests, release). The novel and free serial remain separate coordinated creative tracks.
