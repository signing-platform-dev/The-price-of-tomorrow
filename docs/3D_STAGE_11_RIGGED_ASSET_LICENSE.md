# Stage 11 — Actual skinned/rigged human and authored locomotion

## Source verified
- **Original artist:** Quaternius; official creator website https://quaternius.com/ (the character is credited as original CC0 Quaternius in the public source).
- **Redistributed original binary:** UMRAM-Bilkent/supine-human-model (file assets/human.glb). License text in its repository is **CC0 1.0**; the original non-posed human.glb is the rigged source, not the static patient model.
- **Git blob:** de56d83cdcd5d741955fe6acd983a61e50e367c3, identical source/destination after binary GitHub blob copy; 698,560 bytes.
- **glTF scene:** one Human_Mesh, **41 joints in its actual skin**, and **8 recorded original animation clips:** Idle, Walk, Run, Jump, Punch, Working, Death and ArmatureAction.002. These facts were read from the GLB's actual JSON header, not inferred from a screenshot.
- License CC0-1.0 allows reuse and modification in commercial games. Copyright reuse permission is separate from authoring our final culturally appropriate, professionally dressed character look.
- Detailed provenance is recorded in data/art_manifest.json with final_art_approved=false.

## Delivered integration
1. Committed the actual original 698,560-byte binary glTF/GLB to godot/assets/quaternius_humanoid/human.glb. This is **not** an empty asset placeholder, generated geometry, or a dependency that must be downloaded by the player.
2. New RiggedCharacter Godot script imports the real PackedScene, finds Skeleton3D and AnimationPlayer, measures the actual MeshInstance3D bounds and normalizes visual body height to 1.7m without affecting the existing physical collision capsule.
3. Maps the **original imported Walk, Run and Idle** clips dynamically from the AnimationPlayer into a guarded locomotion state controller (0.18 second blends). It does not reset the animation every rendered frame. Retains the source other clips for future work.
4. Protagonist and a **small, clearly labeled pilot subset** of named NPCs (Nia, Tarek) now render the true authored skinned animation if importing succeeds. The original Stage 8 clothed procedural figures stay as fallback and for cast diversity and legacy rig/pose regression compatibility. There is no claim that every NPC is now bespoke or fully rigged.
5. Original player movement/physics, work shifts, conversations, finances, time limits, interpersonal memories, cross-district buses and the finite-life simulation remain canonical. The new animation drives *visuals only*, not the amount of money/time earned.
6. A specific native Godot CI smoke test checks actual PackedScene import, Skeleton3D >=35 bones, >0 mesh nodes, >=8 authored AnimationPlayer clips, actual clip selection and non-restart between frames, distinct player/NPC instance players, exact CC0 source ledger and real physical door interactions.
7. The existing real Godot Mesa software rendering pipeline takes an additional true in-engine image of this actual skinned actor in Walk state.

## Known quality boundaries
- The original CC0 Quaternius model is deliberately a **rig import and locomotion technical proof**, not a final clothing/art-direction design for a contemporary fictional African market. Character styling/garments are still a high-priority production task.
- Source rig includes eight clips but we have only *integrated* idle, walking and running into the gameplay controller. No claim of fully advanced gait blending, hand gestures in dialogue, face animation, footstep alignment, path-based nav animation retargeting across different bones, or NPC-specific body design.
- The existing stage-10 CC0 Kenney architecture remains unfinished low-poly art. Physical-device performance, real audio/graphics checks, cultural art feedback, extended human QA and long-form balance are still pending.

## Next: Stage 12
Introduce genuinely different licensed dressed characters with a reviewed role-appropriate wardrobe and consistent proportions; split skinned animation control into a testable motion graph (locomotion/sit/work/interact/gesture), check cameras and roof occlusion during real PC playtests, and gather on-device FPS from volunteers. Avoid world expansion until the core slice is aesthetically and mechanically engaging.
