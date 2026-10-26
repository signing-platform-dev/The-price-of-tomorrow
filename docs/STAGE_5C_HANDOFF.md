# Stage 5C — People, Power & Consequences

**Development version:** 0.5.2 — not the final commercial game.

## Production principle

The player controls only one finite life. Every powerful relationship is an imperfect human connection rather than a slot to fill. A promise brings attention before it drains cash; an introduction can yield little while imposing a duty. There is no morality score and no guaranteed conversion from social trust to wealth. NPC public positions can change without player involvement.

## Implemented this stage

- Nine named characters in the social system, including the original eight principal NPCs plus Tarek Nasso, a new, explicitly provisional private financier.
- An eight/ten-week pledge and reciprocal-favor system with explicit future due dates, actual cash costs, relationship consequences, withdrawal, and one-time renegotiation.
- Social context including nine public-links with bounded alignment (−10 to 10). The model intentionally does **not** pretend to know a character's inner thoughts.
- Nine authored public political developments that occur on calendar milestones even if the player ignores them.
- Twelve original branching scenes with 36 decisions, including household commitments, procurement records, press naming decisions, hiring, disputed minutes, public health, debt, and land stewardship. Ten plus one independently scheduled later repercussions.
- The browser Power & Promises dossier (NPC visits, interaction constraints, obligation ledger, observed links, historical log).
- Native Godot social-power tab, GDScript persistence/migration, actions, deadlines, scripted NPC developments, story link effects and smoke-test workflow (native runtime **not verified locally**).
- Save schema 7 migration from schemas 1–6. Previous dead lives remain dead; existing story decisions are not replayed.

## Reliability and verification

Run `npm test` for deterministic tests (including debt, disappearance, relationship changes, migration, and non-duplication); run `npm run build:preview` to create `Playable_Preview.html`. GitHub CI also installs Godot 4.7.2 for headless import and gameplay smoke if its workflow completes. **A successful Node test does not constitute native Godot certification.** Confirm GitHub checks and play the native interface on actual target hardware before any release claim.

## Fiction versus facts

Namera/Mavira, the harbor, individuals, amounts, prices, lobbying mechanisms and private financing arrangements are invented. This is **not** a factual guide to the laws or politics of any particular African country. Literary canon needs the novelist's approval before public release.

## Next milestone

Stage 5D: coherent environmental art/animation, sound, tutorials and narrative polish, then Stage 6 acceptance tests and playtesting across entire lifetimes. Version 1 still requires a substantial authored story and release-quality production. Do not cut final content just to advance the version number.
