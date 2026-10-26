# THE PRICE OF TOMORROW · Living Society 0.2

A **single-player, offline-first political and economic life RPG** in a fictional African republic. The player controls one person across a changing society, without a locked career class or a morality meter.

**Development status:** Stage 2 simulation systems implemented; **not Version 1.0**. The intended full game has a complete lifetime, mature storyline, irreversible opportunity costs, mortality and legacy. Those final systems and the substantial narrative content remain in development.

## Try the gameplay on your phone

Open [`Playable_Preview.html`](Playable_Preview.html) in a modern browser. It is a fully self-contained HTML file; save state remains in that browser. No server or API keys required. Use **New life**, move between districts, work, learn, handle local story decisions, apply for jobs, open a small business, borrow/repay money, interact with NPCs, and advance weeks to see independent societal changes.

Current preview includes:

- 3 unequal starting households and unrestricted career development.
- 6 districts and 6 written opening story dilemmas.
- 4 job roles, 3 businesses, applied loans, weekly interest, inflation and finances.
- 5 independent named NPCs who follow schedules and change civic indicators.
- Weekly management and opportunity costs, delayed choices and a historical journal.
- 1-year and longer calendar simulations, relationship contact, health/stress and changing life phases.
- v1 browser-save migration and exported JSON backups.

## Develop locally

Use **Node.js 22+** for test/build workflows:

```bash
npm test                # 24 deterministic test scenarios
npm run build:preview   # Rebuild the standalone offline preview
npm run serve           # View source web/ using localhost:8765/web/
```

The Godot 4 project is rooted at `project.godot`. Load the folder in **Godot 4.7.2** and run the default scene. The 3D city blockout and native city/economy/people UI read the JSON in `data/`.

**Godot verification warning:** We have not executed Godot 4 in the available environment, so native UI, scene and GDScript parsing need a real Godot editor/headless smoke test. The 24 passing tests cover the browser JavaScript simulation, not the Godot runtime. Engine implementations share rules and content, but do not promise perfect random-sequence parity for every possible interaction.

## Repository layout

```text
project.godot                    Godot native project
/data/world.json                Provisional world/backgrounds and cast
/data/actions.json              Time-consuming actions
/data/events.json               Moral-political story dilemmas
/data/simulation.json           Jobs, enterprises, NPC agendas, delayed effects
/web/engine.js                  Deterministic browser economy/society engine
/web/app.js                     Interactive standalone/browser game UI
/godot/scripts/                 Godot city view, life state, menus
/tests/                         Automated scenarios
/tools/build_preview.mjs        Single-file offline preview builder
/docs/STAGE_2_HANDOFF.md        Explicit functionality and limitations
/docs/ROADMAP.md                Remaining development gates
```

## Creative identity

The Price of Tomorrow is not an educational quiz. It explores financial independence, political judgment, institutional pressures and morally difficult lives through rules and story. Good people can fail; powerful unjust people may prosper. NPCs have independent interests. Principles matter without being represented as a score or mechanically rewarded.

All country, business and character names are currently provisional until the shared novel/game canon is approved. Do not publish private story spoilers from this repository without author approval. Record licenses and attribution for later third-party assets in `docs/ASSET_LEDGER.md`.
