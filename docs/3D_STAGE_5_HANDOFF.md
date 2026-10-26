# The Price of Tomorrow — 3D Stage 5: Three Connected Districts

## Milestone
Expand the Godot free-roam vertical slice beyond the Old Market to two **distinct, explorable 3D neighborhoods** without resetting careers, debts, irreversible choices or the finite-life simulation. Preserve *Big Ambitions* as an interaction/reference target, **not** a visual-polish claim.

## Implemented in Godot 4.7.2
**Three playable hubs** now exist:
1. **Old Market:** previous trader, cooperative, employer, named characters, shared-credit effects, three market interiors.
2. **Civic Square:** new procedural street/plaza landmarks, registry and assembly buildings, each with actual navigable furnished interior, front-door portal, and exits. In-world clerk supports canvassing and formal petition filing through `LifeState.street_action("canvass"/"petition")`. A municipal supervisor enables `LifeState.apply_job("civic_officer")` and `work_shift()` when qualifications and time/energy allow.
3. **Learning Centre:** separate original academic streetscape, physically enterable evening classroom and accounts office, registrar enabling tuition-backed `LifeState.take_action("learn")` (NC 100 base, two time), and an accounts supervisor enabling `LifeState.apply_job("accounts_clerk")` and real paid shifts.

The original `free_roam.gd` player controller, collision, orthographic camera, contextual talk/interact HUD and week progression are reused by all three scenes through `@export var hub_id`, rather than diverging copies of the game economy. An original `DistrictKit` reuses `MarketKit`'s building/furniture/collision mechanisms; `DistrictNavigation` builds obstacle-constrained outdoor Godot paths. `DistrictActors` only shows story NPCs currently visiting the district according to the real canonical `s.npcs[id].district` schedule. This is a staged prototype, not high-polish city art.

## Interdistrict transport and saved world
Every 3D neighborhood has actual walk-up **shared transport markers** for the other two hubs. The physically approached marker calls the preexisting `LifeState.travel_with_cost(destination,true)`, which checks real connected city routes, fare, weekly time, affordability and unresolved stories. It cannot be invoked to give free travel outside the interchange. Successful travel loads another native Godot 3D scene without returning to an abstract menu. Failed travel does not change the district or charge fare.

`exploration_hubs` maps hub IDs to separately saved indoor/outdoor location, last exterior doorway, camera orbit/zoom, and local abstract market daypart. The previous market-only `exploration` record continues to work for old saves, and the latest `requested_tab` still returns to the original native life dashboard. Existing `LifeState` save-schema version remains 8; this is additive data.

The dashboard Explore tab now offers **three native 3D launch buttons** and uses the original route/cost mechanics to enter civic and campus when elsewhere. The other city districts (home, harbor, press) are still illustrated/abstract destinations; they are **not** new explorable 3D hubs.

## Important real economic and social connections
- Canvassing costs real money/time and creates actual supporters. Petitions require twelve supporters and trigger the existing delayed council response system rather than an instant guaranteed political win.
- Education costs tuition/time and raises the canonical `education` stat, opening future jobs when combined with other experience requirements.
- Municipal and accounts jobs use the old chance-based hiring mechanics; salary comes only from actual eligible work shifts, requiring work district, time and energy. No free money or invented career ladder was added.
- Spoken-to named NPCs keep their canonical once-per-week memories and relationship effects.
- Story, finances, age, debt, family and weekly society simulation remain shared across scenes.

## Native acceptance evidence
`tests/native_three_hubs_smoke.gd` is run by `.github/workflows/godot-smoke.yml` with official Godot 4.7.2, alongside Stage 1–4 smoke checks and the older society/career narrative regression suite. This new native end-to-end test covers: both new scene loads; furnished/collidable interior counts; visiting-NPC schedules; approaching civic clerk via door and proximity; real supporter/petition cash/time effect and illicit tuition denial; denied zero-focus travel; paid civic → campus bus; preserved Civic Square location; real classroom tuition/education progression; employer qualifications, native job hiring and wage shift; persistent petitions, employment and education.

## Known limitations
- All buildings and human models remain original Godot primitive geometry / temporary low-poly prototypes. Production-quality 3D models, animations, cinematic lighting, recorded ambience and sound design have **not** been supplied here.
- Hub interiors are detached, ceiling-open spaces with scene transitions, not continuous architectural streaming.
- Only Old Market, Civic Square and Learning Centre are physically explorable. Travel through the 3D map is shared-ride gated; no cars, active transit animations or physical route driving yet.
- An abstract three-daypart clock is not a fully simulated day; autonomous NPC interactions are authored rules, not a general-purpose real-time society AI.
- A graphical human playtest, production controller ergonomics, Android export/profiling, culture/architecture review, accessibility audit and prolonged 8–12-hour play balance remain necessary.

## Next milestone
**3D Stage 6 — Audiovisual vertical-slice polish.** Choose and verify licensable 3D assets for one hub, introduce artistically consistent characters and motion, implement original or properly licensed sound cues/ambience and coherent UI/audio feedback. Test graphical quality and performance on real hardware; don't try to populate dozens of unfinished districts before one convincingly polished interactive scene exists.
