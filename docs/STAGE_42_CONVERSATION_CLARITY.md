# Stage 42 — Honest, readable conversations in the real Godot 3D world

**Implemented 29 October 2026. Verified using official Godot 4.7.2 native GDScript import, three live-scene runtime regressions, and actual Mesa rendered desktop/compact dialogue frames in [Actions run #40809663168](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40809663168). This is Stage 42 source/render acceptance, not completed commercial art, device testing or campaign QA.**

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

## Third increment: responsive NPC framing without fabricated close-ups

The original real 3D conversation is now laid out by a single native `_layout_dialogue_for_viewport()` routine, called on opening and closing a genuine character conversation and on the Godot Viewport `size_changed` signal:

- **Wide (≥1180 × 680):** retain the Stage 41 existing 52%–98% right-hand character conversation panel with the real actor clearly visible on the left. Normal non-actor story panel retains the older 22%–78% anchors; no visual regression is intentionally introduced at the original **1280 × 800** screen size.
- **Medium (≥1000 × 650):** physical character conversation panel occupies 46%–98%, with a slightly taller scrollable area; non-actor archive/newsroom choices use a centered 16%–84% panel.
- **Narrow or short:** prioritize reading the full actual risks over maintaining a paper-thin right panel; use 6%–94% horizontal anchors with top and bottom margins that preserve the money/time strip and a visible border. Existing scrollable choices remain real and no new actions or rewards appear.
- Reset stale Control offsets when switching modes/resizing; remove the fixed 470-pixel minimum from narrower screens; preserve the exact full desktop Stage 41 layout on closing dialogue.
- The world, the physical citizen, prior story and economic state remain intact. Narrow screens deliberately show less uncovered 3D actor area, a trade-off requiring actual screenshot review.

`tests/native_stage42_responsive_dialogue.gd` constructs a real 3D Market vendor encounter, checks **1280×800**, **1060×760**, **940×630**, **800×520** and **820×600** layout branches, verifies the actual NPC identity remains present and the saved life remains byte-for-byte unchanged, and tests exiting back to the old wide layout plus generic story modals. This test passed in the focused official 4.7.2 native acceptance run cited below.

## Verification

`tests/native_stage42_conversation_readability.gd` instantiates the actual live 3D Market scene, moves beside the real vendor and opens the existing authentic perspective conversation, deliberately simulates the stale transit overlay seen in photos, verifies **same-frame** overlay and unrelated chrome suppression, tests restoration when expanded settings were previously visible, checks a generic story modal near the actual shared ride stop, and asserts the saved finite life remains identical. It also checks original travel legend behavior returns when dialogue closes.

The *permanent* `.github/workflows/godot-smoke.yml` now includes all three Stage 42 native tests, **but remains manual-dispatch only**, with no automatic PR-triggered GitHub Actions minutes. To validate on a local machine with official Godot 4.7.2 installed, from repository root:

```bash
godot --headless --path . --import
godot --headless --path . --script res://tests/native_stage42_conversation_readability.gd
godot --headless --path . --script res://tests/native_stage42_choice_legibility.gd
godot --headless --path . --script res://tests/native_stage42_responsive_dialogue.gd
godot --headless --path . --script res://tests/native_stage41_readable_transit.gd
godot --headless --path . --script res://tests/native_stage41_spatial_conversations.gd
godot --headless --path . --script res://tests/native_stage41_conversation_performance.gd
```

`tests/native_stage42_choice_legibility.gd` checks the actual Market vendor choices and a longer disabled story decision for native text wrap, disabled treatment, focus style and read-only state. It also passed in the official native acceptance run cited below.

One-command local opt-in path on Linux x86_64 from the complete checked-out PR branch (downloads a pinned SHA-256-verified Godot only if not already cached; **no GitHub Actions credits**):

```bash
bash tools/bootstrap_godot_472_local.sh --stage42
```

Or with an existing Godot 4.7.2 binary on another desktop OS: `GODOT_BIN=/path/to/godot bash tools/validate_stage28_local.sh --stage42`. The local mode runs all three new Stage 42 tests **plus seven inherited Stage 41 native checks** after strict editor import.

Use the **official exact 4.7.2 engine** rather than a system 4.3–4.5 binary. All three Stage 42 native regressions now **pass** official Godot 4.7.2 engine execution. An official engine import + native PASS + real 1280×800 Market/Civic Mesa conversation screenshots (before/during/after, particularly when the Market contact is near transport) and an actual keyboard/controller accessibility check are still required before approving a merge. Do not mistake source review for a passing Godot run or claim final visual quality.

## Fourth increment: true framebuffer evidence gate (not yet run)

`tests/visual_stage42_dialogue_qa.gd` now creates actual Godot framebuffer screenshots for **two real places** (the Old Market vendor and the Civic Registry clerk) at both the canonical **1280×800** and a compact **900×620** viewport. Its 12 requested PNG frames capture the authentic 3D world **before, during and after** each genuine NPC conversation; this is not an illustrative image or a claim that pixels have already been captured.

The render acceptance checks that the underlying real 3D scene is nonblank; that the NPC is physically present, the correct camera mode is active, the real dialogue panel remains within viewport margins, the stale route panel and unrelated controls are not visible during conversation, and the left-hand camera view **actually changes pixels** on the wide-screen case. It also checks the entire saved life remains unchanged after mere viewing/resizing.

To execute deliberately on a machine with the complete private branch and official Godot 4.7.2, Mesa OpenGL, and either an X11 display or `xvfb-run`:

```bash
GODOT_BIN=/absolute/path/to/Godot_v4.7.2-stable_linux.x86_64 \
  bash tools/validate_stage42_visual_local.sh
```

This explicitly invoked local runner imports source, uses software-Mesa rather than headless/no-image testing, removes **only prior Stage 42 test frames**, and requires all **12 nonempty real PNGs** under `artifacts/stage42_dialogue/`. No GitHub Actions/Codespaces dispatch, license purchases or remote automation. The output remains local and is **not** proof of artistic adequacy, long-campaign stability or actual hardware/controller usability.

**Status:** real 3D framebuffer script passed on official Godot 4.7.2 with Mesa llvmpipe, all twelve frames were captured and inspected at the specified dimensions. Actual consumer hardware/controller and larger campaign/art QA remain later work.

## Official Godot 4.7.2 native and Mesa acceptance — 29 October 2026

**PASS**, with recorded evidence, [GitHub Actions focused run #40809663168](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40809663168) on the actual Stage 42 branch:

1. Official pinned Godot 4.7.2 engine download/checksum and strict full-project editor import: **PASS**.
2. `native_stage42_conversation_readability.gd`: **PASS**. Physically present Market vendor, instant removal of route overlap, originally expanded-settings restoration, genuine generic story overlay and unchanged real state.
3. `native_stage42_choice_legibility.gd`: **PASS**. Source-backed two Market options preserved, wrapped full-width real text, keyboard focus and disabled narrative button treatment.
4. `native_stage42_responsive_dialogue.gd`: **PASS**. Actual NPC, canonical 1280×800 wide framing, intermediate and narrow/short panel anchors, exact modal exit restoration and unchanged finite-life save.
5. `visual_stage42_dialogue_qa.gd` executed with **real OpenGL 3.3 Mesa llvmpipe framebuffer**, using Civic Registry and Old Market live 3D scenes: **PASS**, authentic **12 PNGs** at **1280×800** and **900×620**, captured before/during/after dialogue and uploaded as the run artifact. Real camera pixels changed, nearby actor remained the genuine SceneTree NPC, no stale route panel or economic state change; frame safe areas checked. Artifact [stage42-actual-Godot-rendered-frames](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40809663168/artifacts/12869508501) is available until **1 November 2026**.

The first focused attempt, [run #40809494707](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40809494707), passed all three native tests and photographed the wide Market but failed at a **test harness framebuffer resize**, not due to a failed game-life rule: `root.size` alone retained the original framebuffer under `canvas_items` stretch. The capture fixture was repaired to change `root.content_scale_size` and `DisplayServer.window_set_size` as well, and the subsequent **final run passed all 12 genuinely sized photos**. An intermediate run was automatically canceled by the temporary CI concurrency guard and is **not** counted as a pass. Prior failures are not concealed.

**Human screenshot review:** the large Market conversation now isolates a physically visible character on the left, with readable real choices on the right. The Civic Registry shows real in-room staff and readable legal costs; the same controls adapt to 900×620 without clipping or covering the top status strip. On narrow screens the nearly full-width decision panel necessarily obscures much of the 3D person; this is a **known intentional readability trade-off**. Scene faces, architecture, tiny background nameplates and world typography remain stylized/low-poly. No AAA character realism, voice sync, real consumer-device/controller test, long campaign stability or artistic completion is claimed.

**Credit discipline:** a single short-lived PR-specific workflow was used for these actual checks, with an 11-minute per-run hard cap; an initial failed visual-harness run and an additional canceled/then successful verification are recorded in Actions. Exact billed GitHub Actions minutes have **not** been independently verified. All five permanent workflows remain manual-only; delete the temporary pull-request workflow before merging.

## Next visual and story priorities

The next QA step must judge actual right-hand dialogue typography, wrapped choice height, controller focus, character/world contrast and narrow-window safe areas using real screenshots and a human playtest. Professional art/acting and complete-life campaign balancing remain later production work. No hidden automatic CI or fake claims of passed hardware testing.
