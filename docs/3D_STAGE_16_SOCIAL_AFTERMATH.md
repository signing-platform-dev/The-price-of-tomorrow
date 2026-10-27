# Stage 16 — City Echoes: Consequences Between Encounters

**Implementation:** Godot 4.7.2 gameplay code, not just narrative planning. After *actually* speaking with someone, the player can witness what independently changes between meetings. Observations are persisted across district travel and game reload. The player does **not** receive free rewards or a narrative claim that they caused an independent NPC decision.

## Player experience

An optional **City echoes [F4]** panel in the playable 3D world shows verified events from the canonical weekly simulation. It starts **empty** with a new life. The protagonist must meet an actual person (spend genuine conversation time and accept the relationship consequences) before that person's later public behavior appears in the personal chronicle.

Two currently supported forms are:
1. **Economic public action.** If the real market society signal says Nia and Tarek renegotiated small-trader credit, and the player previously spoke to either, that precise signal is cited. The underlying price, terms and trader behavior are owned by `LifeState`; the chronicle doesn't decide their behavior.
2. **Schedules and independent public movement.** When a previously met character actually changes district via `_process_npcs()`, the player may see a dated, true whereabout update. A recorded `last_move` may be noted, but the report clearly says its motive is unknown. No imagined romance, retaliation, recognition or kindness is inserted.

A later encounter with that NPC incorporates the most recent relevant verified change into the existing nine-voice Stage 15 dialogue. A separate F4 journal lets the player understand that people lead lives when they are not near the camera. F2 Life Threads, existing civic petitions, occupations and the single finite life remain unaffected.

## Source-of-truth guarantees

`godot/scripts/social_aftermath.gd` reads only canonical `s.npcs.<id>.district`, `last_move`, real prior `memories`, `s.city.market_society.signals`, real game week, and name metadata from `data/world.json`. It introduces an **additive** `s.social_aftermath` record with an old-week baseline and up to **48** witnessed entries. Every entry stores its true source field, week, involved NPC IDs and `caused_by_player=false`; events aren't inserted when no actual state change or relevant prior NPC contact exists. Duplicate calls in the same week are ignored.

`godot/scripts/city_echo_panel.gd` builds the compact responsive F4 read-only list. It can be opened with either keyboard or the screen button, and voluntarily closed without time or money. It hides when an NPC is speaking, never blocks a mandatory story branch and doesn't displace F2. It never transmits data, identifies the player externally, samples location, or shares private content.

A saved life made before Stage 16 starts with an empty observation baseline; **we don't reconstruct a fake history**. If a dashboard advances the real week before the player returns to 3D, the saved earlier observation may reconcile once on reentry. Although the chronicle notices certain important public changes, it doesn't simulate individual motives or confirm a causal chain unless the original engine explicitly provides one.

## Automated acceptance

`tests/native_stage16_social_aftermath.gd` is a new real-Godot 4.7.2 test that:
- Physically approaches Nia and Tarek in the active Old Market, incurs two genuine conversations, and verifies canonical contact records and unchanged source truth.
- Advances a **real week**, witnesses the actual new Nia/Tarek small-trader credit negotiation, verifies matching dates and source fields, and opens the native **F4** list.
- Confirms the same event can contextualize Nia's later conversation without spending another time unit.
- Advances a further week and verifies an observed location change corresponds to a real canonical scheduled NPC relocation, not a narrative shortcut.
- Checks persistent reloading, repeated observation idempotence, the 48-entry cap, and the **absence of personal observations about never-met NPCs** on a separate save.
- Runs all previous Godot native acceptance gates for careers, market stock/income, politics, NPC memories, finance, mortal life and visual/audio source validity.

The existing software-rendered Godot capture workflow adds an actual image `stage16_observed_independent_market_followup.png` taken after the market NPC conversation and subsequent real weekly credit negotiation. As with earlier stages, Mesa CI does not prove FPS or usability on actual PCs or phones.

## What this does not imply

The observer doesn't give NPCs a fully private offscreen social world, individual AI conversations, generative memory, voice acting, cinematic facial performances or artificial dialogue from invented evidence. It makes **already simulated independent behavior visible to the player**. Human players must still test whether these true events feel meaningful, whether earlier dialogue feels repetitive, if signage and journal are readable on phones and controllers, and how market loans/civic processes balance during a complete finite-life session.

## Next release gates

Stage 17 should prioritize **playable-product acceptance**: guided 30–60-minute human sessions, Windows/Linux frame-rate profiles and accessibility, native packaged builds, gameplay bugs, world coherency, and professional licensed/culturally grounded assets. Production-readiness should be judged by evidence and quality, not an arbitrary number of milestones.
