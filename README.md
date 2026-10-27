> **3D Stage 10 — Licensed model integration:** Old Market now uses four **real original Kenney City Kit (Suburban) CC0 OBJ meshes** (residential structure, planters, fences, trees) instantiated eight times. Source author, exact original Git blobs, CC0 terms and transformations are recorded in `data/art_manifest.json` and `docs/3D_STAGE_10_ASSET_LICENSES.md`. Low graphics hides extra meshes, while original market doors/economy and player navigation remain functional. These are quality-focused low-poly architecture assets—not complete custom African architecture, production character rigs or finished commercial graphics. 

> **Stage 9 — Old Market now has original image-backed plaster, road, paving and roof materials**, dynamically restored in Low graphics mode; camera-line architecture fade to keep the player visible; and a physical market bulletin showing *real* credit changes and sales after actual economic actions. Native/rendered QA tracks these effects. Materials are original procedural prototypes, not purchased or professionally licensed PBR art; Big Ambitions-level presentation remains a goal. See `docs/3D_STAGE_9_HANDOFF.md`.

> **3D Stage 8 — Original articulated people and real-device QA controls:** New code-generated adult character rigs replace visibly crude NPC/avatar proxies, with face/clothing/hip/shoulder animation and distinct roles. In Godot's 3D worlds, **F3** cycles Low/Balanced/High graphics, **F6** enables reduced motion and **F5** starts/stops *local* FPS sampling (JSON saved to `user://`), without changing game finances. A rights manifest explicitly labels art as procedural *non-final* assets. Genuine rendered close-up screenshots are produced in CI. **This is not Big Ambitions-quality final graphics or real-device FPS validation.** See `docs/3D_STAGE_8_HANDOFF.md`.

> **3D Stage 7 — Visually reviewable Old Market prototype:** Added original batched paving/stall/roof decoration (>500 details in four instanced groups), darker readable 3D HUD, more oblique camera, auto-close interior zoom and restored outdoor view. Native Godot acceptance and a **real Mesa-rendered exterior/interior screenshot workflow** produce downloadable screenshots and runner-labelled performance metrics. Software-runner FPS is *not* device performance; this is still low-poly art, not *Big Ambitions* commercial-level graphics. See `docs/3D_STAGE_7_HANDOFF.md`.

> **3D Stage 6 — Original art direction, motion and sound:** All three native Godot 3D neighborhoods now include themed original geometry/lighting, moving limb poses for the player and pedestrians, and **optional, default-off, procedurally generated PCM ambient/footstep/interaction sounds**. Audio preference persists and affects no story/economic resources. This is a **procedural low-poly vertical slice, NOT commercial-grade Big Ambitions visual or sound parity**. The offline browser preview is still 2D. See `docs/3D_STAGE_6_HANDOFF.md`.

> **3D Stage 5 — three connected, actually explorable Godot hubs:** Old Market, Civic Square and Learning Centre now have distinct procedural streets; Civic Square adds two walkable public interiors, real petitions/canvassing and municipal work; Learning Centre adds two walkable interiors, paid classes and clerical employment. In-world bus markers charge existing LifeState fares/time and preserve each hub's position. See `docs/3D_STAGE_5_HANDOFF.md`. The browser preview remains illustrated 2D, and native visuals remain prototype geometry rather than finished *Big Ambitions* graphics.

> **3D Stage 4 — Market navigation and social consequences:** Godot market characters now follow obstruction-aware NavigationMesh routes, local opening/midday/dusk duties, and authored independent Nia/Tarek and Mira/Bako weekly encounters that affect trade and civic outcomes. These are prototype rules, not fully autonomous city AI. The browser preview remains illustrated 2D. Read docs/3D_STAGE_4_HANDOFF.md.

> **NEW — 3D Stage 3, Living Market:** Native Godot 3D NPCs now follow the existing LifeState's week-by-week location schedules; interactive service staff sell real stock and pay real wages through the existing economy, and named NPC conversations consume time and remember outcomes. The in-world **Next week** control advances household expenses, autonomous agendas and NPC presence. See `docs/3D_STAGE_3_HANDOFF.md`. Graphics are low-poly placeholders and this is *not* a production-complete Big Ambitions-style game.

> **3D Stage 2 — Market & Interiors (native Godot):** Three physically walkable furnished interiors (traders' cooperative, council, community office), exterior door proximity interactions, interior exit actions, preserved viewpoint and room state, original procedural shopfronts, crossings, furnishings and lights. From the native Godot city tab choose **ENTER 3D WORLD**, travel to a front door and press **E** / gamepad **A**. Existing browser preview is still **2D**. Art is prototype kit, not professional environment art. See `docs/3D_STAGE_2_HANDOFF.md`.

> **Stage 5D · People, Power & Consequences:** New relationship commitments, recurring public NPC developments and 12 authored scenes. See `docs/STAGE_5C_HANDOFF.md`. This is a development milestone, **not a completed game**.

# THE PRICE OF TOMORROW · Stage 5D / 0.5.3

**Playable but incomplete.** A serious single-player life, economic and political RPG in a fictional republic. No fixed careers, no morality meter, and no promise that virtue always wins.

**Try the current milestone:** Open `Playable_Preview.html` offline in a modern browser; choose **New life**, visit the **Old Market**, tap scene hotspots, then explore **Street Work** for trading, investigative reporting and civic organizing. The original Harbor File, Life Chronicle, economy, relationships, aging and legacy remain available. Your save remains in your browser's device-local storage. Export a backup from the game menu before clearing browser data.

**Run development tests:** `npm test` (94 checks including 24 new Stage 5D tests); `npm run build:preview` for a freshly generated standalone preview.

**Native prototype:** Import `project.godot` in Godot 4.7.2; a matching but not feature-perfect Godot source version now includes original procedural market props and street actions. Use GitHub Actions `godot-smoke.yml` to confirm parser and startup; Android build, hardware performance, detailed UI visual QA, and full lifetime test remain open.

**Private canonical repository:** `matetcho-steven/The-price-of-tomorrow`. The game country's name, character biographies, and political history must be coordinated with the independent novel; they're provisional.

See `docs/STAGE_5B_HANDOFF.md`, `docs/ROADMAP.md`, `docs/ASSET_LEDGER.md` and `docs/CREATIVE_CONTRACT.md`. This is not a completed 8–12-hour commercial Version 1.


## Stage 5D — A city that breathes (0.5.3)

The offline browser now includes five originally drawn, differentiated district panoramas in addition to the Stage 5B market SVG. Shared city data under `data/city.json` drives a connected travel network, **walking vs. shared transport costs**, and twelve authored street encounters with differentiated social and financial impacts, one-way decisions, and delayed local follow-ups. Save schema upgraded from seven to eight; the old biography, obligations, money, decisions and career data are preserved. Both native Godot and browser have route and encounter mechanics; their interface arrangements and audiovisual polish remain different. The optional in-browser synthesized electronic ambience is opt-in only, is not licensed third-party music, and pauses when the document is hidden.

**Important:** Scenes, signs and buildings are fictional stylizations, not a historically verified Ghanaian street. Authenticity review, controlled assets, Android physical-device performance, and extensive route and narrative QA remain open. This is a prototype milestone, not the promised full commercial V1.

To test the entire core: `npm test`; run `npm run build:preview` to regenerate the standalone portable offline HTML. Do not mistake simulation unit tests for subjective literary playtesting.
 