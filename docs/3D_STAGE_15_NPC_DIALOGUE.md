# Stage 15 — Character-specific dialogue and accountable social favors

## Working changes
The fictional republic's nine established named characters now have **distinct hand-authored conversational voices**, rather than receiving only identical short generic interaction responses. The nine people are Ama Belaro (reporter), Daniel Orsu (deputy minister), Nia Kebre (contractor), Samuel Dera (teacher), Mira Tesso (family member), Elias Kandri (municipal auditor), Bako Mori (transport organizer), Zara Oden (clinician), and Tarek Nasso (private lender). All writing is original fictional text stored in `data/npc_dialogue.json`, without third-party voice clips, synthesized speech, or public-person likenesses.

The Godot 3D conversation now displays each character's occupation-driven opening, the most recent personal memory, and different responses to listening, asking for an introduction or challenging an unsupported claim. These lines are not an independent branch of simulation: `NPCDialogue.react` selects the appropriate original writing **only after** the existing `LifeState.talk_to_npc` has actually determined trust, resources, RNG, evidence and acceptance/refusal. Characters whose relation is very low react more cautiously; characters with positive history can become more forthcoming. Nia and Tarek's visible dialog also reflects actual tightening of credit by autonomous market actors.

### A genuine ongoing obligation, not a morality mechanic
A **successful** original `request` action already grants one contact/network improvement and consumes one focus. Stage 15 preserves both outcomes. It now also records **one pending reciprocal obligation per named NPC** in the additive `LifeState.s.social_reciprocity` state. The favor has a three-week period. While that specific NPC is genuinely present in the same district, the player can return to help with correspondence for **NC 45 and one focus**, gaining at most **+2 with that individual's relationship**. Their personal memory and the real finance ledger reflect the expenditure. This option must be activated while close enough to the NPC in the 3D world.

If the player never reciprocates, the due week closes the obligation and decreases **that individual's** relationship by one, once. A different NPC's favor is not conflated with theirs. An unsuccessful request creates no obligation. Additional introduction requests are blocked while an introduction is unsettled and for **eight weeks** after repayment or expiry; existing NPC availability and money/time guards still apply. This prevents repeatedly farming the existing network benefit. All repeated repayment attempts after fulfillment/expiry fail with no cost. Each result is retained in a bounded 24-entry history, and idempotent weekly resolution never creates duplicate penalties.

This is **not** a morality score, "good deed" XP, magical wage, lending product or a guaranteed relationship. Social reciprocity competes with real household bills, wages, study and leisure for scarce money and time. Ignoring an obligation is a legitimate player choice; the character is still free to travel and pursue any career.

### Integration and persistence
- `data/npc_dialogue.json`: nine identifiable original voices with guarded/trusted variants and evidence-sensitive responses.
- `godot/scripts/npc_dialogue.gd`: actual conditional opening, response adaptation and personal memory/hint generation; no unverified generated claims.
- `godot/scripts/npc_reciprocity.gd`: bounded source-of-truth social commitment rules, availability guards, real NC/focus debits, relationship effects, settled/elapsed history and deterministic due-week resolution.
- `godot/scripts/life_state.gd`: additive old-save migration, favorable `request` hook, actual `reciprocate_npc` action and independent social consequence advancement each week, whether or not the player is in the same district. Older saves are preserved; no core schema bump or careers rewritten.
- `godot/scripts/free_roam.gd`: source-conditioned conversation, actor-specific opening and latest line, a contextually enabled costly follow-up option, plus feedback when an actual NPC expectation lapses. The 3D controller retains real distance/district guards and Life Threads integration.
- The existing original skinned character/motion, market economy, autonomous actor schedules, literature/game distinctions, and household money/time remain intact.

### Automated and visible acceptance
`tests/native_stage15_dialogue_social.gd` must open a real 3D dialogue with Nia, confirm all nine authored character voices, request and **actually obtain** a legitimate introduction through the existing deterministic game RNG, verify authentic network/focus effects, repay it for precisely NC 45 and one focus, verify the particular NPC's memory and saved account, and separately let a genuine lender introduction expire after three actual household weeks. It checks one trust decrement, no repeat penalty, and saved persistence. An unsuccessful request is never misreported as granted. This test joins all existing Godot 4.7.2 and narrative/economy regression gates.

The real Mesa-rendered Godot screenshot workflow captures three more **actual game frames**: Nia's pre-interaction statement, a granted favor with the available reciprocity choice, and the real time/cash/trust consequence after helping. Screenshots and CI process are not a human playtest.

### Unfinished production tasks
The text is original but only a first written pass. NPCs do not yet have advanced spoken dialogue, professionally expressive faces/lips, gesture-specific authored motion, long multi-year authored arcs for *every* NPC, or branching spoken scenes comparable to a story-focused commercial RPG. Model variety and African cultural visual grounding still need art-directed work, physical-PC/device performance remains unmeasured, and no independent 30–60 minute human playtest has been run. **Do not call this feature finished commercial narrative content.**

### Next
**Stage 16:** make NPC-specific commitments affect longer written arcs and credible institutions without allowing quest reward loops; improve feedback and natural interaction discoverability using measured player testing. Prioritize a polished complete first playable episode over wider decorative map expansion.
