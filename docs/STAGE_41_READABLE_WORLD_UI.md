# Stage 41 — Readability and visual identity, first source increment

## Why this is a production requirement

The **real** Stage 40 Mesa screenshots exposed avoidable defects: five minuscule world-space route labels overlapped near the street, identical olive/grey street layouts weakened place identity, and oversized top menus obscured portions of the playable 3D scene. This increment improves legibility **before** larger art/animation work; it is NOT a declaration that the game now has commercial graphics.

## Implemented

- **Compact high-contrast HUD:** a 108px deep dark status banner instead of the former 123px stack; small title, practical inputs and financial/time counters arranged into three distinct rows; header buttons and Life Threads/City Echoes shortcuts aligned without consuming almost a quarter of the frame.
- **Physical transit wayfinding:** when, and only when, the avatar actually approaches the real shared-transport interchange, a readable screen-space, dark-and-gold directory lists **the five existing routes** from the current district. It clearly states fares/time still apply and that the avatar must physically walk to a specific marker and interact. The directory is a view, not an invented route, remote travel button, changed cash/timer, or fast travel menu. It disappears inside buildings and when dialogue or weekly receipts open.
- **Suppressed overcrowded 3D waypoint labels:** rather than rendering five overlapping microscopic text elements, only the genuinely nearest marker can show a larger, outlined 3D caption at useful distance. The actual physical route markers and `LifeState.travel_with_cost` remain unchanged.
- **Distinct material treatment:** industrial Harbor Works receives slate/steel streets and a non-colliding far-edge basin/quay band; the Independent Newsroom ward gains light limestone walking surfaces and physically accurate non-colliding crossing paint. These original meshes are cosmetic, not transport, harvestable materials, businesses or new collision obstacles. All six native districts and original game systems remain unchanged.
- **No new licensed images, no external fonts, no sound samples, no ads.**

## Testing plan and honest boundary

Source test `tests/native_stage41_readable_transit.gd` constructs real Harbor and Press scenes and verifies route panel existence, a compact real HUD banner, five actual physically located destinations, nearby-only appearance, a maximum of one 3D label, modal and interior suppression, and **bit-for-bit unchanged lifetime save data** during read-only wayfinding.

`tests/visual_stage41_readability.gd` produces actual 1280×800 software Mesa images at the physical stop in both districts, captures the identical world after hiding only the route panel, and verifies at least 650 genuine differing sampled route-panel pixels with no source data edits. This is rendered visual evidence, not professional composition approval.

The tests are attached to the normal **manual-only** native workflow and available locally through:
```bash
bash tools/bootstrap_godot_472_local.sh --stage41
bash tools/bootstrap_godot_472_local.sh --through41
```

**Status:** source committed. This increment is not native/Mesa approved until the new exact checkout actually passes. After verification, retain the real screenshots for human evaluation. Remaining visual release gates are still large: high-quality architectural models and textures, readable and culturally grounded environmental identity, varied explorable interiors, convincing animated humans and NPCs, character close-up cinematography, sound mix, accessibility at 720p/1080p, GPU-performance profiling and human hands-on testing.
