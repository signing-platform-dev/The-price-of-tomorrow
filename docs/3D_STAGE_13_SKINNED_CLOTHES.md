# The Price of Tomorrow — 3D Stage 13: Separately Skinned Garment Prototype

## Actual implemented result
The project's existing Quaternius public-domain GLB source already contains skin weights, 41 joints and imported animations. Stage 12 only tinted the complete original body and attached small solid props. **Stage 13 creates two different, genuinely skin-weighted garment renderer objects** in Godot from the existing source mesh:

- UpperGarment: a slightly offset upper-body garment renderer, sharing real skeletal influences with the source.
- LowerGarment: a separately shaded lower-body clothing renderer.
- The two `MeshInstance3D` objects **reuse** the licensed source mesh's immutable topology, actual `Skin`, `Skeleton3D` node path, weighted bone indices and skin weights rather than attaching rigidly to the hip/head. Their **different ShaderMaterial masks** render upper/lower anatomical bands separately. Both deform with the original source's Idle, Walk, Run and Working animations. Mesh and shader references are shared when possible to keep NPC spawning efficient.
- `CharacterWardrobe` now applies a separately colored skin-toned source underlayer, upper clothing and darker trouser layer. The existing Everyday / Office / Trade / Campus controls change actual garment materials, and saved preferences still survive travel and reload.
- The pilot animated NPCs also receive independent instances of the new weighted clothes. An avatar wardrobe profile never creates free cash, status, time, qualifications or NPC reputation.
- This introduces **original shader-masked clothing regions using the existing CC0 source mesh**, not independently purchased character clothing, a proprietary asset pack or a human-designed production costume.

## Source and rights
No additional third-party assets were imported: original Quaternius CC0 `godot/assets/quaternius_humanoid/human.glb` and its source attribution/sha remain unchanged; original `godot/scripts/skinned_outfit_layers.gd` generates separate original shader-based upper/lower material layers. Every mesh derived from source triangles retains the same CC0 licensing. The machine-readable `data/art_manifest.json` explicitly marks original generated clothing as **not final art approved**.

## Verification
- Mandatory Godot 4.7.2 native script `tests/native_stage13_skinned_clothes.gd` validates that the upper and lower meshes are separate objects, have the source's unchanged bone and weight streams, resolve to their real imported Skeleton3D, respond to distinct colors, preserve authored Walk/Run/Working state changes, survive save/reload and don't damage market doors, money or time.
- The Xvfb/Mesa Godot screenshot workflow renders `stage13_source_skinned_jacket_and_trousers.png` and `stage13_skinned_garments_in_walk.png`, alongside earlier real in-engine 3D screenshots. These are actual Godot pixels, not a generated promotional image.
- CI proves engine imports and simulation invariants, **not** that the result is high-quality fashion or comfortable gaming on a real PC.

## Art limitations / next acceptance
This is a **prototype separated by original rest-mesh height-band shaders**, not bespoke hand-modeled garments with clean seams, cuffs, pockets or material UVs. It may show clipped seams, uneven silhouette, undesired face/arm coverage and unconvincing tailoring. The same Quaternius anatomy continues to be reused for pilot characters, and their faces/hair diversity remains too limited for commercial publication. Full cultural art-direction review is still necessary for our fictional African cities.

Before any commercial art claim, commission/obtain legally usable fully modeled and genuinely skinned jacket, shirt, trousers, skirts/dresses and culturally coherent hair/headwear assets, implement per-NPC silhouettes/faces, verify clothing across all author animations and camera angles, capture real physical-PC GPU and input test data, and complete human longer-form gameplay testing.

## Next phase
**Stage 14: true content/experience vertical slice QA:** measure player movement, career decisions, social arcs and economic decision satisfaction in a full mixed-life session; improve 3D facial models and dialogue gestures with licensed/owned original production assets only once fit/art-quality criteria are met. Do not extend the map merely to inflate scope.

### Engineering correction and performance
Initial construction of copied triangle surfaces was replaced by **shared source skinned mesh + distinct two-range shader masks**. Reusing the single original imported Mesh avoids rebuilding bone-weighted topology and reduces memory/CPU cost as additional autonomous NPCs enter the neighborhood. Separate MeshInstance3D nodes still bind to real skeletons and have separate color controls. This approach cannot produce a new silhouette or seams, and visual clipping is expected at the band edges.
