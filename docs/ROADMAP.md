# Production Roadmap — one complete Version 1.0

## Our rules
Stage gates measure **working deliverables**, not enthusiasm. Never claim the commercial game is complete merely because a browser slice works. No major content production until an engine-level save/load/choice test succeeds.

### Stage 1 — Foundation (0.1, delivered source)
- [x] Formalize creative constraints and shared story contract.
- [x] Make canonical JSON schemas for background, districts, cast, actions and narrative encounters.
- [x] Create a functioning browser mechanics lab, mobile-friendly UI, decisions, escalating living costs, persistent local saves, seeded luck and journal.
- [x] Automated browser-engine logic tests.
- [x] Create Godot 4.7.2 project scaffold, 3D city blockout, locations, choices, weekly actions and saves.
- [ ] Open and manually run Godot project in Godot 4.7.2; current environment has no Godot binary.
- [ ] Agree on final country, city, socioeconomic and prequel canon with the novelist.
- [ ] Create private GitHub repository and push foundation sources (completed).

**Stage-1 acceptance:** browser loop can be played on Android, tests pass, Godot project opens and performs at least one irreversible story choice, saves and reloads.

### Stage 2 — Living Society (0.2, systems implemented)
- [x] Four salaried positions with shift time, application eligibility and cooldowns, and independent starting-background progression.
- [x] Three owned enterprises with uncertain recurring returns, operating costs, liquidation and active management time.
- [x] Credit ceilings, repayments, loan interest, household inflation, modeled economic phases and transaction ledgers.
- [x] NPC schedules, institutional agenda moves, relationships, conversations, and public news.
- [x] One-time delayed consequences triggered by player flags, without a moral alignment score.
- [x] Web save schema v2, migration from Stage 1, and seeded deterministic JS tests.
- [x] Godot 4 code and UI for the Stage 2 systems, sharing the simulation JSON.
- [ ] **Native Godot runtime smoke test** and repair, on actual Godot 4.7.2 installation.
- [ ] Realistic tax/housing/dependents detail, corruption pressure based on active simulation, and richer NPC private motivations.
- [ ] Integrity check for every Godot/JS mechanics pair using identical scenario fixtures (random streams may differ).
- [ ] Browser save corruption backup/recovery beyond JSON schema validation.

**Stage-2 status:** The browser loop and 24 tests pass. See `docs/STAGE_2_HANDOFF.md` for candid limits. Native acceptance remains pending.

### Stage 3 — Scripted vertical slice (0.3)
- One compelling 45–90 minute complete dramatic story with at least 3 valid approaches to the central conflict and 2 materially different resolutions.
- NPCs react to your choices, not just their own dialogue trees.
- Writer/editor review of each major character motivation.
- One visually finished city hub; proof of target-device Android performance.

### Stage 4 — Complete life skeleton (0.5)
- Four acts: Becoming, Choosing, Consequences, Reckoning.
- Longitudinal aging, illness and mortality, relationships, career transitions, accessible political progression and economy.
- 3 starting backgrounds and 4–5 overlapping career directions.
- Full-life endings and individualized legacy recap, with no morality ranking.
- All paths reach closure with placeholder visuals/dialogue as needed.

### Stage 5 — Narrative production and art (0.7)
- Around 20 important cast members, 4 explorable hubs, 120–180 edited events and 30–50 consequential branching decisions as **targets**, subject to test feedback.
- Authentic bespoke city signs, buildings, textures, clothing and audible ambience.
- Recorded license receipts and asset attribution.
- English pass; additional languages if resources permit.

### Stage 6 — Alpha / beta (0.9)
- Every background completes a lifetime; save migration, narrative contradiction detection and economic stress tests.
- Android/PC optimization, touch and keyboard accessibility, UI scale, color contrast.
- African cultural and political sensitivity review, economics review, independent narrative editor, outside testers.

### Stage 7 — Version 1.0
- An 8–12 hour **target** for first lifetime, not a guarantee.
- Offline single player, new life → meaningful choices → end of life → legacy → restart.
- Shipping complete story without requiring DLC or V2.

### Later additions, subject to actual player demand
New districts, new career sectors, more language support and narrative depth. Multiplayer is **not** a minor enhancement and must be separately costed and designed.

## Milestone confirmation — Stage 3 / 0.3 (October 2026)
- Harbor File vertical slice implemented with conditional story routes, political documents, choice-specific time costs, NPC reactions and autonomous institutional resolution.
- Browser engine test suite 41 passing checks. Preview assembled from common canonical data.
- Remaining acceptance **before V1**: real Godot editor/runtime parse and interaction; narrative playtime measurement; mortality/legacy; expanded lifetime, careers, relationships and authored content; professional art and device testing.

## Milestone confirmation — Stage 4 / 0.4 (2026-10-26)
- Implemented playable finite-life state, deterministic age-related mortality, age reflections, explicit guardianship and bonds, family recurring costs, save migration and conflicting posthumous legacy.
- Fast-forward executes individual weeks and respects unresolved local story scenes; optional paid work routine keeps opportunity cost.
- Native Godot adapter and UI created but still require actual engine/editor runtime verification.
- Stage 5 starts expanded late-life narrative arcs and art-direction; Stage 4 remains a mechanics milestone, not the complete 8–12-hour V1.

### Stage 5A implementation status (0.5, 2026-10-26)
- [x] 27 authored age-gated scenes covering all four acts, with 2–3 choices each.
- [x] 32 age-sensitive public NPC changes across eight major people.
- [x] A source-preserving Life Chronicle and age-window navigation.
- [x] Long-delay choices and posthumous narrative acknowledgement.
- [ ] 8–12 hours of editorially reviewed story, true alternative life outcomes, full cast and all planned career ladders.
- [ ] Finalized country lore approved by the novelist; culturally verified art for one complete hub.
- [ ] Godot headless and graphical acceptance, Android and PC exports, playtesting and performance measurements.


## Stage 5B status (October 26, 2026): Implemented (0.5.1)
- [x] Original interactive urban-market scene with four focus hotspots (browser) and Godot procedural street dressing.
- [x] Real resource-management career loops: trader stock/sale, verification-based journalism and delayed civic petitions.
- [x] Eight conditional 3-choice scenes tied to livelihood decisions and long-tail consequences.
- [x] Persist street states in browser and native schema v6; no permanent career lock.
- [x] Deterministic Node regression scenarios for cost and negative outcomes.
- [ ] Native Godot 4.7.2 CI/parser acceptance for Stage 5B (run after GitHub upload).
- [ ] Authenticity review, native Android profiling, human playtime tests, more emotional narrative reactivity, commercial assets and audio.
- [ ] Comprehensive V1 narrative audit and feature completeness; **NOT finished**.


## Stage 5C — People, Power and Consequences (implemented in source, native CI pending)

- Nine-character power dossier, undertakings and deadlines, interpersonal alignments, autonomous developments and 12 new scenes / 36 choices.
- Stage 5D should prioritize authentic art/sound, stronger authored dialogue, conflict-resolution clarity, accessibility and native/browser parity.
- Stage 6 should run real-device playtests across each principal professional route, age progression, and all harbor endings; balance incomplete career ladders.
- Stage 7 can only be called V1.0 when end-to-end narrative, graphics, performance, accessibility, content rights and playability are actually accepted.


### Stage 5D (implemented as development milestone, pending native and Android review)
Five district panoramas, connected time-priced journeys, optional synthesized audio and twelve micro-narratives with remembered choices and timed follow-ups. Next: qualitative author review, deeper RPG interactions and the complete lifetime route matrix; substantial V1 not yet achieved.

## New 3D development track — Big Ambitions-inspired interaction

**3D Stage 1 (implemented in source, subject to engine/real-device acceptance):** playable CharacterBody3D, elevated camera, keyboard/gamepad inputs, collisions, contextual hotspots linked to existing simulation, saved view/location, Old Market prototype. See docs/3D_STAGE_1_HANDOFF.md.

**3D Stage 2 (implemented source; native QA gate pending):** modular procedural market dressing, physical building collision and doors, three walkable interiors, proximity-driven scene transitions and persisted room state. See docs/3D_STAGE_2_HANDOFF.md. Professional exterior/interior art, navigation polish, lighting/occlusion and human visual playtesting remain open.

**3D Stage 3 (implemented; native CI accepted):** physically approachable market sellers, clerk, employer and week-scheduled named NPCs; actual `LifeState` purchase/sale/stock, wage application/shifts, conversations, social memory, household cost and weekly routes; persistence and regression tests. See `docs/3D_STAGE_3_HANDOFF.md`. Local NPC pacing is cosmetic, not autonomous AI; next: real navigational schedules and richer world simulation.

**3D Stage 4 (implemented and native-tested):** procedural Godot NavigationMesh and routed market pedestrians, local opening/midday/dusk staffing, and conditional Nia/Tarek plus Mira/Bako interactions that affect real market income and civic indicators. See docs/3D_STAGE_4_HANDOFF.md.

**3D Stage 5 (implemented; native integration accepted):** Civic Square and Learning Centre 3D scenes, four new physically walkable interiors, real petitions and municipal employment, tuition and clerical work, physically initiated fare/time-gated bus travel between three hubs, and per-hub position persistence. See `docs/3D_STAGE_5_HANDOFF.md`. Still a prototype; not all six districts are 3D.

**3D Stage 6 (implemented in source and native CI):** original visual dressing across three hubs, Godot dynamic limb posing, per-hub synthesized audio, ground footsteps and in-world feedback, opt-in sound preference, lighting. All assets original. See docs/3D_STAGE_6_HANDOFF.md. **Not yet** comparable to reference-game professional asset, animation or audio quality. Physical-PC graphical QA / actual speakers, GPU profiling and release art remain pending.

**3D Stage 7 (implemented in source, engine QA and screenshot pipeline):** Old Market original instanced sidewalk/roof/trade-detail benchmark (588 instances/4 batches), real Mesa-rendered PNG captures and runner-labelled performance diagnostics, improved HUD legibility/oblique camera and persisted context-aware interior zoom. See docs/3D_STAGE_7_HANDOFF.md. This verifies rendering output, **not** Big Ambitions-level visual quality or PC/mobile GPU performance.

**3D Stage 8 (original character and device-QA foundation implemented):** original articulated avatar/NPC adult low-poly rigs with facial/hair/clothing detail, persistent Low/Balanced/High graphics, reduced-motion setting, optional local FPS measurement tool, third true-rendered character close-up, and art provenance manifest with no unverified license claims. See `docs/3D_STAGE_8_HANDOFF.md`. **Pending stage-8 production gates:** professionally reviewed/licensed models, target-PC/mobile benchmarks, human visual/controller/audio/accessibility sessions and extended-lifetime gameplay balance. These cannot be declared complete from automated CI.

**3D Stage 9 (next):** first production-approved market slice: incorporate rights-cleared higher-quality assets/rig animation, evaluate real-PC screenshot and performance feedback, reduce camera/interaction friction and run longer finite-life playtest acceptance.

**3D Stages 6–8:** professional licensed art, animation, audio, city expansion, optimization and full PC beta / release checks. Original narrative/lifetime/legacy acceptance remains required. This is a revised presentation track, not a cancellation of the game's principles.

**3D Stage 9 (implemented, test gate pending):** original reusable image-backed plaster/road/roof/paving materials for Old Market; visibility-aware camera wall fade without collision changes; in-world credit and trading noticeboard linked to canonical economic consequences; Godot screenshot and native acceptance. Source `docs/3D_STAGE_9_HANDOFF.md`. This is **not** final-art or Big Ambitions quality parity.

**3D Stage 10 (next):** rights-cleared professionally modeled neighborhood set, mature skinned character animation, cohesive material/lighting style and independent physical-device performance/aesthetic acceptance.

**3D Stage 10 (imported CC0 model vertical slice):** four real independently audited Kenney City Kit (Suburban) OBJ art models in a playable 3D Old Market: authored building, trees, planter, fence in eight placements; rights/source checksums, Godot import validation, real screenshots and Low-detail compatibility. See `docs/3D_STAGE_10_ASSET_LICENSES.md`. **Not final graphics**: skinned character/animation, custom African art direction, target-PC FPS and human visual QA still pending.

**3D Stage 11 (next):** verified CC0 rigged humanoid plus real Godot AnimationPlayer/AnimationTree locomotion, coherent architectural art set, production materials; measure PC/device performance and preserve finite-life simulation. Don't call it commercial-ready based on headless checks.

**3D Stage 11 (CC0 humanoid rig and keyframed locomotion imported):** actual Quaternius public-domain rigged GLB (41 skinned joints and 8 authored clips) visibly replaces player and named pilot NPC proxy meshes. Native Godot imports and plays real idle, walk and run, keeping the Stage 8 articulated clothed fallback and all finances/social simulation. Exact source hash/license under `docs/3D_STAGE_11_RIGGED_ASSET_LICENSE.md`. **No** release-quality attire or diverse full-cast rigging claimed.

**3D Stage 12 (next):** model-sheet-driven, contextually appropriate clothed characters and per-role customization, more animation state use for conversation/work gestures, measure real-device performance and run multi-hour player experience acceptance before more city expansion.

**3D Stage 12 (implemented):** actual source-skeleton-bound accessories, identity-stable wardrobe accent palettes, saved avatar appearance controls and source Quaternius Working clip tied to successful economic actions. This is a role/animation technical slice, not finished tailored clothing or artist-approved NPC diversity. See docs/3D_STAGE_12_WARDROBE_ACTIVITY.md.

**3D Stage 13 (next):** professionally skinned garments and alternate faces/hairstyles, a richer activity/dialogue animation graph, target-PC audiovisual QA and longer real playtesting before city expansion.

**3D Stage 13 (implemented, automated QA):** source-skin-bound upper/lower clothing renderer layers, non-destructive shader separation and independent jacket/trouser colors, reusing the original Quaternius skin weight data on the actual imported rig. Live wardrobe persistence/NPC styles and source animation integration preserved. Source: `docs/3D_STAGE_13_SKINNED_CLOTHES.md`. **This is a functional costume appearance prototype, not professionally designed garments or approved full character art.**

**3D Stage 14 (next):** coherent art direction and proper custom garment mesh topology, expressive faces/hair variants and dialogue/action animations; evaluate a real 30+ minute game loop on player hardware with FPS/audio/UI measurements, social/economic balancing and market-life satisfaction before city expansion.

**3D Stage 14 (real player experience vertical slice implemented):** optional HUD guidance/journal for actual 3D market stock purchase/sale, real weekly household costs and autonomous trade credit; actual Civic Square signatures → specific petition → 8-week reply; and two distinct canonically available NPC conversations → next-week schedules. F2 toggle and saved opt-in bounded journal. No player money/XP/reputation cheats. Full test: `tests/native_stage14_life_threads.gd`, documentation: `docs/3D_STAGE_14_LIFE_THREADS.md`. **Actual multi-hour human engagement and hardware profiling not yet verified.**

**3D Stage 15 (next):** polish the first full player's week and a choice/consequence arc with more specific human dialogue and responsive action feedback, test with real players on representative PCs and pursue original licensed production clothing/buildings rather than broadening the map.

**3D Stage 15 (implemented and accepted natively, rendered QA pending final gate):** nine authored yet provisional citizen voices, real shared-world contextual concerns and actual NPC memory/trust/contact requirements in the 3D physical conversation window. Outcome receipts and bounded saved dialogue_ledger use the canonical LifeState's *observed* focus, relationship, contact and network changes; duplicates and failures create nothing. See `docs/3D_STAGE_15_NPC_DIALOGUE.md` and `tests/native_stage15_dialogue_consequences.gd`. Not professional spoken dialogue, mature facial art or human-engagement certification.

**3D Stage 16 (next):** longer-term between-meeting NPC follow-ups grounded in actual world events and remembered choices, deeper player economic/political opportunity cost and real-device/UI playtesting without expanding placeholder neighborhoods.

**3D Stage 16 (observational social-aftereffects vertical slice):** real source-verified NPC market-credit agreements, public moves and scheduled relocation enter a bounded, voluntary F4 City Echoes journal only after a genuine previous conversation. Later real 3D NPC dialogue refers back to actual autonomous events without attributing them to the protagonist. Does not modify legacy LifeState finance, social RNG, time, morality or career eligibility. Native Godot QA and software-rendered screens validate the observation path. See `docs/3D_STAGE_16_SOCIAL_AFTERMATH.md`.

**Stage 17 (next, quality gate rather than automatic feature inflation):** playable packaging on representative PC, real frame-rate/audio/controller testing, 30–60-minute player feedback, authored dialogue final review, credible culturally grounded production models/rigs, accessibility and balancing. Do not call these complete based only on CI.

**3D Stage 17 (reproducible PC playtest distribution implemented):** actual Godot 4.7.2 Linux/Windows desktop exports built from official release templates in GitHub Actions; clean-folder exported Linux startup and Windows signature validation; checksum/archive provenance and closed-volunteer test guide. Additive opt-in, local-only F7 anonymous gameplay/FPS summary and mandatory native engine test. Builds are *unsigned closed playtests*, not product releases. Full handoff `docs/3D_STAGE_17_PLAYTEST_DISTRIBUTION.md`, tester report `docs/STAGE17_VOLUNTEER_REPORT.md`.

**3D Stage 18 (next, not pre-approved):** collect actual volunteer 30–60-minute playtest and physical-PC frame rate, accessibility and gamepad evidence; prioritize verified defects and difficult character visuals/dialogue/decision experiences; only then improve/re-export commercially suitable assets. **No fixed number of remaining stages can certify release quality without this evidence.**
