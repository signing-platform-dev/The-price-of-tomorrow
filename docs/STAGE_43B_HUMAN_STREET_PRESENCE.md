# Stage 43B — grown-up human presence in live 3D streets

Implemented as actual GDScript on the existing actor rigs and physically walked six-district world. **Source, native Godot 4.7.2 and genuine Mesa OpenGL checks have now PASSED. This is a modest visual increment, not finished professional character art.**

## Focused changes

1. `CharacterArt`: small original adult temporal shading/cheekbone transitions, a bridge along the existing nose, chin and hairline details, subtly layered clothing lapels/seams/folds and dark shoe soles. These are built directly under the **original animated head, chest and leg pivots**; they therefore follow the existing Stage41 real brow/eyelid/mouth and gesture animation, with no replacement emotional logic, invented speech/face capture or skinned-avatar claim. The two CC0 licensed rigged adults remain unchanged.
2. `MarketActors`: the pre-existing source citizen nameplates are smaller, drawn **with depth testing**, and shown only if the actual player stands within seven world meters of a person in the same physically entered space. They fade softly at the edge. The actor is never removed or fabricated; `visible_contacts()`, walk navigation, source NPC weekly locations, livelihood, shifts and all conversations remain canonical.
3. `free_roam.gd`: world citizen labels update on the existing 85ms proximity tick, plus **synchronously when the existing dialogue opens/closes**, so the physical adult's close-up isn't hidden beneath a giant floating name, and exiting restores a nearby person as an approachable human.

## Native and real-render acceptance

- `tests/native_stage43b_human_presence.gd`: genuine Market vendor and Civic Registry clerk; original face-act animation nodes preserved, all authored new pieces attached, near-only labels, depth-occlusion mode, same-frame dialogue visibility restoration and exact byte-identical finite-life state.
- `tests/visual_stage43b_human_presence.gd`: original Market and Civic **actual 1280×800 Godot 4.7.2 Mesa** before/after screenshots of the same real actor and same 3D camera; hide only newly authored facial/clothing pieces for comparison and require actual pixel changes. This does not prove photorealism.
- The regular `.github/workflows/godot-smoke.yml` remains **manual-only**; Stage43B native regression is registered there. The native source checks have now been executed and passed on the official engine; a separate Mesa visual acceptance produced real rendered pixels.

## Constraints

No saved data migration, new NPCs, collision changes, cost/weekly schedule, false emotional state, character identity inference, new licensed art or stateful background agent. The original faces remain modest primitive/procedural assets rather than professional realistic people. The improvements aim at grounded visual restraint, not a false claim of a fully finished 3D life simulator.

## Actual validation and visual QA — 29 October 2026

[Official focused Godot 4.7.2 Actions run #40817225858](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40817225858) — **PASS**:

- Strict full editor import/GDScript parse: PASS.
- Inherited Stage41 actual brow/eyelid/mouth acting and rest pose: PASS.
- Inherited Stage41 spatial NPC nameplate, identity, pose and restore: PASS.
- Stage43B physically instantiated Market trader and Civic Registry clerk, eight subtle face parts and nine tailored/fabric/sole parts anchored to the original articulated skeleton, labels hidden when distant and restored after a real 3D close-up, exact LifeState invariance: PASS.
- Real Mesa llvmpipe OpenGL 3.3 1280×800 **four frame** A/B of physically present Market and Civic workers, same camera with/without new detail: PASS.
- Unaltered framebuffer changed **1,129 sampled pixels (Market)** and **1,425 (Civic)** when new original face/clothes geometry was hidden; these are sampled differences, *not* a photorealism score.
- [Download original short-lived CI artifact (four actual PNGs)](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40817225858/artifacts/12872901878). Artifact expires under three-day Actions retention.

**Transparent regression history:** [initial run #40817043128](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40817043128) caught an inherited Stage41 check when the repositioned avatar had not yet refreshed label visibility. The real source fix refreshes the nameplate synchronously on camera position as well as walking proximity/dialogue. [Run #40817134252](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40817134252) then caught a test-harness state baseline taken before an intentionally saved camera-mode preference; the Stage43B test now snapshots after that allowed preference change. A superseded intermediate Actions run was canceled by concurrency; only #40817225858 is counted as the final PASS.

**Manual screenshot review:** the Market trader and Civic clerk are genuinely rendered inside actual game locations, with readable source-backed choices. The new clothing seams and facial features are visible but **subtle**. Face proportions and body construction still clearly show primitive, stylized shapes. Some background character/world details are unrealistic. This is **not** equivalent to professional facial geometry, modern high-resolution clothing, full adult motion capture, consumer hardware performance or finished game quality.

The temporary PR-synchronized testing workflow is removed after successful verification. Permanent GitHub workflows remain manual/opt-in only. The test used bounded GitHub Actions compute; exact billed minutes were not independently measured.
