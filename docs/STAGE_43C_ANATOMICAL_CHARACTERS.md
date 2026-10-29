# Stage 43C — Procedural adult anatomy instead of primitive cylinders

## What actually changed

- `CharacterBodySculpt` generates original, smoothly shaded **indexed ArrayMesh surfaces** with elliptical human-oriented cross-sections along anatomical height. The face/head profile narrows into a jaw rather than remaining a generic sphere. The torso has a defined shoulder/chest/waist curve; sleeves and trousers are tapered with curved joints rather than unbroken rectangular/cylindrical tubes.
- Three small deterministic body-proportion variants, keyed to existing fictional actor ID; no inference from real people, no job-based human proportions, no ethnicity or gender classification. Meshes are created **once and cached** across all people, avoiding per-frame generation.
- The existing **six mesh nodes** retain their names and the existing animated original head/torso/arm/leg `Node3D` pivots. The existing actual Stage41 eyes, nose, eyelids, brows, mouth and their original animation code remain; prior Stage43B hand-tailored clothing continues. The two CC0 pre-existing fully rigged Quaternius people remain untouched.
- Reversible `CharacterArt.set_sculpt_enabled()` allows **same camera, exact same actual adult** A/B testing against the original primitive mesh without creating duplicate actor bodies or altering economic state. This is a visual-only change. No new collider, route, person, script action, saved property, reward or consequence.
- No claims of high-end character scans, commercial-grade faces, realistic skin shading or cloth simulations; the new visual is still a restrained source-authored stylized human and is not a replacement for professional art production.

## Native and screen-quality acceptance

`tests/native_stage43c_anatomical_character.gd` verifies actual Godot mesh vertex/triangle/normal data, all six correctly replaced parts, original mesh reversibility, existing facial expression feature names, preserved walking motion and live Market and Civic staff actor identity; game `LifeState` unchanged.

`tests/visual_stage43c_anatomical_character.gd` screenshots actual Market vendor and Civic Registry clerk at **1280×800** using Mesa with 3D conversation camera and switches *only* the six replacement meshes, producing four real PNGs and requiring genuine changed framebuffer pixels at the same viewpoint.

This source is only accepted after official Godot 4.7.2 **strict project import + native regressions** and actual **Mesa/real Godot framebuffer A/B**. The permanent GitHub smoke workflow is **manual-only**. Temporary capped CI used to validate must be deleted before merging.

## Art scope remaining

Actual adult facial sculpting (ears, skin deformation, jaw and expressive muscles), clothing topology and believable tailored garments, outdoor human motion, rich scene material maps and creator-approved 3D art are still major production requirements. Preserve finite lives, autonomous morally complicated NPCs, career opportunity costs and realistic institutional consequences as gameplay foundations.
