# Stage 43B — grown-up human presence in live 3D streets

Implemented as actual GDScript on the existing actor rigs and physically walked six-district world. **Source changes must pass native Godot and genuine Mesa images before merge.**

## Focused changes

1. `CharacterArt`: small original adult temporal shading/cheekbone transitions, a bridge along the existing nose, chin and hairline details, subtly layered clothing lapels/seams/folds and dark shoe soles. These are built directly under the **original animated head, chest and leg pivots**; they therefore follow the existing Stage41 real brow/eyelid/mouth and gesture animation, with no replacement emotional logic, invented speech/face capture or skinned-avatar claim. The two CC0 licensed rigged adults remain unchanged.
2. `MarketActors`: the pre-existing source citizen nameplates are smaller, drawn **with depth testing**, and shown only if the actual player stands within seven world meters of a person in the same physically entered space. They fade softly at the edge. The actor is never removed or fabricated; `visible_contacts()`, walk navigation, source NPC weekly locations, livelihood, shifts and all conversations remain canonical.
3. `free_roam.gd`: world citizen labels update on the existing 85ms proximity tick, plus **synchronously when the existing dialogue opens/closes**, so the physical adult's close-up isn't hidden beneath a giant floating name, and exiting restores a nearby person as an approachable human.

## Native and real-render acceptance

- `tests/native_stage43b_human_presence.gd`: genuine Market vendor and Civic Registry clerk; original face-act animation nodes preserved, all authored new pieces attached, near-only labels, depth-occlusion mode, same-frame dialogue visibility restoration and exact byte-identical finite-life state.
- `tests/visual_stage43b_human_presence.gd`: original Market and Civic **actual 1280×800 Godot 4.7.2 Mesa** before/after screenshots of the same real actor and same 3D camera; hide only newly authored facial/clothing pieces for comparison and require actual pixel changes. This does not prove photorealism.
- The regular `.github/workflows/godot-smoke.yml` remains **manual-only**; Stage43B native regression is registered there. Never mistake source review for real render execution.

## Constraints

No saved data migration, new NPCs, collision changes, cost/weekly schedule, false emotional state, character identity inference, new licensed art or stateful background agent. The original faces remain modest primitive/procedural assets rather than professional realistic people. The improvements aim at grounded visual restraint, not a false claim of a fully finished 3D life simulator.
