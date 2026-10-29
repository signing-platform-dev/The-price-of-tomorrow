# Stage 43F — Black adult characters for a believable West African setting

**Status:** isolated asset-build pilot. Do not merge into main or replace a playable citizen until actual Godot render/animation acceptance passes.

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
