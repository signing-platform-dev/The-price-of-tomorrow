## 28 October 2026 — actual engine and Mesa verification

**Verified and recorded** with official Godot 4.7.2, not source-only speculation: [successful capped native + real Mesa run #40611578596](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40611578596). It passed npm and authored-story integrity checks, strict real editor import/20-frame boot, and **five of five native Stage 38/39/40 tests**, including the new real harbor/public-record and press/paid-editorial tests.

The software-Mesa/Xvfb test generated **six real 1280×800 screenshots**: two exteriors, two walkable furnished interiors and two physical read-only records overlays. The browser-rendered source checks observed ~13,192 and 13,217 genuine sampled pixels change when opening the Harbor and Press records UI, respectively. The native scripts show no unwanted money/time/RNG change from merely inspecting records.

**Visual caveat:** the genuine captured frames show small, hard-to-read world-space/transit labels, a distinctly blocky geometry style, very similar four-corner site plans, and crowded upper HUD. This is a verified functional 3D proof, **not** commercially acceptable finished graphics. Stage 41 must address readable camera typography, art variety, environmental detail, close-up animation, grounded design and hands-on device testing. Do not represent screenshot pixel diversity alone as artistic approval.

**Credit discipline:** only one small, exact-branch GitHub Actions job was launched for this increment. After it passed, the temporary one-shot workflow was deleted and its marker PR #67 was closed unmerged. All five normal workflows remain manual-only. Exact organization minutes remaining were not retrieved.

# Stage 40 — Harbor Works and the Independent Newsroom are physical places

## What is implemented (not merely planned)

The two remaining original districts in `data/world.json` now have native, traversable Godot 4.7.2 scenes: `godot/scenes/harbor_roam.tscn` and `godot/scenes/press_roam.tscn`.

Each has two actually furnished rooms accessible through the existing collision/door/character/camera system. Harbor Works features Workers' Records Hall and a Corridor Survey Office; its other yards are visibly closed. Industrial cranes, a loading area and weathered container silhouettes are authored original geometry, **not imported or licensed stock photographs**. The independent newsroom features its editorial room, printing and corrections office, radio antennae, news files and local notices. The existing pedestrian navigation, separate saved exploration states, lighting/graphics presets, original procedural opt-in audio, NPC location rules and finite-life travel costs are reused. The main city and each local shared transport stop now include all six original districts. No new path gifts the player a travel fare, a route, wages, a stock order or a house.

**Physical Harbor archive:** Enter the actual Workers' Records Hall and approach its marker. Read the original `LifeState.harbor_documents()` evidence **without spending** an opportunity; only documents legitimately unlocked by the actual week and earlier choices appear. After the genuine assembly decision, the winning resolution and its disputed aftermath can be read without pretending an inquiry has proved guilt. No document reading changes the lifetime save or unlocks a false testimony.

**Physical press desk:** Enter the actual newsroom and approach the editor's table. The player can source one unverified account, verify an existing lead, publish a checked lead, publish early with consequences, or pay to correct a real earlier publication. All five actions use `LifeState.street_availability()` and `LifeState.street_action()`, with the **existing** costs, one-time opportunities, editorial source/verified stocks, adverse corrections and permanently saved ledgers. Invalid actions, action from the street, remote button presses and already unavailable actions cannot bypass the financial/ethical rules. Reading the press summary is free.

**Late-life story:** Each district also has a physical testimony marker, but the canonical `LifeState.available_events()` determines what the player actually qualifies to encounter. The harbor hosts its own post-resolution story; the press hosts later source and archive disputes. Stages 38–39 remain independent of these locations, so previously saved stories and ordinary tab access are not destroyed.

## Added source and test gates

- `godot/scripts/harbor_press_kit.gd`: distinct original low-poly scene kit with real interiors.
- `godot/scripts/free_roam.gd`, `godot/scripts/main.gd`: physical interactive desks, story markers, scene transitions and six-district transit.
- `godot/scripts/scene_dressing.gd`, `godot/scripts/world_audio.gd`: distinct original visuals and procedural harbor/newsroom sound, no new licensed media.
- `tests/native_stage40_harbor_press.gd`: tests physical room/door/desk construction, actual historic record access, truthful harbor resolution story eligibility, media action spatial gates, actual costs and saved verification.
- `tests/visual_stage40_harbor_press.gd`: requires **actual software-Mesa Xvfb framebuffer**, captures exterior/interior/live records dialog in each district, verifies real changed pixels and zero cost for reading alone.
- Adds the native test to the existing **manual-only** Godot smoke workflow and to the `--stage40` local pinned-Godot 4.7.2 runner.

**Status for this increment:** source authored. The prior Stage 40 home and market/civic tests were passed on an earlier checkout, but new Harbor/Press changes **have passed** focused official Godot and six real Mesa frame checks, with broader release QA and aesthetic review outstanding. No new GitHub Actions minutes should be spent automatically. Remain a draft until verified.

This is not a seamless megacity or professional art. Harbor politics, labor disputes, independently surviving family/press narratives and career agency need further content; animation and environmental graphics need full commercial-quality iteration.
