# 3D Stage 21 — actual citizen selection, physically approaching people

**Game milestone:** Outdoors, the player's left mouse button now distinguishes **visible character** from **walkable ground**. Clicking a visible market worker or independent citizen makes the player physically walk to conversation distance via the existing Stage 20 Godot navigation/collision body. Reaching them shows **E / gamepad A**—the player decides whether to speak. Conversation and transactions never trigger merely because a character was clicked.

## Player experience and honesty

- Select the 3D character's **visible body**, not an oversized floating label. Selection uses the actual camera's projected lower/upper body segment and a fixed pixel-radius hit, then rejects a character obscured by physical walls/obstacles with a real physics-space visibility ray.
- An amber world-space ring and "Approaching · [name]" label highlight the exact chosen character, while the original teal world destination marker tracks the route. Near the individual, the label changes to **"E / A · Speak to [name]"** and the player stops within the *real* proximity limit.
- The approach point is chosen from several walkable positions around the character, biased toward the player's side, and checked against the district NavigationMesh. No fabricated straight line or teleport. Routes update when a moving character changes location substantially; missing/stale/off-duty characters cannot be addressed.
- Clicking an unrelated outdoor ground location, using manual keyboard/controller movement, entering a room, opening a conversation, reviewing the consequential week, changing shift, traveling between districts, or leaving a scene cancels the actor focus. No invisible persistent pursuit.
- A click **never** automatically pays stock, earns wages, creates NPC memory, spends focus/time or bypasses a finite life. The actual dialogue remains explicitly E/A/Interact within existing 3D proximity.
- Genuine NPC autonomy remains unchanged: Stage 21 doesn't force citizens to stand still, follow the avatar, grant an introduction or alter independent weekly intentions. Status/target tracking is transient and never written into the save.

## Scope and acceptance gates

- **Code:** `godot/scripts/citizen_approach.gd` contains projected visible-body targeting, physics-line-of-sight, transient target highlighting, safe 3D approach-point selection and optional route refresh. `godot/scripts/free_roam.gd` hooks this ahead of the Stage 20 ground ray while preserving the same physical `CharacterBody3D`, NavMesh map, keyboard/gamepad and canonical NPC interaction gates.
- **Native regression:** `tests/native_stage21_citizen_approach.gd` boots the **real** market scene. It tests camera-screen selection, hidden or physically occluded target rejection, true player movement across several physics frames into the strict dialogue radius, no auto-open, no cash/time/stock changes, deliberate contact with the correct character, and manual/daypart/modal cancellation.
- **Desktop exports:** Both `.github/workflows/godot-smoke.yml` and `.github/workflows/desktop-playtest.yml` include that test alongside prior native acceptance; Linux/Windows remain closed test packages.
- **Visual proof:** Mesa/Xvfb renders a new actual Godot frame `artifacts/stage7/stage21_physical_citizen_approach.png` with the selected person's amber focus, not a promotional mockup.

**Unfinished:** sophisticated full-body animation blending, final bespoke African adult likenesses, complex multi-floor navigation, audio/voice/physical Windows/Linux user testing, professional cultural/art signoff and V1 balancing. Stage 18's human physical-device QA remains open. This is one concrete interactive affordance, not commercial completion.
