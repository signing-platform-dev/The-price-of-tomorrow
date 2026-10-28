# Stage 41: architecturally distinct rooflines across six playable neighborhoods

## Why
Actual 1280×800 Godot/Mesa screenshots revealed nearly identical four flat-roofed boxes in Harbor Works and the Newsroom. A larger city or a new HUD does not solve repetitive visual massing. This increment introduces original, easily reviewable architectural silhouettes over the existing collision-safe native buildings and interiors.

## Implemented source
- New `godot/scripts/district_roofline.gd`: one shared, data-bounded, *non-colliding* cosmetic pass with four distinct building positions per canonical district. Geometry and materials are cached by dimension and color; the pass creates no doors, jobs, scripted NPCs, inventory, paid interactions, or location changes.
- **Harbor:** three-row low sawtooth workshop skylights and metal extraction hoods visible above industrial roofs.
- **Independent Newsroom:** offset print skylights and modest air/ventilation stacks, separating it visually from the industrial cranes.
- **Residential Home:** simple timber roof shade and water cisterns, not luxury architecture.
- **Market:** modest alternating textile canopies and covered storage ventilation, not extra saleable stock.
- **Civic Square:** understated balustrades, roof lanterns and rainwater shade structures.
- **Learning Centre:** roof light wells and practical pergolas.
- All six obtain inset roof decks, parapet relief and asymmetrical entrance shade on the two public buildings; existing closed buildings stay closed.
- `SceneDressing.dress()` now attaches the new pass as a child, so the existing **Low graphics preset hides it all**, retaining lower-end PC fallback; Balanced/High show the original geometric architectural detailing.
- All new meshes are `MeshInstance3D`, with *no* `CollisionObject3D`. They do not alter pedestrian navigation, scene addresses, scene transitions, economic systems, household care, source-backed Harbor records or journalistic costs.

## Acceptance — new source checks
`tests/native_stage41_rooflines.gd` validates all six unique district signatures, 4 buildings each, a controlled decorative mesh budget, cached common assets, no collisions, no fake economy effects, and correct optional art visibility.
`tests/visual_stage41_rooflines.gd` renders both **real** Harbor and Newsroom facades in official Godot under software Mesa at exactly the same camera coordinates and visual settings with the decorative roofline **on and off**, then saves 4 × 1280×800 PNG frames and checks that genuine roof geometry changes at least 500 sampled pixels in each district. The reported changed pixels do not certify human artistic quality.

Both native source tests are available from the existing pinned local `--stage41` and `--through41` modes; the permanent GitHub Actions test entry remains **manual-only**.

## Current boundary
This is a significant but **still low-poly procedural** environment pass. It does not deliver commercially finished textures, grounded culturally reviewed signage, complex 3D building typology, character acting/voice, human PC playtest, final performance targets, or a fully seamless city. No new licensed photo/model/font/sound assets have been added.

**Native/Mesa evidence must be recorded here before a merge.** Keeping a draft PR rather than claiming unexecuted source has passed is deliberate. The previously verified Stage 41 route/HUD changes on `main` remain intact.
