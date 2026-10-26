# THE PRICE OF TOMORROW · Stage 1 / Foundation 0.1

A playable early mechanics foundation for the long-term **single-player African life, economic and political RPG**.

> **This is NOT the complete Version 1 game.** It is a first development milestone with working mechanics, six narrative encounters, six locations, a native Godot 3D blockout, and a browser lab for easier mobile reviews. See `docs/ROADMAP.md` for the remaining work.

## First experience — on your phone or computer
Open the accompanying standalone file **`The_Price_of_Tomorrow_Playable_Preview.html`** in a modern browser. You can create a character, travel, work, study, encounter political dilemmas, spend weekly time, lose or earn money, and save a life to local browser storage. The preview is a *mechanics lab*, not a 3D mobile build.

To run from source instead, in this project directory:

```sh
python3 -m http.server 8765
# Open http://localhost:8765/web/ in your browser
```

Source files live in `web/` and share the JSON under `data/`.

## Native Godot 3D project
1. Install **Godot 4.7.2 stable (standard edition)** from the official Godot site.
2. Open Godot and **Import** this folder's `project.godot`.
3. Click **Run Project (F6/F5)**; the main scene is configured.
4. Explore the procedural 3D city, visit districts, select actions, progress weeks, save and resume. Godot saves data in its `user://` data folder.

**Verification caveat:** the Godot executable is not installed in the current creation environment, so the native project has been built from its documented file format but **not runtime-tested yet**. Check Godot's Output and Debugger panels when importing; report any errors verbatim so we can correct them before expanding the engine work. Browser logic is tested separately.

## Test the browser core

```sh
node tests/test_engine.mjs
# Tests cover starting circumstances, flexible career actions, time costs,
# affordability, one-time story choices, saving, debt, seeded luck and data integrity.
```

## File map

```
project.godot                       Native Godot project root
/godot/scenes/main.tscn             Native entry scene
/godot/scripts/life_state.gd        Godot game state, save and events
/godot/scripts/city_view.gd         Procedural 3D blockout
/godot/scripts/main.gd              Godot exploration/choice UI
/data/                               Shared world, actions and literary event JSON
/web/                                Browser mechanics lab source
/tests/                              Automated JS core tests
/docs/                               Creative contract, design Bible, roadmap, licenses, novelist handoff
```

## GitHub workflow
Create a **private empty repository** named `the-price-of-tomorrow` and share its URL. Once a repository is available, the source can be committed there; avoid using GitHub Pages for unfinished private story material. Do **not** commit private literary spoilers to a public repository. Keep `main` stable and use branches like `feature/economy`.

## Stage 1 boundaries
- No final artwork, paid asset dependency, multiplayer, narrator audio or real-name political associations.
- Fictional country/city/character names are **provisional** pending writer/game canon signoff.
- The economic simulation is intentionally small; its numbers are fictitious and not financial advice.
- The game currently models an opening period only. Full lifespan, death and legacy belong to later stages before Version 1.0.
- Godot and browser currently share content files but do not yet provide perfect mechanical parity; consolidate rules in a future Stage-2 port and compare deterministic saved scenarios.