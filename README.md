> **NEW STAGE 5A (0.5):** 27 authored cross-decade personal scenes, 32 evolving NPC epochs, long-tail consequences, a Life Chronicle interface, and schema v5 migration. Not yet the finished version 1. See `docs/STAGE_5_HANDOFF.md`.

# THE PRICE OF TOMORROW · The Harbor File / Stage 3 (0.3)

An **offline-first, single-player political and economic life RPG** in a provisional fictional African republic. Players live one person's life without a preset career, a morality score, or guaranteed justice. Time, money, health, skills, reputation and relationships constrain their choices. NPCs have their own agendas.

**Status: playable Stage 3 narrative vertical slice, NOT the complete Version 1.0.** The full lifetime, finite death/legacy, additional career arcs, mature narrative, authentic art, native runtime verification and external playtesting still require development. See [the production roadmap](docs/ROADMAP.md) and [Stage 3 acceptance report](docs/STAGE_3_HANDOFF.md).

## Play the Harbor File

Open [`Playable_Preview.html`](Playable_Preview.html) in a modern desktop or mobile browser. The build is self-contained and runs offline; game saves remain in your browser. Choose **New life**. Start by visiting the city and its six districts, earning money and meeting people. In **Week 3**, open the **HARBOR FILE** tab and review the first public evidence exhibit. As the harbor development crisis unfolds, participate as an employee, investor, witness, journalist, neighborhood organizer or a bystander. The national council reaches a decision in **Week 77** even if you ignore the crisis. Earlier choices and circumstances may lead to distinct endings for the crisis.

The gameplay currently includes:

- Three unequal household backgrounds but **no locked careers**.
- Income, wages, employment applications, enterprises, debt, inflation, household costs and competing uses of time.
- Five named autonomous NPCs with personal incentives, schedules and changing relationships.
- Six explorable districts in an illustrative 2D browser interface; a separate **native Godot 3D blockout** exists but has not passed an engine runtime smoke test.
- Thirty-four authored story scenes in total (28 new Harbor File moments), conditional access to eight dossier exhibits, personal decision history, and four possible council outcomes.
- Evidence limitations, choices with costs, consequences that may arrive much later, and the ability to leave a decision unresolved.
- Deterministic event selection for a given seed and set of actions; save migrations from earlier prototype stages.

The browser lab is not a final Android build or fully authored V1 game. In particular, **45–90 minutes of Harbor File playtime has not been validated** against actual testers.

## For developers

Requires Node.js 22+ for the web tooling and Godot 4.7.2 for separately testing the native source.

```sh
npm test               # 41 checks: foundation (10), society (14), Harbor File (17)
npm run build:preview  # Rebuilds the self-contained Playable_Preview.html
npm run serve          # Start development server at localhost:8765/web/
```

The native project starts at `project.godot` and has its main scene in `scenes/`. **Native Godot parsing, playability, and Android export are not verified**; use Godot's editor, log all errors and gate new native features on smoke tests. Passing Node tests only establishes the deterministic JavaScript engine's verified cases, not native engine parity.

## Source map

| Location | Purpose |
| --- | --- |
| `data/world.json`, `data/actions.json` | Provisional setting, locations, character backgrounds and player actions |
| `data/simulation.json` | Jobs, enterprise economics, NPC agendas, consequences |
| `data/events.json`, `data/harbor.json` | Harbor File dialogue, dilemmas and documentary canon |
| `web/engine.js`, `web/app.js`, `web/style.css` | Web simulation and browser user experience |
| `godot/scripts/`, `scenes/`, `project.godot` | Native Godot 3D prototype and political event adapter |
| `tests/` | Automated scenario and migration tests |
| `docs/STAGE_3_HANDOFF.md` | Detailed scope, tests and omissions |
| `docs/ASSET_LEDGER.md`, `docs/NOVEL_HANDOFF.md` | Licensing strategy and independent prequel-novel coordination |

## Editorial boundaries

The fictional country's name, political history and cast are **provisional pending coordination with the separate novelist**. No character, party or group is a simple avatar of virtue or vice. The story asks readers and players to examine justice and survival without making virtuous outcomes a guaranteed reward. This repo remains **private** while its original narrative and game assets are in production.

## Stage 4 quick commands

```bash
npm test
npm run build:preview
```

The Godot adapter is source-level only until an actual Godot runtime smoke test passes. The browser preview is a polished interaction shell, not a finished authored life narrative. Stage 5 will expand the content and visual direction.
