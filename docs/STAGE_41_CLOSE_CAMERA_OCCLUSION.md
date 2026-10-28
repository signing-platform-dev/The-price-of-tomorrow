## Verified on the real official Godot renderer — 28 October 2026

A **single** bounded official Godot 4.7.2 Linux run [#40622086301](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40622086301) succeeded. It passed:
- Strict GDScript editor import for the changed world scripts.
- Inherited `STAGE41 CAMERA PASS`: original F8 orthographic/perspective controls, room use, finite-life save and cost conservation.
- New `STAGE41 FOLLOW PASS`: F9 close framing, physically inserted and detected real solid wall (camera moves in front), restoration after the obstacle is removed, indoor eye distance, restored F8 wide perspective, per-district stored mode and identical actual seed/NC/time/week.
- **Four real 1280×800 Mesa software-rendered frames**, at unchanged avatar location in Harbor Works and Home neighborhood, wide and new close native perspective. Real scenery pixel difference: **5,480 sampled Harbor pixels** and **5,380 sampled Home pixels**; no financial mutation, no horizontal teleports.

**Observed result from inspecting the screenshots:** the avatar is larger and foreground street-level details are closer, but the viewpoint remains **elevated** and the image still shows low-poly geometry and crowded navigation/HUD overlays. It is not yet a finished over-the-shoulder cinematic third-person camera. The screenshot evidence demonstrates real geometry/projection differences, not commercial aesthetic approval or hands-on control feel.

One capped Actions job was used; exact billed minutes were not independently retrieved. The temporary branch-triggered verification workflow and marker PR must be deleted/closed unmerged before merging the permanent game code. Persistent workflows remain manual-only.

# Stage 41 — character-focused perspective and *physical* wall clearance

## Actual player-facing change

After opting into native Godot perspective with **F8**, a player may use **F9** (or Settings → Close follow) to move the camera closer to the physically controlled adult avatar. The existing distant perspective and original orthographic/isometric views remain available, and older saves still default to the original isometric presentation. F9 cannot silently replace the familiar F8 behavior or trigger while a canonical dialogue/weekly transaction is active.

The close framing uses **real Camera3D perspective** with a 61° FOV and a gentle shoulder offset; the real 3D world and existing Quaternius CC0 humanoid rig continue to render. The avatar's actual CharacterBody3D collision remains authoritative. A physics raycast from the avatar's upper body to the camera's desired eye detects *real* static obstacles; the eye is placed in front of the collider rather than letting solid architecture cover the character or making a fake see-through cutscene. When unobstructed, the desired eye distance returns. The previous transparent roof fallback remains separate.

**The player's location, weeks, time/focus, money, storyline, NPC choices, contracts, social relationships, inventory, travel fares and jobs do not change** when moving the camera. Individual districts remember their own close-follow flag in the existing canonical `exploration_hubs` save map, alongside F8 mode, position, yaw and zoom.

The animation selector now bases walking/running on **actual horizontal physical displacement** after `move_and_slide()`, rather than key presses alone. This stops playing animated footsteps and running in place while colliding with a building. Actual imported animation clips are unchanged and the existing player/NPC movement engine remains intact. This is an animation correctness improvement, not newly authored motion capture or a commercial cinematic system.

## Implemented source and acceptance

- `godot/scripts/camera_clearance.gd`: collision-ray-based camera eye positioning with no avatar movement or collider disabling. Counts occluded and unoccluded updates.
- `godot/scripts/world_camera_modes.gd`: opt-in shoulder-offset close mode; previous API call sites remain compatible using an optional argument.
- `godot/scripts/free_roam.gd`: F9/button toggle, source-verified per-district save/reload, camera ray updated at most ~18 times/second while close mode active, real motion-driven CC0 walk/run state.
- `tests/native_stage41_close_follow.gd`: true Godot mode/default/indoor/save assertions, inserts a real StaticBody3D directly between avatar and eye, checks the resulting camera physically backs off and restores full desired distance when removed; checks money/time/week/seed conservation. Runs via existing local `--stage41` and permanent manual-only smoke.
- `tests/visual_stage41_close_follow.gd`: requires real 1280×800 software Mesa frames at the same character position, comparing wide perspective with close follow in two native districts (Harbor, Home); uses actual center-world pixel differences rather than the camera button alone, and verifies saved financial state is unmodified.

## Quality and safety boundary

This implementation is a **closer gameplay camera**, not photorealistic art, a complete cinematic dialogue camera, third-person aiming/shooting, or fully polished over-the-shoulder control. At close distances, wall-to-wall camera jumps and shoulder visibility still need *hands-on* device testing. Actual consumer desktop FPS and controller camera feel have not been signed off. Animation polish, reliable NPC expression/voice, environment art, realistic textures and complete 8–12-hour V1 still remain.

**Verification status:** focused real native physics and real Mesa screenshots PASSED. The permanent manual-only regression entry and zero-Actions local runner are available; consumer hardware, artistic quality and complete Stage 41 still need review.
