# Stage 4 / One Life 0.4 — acceptance and limits

## Purpose and delivery

This milestone implements **finite player mortality, midlife/late-life progression, posthumous legacy, personal commitments, dependents, education funding, and accelerated-but-simulated time** on top of the Stage 3 Harbor File, Stage 2 economy and Stage 1 travel/action mechanics. It is still a **production foundation / integrated vertical slice**, not the promised commercial version 1.0.

### Implemented in the web engine

- Every new character begins at 22 with no fixed profession, gains a year every 52 simulated weeks, has age-marked reflections, and eventually dies; long-run age-associated mortality is seeded and the exact end is hidden from the player. Severe health crises can also end a life. The mortality coefficients are **fictional game-balance values, not a medically or actuarially accurate table**.
- Death closes the state. Travel, jobs, money actions, story actions, family choices, and weekly time progression return failures afterward. A completed life can be saved and loaded, but not resumed for gain.
- The legacy report is constructed from family support, relationships, education, work and property, politics, and life record. It has multiple contradictory voices, **no moral meter, no 'good/bad' ending classification**.
- Long-term partnership requires accumulated relationships, co-location, age and time; it can end at a cost. Guardianship and support for dependents produce ongoing expenses; giving care or funding education uses both cash and time. These are **small rule-based scaffolds**, not a fully realized romance/parenting simulator or implied marriage mechanics.
- You can advance up to 13 or 52 weeks and elect a repeatable salaried-work routine. Each individual week executes business results, bills, inflation, NPC and political movement, death risk, and delayed consequences. Time jumps stop for a currently available local story, major birthday, or death; they are **not a time teleport**.
- Personal insolvency is modeled as a restrictive restructuring after debt exceeds a threshold: debt is reduced, future credit access and some wages are restricted, and reputation/stress are affected. This keeps lifetime balances finite but needs full economic balancing, creditor storyline and legal-world research for Version 1.
- Save schema v4 migrates Stage 1/2/3 saves, retaining previous choices, family indicators, finances, and Harbor decisions.
- The standalone offline preview embeds exactly the same source data as the modular browser version.

### Engine-native Godot implementation

The Godot adapter now has the Stage 4 save schema, finite-life processing, native posthumous legacy screen, family interactions, lifetime progression and wage/insolvency calculations. The engine executable is not available in the build environment: **GDScript parser/runtime, UI interaction and exports are not verified**. Unlike browser and engine-native code, RNG and dialogue presentation are not bit-for-bit identical, and native content still needs manual visual QA. Do not claim a production Godot build until the editor and export pipelines pass.

### How to play / review

Open `Playable_Preview.html` on Android or desktop in a modern browser (or serve `web/index.html` from a local static server).

- Create your character. Visit **Your Life** for family/guardian interactions and advancing a season or year, including repeating salaried work if you are located at the job's district.
- Visit **The People** to deepen a relationship, then return after reaching 23 years of age and enough relationship to propose a commitment to eligible characters.
- The Harbor File from Stage 3 continues to run for the first 77+ weeks, even with no player intervention.
- Die through simulated old age or health collapse, then read **The Legacy**, export the record and begin another life.
- When testing mortality, use a script or test fixture: reaching a late-life death through natural weekly gameplay should take many turns and several decisions. Don't claim that 0.4 contains a complete multi-decade authored narrative.

### Verification

- `npm test` runs deterministic Stage 1, 2, 3 and Stage 4 suites.
- `node --check web/engine.js && node --check web/app.js && npm run build:preview` validates JavaScript and generates the offline HTML.
- No external asset dependencies are required to open the preview. No personal data leaves the device; local save/export is opt-in.
- `Godot` engine editor/runtime acceptance and actual browser visual smoke are **not claimed** in this environment, pending execution in a permitted browser and real device.

### Acceptance requirements before claiming the whole game is complete

- A first-life 8–12 hour editorially coherent experience with substantial midlife and later-years writing, not just time skips.
- Credible additional career ladders and switching, character evolution across decades, family/relationship arcs with realistic consequences, NPC deaths and leadership succession.
- The full economic and political system needs expanded branch coverage, broader balance scenarios and diverse player testing.
- Distinctive, coherently art-directed city assets, performance and accessibility testing on Android and Windows, soundtrack and human editing.
- Full Godot runtime, export, headless CI and on-device tests; mobile touch interactions and offline save/migration checks.

Next milestone: **Stage 5 — Narrative and visual production**, starting with authored later-life acts and multi-year NPC arc continuity, before adding assets that increase support cost.
