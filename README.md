# The Price of Tomorrow — Life Chronicle 0.5.0

**Stage 5A development milestone**, not the complete Version 1.0: an offline-first, one-life political and economic role-playing simulation set in a *provisional* fictional African republic.

Players have no predefined permanent career or morality score. Money, time, health, responsibilities, reputation, relationships, institutions, luck and irreversible decisions shape each life. The game ends with a contested legacy, not a winning score.

## Play now

Open `Playable_Preview.html` in a modern browser, or use `npm run serve` and open the local `web/` application. Saves use the browser's local storage. The browser preview is a **2D interaction laboratory**, not a shipping Android application.

Explore the **Life Chronicle** and **Harbor File**, work or create businesses, age through the four acts, get to know people and discover a posthumous legacy. A single playthrough cannot access every scene; some narratives depend on age, previous decisions, resources and location.

## What's included

- A complete simulated **finite lifetime**, with changing age, money, health, family commitments, debt, and an irreversible end.
- Employment, starting and running businesses, borrowing, inflation, economic uncertainty and persistent financial effects.
- An independent Harbor development crisis, including documentary evidence and political decisions even if the player opts out.
- **27 additional authored Chronicle scenes** across Becoming, Choosing, Consequences and Reckoning, added to the existing 34 events; **12 additional delayed effects**.
- **Eight recurring named NPCs**, including **32 public life/career milestones**; they have limited deterministic agendas, not generative personalities.
- Divergent remembered actions and a posthumous Legacy screen without a simple good/evil meter.
- Save schema 5, including migration from earlier prototype versions.
- Mobile-adaptive and reduced-motion-friendly Chronicle interface; mature provisional art direction, without bundled external art.
- A native Godot source project and procedural city blockout at `project.godot`, alongside the browser version.

## Development and verification

```sh
npm test                # 70 deterministic Node tests
npm run build:preview   # regenerate the standalone HTML preview
npm run serve           # development server
```

**Automated acceptance checked on GitHub Actions (October 26, 2026):** 70 Node tests, JSON and preview build checks pass; official **Godot 4.7.2** performs a headless editor import followed by a 20-frame native game run without logged parse or runtime errors. This verifies basic engine startup, **not** gameplay parity, Android exports, performance on phones, human playtesting, or full commercial-release quality.

## Key directories

| Path | Purpose |
| --- | --- |
| `data/` | Public story data, NPC arcs, economy, Harbor events and lifetime rules |
| `web/` | Browser engine, UI and responsive styles |
| `godot/` + `project.godot` | Native Godot prototype |
| `tests/` | Deterministic economy, political, lifespan and Chronicle regression tests |
| `docs/STAGE_5_HANDOFF.md` | New implementation, verification and limitations |
| `docs/ASSET_LEDGER.md` | Creative and third-party licensing provenance |
| `docs/NOVEL_HANDOFF.md` | Parallel, independent prequel-novel continuity |

## Scope and IP constraints

The country, institutions, characters and literary canon remain provisional until coordinated with the separate novelist. The current architectural blockouts are *not* presented as culturally authenticated African locations. Commercial-quality writing edits, asset creation, coherent styling, sound, game balance, translations, smartphone QA, accessibility auditing and complete Version 1 content remain significant future work. Keep this repository private while the original intellectual property is developed. See `docs/ROADMAP.md`.
