# Stage 3 acceptance report — The Harbor File 0.3

## What is actually implemented

This milestone builds a persistent, nonpartisan, character-driven political crisis inside the existing economic life simulation. **It is a narrative vertical slice, not a complete lifetime and not an 8–12-hour V1 release.**

- **The Harbor File:** 28 new authored scenes across four substantive movements and an aftermath movement, in addition to six Stage-1 opening events. The text is original, and the provisional republic and cast remain subject to approval alongside the separately developing prequel novel.
- **Branching:** optional story windows with expiration, availability based on earlier flags and evidence, NPC reactions, material/weekly time requirements, a reversible leave-without-deciding control to avoid zero-time deadlocks, and choices that alter economic and institutional conditions. Four conditional scenes are only accessible after relevant earlier actions.
- **The dossier:** five-stage public timeline; personal decision history; eight documents, some contingent on actually obtaining the evidence; links to travel to open narrative moments; persistent outcomes. These are evidence exhibits with declared limitations, not truth-certainty or morality scores.
- **Autonomous national outcome:** the city reaches a council decision in Week 77 whether or not the player participates. Institutional outcomes include construction under oversight, suspension, rapid completion and fractured compromise. Economic/political conditions and earlier choices contribute to the decision; none is a moral ending, and no player is required to be a hero.
- **Continuity:** Stage-1 and Stage-2 browser saves migrate to schema 3 without resetting careers, property, relationships or previous choices. A native Godot adapter includes the new story data, event eligibility, choice costs and council-resolution calculation.
- **Offline preview:** one HTML file generated from canonical source with no remote assets, APIs or mandatory accounts.

## Verification

- `npm test`: 10 foundation + 14 living-society + 17 Harbor File checks = **41 deterministic tests**.
- `node --check web/engine.js`, `node --check web/app.js`, `npm run build:preview` passed.
- **Browser manual interactive check:** document separately whether a local headless Chromium smoke test completes; tests above do not by themselves establish visual usability on specific devices.
- **Native Godot runtime:** Source-level integration only so far. The engine binary is not included and the project is not claimed to have passed Godot's editor parse or Android export. Godot parity requires an engine-side smoke test as a development gate.

## Scope limitations and realism

The 28 new scenes are around 5,000 authored narrative words, with mutually exclusive moments. A first playthrough is **not verified to take 45–90 minutes**; that duration remains an editorial/playtest target and needs further content and pacing work if testing finds it too short. Scene backgrounds are a procedural Godot blockout or stylized browser illustration, not a final authentically art-directed African city. NPC autonomy is rule-based, not unrestricted natural-language AI. The current council decision is a transparent rule system, not a complete political institution simulator. Major characters' age-specific arcs, careers beyond current prototypes, permanent death and posthumous legacy remain for later stages. Do not market this as V1.

## How to review

1. Open the standalone `Playable_Preview.html`, create a life and visit **The City**.
2. Advance to Week 3; open **HARBOR FILE** for the opening chapter and first public document.
3. Visit Civic Square; make a choice in **Where the Road Will Go**. Check that it costs time when selected and records a named action.
4. Advance through subsequent weeks, finding linked story moments in the dossier; explore press, harbor, market, campus and home.
5. Week 77 brings a council decision even when you have taken none of the story routes. Four scenario outcomes are covered by deterministic tests.
6. Save, reload, and confirm your dossier choices, unlocked documents, relationships and finances persist.

## Next gate

Stage 4 should implement **finite mortality, family and career expansion, the complete-life progression architecture and a non-moralizing legacy system**, while extending character-specific followups and adding a truly measured narrative playtime gate. Do not disrupt the separate prequel-novel canon.
