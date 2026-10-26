# THE PRICE OF TOMORROW · The Harbor File 0.3

A **single-player, offline-first African political, economic and philosophical life RPG** set in the fictional Republic of Namera (working canon). **One player character, no fixed starting profession, no universal morality score.**

**Status:** Stage 3 narrative vertical slice with supporting economics and independent NPC behavior. **Not the finished Version 1.0.** Full lifetime, permanent death, legacy, final art and complete career breadth remain future work.

## Play on Android or PC without installing an engine

Open **`Playable_Preview.html`** directly in a current browser. Choose a household, visit the six city districts, work and study, build connections, operate businesses, borrow/repay, save locally and follow **The Harbor File**. After Week 3 its dossier introduces a multi-stage public infrastructure crisis. Some scenes expire. Important scenes consume weekly time; choices may change the future of characters and institutions. The city decides the fate of the corridor in Week 77 even if you never participate.

A **HARBOR FILE** tab contains five narrative movements, location links, relevant evidence documents with uncertainty notes, a personal decision history and eventually an institutional outcome. The fiction is not political advice or an endorsement of any real party.

## Source and tests

- Godot project: `project.godot` (Godot 4 native blockout, source-level integration, **native runtime test pending**)
- Original narrative: `data/events.json` and `data/harbor.json`
- Society and rules: `data/simulation.json`, `data/actions.json`, `data/world.json`
- Browser core and UI: `web/engine.js`, `web/app.js`, `web/styles.css`
- `npm test` — 40 deterministic checks across Stage 1, Stage 2, and Stage 3
- `npm run build:preview` — produce self-contained `Playable_Preview.html`
- `npm run serve` — run local server; open `http://localhost:8765/web/`
- Stage-specific details: `docs/STAGE_3_HANDOFF.md`

**Note:** Browser and Godot implement common content and major rule families but are separate runtimes. No native runtime equivalence claim is made before Godot headless/editor tests and manual device reviews.

## Creative constraints

One life, irreversible opportunity cost, imperfect information, plausible economic and political institutions, independent morally complex NPCs, unequal luck and no guaranteed rewards for decency. Provisional names and chronology must be synchronized with the novel's independently managed Story Bible before publishing. Version 2 should add new content, not be necessary to finish Version 1.

[Full roadmap](docs/ROADMAP.md) · [Stage 3 acceptance](docs/STAGE_3_HANDOFF.md) · [Asset ledger](docs/ASSET_LEDGER.md)
