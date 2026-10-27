# 3D Stage 22 — District light changes as the local daypart changes

**Player-facing implementation:** the existing Opening → Midday → Dusk district-shift control now changes real Godot 4.7.2 **sky/background, directional sun angle and intensity, ambient color, street lamps, glowing facade windows and interior overhead lighting**. This works in Old Market, Civic Square and Learning Centre. These are genuine editable engine nodes/materials and render in-game; they are not AI promotional images or a flat dark overlay.

### How it works

- `godot/scripts/district_daypart_lighting.gd` constructs original reusable three-dimensional lampposts and emissive glass panels on each existing building. Four outer-region streetlights illuminate public roads in dusk, eight facade panes visibly glow warm, and two existing-room lighting zones stay navigable and readable. No copyrighted art has been introduced.
- **Opening:** low warm sunlight and mild ambience. **Midday:** brighter high sun and no expensive operating streetlights. **Dusk:** lowered warm sunlight, a deeper sky, lit lamp fixtures and facade windows. Transitions are immediate, deterministic, never flashing, and compatible with existing reduced-motion preference.
- The four poles live **outside the known traversable NavMesh**; no uncatalogued obstacle is introduced that would make Stage 20–21 physical click-to-walk or autonomous NPC movement cross a collision wall.
- The same saved `exploration_hubs[hub].shift` is authoritative. Re-entering the same hub restores its daypart/graphics state. Any real weekly advance intentionally returns the local daypart to Opening, along with the preexisting NPC/staff shift reset. All monetary, time, relationship, social and mortality rules remain unchanged.
- Existing graphics `Low/Balanced/High` is respected: **Low** disables local OmniLight3D point-light contributions yet keeps visible emissive signage and readable ambient sun/sky; **High** preserves optional sun shadows. Interior fixtures are independent of the outdoor market marker. No strobe/shader motion or network dependency.
- **Caveat:** the existing local `shift` button is a scene presentation/daypart control, not a 24-hour continuous time simulation or real-time calendar. A switch does not spend the five canonical action points or earn a work shift; the one finite-life weekly passage remains a separate explicit decision.

### Validation

- `tests/native_stage22_daypart_lighting.gd`: boot the actual 3D market, verify three physically distinct sun/sky/ambient states, 4 poles outside walkable polygons, 8 emissive facade panes, 2 lit working rooms, Low GPU light disablement, High shadows, saved daypart and round-trip scene reopening, all three districts and no unintended cash/time/NPC/inventory/story mutation.
- `tests/visual_render_capture.gd` adds two **actual Godot/Mesa** render captures (`stage22_midday_living_market.png` / `stage22_dusk_illuminated_market.png`) with a minimum changed-pixel threshold in a fixed world-space frame. That pixel difference verifies that genuine on-screen material/lighting output changed rather than only a status text label. CI remains software-rendered on a virtual Linux display, not a measured target PC.
- `.github/workflows/godot-smoke.yml` and `.github/workflows/desktop-playtest.yml` gate new desktop exports on the native acceptance and preserve prior game/economic and privacy tests.

**Not completed by this stage:** real-world Ghanaian/African photorealistic modeling, professionally art-directed cinematic night cycle, real PC GPU/light budget, human accessibility or cultural review, staged-outdoors ambient sound library, commercial release hardware/device testing. These require real users and audited source art; don't mistake green CI for final approval.
