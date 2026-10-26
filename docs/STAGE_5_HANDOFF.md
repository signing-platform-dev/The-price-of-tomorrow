# Stage 5 / Life Chronicle v0.5 — delivery and candid limits

## What is implemented now

This is **the first complete Stage-5 development slice**, not the completed production Stage 5 or the planned 8–12-hour Version 1.0.

- **27 authored personal scenes**, 2–3 choices each, across four phases (Becoming, Choosing, Consequences, Reckoning) and five themes: household, trade, journalism, civic governance and education. The earlier Harbor File (34 story events) is preserved. Not all content is reachable in one playthrough.
- **A Life Chronicle interface** shows story opportunities in their age windows and districts; a player can decline to participate. A separate record saves chosen actions and integrates them into the posthumous legacy, without a moral meter.
- **8 recurring named NPCs**, including municipal auditor Elias, transport organizer Bako and clinician Zara; **32 public career milestones** change their visible circumstances over decades. Some public reports respond to earlier choices. These are bounded, authored schedules, not genuine sentient agents.
- **12 newly delayed consequences** triggered by personal decisions, some following the player several years later. Their economic effects are designed to be ambiguous, not a hidden virtue reward.
- Age-gated story eligibility, conditional participation, money requirements for paid decisions, save **schema 5** migration preserving Stage 4 characters, decisions, legacy and NPC memories.
- Original CSS-only editorial visual treatment for the four life acts, a mobile-adaptive archive layout and reduced-motion support. No external copyrighted art and no unlicensed assets have been bundled.
- Godot data loading, story age gates, character milestones and a native Life Chronicle tab have been coded. **Godot has passed a 4.7.2 headless startup CI check (see verification).** Native parser/runtime errors, exports and real mobile performance remain unverified. JS and GDScript remain separate implementations; behavioral parity testing is still needed.

## How to review

1. Open `Playable_Preview.html` locally (standalone, works offline) or run `python3 -m http.server 8765` and visit `web/`.
2. Begin a character, open **Life Chronicle**, and visit places where open story leads appear.
3. Live seasons/years via Your Life. Stories appear as age windows open. NPCs change public roles at thresholds. Your Harbor outcome remains part of the country's background.
4. When the life ends, view narrative records and posthumous perspectives.

## Verification and constraints

- `npm test` checks deterministic original subsystems and the Stage 5 age gates, story data references, payment constraints, NPC years, save migration and legacy.
- `node --check web/engine.js && node --check web/app.js && npm run build:preview` rebuilds the embedded, no-dependency preview.
- **Local Playwright Chromium was blocked by an administrator rule**, for both file and localhost access, so no browser visual-smoke pass is claimed; screenshots have not been validated at this stage.
- Godot 4.7.2 was downloaded by GitHub Actions; its headless editor import and native game run for 20 frames passed after adding the missing root project.godot file. This is a preliminary parser/startup smoke test, not full gameplay or Android validation.
- No critical human editorial review, African cultural authenticity review, localization, scene performance budget, engine export, or production artwork has been completed.

## Next development tranche

1. Expand the passing Godot startup check with interaction, save/resume parity and on-device exports; repair any observed discrepancies.
2. Editorially revise the scene set with the novelist's final agreed country/canon and map important choices into different institutional and family outcomes.
3. Add a licensed asset manifest and one fully dressed, culturally verified district rather than a generic African city.
4. Broaden interactive career ladders, cross-decade families and socioeconomic consequences; full systematic branch and balance tests.

**The final Version 1 remains substantial and complete by design; version 0.5 is not an early access commercial release.**
