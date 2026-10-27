# Stage 17 — Real Native Playtest Packages and Local QA (October 27, 2026)

- Built reproducible unsigned **Linux x86_64** and **Windows x86_64** desktop-playtest exports from the actual Godot 4.7.2 project and official release templates. Explicit JSON inclusion preserves canonical game data/dialogue in the exported PCK archives.
- Added dedicated GitHub Actions CI job: import/parse all actual assets/scripts, run native acceptance, build both executables, smoke **the Linux exported binary from a clean directory**, verify ELF/Windows PE/Godot PCK signatures, generate SHA-256 build/source manifest and ZIP with a closed-test manual.
- Added opt-in **F7** anonymous local tester diagnostic log: duration, real canonical action-category counts, actual weeks advanced and FPS p10/median; opt-in session persists through 3D scene changes without changing player finances, NPC behavior, narrative, eligibility or time. No automatic telemetry/upload.
- Added official native Stage 17 test: recorder off by default, consent-on, controlled FPS statistics, actual 3D trading, real weekly economy, cross-scene restoration, consent-off report and absence of player name/dialogue/money values.
- Added volunteer physical Windows/Linux test protocol and form. **Not yet validated:** Windows GUI boot on hardware, real player engagement, actual PC GPU/thermal stability, rich controller accessibility, final African architecture/clothing art and storefront release.
- Source stage-17 binary evidence: Linux 73,519,416 bytes + 1,095,820-byte PCK; Windows 109,127,680 bytes + 1,095,820-byte PCK. Download manifests contain exact checksums/commit.

# 3D Stage 16 — Witnessed NPC Aftereffects and City Echoes (October 27, 2026)

- Implemented additive read-only `social_aftermath` observation record (max 48 entries) that watches only actual weekly `LifeState` NPC moves, canonical districts and market-credit commitment signals **after the player's prior real encounters**.
- Added optional **F4 City echoes** in-game button/panel with source-grounded public changes, dates and an explicit disclaimer that independent NPC decisions are not caused by the protagonist.
- NPC-specific follow-up lines now include relevant observed changes when the player meets an actual character again. No direct relation/network/money/time changes or invented privacy-sensitive motives.
- No-reward, bounded, cross-save persistence. Old saves start with an empty baseline; the diary cannot backfill made-up past events or duplicate the same week.
- Native Godot 4.7.2 regression performs actual in-world Nia/Tarek conversations, autonomous market-credit tightening, next week's independent district routes, same-week deduplication, save/load, a capped chronicle and empty histories of never-met strangers.
- Actual software-rendered Godot screenshot captures the **verified F4 follow-up** after a real market credit event; human artistic/usability and real-device performance audits remain necessary.

# Stage 15 — Individuated NPC Dialogue and Consequence Ledger (October 27, 2026)

- Authored nine distinct provisional psychological voices and conflicts for the full fictional cast, including contractor Nia, financier Tarek, family member Mira, organizer Bako, reporter Ama, politician Daniel, auditor Elias, teacher Samuel and clinician Zara.
- Improved real 3D person-to-person conversations with source-grounded changing market/civic context, last canonical personal memories, real relationship descriptors, evidentiary prerequisites and risk/cost previews.
- Added real outcome receipts showing actual time consumed, relationship before/after, and networking changes only after an authenticated canonical `LifeState.talk_to_npc` committed action. Declined/duplicate dialogue grants no memory or reputation.
- Bounded saved `dialogue_ledger` records up to 60 real exchanges per finite life without changing the preexisting narrative/economic RNG.
- Native Godot 4.7.2 tests speak to Nia and Tarek in the actual market, verify exact social negative/variable deltas, denied favor/repeated conversation and save/reload. Real Mesa screenshot pipeline captures dialogue's before/after feedback.
- Provisional script requires novelist/editor sign-off. Cinematic voices, facial gestures, branching authored campaigns and real player/device QA are unfinished.

# 3D Stage 14 — Real Trade, Civic and Relationship Consequence Paths (October 27, 2026)

- Created optional in-world F2 Life threads journal with three genuinely playable, independent voluntary progressions through existing economics, civic action and NPC relationships. Hidden when chatting and dismissible without changing career.
- Economic milestone: buy at the real 3D vendor (actual cash/time/inventory cost), sell under real demand and autonomous trade credit, then see actual next-week household expenses and unsold-stock risk.
- Civic milestone: gather actual council petition signatures, file with correct fee/time, track a specific petition ID through its existing eight-week administrative reply, accept either approval or refusal.
- People milestone: speak to two distinct real NPCs with canonical availability, relationship consequences and limited time, then live through another week of autonomous schedules.
- Persisted a small bounded path log alongside the canonical saved LifeState; never grants rewards, moral scores or social trust automatically. Actual life money/time and delayed outcomes remain controlled by the original simulation.
- Native engine acceptance exercises a real 3D market purchase/sale and full petition/NPC loops. Xvfb Mesa screenshot evidence captures the actual optional life HUD, money/time trade log and weekly household consequences.
- Still missing: human 30–60-minute playtest data, real target-PC FPS and controller UX, richer writer-authored voice lines, polished adult character faces, animations and comprehensive commercial art quality.

# 3D Stage 13 — Separate Animated Clothing Rendering (October 27, 2026)

- Added true separate upper/lower clothing MeshInstance3D layers sharing the imported Quaternius CC0 humanoid's actual Mesh/Skin/Skeleton3D with distinct original Godot shader masks and color parameters. No manual re-creation of licensed mesh data or expensive per-NPC CPU retopology.
- Preserved skin-toned underlying face/hands/body, independently shaded top and trousers, and all four persistent role-inspired outfits. Each independently animated NPC uses its own material state while sharing immutable source geometry.
- Native Godot verification checks binding to Skeleton3D, real imported vertex weights, two separate materials, actual Walk/Run/Working clips, save/reload, NPC wardrobe independence and cash/time/door compatibility.
- Added two genuine Godot Mesa-rendered appearance screenshots: garment standing and garment while imported walk animation plays.
- **Visual-quality boundaries:** Clothing bands are shader-driven on existing human source topology, not professionally modeled/skinned suits or shirts. Cut lines, body proportions, realistic hair/faces, cultural art review and physical-PC FPS/accessibility testing remain unresolved.

# Stage 12 — Bone Costume Accents and Imported Activity Animation (October 27, 2026)

- Added original bone-following costume accents, four identity-stable role palettes, in-world Outfit accents selector and saved avatar_style setting.
- The Quaternius-authored original Working keyframes play during successful trading, civic, classroom and paid work actions and return to Idle; failed actions grant no visual labor response.
- Existing cash/time, autonomous NPC, collision, and finite-life progression remain canonical and unchanged.
- Official native Godot 4.7.2 acceptance covers real bone attachments, saved cosmetics, economic spending and genuine source Work animation. Actual Mesa-rendered screenshot added.
- Not full professional wardrobe assets, bespoke facial hair, authentic cultural art approval or real device graphical performance sign-off.

# Stage 11 — Quaternius CC0 Skinned Humanoid and Native Animation (October 27, 2026)

- Integrated genuine externally authored Quaternius CC0 original 698,560-byte GLB binary, intact from public UMRAM-Bilkent original source. Actual 41-joint skin and eight imported source clips, not fake pivot-animation substitutes.
- New `RiggedCharacter` finds Skeleton3D/AnimationPlayer, normalizes authored mesh to adult scale, and changes authored Idle/Walk/Run clips with guarded blending without restarting on every frame.
- Protagonist and pilot named-market NPCs (Nia, Tarek) use the imported skinned rig; original clothing-differentiated procedural characters stay as fallback, limiting uncritical visual homogenization.
- Source and exact Git blob SHA, CC0 commercial license and non-final artistic status recorded in machine-readable art manifest and detailed source handoff.
- Native CI tests source scene, skeleton, skinned mesh, all eight animations, actual state shifts, independent NPC animation players, money/time invariants, doors and rights. A new real Godot screenshot visualizes the source walking rig.
- No false completion claim for the rest of the cast, animation retargeting, dialogue faces, tailored clothing, human quality review or device-level GPU profiling.

# Stage 10 — Actual Kenney Licensed 3D Models (October 27, 2026)

- Imported four original **Kenney City Kit (Suburban) CC0** authored OBJ models with source topology, UVs and normals preserved; replaced missing external MTL texture references with project-assigned tints. No third-party image/material binaries required.
- Integrated a real model of a residential building, two landscaped planters, three fence segments and two sculpted trees into the actual Godot 3D Old Market—not a generated visual-only mockup.
- Kept native building collision, Old Market entrances, NPC pathfinding, finance, schedules and persistent finite-life consequences intact. Low hides detail meshes; Balanced and High include them.
- Added machine-readable third-party source and rights records, independent native model import / triangle / physics / economic regression acceptance, plus a real software-Godot captured Kenney residence showcase image.
- Current limitations: most buildings remain procedural, Kenney meshes are low-poly and not yet an art-director-approved African streetscape, and licensed skinned-character animation remains unfinished. Hardware/audio/extended player testing also remains open.

# 3D Stage 9 — Material Variation, Camera Clarity and Living Economy Signs (October 27, 2026)

- Procedurally generated four true mipmapped image textures for exterior painted plaster, roofing, asphalt and paved roads; reused materials across surfaces with low graphics preset restoring old lightweight materials.
- Camera-to-avatar wall/roof occlusion ray and render-only fading; physical architecture collision remains intact.
- Physical Old Market trade board reflects real week, credit terms, price index and sales, updating after interactions and NPC-to-NPC economic changes.
- Native Godot end-to-end gate checks texturing, inventory money/time debits, weekly credit changes, graphics switches, wall transparency restoration and saved economic outcomes.
- Separate virtual display review captures real textured Old Market/noticeboard screenshot; real PC frame budgets and aesthetic approval still unverified.
- **Not production graphics:** no imported premium model/textures or real-device playtest yet.

# 3D Stage 8 — Articulated Character Art, Device Settings and Verifiable Licensing (October 26, 2026)

- Replaced visible player/NPC block proxies with original adult low-poly 3D designs: articulated shoulders/hips/head, coat, shoes, clothing variation, facial details, hair and stable character appearance. Kept hidden legacy meshes for existing code regressions.
- Connected existing walking and navigation motion to true animated hierarchy pivots. Cast story schedules, NPC relationships and lifetime simulation remain canonical.
- Added persistent Low / Balanced / High graphics controls, disabled decorations/shadows in Low, restored full ornamental geometry in Balanced/High, with shadows reserved for High.
- Added player-selected reduced-motion mode and native FPS/draw-call diagnostic recording; no telemetry uploads. Local JSON reports include mean/median/p10 FPS and runner/platform notes.
- CI native tests now validate actual rig presence/animation, option persistence, diagnostic math, baseline money/time invariants and explicit original-asset provenance (no fake final-art approval).
- CI software-rendered screenshots now include playable-camera character detail, a real front-facing Godot 3D portrait, market exterior and cooperative interior. A collapsible Settings button reduces UI clutter.
- Added a 208-week canonical finite-life economy/NPC/save soak gate in native CI. Human long-session gameplay remains outstanding.
- Final commercial assets, real-device profiling and human gameplay/art accessibility acceptance remain open.

# 3D Stage 7 — Visual Benchmark, Screenshot QA & Camera Readability (October 26, 2026)

- Focused Old Market art improvements: original stall fascias, goods baskets, crossing/sidewalk patterns, rooftop detail and transport trim with 588 repeated decoration instances in just four MultiMesh render batches.
- Improved street/civic color contrast, 3D title readability (dark teal overlay and dialogue panels), more oblique camera framing, automatic closer interior camera and preserved outdoor zoom.
- Reduced gameplay hotspot scanning frequency without removing immediate checks on interaction.
- Established separate real-render OpenGL/Xvfb screenshot and runner-scoped diagnostics pipeline; uploads rendered 1280x800 exterior and cooperative interior PNGs plus draw calls/CPU-frame metrics. Screenshots are rendered engine evidence, not concept art.
- Added native regressions validating batching, scene limits, camera save/restore, unchanged economic time/money and continued civic simulation.
- Still unfinished: real target-device GPU profiling, authentic architectural materials, professional rigged characters, camera/input/accessibility user testing, physically accurate ambience and long-term gameplay polish.

# 3D Stage 6 — Original Audiovisual Slice (October 26, 2026)

- Added original authored 3D decorative geometry and three cohesive mood palettes: market awnings and goods, civic plaza inlays, academic pergolas/book stacks, roof parapet details, street furniture and signage; shared material/mesh caching for repeated structures.
- Character proxies now visibly articulate leg/arm/head/torso while walking/running and subtly pose when idle, including navmesh pedestrians; off-duty staff disappear when their local shift closes. No rigged production character models yet.
- Original PCM16 generated ambience per hub and short footsteps, accepted/declined action cues. Audio is OFF until opted in, with the preference persisted and immediate mute.
- More deliberate ambient backdrop and directional shadow casting in all three native 3D scenes; no licensed or external art/audio assets imported.
- Fixed unique limb names and typed-array actor-dialogue option rendering discovered during native QA.
- Automated Godot 4.7.2 acceptance covers sound sample data/loop modes, opt-in/persisted mute, player limb motion, distinct district decoration, and invariants on economic resources. Visible gameplay, speaker/controller checks and FPS profiling remain open.

# 3D Stage 5 — Connected Civic and Learning Hubs (October 26, 2026)

- New original native 3D Civic Square and Learning Centre neighborhood scenes, each with two physical public interiors, furnished walkable rooms and scheduled canonical visitors.
- Added proximity-gated shared transport between Old Market, Civic Square and Learning Centre. Fare, connected routes, weekly time and unfinished conversations are checked by original LifeState. No free district teleport.
- Civic registry offers real canvassing/signature acquisition and delayed council petitions. Municipal supervisor supports actual qualified civic-job applications and paid work.
- Learning Centre registrar offers real tuition-backed classes. Accounts supervisor supports real qualified clerk applications and wages.
- Per-hub player indoor/outdoor position, camera and local shift now persist separately; older Stage-1 market-only save records remain supported.
- New native Godot 4.7.2 end-to-end regression test verifies entrances, staff, stories, fare denial and payment, classroom expenditures, jobs, work income and data persistence.
- Three districts are physically explorable; remaining districts, vehicles, quality artwork, rigged NPCs and recorded audio remain future work.

# 3D Stage 4 — Market Navigation and Consequences (October 26, 2026)

- A procedural Godot NavigationRegion3D excludes shopfronts, market stalls, shelter, benches and planters; characters now use genuine navigation paths rather than decorative pacing.
- Named NPCs have deterministic local opening, midday and dusk destinations; market staff become unavailable after dusk. Changing the local shift does not advance time or create income.
- Conditional, independent weekly Nia–Tarek and Mira–Bako encounters now produce persistent credit/civic signals and modest economic impacts on actual stock sales.
- Added Stage 4 end-to-end native checks for pathfinding, movement, working-hour availability, economic impacts, event idempotence and persistent saves. Earlier story/economy regressions retained.
- NPC movement and authored negotiations remain limited prototypes, not fully autonomous citizens with hour-by-hour routines. No finished 3D graphics, audio or multi-district walking yet.

# 3D Stage 3 — Living Market (October 26, 2026)

- Low-poly canonical NPC roster tied to LifeState week-level agendas; trader, cooperative clerk and market shift supervisor service actors.
- In-world spatial conversations (keyboard/controller and clickable UI) perform real stock buying/sales, job applications, paid shifts and weekly NPC relationship actions; transactional results persist in the original save.
- Next-week control applies original household and business expenses, NPC travel and socioeconomic consequences, then refreshes the local character roster.
- Native Godot e2e checks validate proximity gates, role restrictions, debited stock/cash/time, uncertain sales, wages, memories, weekly attendance, and restore after reload.
- Intentional boundaries: character models and motion remain low-poly placeholders, no recorded voices or animated rig, no citywide pedestrian navigation or daily job AI; browser still 2D.

# 3D Stage 2 — The Market Has Doors (2026-10-26)

- Added reusable original `MarketKit` for four fully modeled street facades, three functional public doors and three detached isometric-friendly indoor scenes with walls, floors, furniture, lights, signs, shelves and counters.
- Three interior rooms (Cooperative, District Council, Community Office) are physically walkable with collision and usable localized action markers; private homes remain closed.
- Door proximity + interaction opens interior, indoor exit restores exact exterior doorway; controller and keyboard supported.
- Room/position/camera persistence survives a scene reload, while all money, week and life simulation remain unchanged by doorway movement.
- Native Godot Stage 2 test covers entry via real interaction, moving indoors, restoring interior, exiting outside, multiple room switching and no free economic actions.
- No third-party models or art included; required visual QA, commercial material detail, NPCs and direct in-world business interactions remain future work.

# 3D Stage 1 — First Free-Roam Neighborhood (2026-10-26)

- Added actual Godot CharacterBody3D avatar and physics-driven top-down / elevated 3D walking simulation in Old Market.
- Camera-relative movement with keyboard and analog stick, run, orbit and zoom, collisions against market structures.
- Six in-world markers link to the existing market street work, economy, harbor, residents, power and district activities.
- 3D entry obeys travel/energy costs; return preserves original life simulation, saved position, camera settings and tab.
- Added on-screen touch/clickable interaction and exit buttons, native headless smoke and 3D handoff documentation.
- Placeholder art only; no polished animation, interior gameplay, sound design, mobile touch movement or human UX QA yet.

# Stage 5D · A City That Breathes (0.5.3)

- Original five district vector panoramas plus existing Old Market art, designed for low-end browser GPUs and zero remote imagery dependencies.
- Costed, connected six-district travel graph with walking energy/time cost and optional public fare; UI paths use the new journey API.
- Twelve mature neighborhood encounters with three defensible choices each, deferred authored consequences, relationships, costs and no alignment/morality scoring.
- Save schema 8, additive migration for 1–7, preserved completion and legacy.
- Native Godot city routes and street encounters from the same JSON, smoke-test workflow expanded.
- Optional generated WebAudio atmosphere with explicit interaction, hidden-tab stop and offline operation.
- Stage 5D deterministic tests, native smoke source, docs and release preview.

Release limitations: minimal native environmental art; full-game length and quality unverified; no human authenticity review; no on-device Android performance measurement.

## 0.5.2 — Stage 5C: People, Power & Consequences

- Added a social ledger of promises, reciprocal favors, defaulted obligations, changing NPC alignments and independent news developments.
- Implemented 12 significant authored aftermath scenes, 36 branches, and delayed consequences tied to recorded decisions.
- Added responsive Power & Promises interface and corresponding Godot scene tab/actions.
- Upgraded to save schema 7 while retaining all prior funds, careers, records, relationships and mortal outcomes.
- Added deterministic power regression suite, native GDScript power smoke acceptance gate and fixed malformed indentation in test workflow.
- Retained licensing boundaries: no externally sourced art has been introduced.

# Stage 5B / 0.5.1 — The Street Has a Cost

- Original illustrated clickable Old Market with four linked gameplay hotspots (all authored SVG; no licensed photos).
- Native Godot procedural urban stalls, canopies, unbranded van, civil noticeboard.
- Stock procurement, sales under price/demand uncertainty, temporary trader-cooperative membership, spoilage.
- Verification-based journalism: sources, corroboration, publication, misreporting consequences and costly corrections.
- Civic organizing: support signatures, hearing petitions and decisions arriving eight weeks later regardless of player attention.
- Eight psychologically nuanced three-way scenes that link to players’ actual careers and late-life histories.
- Stage 5B browser and native save schema v6, migration from earlier stages, additional independent legacy voice.
- Twenty-four new automated street-regression checks; prior suites retained; CI JSON validation expanded.
- Exact native Godot parser/run & Android QA pending fresh GitHub acceptance for this version.

# Stage 4 / One Life 0.4 (2026-10-26)
- Finite life with age, health, persistent mortality, bounded simulated time jumps, milestone reflections and permanent ending.
- Posthumous legacy from conflicting viewpoints; no morality meter or fixed worth score.
- Household relationships, guardianship, education support, recurring care costs, optional commitment and separation.
- Debt distress / insolvency rules; save schema 4 migrations for Stages 1–3.
- Browser preview, native Godot source adapter, Stage 4 test suite and source handoff documentation.
- **Important:** prototype milestone, not finished V1. Godot runtime and real device playtesting remain to be verified.

# Development changelog

## 0.3.0 — Stage 3 / The Harbor File (October 26, 2026)

- Authored and integrated 28 new interconnected political drama scenes with conditional pathways and meaningful costs; existing Stage-1 story events retained.
- Implemented five-chapter Harbor dossier, eight evidence exhibits with access limits, council outcome simulation and case-memory log.
- Added NPC reactions, delayed repercussions and nation-level resolution at Week 77, including an outcome when the player ignores the crisis.
- Improved decision UX: leave without deciding, no zero-time or insufficient-money softlocks, return to pending scenes.
- Updated Stage 1/2 save migration to schema 3, browser and Godot native source adapters, automated checks and standalone offline preview.
- Verified 41 Node tests, JavaScript syntax and offline HTML build; native Godot runtime and Android export remain untested.

## 0.2.0 — Stage 2 / Living Society (October 26, 2026)

- Added data-driven jobs with application eligibility, rejection/cooldown and shift-based compensation.
- Added owned businesses with startup capital, recurring operating expenses, volatile customer demand, labor/management time and partial liquidation.
- Added credit limits, borrowing/repayment, weekly interest, transaction ledger and changing household inflation.
- Added independent NPC locations and news-producing agenda decisions, memory/contact and relationship interactions.
- Added delayed, one-time story consequences that influence finances, relationships, trust and institutions.
- Added health/stress state, temporal life phases and 1->2 browser/native save migration.
- Added responsive Economy/People UI; native Godot panels and actions; reproducible offline HTML build.
- Expanded Node regression suite from 10 to 24 passing scenarios; validated in headless Chromium via inline HTML.
- Caveat: Godot 4 native runtime still requires actual editor/headless verification.

## 0.1.0 — Stage 1 / Foundation (October 26, 2026)

- Initial browser life simulation, 3D Godot city blockout, six locations, opening political dilemmas, foundational tests and creative documentation.

## 0.5.0 — Stage 5A: authored four-act Life Chronicle (2026-10-26)
- Added 27 original choice-driven later-life scenes, 32 changing public NPC biographies, three characters and 12 long-tail consequences.
- Added an accessible Life Chronicle route with age windows, recorded decisions and late-life legacy evidence.
- Added schema v5 migrations and native Godot reading of expanded content (engine runtime still pending).
- Preserved Harbor File and the no-fixed-career, no-morality-score, finite-life contract.
- Enhanced graphic editorial hierarchy via local CSS; curated free assets remain a later production task.
