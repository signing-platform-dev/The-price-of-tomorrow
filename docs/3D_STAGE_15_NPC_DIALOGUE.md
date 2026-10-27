# 3D Stage 15 — Individual Human Voices and Truthful Social Consequences

**Implemented in the real Godot 4.7.2 free-roam scenes, subject to automated engine and rendered-output acceptance.** This stage enriches player–NPC interaction without rewriting the canonical economic simulation, introducing morality points, or claiming voice-acted final dialogue.

## What the player experiences
When approaching an actual named citizen in the 3D streets of Old Market, Civic Square or the Learning Centre, a dialog panel now displays:
- An **individual authored opening and tension** for that exact person, reflecting their documented role and internal contradictions in the provisional Republic of Namera lore. All **nine** existing fictional NPCs have distinct voice data in `data/npc_dialogue.json`.
- A **dynamic, true context**: tightening trader credit (Nia/Tarek), local transport safety (Bako), or the actual existence/absence of verified corridor/audit evidence (reporter Ama, official Daniel and auditor Elias). Other characters continue to voice their own independent priorities; no fake player-sponsored dialogue outcome is added.
- Their **real existing relationship score** and a non-moral, descriptive status (cautious, strained, familiar but not obliged).
- Their **canonical last meeting**, exact time/prerequisite warnings and distinct descriptions for Listen, Request Favor and Challenge with Evidence. The actual `LifeState.talk_to_npc()` still decides whether a person is physically there, already contacted this week, willing to help, convinced by evidence or simply uninterested.
- After a valid and actually committed conversation, an immediate **consequence receipt**: NPC's source-system response, true time spent, relationship delta, network change (if any). The same exchange appears in the ongoing panel when returning to that person later.

## Morally complicated people, not a morality meter
The authored opening lines differ in their convictions, blind spots and private motivations. Examples:
- Nia Kebre worries about paydays and small suppliers while running hard bargains.
- Tarek Nasso may bankroll public services while holding traders to merciless terms.
- Ama Belaro worries about evidence versus sources' safety, while her reporting may still be wrong.
- Mira Tesso sees actual household bills that politicians' promises don't pay.
- Daniel Orsu sees coalition survival and public office power as means to reform, with compromises that may betray that aim.
- Bako Mori organizes transport solidarity but doesn't automatically represent every driver.
- Samuel Dera worries about lost class time and rent, not just abstractions.
- Elias Kandri is a procedural auditor whose scrutiny can both protect and delay.
- Zara Oden prioritizes patients but admits healthcare decisions can impose harm elsewhere.

All spoken prose is provisional and editorially reviewable. **A beautiful line never changes game state**; actual dialogue results come from the original stochastic, condition/flag-sensitive engine.

## Authenticity, abuse limits and save durability
`godot/scripts/npc_conversations.gd` reads the provisional voice data, consults only `LifeState` for actual standing/availability/flags/market credit, and records results **only if a real canonical NPC memory matching approach, week and source response was created and the same action consumed real focus**. Therefore a declined favor prerequisite, missing location or repeated visit within one week does **not** manufacture a new social conversation.

A separate `s.dialogue_ledger` stores no more than **60** actual exchanges per life, with the true week, speaker ID, canonical response, relation before/after, focus and network changes. It persists in the existing saved life; no additional database, online telemetry, user identifier or analytics ingestion is created. Earlier saved games simply start with an empty optional ledger. Restarting a 3D scene preserves the original NPC memories, household budgets and relationships.

## Testing / inspection
- `tests/native_stage15_dialogue_consequences.gd` is a mandatory native Godot 4.7.2 test. It asserts all nine role/voice profiles exist, physically approaches Nia and Tarek in Old Market, verifies a failed favor request incurs **zero** time/network/ledger changes, commits a real Listen with exact canonical relationship/memory/time deltas, rejects a second conversation in the same week, and demonstrates an unsupported Challenge that really costs time and harms an existing relationship. The saved ledger is reloaded and checked, then the game advances another week without losing its bounded records. No reward is minted.
- The real 1280×800 **software-rendered Godot visual-review workflow** gains `stage15_ania_distinct_moral_perspective.png` and `stage15_real_relationship_consequence.png`, displaying an actual physical NPC and the native dialog before and after a real interaction.
- Inspect the actual PR GitHub Actions results before relying on this as a complete stage; frame captures are true Godot pixels, not AI artwork. A Mesa software renderer does not constitute a hardware GPU benchmark.

## Unfinished production requirements
These are initial **written perspectives** and numerical consequence receipts, not advanced cinematic dialogue trees, high-quality localization into French/German, actor voice recordings, facial rigging/lip-sync or artist-approved mature visual design. Choices still map to the original three approaches; no new branching campaign ending is claimed. Dialogue editor/novelist must validate character canon, culturally plausible speech and all line variants. On target Windows/Linux/Android hardware, run multi-hour sessions to evaluate NPC memorability, repetition, realism, audiovisual clarity and the player's freedom to refuse politics and remain an ordinary worker.

## Next — 3D Stage 16
Improve consequences that persist **between** encounters: authored NPC follow-up contextualized to genuine moves/events without ungrounded outcomes, richer memory-bound follow-up prompts, more nuanced civic investigation and private-life interactions, and real device/controller usability alongside production-quality model/animation acquisition.
