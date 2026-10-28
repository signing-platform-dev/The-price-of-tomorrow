# Stage 41 — Source-authored living adult faces, not implied consent or fake lip sync

## Implemented real Godot 3D source

The player can already approach a real 3D citizen and view their body-language gestures during the actual canonical dialogue. Stage 41 now gives the **original procedural adult faces** physical, reversible, low-cost native mesh movement at that moment, instead of relying entirely on a static stylized mask:

- Two actual eye meshes blink on a deterministic, per-character phase (not synchronous global randomness; no modification to game seed).
- Two real brows move subtly and asymmetrically for conversational cues; existing mouth geometry widens/opens *slightly* for a limited, authored interaction accent. **It is not spoken dialogue, phoneme sync, an emotion classifier or proof that a favor was granted.**
- The original `CharacterArt` facial mesh gains modest real eyelid surfaces, ears and lower-lip contour, all source-authored in Godot, without external art licenses, paid textures or doubling skeletons.
- `CharacterFaceActing` snapshots all five existing eye/brow/mouth transforms and restores them **exactly** after every update, for reduced-motion, and upon closing the encounter. The existing `ConversationPerformance` retains full responsibility for body gestures and real narrative action gating. Two CC0-skinned citizens continue with their actual imported animation clips; procedural facial transformations are applied only when the procedural art is the visible model.
- Deterministic bounded gestures cannot advance a year, modify NC, focus, social relationships, source documents, stock, employment, trust or autonomous NPC agency. A visually guarded brow is not a moral judgment or a game outcome.

## Acceptance

New `tests/native_stage41_facial_performance.gd` builds an **actual** playable Old Market, approaches its real vendor, switches into native perspective and opens a real character dialogue, then checks: exactly two eyes/two brows/mouth, original sculpted lid/ear pieces, genuine eye blinks and reopening on real mesh geometry, a bounded mouth/brow gesture, **reduced-motion exact pose restoration**, refused action not becoming an authored response, and exact saved money/focus/week/seed preservation. It tests that all five original geometry transforms are restored on exit.

New `tests/visual_stage41_facial_performance.gd` renders genuine **1280 × 800** software-Mesa screenshots of live Market and Civic Registry contacts, before and during a reaction, and checks changes in pixels close to the real head's projected coordinates—not just text or a black dialogue panel. The test is a source fidelity and basic visibility check, not independent professional aesthetic approval.

The existing permanent Godot workflow remains **manual-only**; the focused native acceptance also runs locally without GitHub Actions credit using `bash tools/bootstrap_godot_472_local.sh --stage41`.

**Status:** source is on a development branch awaiting official Godot editor import, real native regression and real Mesa visual test before merge. The final game still needs professional humans/face rigs, real acting, readable choices, material texture work, human device testing and its complete 8–12-hour campaign. No voice performances or cinematic recordings are fabricated.
