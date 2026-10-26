# Stage 5B · The Street Has a Cost · version 0.5.1

## Implemented features (actual source, not promised V1 features)

**Distinctive illustrated district.** Old Market now has a self-contained original vector street scene: irregular concrete storefronts, covered vendor counters, a small public transport van, notice walls and working streets. Four touch-accessible hotspots expose a specific focus and lead directly to livelihood gameplay. The fictional city and its names remain provisional. This is **not** a photorealistic or culturally authenticated reconstruction of Makola, Accra, or any named real location. No external photographs, stock illustrations or logos are bundled.

**Bounded career practices.** Players can buy ordinary or higher-quality stock, sell on uncertain demand, join a cooperative for a temporary procurement discount, collect leads, verify reporting, publish verified/unverified journalism, correct mistakes, canvass civic support, and file a petition for a delayed hearing. No fixed classes; the same lifetime may pursue all three professions, limited by place, focus/time, money, inventory, evidence, and social commitments. Lost goods remain losses and shortcuts have potential collateral damage. Outcomes depend partly on a deterministic pseudo-random stream (not hidden character morality).

**Independent institutional response.** Civic petitions take eight weeks and may be granted or refused; no immediate win button. Every fourth week, unsold everyday goods risk spoilage. Deferred institutional results process during normal week advance (including `advanceWeeks`). This is a simulation, not a real-world economic forecast.

**Authored consequence scenes.** Eight new, three-choice stories with credible conflicting interests: delivery invoices, a traders' buying circle, a document discrepancy, a reporting error, the impact of a petition, electoral bargaining, and late-life encounters with old trade/reporting decisions. Street moments remember choices without determining every future outcome or rewarding virtue mechanically.

**Continuity.** `schema_version: 6` browser saves migrate versions 1–5 without changing earlier financial and narrative records or reviving a dead player. Native Godot source has parallel bounded street actions, market decoration and save schema v6. The two engine implementations have *similar rules but are not guaranteed bit-for-bit identical*, particularly in background random streams and visual presentation.

## Test & review

```sh
npm test
npm run build:preview
# file Playable_Preview.html can open without network; saves remain only on the current device/browser.
```

Stage 5B adds 24 Node checks for stock, chance, reporting, civic institutions, affordability, delayed outcomes, migration and irreversible death. Existing regression suites continue to run. The Godot parser/smoke gate executes in GitHub Actions on changes to native/data sources. At this handoff, actual Android export and native full-playthrough QA are NOT completed; do not represent the current prototype as commercial Version 1.

## Expert-review queue

- Review architectural forms, markets, transport arrangements, public notices and retail signs with people familiar with diverse African urban settings. Remove inaccurate signals before release.
- Measure performance/readability at low-end Android resolutions; prototype scene is deliberately low-complexity, not AAA art.
- Test early and late lifetimes with different starting circumstances, financial choices and decisions about injustice.
- Add original sound ambience and verified CC0 art only when each asset is checked and logged.
- Confirm novelist's country history and geography; do not silently invent canonical politics from placeholder locations.

## Stage 5C potential extension (not automatically implemented)

Increase narrative reactivity and depth: personal aftermath scenes responding to specific press errors/co-op/labor issues, family reactions, changing NPC alliances and institutional constraints. Verify the native Godot street loop against browser integration and conduct human playtests before scope expansion.
