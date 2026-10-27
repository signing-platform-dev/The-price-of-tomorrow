# 3D Stage 12 — Skeleton-following costume accents and authored work motion

## Implemented
- `CharacterWardrobe` attaches small, independently original geometric accessories to the **actual 41-bone Quaternius Skeleton3D** at Head and Spine2 using `BoneAttachment3D`. Accessories respond to genuine imported source skeletal animation. A deterministic wardrobe accent palette supports Everyday, Office, Trade and Campus, with stable identity-based color variation and role defaults. The actual underlying CC0 source mesh receives color tint only.
- The playable character has a real in-world **Outfit accents** selector under the already collapsible Settings menu; changes immediately update the imported character and persist in `LifeState.s.visual_preferences.avatar_style` across districts/restarts. No time or cash is spent; the profile persists through graphics preset or reduced-motion changes.
- Nia and Tarek (the Stage 11 pilot subset using source rigs) now get identity-configured palettes and bone attachments. The remaining original `CharacterArt` characters retain distinct original clothing prototypes.
- The Quaternius source GLB already contains an artist-authored **Working** animation. `RiggedCharacter.play_activity("working")` now activates the real AnimationPlayer clip when physically approved market trading, valid paid shifts, education, canvassing or petitions occur. It returns to imported Idle automatically after a brief interval. Failed/unauthorized interactions don't trigger labor animations. The original weekly `LifeState` economy alone determines cost/outcomes; animation calls cannot generate income, time or NPC relationship changes.
- `RiggedCharacter` continues to use genuine Walk/Run/Idle state transitions; the additional Working clip uses the same source skinned skeleton. Animation playback is an actual imported clip, not a replacement moving-geometry illustration.
- Adds `tests/native_stage12_wardrobe_activity.gd` as mandatory official Godot 4.7.2 headless acceptance. Test verifies true bone attachments, live style color changes, saved preferences, actual market purchase as the prerequisite for Working, completion back to Idle, independently configured NPCs, persistence on scene reentry and a rights manifest declaration.

## Asset provenance and truthfulness
- New code-based accessories and palette material control are original to this repository; all real skinned animation clips and source mesh remain **Quaternius CC0**, their original model/skin/clip file tracked precisely in `data/art_manifest.json` and `docs/3D_STAGE_11_RIGGED_ASSET_LICENSE.md`.
- This milestone does **not** add entirely separate professionally skinned shirts, dresses or suits, hairstyles accurately sculpted for every role, gender customizers, facial blendshapes, authentic contemporary African wardrobe references, or genuine dialogue-specific gestures. A body-wide color tint plus skeletal ornamentation is a **functional, preliminary costume system**.
- `final_art_approved=false`. Cultural authenticity, per-character concept art, model sheets, character variety, human aesthetics and actual PC/mobile performance are still outstanding.
- No new game district, career or income cheat added. Existing mortal-life, opportunity-cost, independent NPC and business systems are preserved.

## Hands-on testing remains
Open native Godot 4.7.2, enter Old Market and Settings → Outfit accents. Inspect character from front and in running/walking motion. Visit a trader, purchase an actual stock bundle if affordable and see the source Working animation without losing control of the real simulation. Enter Civic Square and return; ensure preferred style remains. On target PC test frames/minutes using F5, confirm visible accessories on actual skeleton, evaluate clipping, silhouette, character diversity and accessibility. These tasks cannot be certified from CI alone.

## Next milestone
Stage 13 should emphasize **distinct full outfits as skinned meshes** (not more accessories), motion-safe costume topology, credible mature human faces/hair/cloth, real-PC performance and final art-direction review for one neighborhood. The game's commercial artistic quality and substantive lifetime gameplay still require substantial work.

## Actual rendered review
The software-Mesa visual review in GitHub Actions outputs **nine actual 1280×800 Godot screenshots**, including separate `stage12_office_accent_idle.png` and `stage12_bone_attached_office_working.png`. They demonstrate the same actual imported skinned figure and palette/attachment transition under imported Idle and Working author clips. This still requires a human art review; the Work pose is crouched/bent and is not a substitute for bespoke cashier/teacher/journalist gestures.
