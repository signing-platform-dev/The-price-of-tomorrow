# Stage 43G — Camera sightline for real Black adults in live 3D conversations

**Status:** **APPROVED** after genuine native Godot 4.7.2 and independently inspected Market/Civic software-Mesa 3D screenshots. Stage43G is a camera clarity stage, not a general photorealistic cast expansion.

## The actual problem

Stage43F successfully introduced two original Black textured, skinned, animated adult workers into Market and Civic. Genuine 1280×800 Godot screenshots exposed a real foreground **Street Marker Post** near the Market supervisor that obscures part of that person's face/upper body during the physically approached conversation. Actual SceneDressing generates that non-colliding decorative marker at approx x=5.6, z=-8.1, close to the existing Market supervisor at (5.25,-9.1).

## Implementation (visual-only)

- `ConversationHumanVisibility` caches only named decorative `Street Marker Post`, `Street Marker Globe`, and `Market signage pole` mesh objects from the true SceneDressing and MarketQuality; it does not target roofs, walls, real citizens, public signs, actual structures with business meaning, navigation or collision.
- Per authentic conversation camera frame (~55ms), compute whether a real approved decoration intersects a shallow, world-space line segment from **actual native Camera3D** to three vertical head/upper-torso landmarks of the exact existing citizen. A narrowly matched decorative mesh gets an isolated **genuinely alpha-blended copy** of its original StandardMaterial3D with alpha 0.07 and a per-instance transparency hint. The original shared source material is never modified. No collisions, NPC scene nodes, geometry, materials, finances or story decisions are modified.
- Record each original **material_override reference** and `MeshInstance3D.transparency` and **restore both precisely** when the person leaves the sightline, conversation ends, or another NPC interaction begins. This is not a global disappearance/exterior x-ray feature. Preserve unrelated users of the Stage9 general roof visibility camera.
- The existing physical camera, office/market interactions, UI and actor Identity/Role, source Idle/Walk/Run and finite-life save state remain the same. The feature is only available in real perspective human dialogues (not normal shopping/play, pedestrian movement, or isometric mode).
- `set_visual_aid_enabled(false)` is for exact native same-camera screenshot A/B evaluation, not a replacement NPC or economic setting.

## Acceptance

`tests/native_stage43g_human_sightline.gd` must find real Stage43F Black workers in the actual Market and Civic Assembly; the Market scene must visually fade at least one approved foreground decoration, verify only approved objects were touched, preserve actor/source motion/population/life and confirm all original object transparency settings after conversation closes.

`tests/visual_stage43g_conversation_visibility.gd` must obtain **four genuine 1280×800 Mesa/Godot screenshot frames**: Market with obstruction softened vs exactly same camera obstruction unfaded; Civic with/without aid control. Market must show a nonzero material pixel difference (not a synthetic screenshot or disappearing actor). This is not enough alone for human art approval: visually examine the actual Black worker and confirm they are more readable, and the post only fades during conversation.

Inherited source Stage41/Stage43B/Stage43C/Stage43F behavior must pass official pinned Godot 4.7.2. Permanent workflows remain **manual-only**. A temporary bounded test workflow must be removed before merge.

## Scope and limits

This is a narrowly authorized visibility fix, **not** a photorealism, 3D asset or full-cast stage. Additional independently modeled Black adults for the Campus, housing, street and other districts, individual hairstyle/material detail, naturally framed face close-ups and low-end device performance are future milestones. Avoid multiplying the same two people as clones.

## Actual technical and human visual acceptance — 29 October 2026

The [completed-success official Godot 4.7.2 and Mesa run #40832654374](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40832654374) passed all of:

- Strict Godot full source import and actual binary models — PASS.
- Inherited original Stage43B Market vendor and Civic petitions clerk's 3D conversation / label regression — PASS.
- Stage43F Market shift supervisor and municipal liaison supervisor's real CC0 skinned Black human rig, Idle/Walk/Run and unchanged finite-life economics — PASS.
- Stage43G native authentic camera sightline: **17 preapproved decorations tracked in Market, exactly two softened**, and **16 tracked in Civic, none softened**, with saved source life unchanged and exact original per-mesh shared StandardMaterial3D references and transparency restored when dialogue closes — PASS.
- The first softening technique (GeometryInstance transparency alone) **did not visibly remove the post** in actual GL Compatibility, even though native values and pixel-delta tests passed. Human art QA correctly rejected it. Stage43G uses independent **real-alpha-blended StandardMaterial3D clones**, preserving the old original material object references. The revised real screenshots prove a meaningful visual difference.
- Four genuine **1280×800** Mesa OpenGL real screenshot frames: Market dialogue with original black post and with translucent post; real Civic Assembly with and without dialog aid. In the Market, originally occluded source worker's **real dark face and cream tunic are now visibly readable**, compared with the old fully blocked face. The Civic interior remains unchanged because no foreground décor intersects the worker. Original Market source frame comparison changed **3,252** tested pixels; this is corroborative only—actual human visual review confirms a clearer face. The Civic difference arises from small character frame animation changes, not from a post fading (zero Civic posts softened).
- [Actual four-frame Godot evidence artifact](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40832654374/artifacts/12879431830) retained four days, plus ChatGPT side-by-side photo in the corresponding work session.

**Accepted scope:** dynamic precise decorative obstruction removal and authored standing Idle on conversation entry for these original Black adult NPCs, fully reversible and no collision/economic/editor mutations. All trial automatic PR workflows were removed; the repository's five pre-existing manual-only workflows remain. Not a redesign of generic building transparency and not a claim that all African characters or city art are finished.

**Next work:** create additional **distinct** Black adult assets for campus and neighborhood workers, then calibrate camera coverage and performance across devices. This visible 3D correction should be retained in the main game even as later human assets and clothing are improved.
