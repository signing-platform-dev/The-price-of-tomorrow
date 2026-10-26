# Stage 2 acceptance report — Living Society 0.2

## Shipped in source

- `data/simulation.json`: offline balance data for **four salaried positions**, **three owned enterprises**, four-week NPC decisions, seasonal economy, delayed consequences, credit and inflation. All values are fictional design parameters.
- `web/engine.js`: seeded deterministic state transitions; hours/energy, employment applications and shifts, business startups/management/closure and operating cash flow, credit limit and repayment, debt interest, household inflation, independent NPC routes and agendas, relationship conversations, buffered civic variables, delayed consequences, health/stress, age and life phases, v1-to-v2 save migration.
- `web/app.js` + CSS: **Economy** and **People** tabs with working finance controls, NPC interactions, news and ledger. Mobile layout exercised in headless Chromium via `page.set_content` because direct navigation was blocked in this environment.
- `godot/scripts/life_state.gd` + `godot/scripts/main.gd`: equivalent in-engine action families and UI panels, `simulation.json` reader and schema migration. Godot runtime **NOT tested** because the binary is unavailable here.
- `tools/build_preview.mjs`: generate a single standalone HTML playable preview from the same tested JSON and JS. It does not require a server or network.
- `tests/test_engine.mjs` and `tests/test_society.mjs`: **24** successful deterministic Node assertions including job hours, finances, repayment, NPC autonomy, delayed consequences, seed replay, 2-year economic simulation and save migration.

## Scope boundaries: honesty about what this is

Stage 2 is still a **systems foundation**. It does not yet contain the complete career/political progression ladder, marriage/relationships arc, full-life mortality and legacy, four finished 3D locations or 8–12 hours of edited playable narrative. Scripted NPC behavior uses seeded state machines, not large language model inference. The current economy omits wages taxation, detailed housing market, dependent children, enterprise employees, currency trading and institutional budget ledgers. These require later review and development.

Health and stress now progress but do **not** cause permanent death in this stage. Multiple life phases are implemented as temporal state categories, not complete narrative acts.

## Product invariants

1. No preselected career; recruitment gates are earned through skills and connections.
2. Time, energy and money cannot be silently refunded after a decision.
3. Salary requires spending time at the job's district; unworked shifts earn nothing.
4. A venture that is neglected can lose money while still incurring costs.
5. Debt principal and interest are distinct from available cash.
6. NPC movements and institutional actions occur without player commands.
7. Major choices schedule delayed consequences which cannot resolve twice.
8. There is **no morality score**, guaranteed reward for virtue or universal success rating.
9. Existing Stage-1 browser saves automatically migrate to schema 2.
10. The current fictional country, currency and character names remain subject to novelist/game canon signoff.

## Next Stage 3 gate

Build a polished **45–90 minute dramatic vertical slice**, complete with one politically/economically complex conflict that has three credible approaches, character-specific reactions, persistent institutional effects and two different resolutions. Add Godot headless CI and actual Android/PC runtime inspection before asserting native stability.

A complete Version 1 still needs full lifetime to end-of-life/legacy closure and considerable authored narrative content.
