# Stage 43E — Genuine Microsoft MIT human asset pipeline: technical PASS, in-game ART GATE BLOCKED

29 October 2026. **Branch-only research artifact; not a shipped game change.** Source base is main (accepted Stage 43C), NOT failed Stage43D. Production actor appearance, life/economy, source story and existing animation remain unchanged.

## Source and license

Official [microsoft/Microsoft-Rocketbox](https://github.com/microsoft/Microsoft-Rocketbox), a Microsoft Research **MIT-licensed** library of 115 independently modeled and rigged avatars. The complete upstream MIT copyright/notice is carried verbatim at `godot/assets/rocketbox_pilot/LICENSE_MICROSOFT_ROCKETBOX.md`. Commercial distribution permitted with required license text preserved. The two pilot originals are:
- `Assets/Avatars/Adults/Male_Adult_07/Export/Male_Adult_07.fbx` plus the original `m013` face/body/opacity image textures.
- `Assets/Avatars/Professions/Business_Female_01/Export/Business_Female_01.fbx` plus the original `f014` face/body/opacity image textures.

Every exact Git-blob SHA, expected file size and official path are pinned in `tools/stage43e_sources.json`, then verified before conversion with `tools/stage43e_fetch_sources.py`. Raw 2K TGA (~80 MB total) and FBX sources are **not** committed; only verified compressed output GLB and exact license.

## Successfully built, committed to draft PR #94 ONLY

1. `godot/assets/rocketbox_pilot/Male_Adult_07.glb` — 3,935,356 bytes, SHA-256 `9d2867eea11072e03708552bcdc0b6c309cbc9b4cfd7c77cbeb019c0d0abee4f`.
2. `godot/assets/rocketbox_pilot/Business_Female_01.glb` — 4,763,080 bytes, SHA-256 `e1f93ee43be862757a8d2cba707c68ded70d3bd89d2226eae66d0d6af51ac58b`.
3. Original Blender-to-GLB and studio PNG converter `tools/stage43e_convert_rocketbox.py` retains source FBX armatures, mesh UVs and photographic face/body textures. Source RGBA opacity material was correctly wired after an initial magenta-hair QA rejection. Current neutral studio snapshots now display natural hair/faces, intact formal and casual outfits, real adult proportions and distinct independent models.
4. **FBX armature and GLB rig** are truly present; original Godot 4.7.2 importer test reported 80 bones and three source-textured surfaces in both preview models. No invented 3D faces or rendered-only stand-ins.

Source conversion [fully successful build #40823790331](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40823790331). Studio photographs in its [short-lived artifact](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40823790331/artifacts/12875093209).

## Actual Godot 4.7.2 city-world test: executable PASS, visual FAIL

`tests/visual_stage43e_rocketbox_pilot.gd` mounts the *real original GLB* on an actual canonical actor for comparison; the test does not persist the replacement. A Godot source-only strict project import and inherited Stage43C life/actor regression passed, then Mesa/OpenGL produced four authentic 1280×800 Godot screenshots in Market and Municipal Registry.

- Godot importer had real 80-bone Skeleton3D and three material-textured surfaces; the first attempt encountered an FBX centimeter unit mismatch (0.018m measured bounds). Test normalization was revised and rerun. The [fully successful engine/render workflow #40824234862](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40824234862) generated genuine before/after frames, and the test's pixel-delta assertions passed.
- **Independent human screenshot review rejects this as a production character upgrade.** In the Market screenshot, the original shop worker vanishes from the expected on-screen location after test mounting, and the replacement cannot be clearly seen there; Civic also fails to show the source person convincingly in view. The computed change scores (10,443 Market and 2,818 Civic pixel samples on an earlier canceled-but-step-passing run) largely detect **a removed figure / changed scene**, and are **NOT evidence of a successful visual upgrade**.
- The original extracted source GLB root glTF node has a 0.01 scale inherited from its FBX centimeters, while the Godot import geometry reported unusual ~0.018m bounds before normalization. A real skeleton can still render off-screen due to armature/root transforms or incorrectly calibrated placement. **Precise failure mechanism not proven**; investigate mesh/armature joint transform, Godot imported AnimationPlayer bind poses, actor screen projection and viewport visibility, not merely reapply generic exterior scale. Do not claim "Godot visual PASS" just because the workflow exited successfully.

Evidence: [actual Godot four-frame Actions artifact](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40824234862) (run artifact may expire). A separate local side-by-side human QA sheet is available in this ChatGPT session.

## Blocked merge / acceptance checklist

**PR #94 must remain DRAFT AND UNMERGED.** The game continues with accepted main Stage43C. Before changing any actual source actor:
1. Reconstruct correct glTF unit/armature conversion so the complete imported human appears physically at the named actor position in the living Market/Civic camera. Capture **real person present**, not disappearance.
2. Validate the actual silhouette, skin, face/hair alpha, materials and visual proportions on each new model in Godot; compare from an avatar-focused camera with known 1.7m geometry. Require both standalone Godot character-studio and real scene shots, not just pixel differences.
3. Verify imported Idle/Walk/Run clips or **real animation retargeting**, correct root/foot motion, believable character movement and preservation of NPC weekly agency and approach interaction. A source skeleton alone is not proof of playable locomotion.
4. Produce individual adult variety and culturally grounded clothing rather than apply one generic person to every worker; choose/commission more suitable clothing and skin/hair assets if needed. Keep all licenses pinned and preserved.
5. Run native source tests, real Mesa Godot preview and meaningful screenshot QA, plus device performance before accepting **any** merge into main.

Both temporary PR-triggered GitHub Actions workflows were removed after validation. Original five permanent workflows remain manual/opt-in only. Test compute used limited Actions minutes (actual charged usage not independently verified).

### Reproducible local QA (opt-in)

```bash
python3 tools/stage43e_fetch_sources.py
xvfb-run -a blender --background --threads 2 --python tools/stage43e_convert_rocketbox.py
# Godot 4.7.2 official engine after assets exist:
godot --headless --path . --editor --import --quit
xvfb-run -a godot --rendering-method gl_compatibility --path . \
  --script res://tests/visual_stage43e_rocketbox_pilot.gd
```

No unsupported claim of fully professional African characters or a released game is made.
