# 3D Stage 1 — Free-roam foundation

## Purpose
This milestone makes the existing Godot life simulator physically explorable for the first time. It is not an overhaul of the economy or literary content and is **not** the commercial 3D release.

## Delivered
- A new independent Godot scene: godot/scenes/free_roam.tscn
- A scripted, original low-poly Old Market street: walkable intersections, sidewalks, market stalls, placeholder buildings and boundary walls with physical collisions.
- A simple third-person player with CharacterBody3D and camera-relative WASD/arrow/left-stick movement, run, physics collision, elevated orbit camera and mouse-wheel zoom.
- E / gamepad A / screen button interactions near six highlighted points. These return to the actual existing native economy, street-work, NPC, power, harbor or city panels. No pretend NPC dialogue or fake money rewards.
- Esc / gamepad B / Back button returns to the life dashboard.
- One life save continues to control career, money, story, district, consequences and legacy. Player location and camera orientation/zoom are preserved under the additive exploration save key.
- Market entry through the existing city panel; travel to the market uses the actual time/energy cost of the Stage 5D world graph, with failure guarded.
- Additional Godot-native headless scene/movement regression test and CI integration.

## Controls
Keyboard: W/A/S/D or arrows to move, Shift to run, Q/R rotate view, E interact, Esc exit. Mouse: wheel zoom, hold right button and drag to rotate.
Gamepad: left stick move, L3 run, shoulder buttons rotate, A interact, B exit. The screen also displays clickable interaction and return buttons.

## Acceptance and honest limitations
- Godot 4.7.2 project import + headless scene smoke must pass on GitHub Actions. A visible desktop playtest, controller hardware check and device profiling remain manual.
- All environment geometry and the avatar are primitives/placeholders. No bespoke animation, footstep audio, driving, complex AI pathfinding or enterable building interiors yet.
- Hotspots connect to existing native menu activities; they do not yet initiate a fully simulated conversation physically inside the world.
- Input tests cover keyboard simulation; actual controller ergonomics need human testing.
- This first explorable district is Old Market. Six illustrated district routes still exist in the wider simulation.
- The 3D scene currently targets desktop keyboard/controller. Touch analog controls, optimized Android builds and low-end phone acceptance are not complete.
- Current world lore and named city remain provisional until aligned with the novel.

## Next milestone (3D Stage 2)
Replace placeholders with an art-directed neighborhood kit and add enterable business interiors/doors. Maintain the same simulation save, player controller, camera and test suite. Do not expand world size until a visually convincing playable hub has been validated.
