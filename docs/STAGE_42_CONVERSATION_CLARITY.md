# Stage 42 — Honest, readable conversations in the real Godot 3D world

**Implemented 29 October 2026. Status: source committed on a separate development branch; official Godot 4.7.2 native/Mesa and human-display checks still pending.**

## Problem and actual correction

The 28 October Stage 41 real 1280 × 800 Mesa screenshots exposed a specific visual contradiction: sometimes the physically approached Market citizen was framed on the left while the transport-route legend remained laid over the scene, and the surrounding navigation buttons competed with a serious dialogue. The root cause was that transport legend visibility depended on a walking/proximity update (~85 ms) that stops while modal dialogue holds movement. The UI could therefore show a stale route panel for the duration of the conversation.

Stage 42 fixes the **actual source** in `godot/scripts/free_roam.gd`:

- Hooks the native `WorldConversation.visibility_changed` signal. Every real character, archive, newsroom and other story use of this shared panel now *synchronously* suppresses the physically gated transit legend at the moment it opens, rather than waiting for a later physics tick.
- While the real conversation is open, hides unrelated HUD exit, travel/advance-week, shift, settings, movement instruction, bottom interaction prompt and life-thread/city-echo shortcuts. The existing top title and actual money/time status remain visible, the right-side real character and source-backed conversation choices remain intact, and Esc/B plus the dialogue's own close control still close the modal.
- Saves each control's pre-conversation `visible` value, including a previously expanded graphics/settings stack; restores all exactly when the conversation closes. Does **not** force normally hidden settings open or discard the player's settings choice.
- Keeps the 3D world, real NPCs and scene photography visible behind the dialog; uses no fake portrait, new character inference, speech, lip-sync or rewritten narrative.
- Enables ScrollContainer focus-following for long keyboard/controller-accessible decision lists. Retains existing scrolled narrative content, decision preconditions and canonical economic actions.
- Does not change fares, route affordances, clock, cash, inventory, relationships, NPC location/agency, save format or the camera modes.

## Second increment: actual choice legibility

- The same original real choices and risk forecasts remain intact, but both **character options** and **narrative/press/archive buttons** now use Godot 4.7's native smart word wrapping, horizontal clipping protection, a narrower-layout-friendly full-width button and 64px minimum touch/focus target. This prevents exceptionally long consequence/restriction captions from forcing a too-wide panel or silently cutting the text.
- Source-native dark evergreen/ivory/gold button states distinguish ordinary, hovered, pressed, unavailable and keyboard/gamepad focus, with clear left-aligned text. This is an original small UI treatment, not a replacement for professional environmental/character artwork.
- A modest "AVAILABLE CHOICES" divider separates a person's lived context from decisions without moving, charging for or rewriting any genuine actions.
- **Important limitation:** native properties are documented by Godot; final screen width, actual wrap height, controller focus order and aesthetics must still be checked in a real Godot build, not assumed from a source inspection.

## Verification

`tests/native_stage42_conversation_readability.gd` instantiates the actual live 3D Market scene, moves beside the real vendor and opens the existing authentic perspective conversation, deliberately simulates the stale transit overlay seen in photos, verifies **same-frame** overlay and unrelated chrome suppression, tests restoration when expanded settings were previously visible, checks a generic story modal near the actual shared ride stop, and asserts the saved finite life remains identical. It also checks original travel legend behavior returns when dialogue closes.

The *permanent* `.github/workflows/godot-smoke.yml` now includes this test, **but remains manual-dispatch only**, with no automatic PR-triggered GitHub Actions minutes. To validate on a local machine with official Godot 4.7.2 installed, from repository root:

```bash
godot --headless --path . --import
godot --headless --path . --script res://tests/native_stage42_conversation_readability.gd
godot --headless --path . --script res://tests/native_stage42_choice_legibility.gd
godot --headless --path . --script res://tests/native_stage41_readable_transit.gd
godot --headless --path . --script res://tests/native_stage41_spatial_conversations.gd
godot --headless --path . --script res://tests/native_stage41_conversation_performance.gd
```

\`tests/native_stage42_choice_legibility.gd\` checks the actual Market vendor choices and a longer disabled story decision for native text wrap, disabled treatment, focus style and read-only state. It is authored but also **not yet executed**.

Use the **official exact 4.7.2 engine** rather than a system 4.3–4.5 binary. The native test is authored and registered, **not yet executed in this development session**. An official engine import + native PASS + real 1280×800 Market/Civic Mesa conversation screenshots (before/during/after, particularly when the Market contact is near transport) and an actual keyboard/controller accessibility check are still required before approving a merge. Do not mistake source review for a passing Godot run or claim final visual quality.

## Next visual and story priorities

A separate Stage 42 follow-up should judge actual right-hand dialogue typography, word wrapping, choice spacing, controller focus, character/world contrast and small-screen safe areas using real screenshots. Professional art/acting and complete-life campaign balancing remain later production work. No hidden automatic CI or fake claims of passed hardware testing.
