# Stage 10 — CC0 Kenney Authored 3D Models

## Verified official permission
Source artist: **Kenney**. Pack: City Kit (Suburban). Official license page: https://kenney.nl/assets/city-kit-suburban — listed **Creative Commons CC0 1.0**, including commercial game use. License text: https://creativecommons.org/publicdomain/zero/1.0/.

Copied from the public CC0 model repository https://github.com/petroulacl/fps-buildings-env-kit (subfolder buildings/kenney-city-kit-suburban/Models/OBJ format). Exact original Git blob IDs are recorded in data/art_manifest.json. This origin record is independent of and corroborated by Kenney's own CC0 publication.

| Vendored mesh in godot/assets/kenney_city_suburban/ | Exact original upstream SHA | Our scene use |
| --- | --- | --- |
| building-type-h.obj | 4bd9ae48cc6cf508b8940817d9b813e2a9ccbf85 | Private-residence building model |
| planter.obj | 181a027a26418b2101cbbe05e50adecd4fde970d | Two perimeter planters |
| fence-1x3.obj | c2cf353f711f0d32b6a90c291912878b3c62d794 | Three fence pieces |
| tree-small.obj | df01945b2afed921328e82c0034c49dae9fa3502 | Two sculpted trees |

**Transformation disclosure:** Authored vertices, UVs, normals and mesh faces remain; unused MTL/material-reference lines have been replaced with comment lines so the model does not require Kenney's source colormap. Godot assigns new original tint materials at runtime. The source geometry is third-party CC0, **not** our original 3D modeling.

## Working implementation
- KenneyMarketSet loads four actual imported OBJ Mesh resources with Godot 4.7.2 and places eight MeshInstance3D objects into the **real playable Old Market**. No remote download at gameplay runtime.
- Imported objects use **only visual overlays** on already reserved/non-traversable locations. Existing doors, collision shapes, NavMesh, employment, business trading, NPC relationships and aging continue in their canonical systems.
- Low graphics profile hides imported extras. Balanced and High show them. Model/resource/triangle diagnostics are machine readable.
- Stage 10 automated native acceptance validates actual meshes/topology, render placement, CC0 manifest rows, unchanged physics/economic state and existing building-interior functionality. Real engine Mesa screenshots are collected separately.

## Boundaries
These are recognizable artist-made low-poly meshes **not** final culturally validated architecture. This stage has **not yet** integrated a licensed skinned humanoid with professionally authored idle/walk/run animations; the original Stage 8 articulated character remains. Real GPU-device and human art quality testing are outstanding. All four imported models are tagged final_art_approved=false in the manifest. Public-domain legal permission is not the same as artistic suitability.

## Next
Stage 11: integrate an independently licensed Quaternius or comparable rigged humanoid and locomotion clips, then complete one coherent scene with production material/lighting review and real-device FPS checks. Preserve single finite life and opportunity-cost gameplay.
