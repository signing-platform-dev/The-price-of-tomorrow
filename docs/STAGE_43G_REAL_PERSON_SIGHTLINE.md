# Stage 43G — Camera sightline for real Black adults in live 3D conversations

**Status:** experimental Godot 4.7.2 branch until real Market/Civic native and Mesa screenshot quality gates pass.

## The actual problem

Stage43F successfully introduced two original Black textured, skinned, animated adult workers into Market and Civic. Genuine 1280×800 Godot screenshots exposed a real foreground **Street Marker Post** near the Market supervisor that obscures part of that person's face/upper body during the physically approached conversation. Actual SceneDressing generates that non-colliding decorative marker at approx x=5.6, z=-8.1, close to the existing Market supervisor at (5.25,-9.1).

## Implementation (visual-only)

- `ConversationHumanVisibility` caches only named decorative `Street Marker Post`, `Street Marker Globe`, and `Market signage pole` mesh objects from the true SceneDressing and MarketQuality; it does not target roofs, walls, real citizens, public signs, actual structures with business meaning, navigation or collision.
- Per authentic conversation camera frame (~55ms), compute whether a real approved decoration intersects a shallow, world-space line segment from **actual native Camera3D** to three vertical head/upper-torso landmarks of the exact existing citizen. A narrowly matched decorative mesh gets `GeometryInstance3D.transparency = 0.88`. No collisions, NPC scene nodes, geometry, materials, finances or story decisions are modified.
- Record each original `MeshInstance3D.transparency` and **restore it precisely** when the person leaves the sightline, conversation ends, or another NPC interaction begins. This is not a global disappearance/exterior x-ray feature. Preserve unrelated users of the Stage9 general roof visibility camera.
- The existing physical camera, office/market interactions, UI and actor Identity/Role, source Idle/Walk/Run and finite-life save state remain the same. The feature is only available in real perspective human dialogues (not normal shopping/play, pedestrian movement, or isometric mode).
- `set_visual_aid_enabled(false)` is for exact native same-camera screenshot A/B evaluation, not a replacement NPC or economic setting.

## Acceptance

`tests/native_stage43g_human_sightline.gd` must find real Stage43F Black workers in the actual Market and Civic Assembly; the Market scene must visually fade at least one approved foreground decoration, verify only approved objects were touched, preserve actor/source motion/population/life and confirm all original object transparency settings after conversation closes.

`tests/visual_stage43g_conversation_visibility.gd` must obtain **four genuine 1280×800 Mesa/Godot screenshot frames**: Market with obstruction softened vs exactly same camera obstruction unfaded; Civic with/without aid control. Market must show a nonzero material pixel difference (not a synthetic screenshot or disappearing actor). This is not enough alone for human art approval: visually examine the actual Black worker and confirm they are more readable, and the post only fades during conversation.

Inherited source Stage41/Stage43B/Stage43C/Stage43F behavior must pass official pinned Godot 4.7.2. Permanent workflows remain **manual-only**. A temporary bounded test workflow must be removed before merge.

## Scope and limits

This is a narrowly authorized visibility fix, **not** a photorealism, 3D asset or full-cast stage. Additional independently modeled Black adults for the Campus, housing, street and other districts, individual hairstyle/material detail, naturally framed face close-ups and low-end device performance are future milestones. Avoid multiplying the same two people as clones.
