## 28 October 2026 — REAL VERIFIED ENGINE CHECKPOINT

A one-time, six-minute-capped official Godot 4.7.2 run **SUCCEEDED**, with [run #40619197777](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40619197777) showing:

- Strict real native Godot editor GDScript and project import: PASS.
- `STAGE41 ROOFLINE PASS`: all six districts each built four distinct, correctly named architecture blocks, with shared geometry/material caches, controlled decorative mesh counts, zero collisions, graphics-Low hiding, zero financial/state edits.
- Four genuine 1280×800 software Mesa screenshots: Harbor and Newsroom at identical camera positions with the new architectural layer shown/hidden. `STAGE41 ROOFLINE VISUAL PASS` with **942** changed sampled Harbor pixels and **1,184** changed sampled Newsroom pixels. The evidence reflects REAL additional facade/roof geometry, not a mocked concept image or a postprocessed render.
- The screenshot artifact is attached to the successful run. A modest visual difference is expected because the original four-square map, broad camera angle and blocking dark HUD were deliberately left intact. **No claim of AAA/professional-quality architecture is warranted.**

Only **one** short GitHub Actions job was used for this increment; actual billed minutes not retrieved. The temporary auto-triggered workflow was **deleted** afterward and test-only PR #72 closed unmerged. All five permanent workflows remain manual-only.

**Still open:** human aesthetic sign-off, professional 3D architectural assets and textures, unique silhouettes visible from street-eye view, convincing human performances, art rights, field-of-view/camera adjustments, optimized FPS on real consumer computers, accessibility at various resolutions and all non-art V1 release gates. The original economy, 3D door physics and finite-life story systems remain unchanged.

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

**Native and real Mesa targeted tests have now passed** on the integrated Stage 41 roofline branch. Only visual/layout/asset improvements were added; the previous 41 HUD and all gameplay contracts remain intact. Commercial art quality and a full device test remain open.
