## Real native/Mesa acceptance — 28 October 2026

The first official bounded Godot run [#40623158612](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40623158612) **successfully compiled/imported** the changed scripts and passed inherited real camera-wall native checks, but failed the new test setup: new lives begin in **Home**, while the test instantiated the Market scene without recording the necessary travel first, so the existing _ready safeguard correctly rejected the scene. No game's economic logic or physical actor camera was changed to conceal that mistake.

The QA scripts now explicitly set the life in the genuine destination before loading any 3D district. The second focused bounded run [#40623338046](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40623338046) **PASSED** strict editor import, `STAGE41 CONVERSATION FRAME PASS` and **four genuine software Mesa 1280×800 screenshots**. On identical source actor scenes before/after opening their real dialogue, the tests observed **6,446** changed sampled left-world pixels in Old Market and **5,798** in Civic Registry, independently of the right-hand UI. Money, focus, week and seed remained unchanged.

The actual screenshots were inspected: both scenes show a physically present stylized adult on the left and the existing dark legal/economic choices on the right. However, the avatar and NPC remain **small at this elevated camera distance**, the city and furniture remain low-poly, and some labels and the text-heavy dialogue are visually crowded. This is an authentic, tested framing and usability improvement, **not an approved cinematic close-up, facial animation or AAA-level human performance**. The source-recorded choices remain the same and are not decorative cutscenes.

Two bounded GitHub Actions jobs were used; the first failed due to the test setup, the second passed. Exact billed organization minutes were not retrieved. Remove the temporary one-off workflow and close its test marker PRs without merging them; retain normal five workflows as manual-only.

# Stage 41 — Physically witnessed NPC conversation framing

## The design problem

Even with a genuine optional close-follow/perspective camera, opening a conversation placed a large dark choices panel across the center of the 3D world. The player's actually approached friend, employer, civil servant or trader could disappear behind the interface. A character-driven economic and psychological game cannot rely on invented portrait cards or generic cutscenes to make those interactions feel situated.

## Actual source implementation

`godot/scripts/spatial_conversation_camera.gd` is a cosmetic scene-composition controller. Its subject must be the **same real, currently visible, physically near (≤2.85m) Node3D** supplied by the existing `MarketActors.visible_contacts()` or `DistrictActors.visible_contacts()`. A fabricated record, distant person, wrong room, absent SceneTree node or historic account cannot trigger the camera.

In the player's opted-in **real perspective** view, opening an authentic NPC conversation briefly changes the visual scene: both physically present people become the focus, the dark scrollable decision panel shifts to the right, and the existing Godot camera pivot eases toward a two-person composition to leave them visible on the left. The actual in-world person temporarily faces the avatar; their original 3D yaw is restored when the conversation closes. All canonical conversation options, source-led NPC memories, affordability/relationship requirements, and dialogue text still use the original `NpcConversations`, `LifeState.talk_to_npc()`, and `perform_world_action()` paths. Only source-visible NPCs can be framed.

The original **isometric view, non-person archives, family desk, event caseboards and other transactions remain on the old centered dialog composition**. Even for perspective users, if the person has moved away or is no longer a real live actor, it declines to produce a fictional close-up. The camera never moves the character, charges time, changes money, changes stats, creates dialogues, overrides physics or chooses a moral outcome.

This is actual native 3D **composition**, not lip-sync, voice acting, an authored facial performance, motion capture or a render of invented characters. Real CC0 characters (where already used) still operate through the existing rig; remaining characters use the current procedural art.

## QA

- `tests/native_stage41_spatial_conversations.gd`: truly instantiate the playable 3D Market, use an actually alive vendor node, walk the test avatar into physical range, open a perspective conversation, verify true target/panel composition and actor orientation restoration, reject a missing actor, check isometric compatibility, and verify that opening/closing dialogue cannot alter cash, focus, week or random seed.
- `tests/visual_stage41_spatial_conversations.gd`: software Mesa native 1280×800 scenes in Market and Civic Square, capturing the exact physical street and real citizen before/after a conversation, then comparing actual left-world scenery pixels (not only altered panel labels); tests read-only finance/time.
- All source QA uses local `bash tools/bootstrap_godot_472_local.sh --stage41` or the permanent **manual-only** Godot smoke workflow. A focused single-use tester may be used and removed after native plus genuine rendered evidence.

**Checkpoint:** Real native and Mesa rendering checks have now passed; wider human visual assessment and final commercial QA remain open. Remaining release work includes authentic character expressions and voice choices, dialogue pacing, ability to reframe when a target moves away mid-conversation, device/hardware legibility, accessibility for non-visual players, realistic environmental art, and the full game campaign.
