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

**Verified in a fully successful official Godot 4.7.2 native and real software Mesa run:** [focused acceptance run #40820387401](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40820387401) (details below). The permanent GitHub smoke workflow stays **manual-only**. Temporary capped CI is removed before merging.

## Art scope remaining

Actual adult facial sculpting (ears, skin deformation, jaw and expressive muscles), clothing topology and believable tailored garments, outdoor human motion, rich scene material maps and creator-approved 3D art are still major production requirements. Preserve finite lives, autonomous morally complicated NPCs, career opportunity costs and realistic institutional consequences as gameplay foundations.

## Verified native and visual results — 29 October 2026

**Official Godot 4.7.2 source and genuine Mesa rendering: PASS**, [Actions run #40820387401](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40820387401).

- Strict full-editor GDScript parsing and asset import — **PASS**.
- Inherited Stage41 face/blink, brow and expression compatibility — **PASS**.
- Inherited Stage43B Market/Civic actor, nameplate and appearance regression — **PASS**.
- Stage43C authentic source ArrayMesh triangle normals/indices, six animated body part replacements, ID-only proportion variations, reversible old exact original mesh references, physical Market and Civic NPC and unchanged finite-life save — **PASS**.
- Mesa llvmpipe OpenGL 3.3 real 1280×800 screen captures: **4 genuine frames**, same camera, same real living Market vendor and Civic Registry clerk, each with/without only the six new model surface shapes — **PASS**. Source-computed pixel differences are **2,830 sampled pixels (Market)** and **2,758 (Civic)**; this proves a change in rendered geometry, *not* perceived beauty or anatomical correctness.
- [Short-lived real-render artifact](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40820387401/artifacts/12873824511) (four source PNGs; 3-day GitHub artifact retention).

**Human review of the real screenshots:** the original cylindrical/spherical bodies have genuinely been replaced with wider shoulder-and-waist profiles, a more shaped head silhouette, curved limbs and simpler contour shading. The figures remain distinctly stylized, with a constructed head/hair and boxy facial detail. In the real Market/Civic close-up they can still look cartoon-like, and the environment itself is low-poly. Further substantial art production is needed before a convincing grounded 3D society or release quality can be claimed.

The brief opt-in local native command on a fully checked-out branch is `bash tools/bootstrap_godot_472_local.sh --stage43c`; it runs inherited Stage41/43B regressions and the new true anatomy test, with no Actions minutes. For genuine 3D A/B on a PC with a working Mesa/X11 display, use the complete repo, Godot 4.7.2 and `tests/visual_stage43c_anatomical_character.gd`.

The focused hosted validation did use GitHub Actions compute (11-minute job cap); exact billable minutes were not independently retrieved. The temporary PR-triggered workflow is deleted after successful verification, and all permanent workflows remain manual-only.

**CI status transparency:** a previous run #40820309293 reached all native/Mesa test PASS lines and uploaded the four PNGs but its overall workflow was subsequently canceled by an automatically superseding PR synchronize; it is **not** counted as a fully successful workflow. The authoritative completed-success run is [#40820387401](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40820387401), with no failed steps. The temporary PR event trigger has now been removed; later metadata commits do not cause further automatic test jobs.
