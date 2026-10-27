# Stage 9 — Old Market surface materials, camera clarity & physical economic feedback

**Status:** Source implementation accepted only after official native Godot 4.7.2 and real-software-rendered review workflows pass. These improvements do not establish parity with *Big Ambitions* commercial art.

## Delivered
1. `MarketSurfacePass` creates four original 48×48 in-memory, mipmapped, gently irregular plaster, roofing, road and paving image maps. It upgrades actual exterior Godot MeshInstance3D nodes while retaining their original color tint, uses shared material/texture caches, and restores plain lightweight material overrides under the Low graphics preset. It changes rendering only, never collision or the player's finite-life outcomes. No imported artwork or photographs.
2. `MarketCameraVisibility` raycasts from the native camera to the adult playable character and temporarily fades only a matching architectural wall/roof mesh when camera-facing geometry obscures the character. Buildings remain physically solid. It restores opacity when the wall leaves the camera line or the player changes rooms/exits. This is early camera UX engineering, not a final physically plausible transparency solution.
3. `MarketBulletin` makes the actual week, local trade-credit terms, economy price index and recorded market sales visible on a physical bulletin in the Old Market. The text comes directly from the canonical LifeState, refreshing after a real purchase/sale and when the week advances. Nia/Tarek tightening terms affects the board and actual sales revenue (as implemented in Stage 4)—not a fabricated market simulation.
4. An additional visible Godot 1280×800 screenshot `stage9_textured_shopfront_and_policy.png` is captured alongside prior market exterior, character portrait, isometric closeup and cooperative interior. The GitHub Actions software Mesa OpenGL review still cannot establish real-PC GPU frame rate or determine whether a human finds the art engaging.
5. `native_stage9_material_interactions.gd` checks actual image texture contrast and reuse, actual trader buying/selling time/money/inventory changes, in-world bulletin updating after weekly negotiations, Low/Balanced/High material switching, and physical wall geometry still being collidable when its rendering is faded.

## Exact boundary on production-art claims
- No professional licensed imported PBR packs, glTF scans or purchased rigged characters have been sourced or incorporated.
- Original materials add genuine visual variation to flat mesh colors but **do not** turn the current low-poly urban scenes into finished studio-quality graphics.
- Camera fading targets relevant architectural meshes. It may require additional manual playtesting for corner cases involving large overhead roofs, multiple consecutive walls and moving NPC occlusions.
- No physical Windows/Linux GPU testing, art director review or real long-session user playtest has been conducted.
- This milestone deliberately improves one compact, economically meaningful hub before expanding world size, preserving the single-life, freely evolving career, autonomous NPC consequences and finite-time agency goals.

## Human-facing acceptance needed before production art sign-off
On a native 3D computer build: verify storefront/roof/ground textures at Low, Balanced and High; inspect camera visibility near public entrances and inside offices; interact with trading clerk; advance a week and compare the physical market bulletin with actual inventory/cash/statistics. Compare saved before/after screenshots, measure device FPS in the existing opt-in Stage 8 recorder, and log graphic, animation and sound shortcomings.

## Next — Stage 10
Advance to rights-cleared PBR building/character assets, finalize a coherent fictional African neighborhood style guide, and integrate one complete facade+interior asset with a genuine animated adult model under measured real-device budgets. Replace the most obtrusive generated stand-ins with production assets only after legal origin and UI readability acceptance.
