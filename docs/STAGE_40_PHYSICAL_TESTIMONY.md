# Stage 40 — Physically approached lived-history caseboards (early integration)

**Status: source implemented, native-tested, not a completed 3D city.**

## Actual player experience
The currently explorable **Old Market** and **Civic Square** now have physical wood-and-paper testimony boards with 3D signposts, collision geometry, a labeled interaction marker and real-world proximity checks (2.6 m). Walk there with your avatar and interact (E/controller A or the on-screen button). The board only lists **currently eligible** Stage 39 stories relevant to the player’s **actual district, age, origin, harbor outcome, prerequisites and previous events**, using `LifeState.available_events()`. It is **not** a menu that teleports the player to an event or opens distant NPC conversations.

Reading a story opens the *existing canonical LifeState.active_event*. Every player choice uses `LifeState.event_choice()`, so the usual actual time, affordability, saved flags, NPC reactions, irreversible seen-events and serialized financial state apply. Declining/closing without a choice uses `LifeState.leave_event()` and costs nothing, never leaving a hidden active event that would block the next week. The board also rechecks real physical proximity before committing a choice, rejects impossible stories and prevents replaying resolved scenes. It never creates salary, stock, money, a guaranteed ending, or an NPC encounter by itself.

The board reuses the existing accessible, scrollable 3D world dialogue HUD. Unavailable choices visibly explain the time or cash requirement. Scene decisions update current cash/time HUD and record an actual narrative outcome. The underlying rendered city remains the previously established stylized native 3D scene with original and CC0-provenance assets, not a finished commercial city.

## Verification, actual evidence

A first real Godot 4.7.2 run found that all 16 newly authored Stage 39 scenes were missing the canonical `title` key required by the real `event_choice()` save and Chronicle methods. That genuine runtime defect caused both the lifetime and 3D story board tests to fail. It was corrected **on Stage 39 and Stage 40 branches**, and the zero-credit Python validator now requires valid titles.

The next **official Godot 4.7.2** run [#40606372033](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40606372033) completed **SUCCESSFULLY** and explicitly reported:
- Python 16-scene/48-decision narrative integrity validator: PASS.
- Existing Node.js regression suite: PASS.
- Real Godot script import with fatal parser-error scanning: PASS.
- **STAGE38 PASS:** real housing, money, family care and persistent NPC memories.
- **STAGE39 PASS:** three background histories, four genuinely different harbor outcomes, played and remembered multi-decade choices, and irreversible final-life archival voices.
- **STAGE40 PASS:** real 3D-world-script physically gated board interaction, correct location/origin eligibility, absence of fake cash/time, uncommitted exit, irreversible saved choices.

The temporary PR-only Actions workflow that consumed the limited runner minutes has been **deleted**, and its test-only PR closed **unmerged**. The permanent workflows remain manual-only. Two short bounded runs were used here; exact billed minutes were not independently checked.

## Remaining limitations

The test exercises real Godot *script and world-node logic*, not a rendered screenshot of the new board, hand-played navigation on Windows, or story coverage of non-3D districts. **Harbor, press and residential home still need explorable native 3D physical spaces** to host their scenes. There is no production-ready 3D interior or photoreal/animated narrative cutscene here.

To reproduce without GitHub Actions on local Linux x86_64:
```bash
python3 tools/check_lifetime_continuation.py
bash tools/bootstrap_godot_472_local.sh --stage40
bash tools/bootstrap_godot_472_local.sh --through40
```

The Stage 40 PR remains a development increment until board visual quality and navigation receive an actual rendered/human playtest gate.
