# 3D Stage 20 — physically navigated mouse click-to-walk

**Actual game feature:** Players can **left-click visible outdoor ground** to walk there in the Godot 4.7.2 3D world. Character movement remains a true `CharacterBody3D.move_and_slide()` simulation with colliders, not teleportation, speed hacks, or a scripted cutscene. Existing WASD/arrows/gamepad analog stick controls remain primary and interrupt a planned route instantly.

## User-facing behavior

- Outdoor Old Market, Civic Square and Learning Centre share a genuinely traversable Godot `NavigationRegion3D` mesh. A click projects a ray from the actual in-game camera and must strike the **physical ground collision body**; clicking buildings/characters, empty sky or UI is not accepted as a secret invisible destination.
- `PlayerWalkNavigator.request()` checks the chosen point using each district's `is_walkable()` rules, asks the actual `NavigationServer3D` for a route and rejects missing maps, blocked/off-map points and remote endpoint snapping. No straight-line fallback permits the avatar to walk through an obstructed wall.
- The game paints a small teal destination disc and **WALK** label at accepted goals. Frame-by-frame NavMesh headings become ordinary velocities on the original player physics body. Standard collision, camera follow, footsteps and the imported Quaternius walk animations continue to run.
- Reaching the destination removes the marker. Obstruction/stalling aborts after a bounded delay rather than endlessly walking through geometry. Clicking a fresh destination plans a new route. Moving with WASD/stick, entering/leaving rooms, beginning NPC dialogue, entering the consequential week-review, switching hubs or leaving the 3D world cancels the route.
- **No automatic commerce or teleported interaction:** The player must still approach a real character or entrance, then use E/gamepad A (or visible Interact button) to perform a preexisting canonical action with its real time, money and relationship costs. Click-to-walk does not advance weeks, trade inventory, collect rewards, or bypass a finite life.
- **Explicit limitation:** Indoor space is still traversed with existing physical keyboard/gamepad controls, not this outdoor NavMesh. Right-click dragging still orbits the camera; ordinary UI buttons retain priority over left-click movement.

## Code and measurable acceptance

- `godot/scripts/player_walk_navigator.gd`: separate, stateful but transient route planner with `path`, waypoints, marker, cancellation and stuck handling.
- `godot/scripts/free_roam.gd`: floor-ray input is **deferred to the physics tick** to avoid unsafe direct physics-space queries in `_unhandled_input`. Uses authoritative existing `MarketNavigation`/`DistrictNavigation` maps. Manual movement takes precedence; no old lifetime-save schema change.
- `tests/native_stage20_click_to_walk.gd`: invokes a true camera screen-to-floor ray, checks actual navigation points and visual target, physically traverses a route using real physics frames, tests manual cancellation, blocked/off-map rejection, household/economy invariants, one-way week modal guard, interior guard and second outdoor district.
- Existing `godot-smoke.yml` and official Windows/Linux desktop export CI require the new native acceptance alongside Stage 1–19 tests.
- Real Godot Mesa/Xvfb screenshot pipeline captures `stage20_real_3d_click_to_walk_target.png` showing the actual moving player and spatial destination; this is runner-labelled **rendered Godot proof**, not AI concept art or physical GPU benchmarking.

**Outstanding gates:** Readability/comfort on a real mouse+keyboard device, all physical Windows/Linux closed-playtests from Stage 18, human enjoyment, art authenticity, final bespoke outfits and release-quality environmental design. Stage 20 is a meaningful control and spatial-navigation increment, not full Big Ambitions production parity.
