# Stage 41 — Real human-scale NPC conversation and bounded gesture performance

## Implemented source, not concept art

The previous Stage41 source uses real Godot characters but photographs demonstrated that a real NPC was still only ~60–90 pixels tall, hidden near the edge of a bulky dialogue panel. This increment adds **a physically closer two-person conversation lens** while preserving the existing walkable Godot world, the original isometric camera outside conversations, actual NPC locations, and canonical dialogue decisions.

When a player physically approaches a **visible, active** NPC in opted-in perspective view, the living 3D character and player become the actual subject. Their camera now has **57° native perspective FOV**, an approximately 4.7m target eye, gentler viewing angle and the existing right-aligned, scrollable action panel. A raycast via existing `CameraClearance` respects solid architecture rather than hiding walls. When the conversation ends, the player's saved projection/F8/F9 preference, wide view and NPC orientation are restored. The camera never moves the actual avatar or charges action time.

`godot/scripts/conversation_performance.gd` adds deliberately restrained **original procedural** arm, head and torso movements to actual `CharacterArt` adult character rigs. The source knows only what the **player actually did**: listening can prompt a nod, requesting a cautious considering gesture, challenging a guarded posture. It does **not** assert acceptance, moral goodness, emotion, truthful testimony, family consent or any outcome. It reacts to successful existing actions only, with a strictly bounded 1.35s response. The rest of the time, tiny idle listening gestures remain. The script restores the original joint rotations when the conversation ends. For an already imported **CC0 Quaternius real-skinned actor**, only a tiny outer-root visual lean is applied while its **real imported idle animation continues**—no invented lip sync or new mocap. Reduced-motion setting turns gestures off and restores neutral pose, without losing conversation choices.

Important consistency fix: the dialogue frame checks that the exact **same living Node3D actor remains visible, on duty, in this district and within 3.1m**. If the person leaves, ends a shift or disappears, the conversation closes and all visual transforms restore. Stale non-present NPC decisions do not remain live. Ordinary non-character trade, press, rent, harbor archives and weekly dialogue are unaffected.

The work is visual/interaction only. **No changes** to finite-life cash, debts, focus, weeks, age, careers, social relationships, laws, NPC autonomy, choices, save schema, taxes, stock or travel fares. Neither the body-language cue nor a camera photograph changes the NPC's actual economic/political decision.

## QA gates

- `tests/native_stage41_conversation_performance.gd`: authentic Market clerk and CharacterArt scene, close genuine native camera, physical adult head/arm movement, request/challenge neutral if declined, reduced motion, end-of-shift disappearance auto-closing, restored F8/isometric, unchanged money/week/focus/random seed.
- `tests/visual_stage41_conversation_performance.gd`: 1280×800 **real** Mesa/Xvfb captures of an actual Market and Civic person before/during real dialogue, and their actual visible body-language reactions when procedural art is present. It verifies the NPC **projected height becomes at least 30% larger**, the real subject remains left of the right-aligned panel, changed scene pixels (not merely UI), and zero financial/time edits. This is not a fake portrait, stock image, rendered AI illustration or promise of new voice acting.
- Registered in the permanent **manual-only** Godot smoke workflow and the no-GitHub-Actions local `--stage41` regression.

## Quality boundary

Even after native tests pass, meaningful artistic signoff will require careful evaluation of the saved screenshots and hands-on playtesting. This is stylized physical body language, not reliable real-human facial action, actual talk animation, complex voiced screenplay, full state-dependent polyphonic acting, a motion-captured performance or production-ready African-inspired character identity. Real close-camera blocking near tight interiors and 720p/control accessibility still require user-device evaluation.

**Status at implementation:** source committed to an unmerged development branch. Do not claim official engine or software Mesa success until the exact checkout completes those checks. Keep a separate test-only, bounded temporary CI run if local official Godot cannot be executed, then delete the temporary auto-trigger and leave all five regular workflows manual-only.
