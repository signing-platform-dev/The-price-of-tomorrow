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

**Checkpoint:** Source committed; native and real rendering checks must pass before merge. Remaining release work includes authentic character expressions and voice choices, dialogue pacing, ability to reframe when a target moves away mid-conversation, device/hardware legibility, accessibility for non-visual players, realistic environmental art, and the full game campaign.
