# Stage 43F — Black adult characters for a believable West African setting

**Status:** two real Black adults sourced, verified and imported into the ACTUAL game; the original Market shift supervisor and Civic municipal supervisor were upgraded. **Official 4.7.2 strict import, inherited original facial & NPC tests, original economic-state checks and authentic Mesa game screenshots have all PASSED**. See final acceptance below.

## Non-negotiable direction

The game needs Black adults who look like actual distinct people. Avoid using white-looking avatars as permanent placeholders, rigid cloned workers, or crude dark albedo swaps. People differ in complexion, age, hairstyle, facial structure, clothing, posture, body shape and personal presentation; no single facial structure or skin color defines Black identity. Characters should suit a contemporary African district's ordinary civic and market life, without automatic ethnic costumes, tribal marks, fantasy attire, caricatures or imported national-police insignia.

## Authored individual adult pilots

- `market_vendor_black_adult.json`: mature Black adult Market trader; photo-based MakeHuman African skin, short dark hair, subtle facial hair, understated tunic and everyday trousers, realistic footwear; distinctive face/body proportions.
- `civic_clerk_black_adult.json`: Black adult Civic Registry worker; independently authored face/body proportions, deep brown eyes, dark box braids, muted professional workwear and small earrings.
- Both ask for 65-bone game-compatible skeleton, real skin weights, Idle/Walk/Run/other source animation clips and facial expression/blink/speech morph targets. This must be verified *after* actual export, not assumed.

## Verified public source / rights

The [Ara 3D Gen](https://github.com/olatunde85/3d-gen) generator pinned to exact SHA `cbb1abac9dce239af2cfacb26826bb0032f4d7a9`, MIT code and CC0 MakeHuman skin/base/hairstyles. Local notices `UPSTREAM_GENERATOR_LICENSE.txt`, `UPSTREAM_MAKEHUMAN_ASSET_NOTICE.txt`. Motion clips use CMU Graphics Lab captures; allowed for commercial project use, **not standalone reselling**. The output files must preserve provenance and avoid claiming unverified model copyright clearance for future added assets.

## Build and acceptance

Generate in a limited opt-in CI trial via `npm ci && npm run setup-assets && npm run export -- --params ... --formats glb --out ...`, verifying GLB binary, actual Mesh, Skin and Animation data, texture images and file sizes. Source MakeHuman data is sizeable (~420 MB unprocessed); store only compact final GLB, never raw upstream dataset.

Do not reproduce Stage43E's false-positive: screenshot pixel differences caused by making original characters disappear. Require an **actual visible** fully textured human at the true actor position, with correct ground height and camera framing, useful torso/face/foot dimensions and a believable pose. Also require source Idle/Walk/Run clips to affect bones in Godot while preserving economic decisions, finite life, dialogue, source actor schedules and NPC population.

**Main branch is deliberately untouched until art and animation QA.** This is a substantive attempt to supply correct Black characters, not a release-quality certification.

## Source, model and original world proof — verified

- Generator pinned to exact MIT/CC0 SHA, Model 1 `market_vendor_black_adult.glb`: **13,964,596 bytes**, SHA-256 `0adf75262a8c9efe3d92463f8f772fab90875ead695617e511e7fbdcc04915e0`. GLB: one real skinned mesh, 70 source animation clips, 13 material surfaces, 15 embedded textures/images, 71 glTF nodes.
- Model 2 `civic_clerk_black_adult.glb`: **12,042,620 bytes**, SHA-256 `ac673d4a152ee5961a72d8c5b81df16417699b938ce79b70dcd5562da3e412ec`. GLB: one real skinned mesh, 70 source animation clips, 11 material surfaces, 13 embedded texture/images, 71 glTF nodes.
- Original MakeHuman build run [#40826058662](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40826058662) produced the two tested outputs but its overall workflow was canceled because other PR commits superseded it and the push conflicted. A lightweight [recovery run #40826387343](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40826387343) successfully committed those **same SHA-verified binaries** to the draft branch without recompiling them. All raw bulk assets excluded. Both temporary generation/recovery workflows were deleted.
- The first real Godot source-only live-world run #40826547513 passed imported GLB rig and physically present person tests but human visual review revealed the imported clip **Crouch idle** had been selected by substring matching; screenshots were therefore **not** accepted.
- [Fully successful standing-person Godot/Mesa run #40827069556](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40827069556) verified **the exact imported `Idle` standing clip** for both, genuine Skin/Skeleton3D with 69 reported bones, photo-textured mesh surfaces (13 Market / 10 Civic), original two game dialogue scenes, real life/economy preserved. Genuine 1280×800 actual source screenshots: [short-lived artifact](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40827069556/artifacts/12877365693). Nonempty-vs-empty figure pixels: Market **1,392**, Civic **1,514**; old figure comparison Market **2,297**, Civic **2,487**. **Independent screenshot visual review:** both characters now stand upright, visibly have dark complexions, and carry ordinary modern clothes/hairstyles. They look more complete than the previous primitive adults but **still noticeably stylized**, especially in the source game camera and primitive environments. This is a narrow proof, not a photorealism guarantee.

## Actual playable integration prepared but not yet accepted

- `godot/scripts/source_black_adult_rig.gd` is an original, actual Skeleton3D/photo-material/AnimationPlayer wrapper with metres-based calibration, feet alignment, +Z-to-Godot -Z face orientation, canonical source clips Idle/Walk/Run and exact failed-asset fallback.
- Original `MarketActors` source actor **Market supervisor** and original **Civic municipal supervisor** are the only two pilot live NPCs switched. Their IDs, working spaces, economic constraints, autonomous schedules, proximity nameplates, conversational decision tables and finite life stay the same. The previously tested vendor and petition clerk keep their procedural fallback art to preserve Stage41/43B animation regression assumptions. No new NPC, finance fields, jobs, doors, dialogue or save migration.
- `FigureMotion` now tells this source-skinned rig to play original Walk/Run on the existing NPC route scheduler, or original standing Idle while stationary.
- `tests/native_stage43f_black_adult_staff.gd` requires both original physical adult workers, real 60+ bones, photo-textures, feet placement, orientation, canonical Idle/Walk/Run and unchanged LifeState/population.
- `tests/visual_stage43f_integrated_black_workers.gd` requires **actual real scene** source-vs-old 4 PNG screenshots, with separately sampled **EMPTY person** negative controls, so disappearance of the old actor cannot pass the test. Original game-finance state stays byte-identical.

**Acceptance rules:** strict official Godot 4.7.2 native parsing, inherited Stage41/43B/43C test regression, new real two-worker source test, 4 actual Mesa framebuffer frames with real PERSON visibility against EMPTY, independent screenshot art review, no permanent CI trigger, no merge before all pass.

## Stage43F integrated game acceptance — 29 October 2026

[**Fully successful official Godot 4.7.2 run #40827866368**](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40827866368) — **PASS**:

- Strict project source import and both source-animated Black humanoid GLBs: PASS.
- Inherited Stage41 facial eyelid/brow/lip animation: PASS.
- Inherited Stage43B original Market vendor / Civic petitions clerk real-world conversation and near person labels: PASS. Both keep their existing working original appearance.
- Inherited Stage43C original adult animation rig and source-mesh body sculpture: PASS.
- New Stage43F **real playable Market and Civic source workers** instantiate the originally employed Market supervisor and civic municipal liaison supervisor (not duplicated). Real source **69 bones** per model, 13 and 10 original textured skin/clothing surfaces, visually verified metre-height 1.803m and 1.775m. Both original Identity-safe true source Idle/Walk/Run AnimationPlayer clips work, actual source staff nameplates and dialogue options remain unchanged, original animated fallback available if imported GLB fails, no new collision or saved data: PASS.
- Real Mesa/OpenGL 3.3 **four 1280×800 PNGs** captured from the genuine Market and Civic Assembly conversations, with each original worker shown in the actual game alongside a same-camera prior procedural fallback. The critical third **EMPTY** reference was also sampled (not counted as a saved screenshot), to prevent a disappearing person from counting as a successful visual improvement. Actual human-model pixels vs empty: **939 Market**, **1408 Civic**; source model vs original: **1547 Market**, **2118 Civic**. **PASS**.
- [Original four screenshot artifact](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40827866368/artifacts/12877765724) (GitHub retention 4 days).

**Independent visual review:** new Black adult person is visible and standing in both actual game scenes. The Civic official has visible dark skin, braids, a modern jacket and skirt, with more natural body geometry. The Market worker has dark skin and ordinary tunic/trousers, but a nearby lamppost/market booth **partly occludes their face/body in the real conversation camera**. That framing remains a separate important next art/UI stage. The game and older non-upgraded NPCs remain low-poly; two authentic Black characters do **not** equal a globally finished, realistic Black African cast, nor does this test establish mobile/low-end GPU performance.

**Approval:** source models, gameplay integration and two original NPC replacements are accepted as a contained **Stage43F increment**. Not photorealistic game release signoff, not entire cast. Additional culturally varied individual African adults, grounded street environments and better source-level conversation camera framing are required in future work. Temporary automated source-generation, asset-recovery, source art-preview and final integration workflows have **all been removed**; five permanent repo workflows remain manual-only. GH Actions compute was used, precise billable minutes unverified.
