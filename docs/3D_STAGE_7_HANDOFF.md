# 3D Stage 7 — Old Market Visual-Quality Benchmark and Measured Review

## Scope delivered (October 26, 2026)
The *Big Ambitions*-inspired goal is a readable, interactive, enjoyable economic and political 3D life game. **This milestone establishes an actual art benchmark and a reviewable rendering pipeline** rather than claiming that our placeholder geometry is visually indistinguishable from a shipped commercial title.

**Original Old Market art improvements:** `godot/scripts/market_quality.gd` adds a curated warm stone/teal/clay visual layer. The market has original modeled woven stall fascias, awning hems, baskets, bundles, placards, a trimmed bus shelter, market-wayfinding sign elements and street/roof material variation. Four Godot `MultiMeshInstance3D` batches instance 588 decorative sidewalk, crossing, roof and bollard pieces. These are original Godot meshes/materials; **no** downloaded assets, commercial 3D packs, sound libraries or font binaries are embedded.

**Spatial presentation:** `free_roam.gd` has a more legible dark teal/gold panel style for interaction prompts and conversations. Entering a physical interior brings the camera to a closer orthographic zoom of 13.5; exiting restores the player-adjusted outdoor zoom, including after saved visits. The existing story, civic, business, education, relationships, travel, finances and one-life gameplay are unchanged. Proximity selection is rechecked on interaction and automatically every 0.085 seconds, reducing scene-wide candidate scanning from every physics frame. This is modest CPU hygiene, **not** a measured FPS improvement.

**Focused scope:** Batch geometry is loaded only for Old Market, not all three hubs. Rendering and art assets elsewhere remain Stage 6 quality. The shared character controller, three 3D neighborhoods, seven public interiors, full simulation and sound controls continue to work.

## Genuine engine and *rendered* QA
1. `tests/native_visual_quality_smoke.gd` in `.github/workflows/godot-smoke.yml`: actual Godot 4.7.2 native validation verifies four MultiMesh draw groups, >=500 instanced cosmetic details and <=65 extra standalone decorative meshes, camera zoom entering/exiting a building, saved exterior preferences, normal life-money-time invariants, scene reload and no duplicate Old Market art in Civic Square. The older engine and narrative checks remain required.
2. `tests/visual_render_capture.gd` plus `.github/workflows/visual-review.yml`: a **separate software-rendered** Xvfb/Mesa OpenGL run outputs actual 1280x800 viewport PNG images for an Old Market street view and a cooperative interior, plus `metrics.json` with the Godot runner's observed FPS, processing time, draw-call monitor, resolution, benchmark batch size and explicit software renderer environment notes. The PNGs must be nonblank. The workflow uploads a 14-day artifact `godot-stage7-render-review` on the PR.
3. A software Mesa GitHub Actions FPS measurement is **not** a meaningful promise of speed on the player's GPU, low-end PC or Android handset; actual device checks remain unperformed. Nor does a nonblank screenshot prove attractive art. Real human visual QA is necessary.

## How to inspect on your own PC
In the private GitHub repository, open `project.godot` with Godot 4.7.2. Launch the game, go to Explore > Enter 3D World > Old Market, move with WASD/gamepad, zoom with mouse wheel. Examine walking routes, stalls, roof/street detail, then enter Traders' Cooperative; the camera closes in automatically. Leave and ensure your outdoor zoom is restored. Try a purchase or paid work shift, and verify your finances/weekly time still behave as before.

For screenshot QA in CI: open the Stage 7 render-review workflow run attached to the merged PR, download `godot-stage7-render-review` and inspect `old_market_exterior.png`, `cooperative_interior.png` and `metrics.json`. Captures show actual rendered Godot pixels, not AI concept art.

## Important limitations
- The image output and style are original **procedural low-poly prototypes**, not polished PBR production buildings, authentic African-specific architecture, rigged characters, expressive animations or high-fidelity environmental sound. Independent cultural review and rights-cleared art direction are still required.
- Decorative MultiMesh optimization does not magically combine the existing hundreds of older building meshes, character meshes or dynamic world objects. It reduces object overhead only for the new ~588 repeated decoration pieces; GPU profiling on real target hardware is still needed.
- The screenshots will be software-rendered visual evidence, not a designer's approval. Human aesthetics, scene occlusion, lighting, performance, sound balancing, gameplay longevity and accessibility are separate gates.
- This stage does not add extra cities, NPC career arcs or release-readiness claims. It protects our existing substantial economic/story simulation while giving the project a real visual-quality review surface.

## Next — 3D Stage 8
Run a visible asset/animation production pass and hardware performance budget for one Old Market vertical slice. Source licensed or commission original rigged character sets and high-quality city kits, maintain a clear license ledger and cohesive mature fictional African setting, and replace temporary figures progressively. Add visual regression snapshots, indoor occlusion/player readability checks, controller/usability playtests, save migration and extended life-balance sessions; aim for a commercial-quality neighborhood *before* a wider map expansion.
