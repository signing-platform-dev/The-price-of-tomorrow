# Production Roadmap — one complete Version 1.0

## Our rules
Stage gates measure **working deliverables**, not enthusiasm. Never claim the commercial game is complete merely because a browser slice works. No major content production until an engine-level save/load/choice test succeeds.

### Stage 1 — Foundation (NOW, 0.1)
- [x] Formalize creative constraints and shared story contract.
- [x] Make canonical JSON schemas for background, districts, cast, actions and narrative encounters.
- [x] Create a functioning browser mechanics lab, mobile-friendly UI, decisions, escalating living costs, persistent local saves, seeded luck and journal.
- [x] Automated browser-engine logic tests.
- [x] Create Godot project scaffold, 3D city blockout, locations, choices, weekly actions and saves.
- [x] Create private GitHub repository and commit Stage-1 sources.
- [ ] Open and manually run Godot project in a Godot editor; current environment has no Godot binary.
- [ ] Agree on final country, city, socioeconomic and prequel canon with the novelist.

**Stage-1 acceptance:** browser loop can be played on Android, tests pass, Godot project opens and performs at least one irreversible story choice, saves and reloads.

### Stage 2 — Systems spine (0.2)
- Economy with wages, loans, businesses, price shocks, taxes, housing, skills and eligibility; unit tests of conservation and debt.
- NPC state machine: traits, needs, private facts, power, memory and relationship changes; no costly open-ended LLM dependency.
- Event scheduler that reacts to world state and past choices rather than fixed week only.
- One robust save schema, migration, replay logs and corruption recovery.
- Responsive Godot UI parity with browser mechanics lab.

### Stage 3 — Scripted vertical slice (0.3)
- One compelling 45–90 minute complete dramatic story with at least 3 valid approaches to the central conflict and 2 materially different resolutions.
- NPCs react to your choices, not just their own dialogue trees.
- Writer/editor review of each major character motivation.
- One visually finished city hub; proof of target-device Android performance.

### Stage 4 — Complete life skeleton (0.5)
- Four acts: Becoming, Choosing, Consequences, Reckoning.
- Longitudinal aging, illness and mortality, relationships, career transitions, accessible political progression and economy.
- 3 starting backgrounds and 4–5 overlapping career directions.
- Full-life endings and individualized legacy recap, with no morality ranking.
- All paths reach closure with placeholder visuals/dialogue as needed.

### Stage 5 — Narrative production and art (0.7)
- Around 20 important cast members, 4 explorable hubs, 120–180 edited events and 30–50 consequential branching decisions as **targets**, subject to test feedback.
- Authentic bespoke city signs, buildings, textures, clothing and audible ambience.
- Recorded license receipts and asset attribution.
- English pass; additional languages if resources permit.

### Stage 6 — Alpha / beta (0.9)
- Every background completes a lifetime; save migration, narrative contradiction detection and economic stress tests.
- Android/PC optimization, touch and keyboard accessibility, UI scale, color contrast.
- African cultural and political sensitivity review, economics review, independent narrative editor, outside testers.

### Stage 7 — Version 1.0
- An 8–12 hour **target** for first lifetime, not a guarantee.
- Offline single player, new life → meaningful choices → end of life → legacy → restart.
- Shipping complete story without requiring DLC or V2.

### Later additions, subject to actual player demand
New districts, new career sectors, more language support and narrative depth. Multiplayer is **not** a minor enhancement and must be separately costed and designed.
