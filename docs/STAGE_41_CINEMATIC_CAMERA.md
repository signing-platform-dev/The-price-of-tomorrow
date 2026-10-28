# Stage 41 — Opt-in real perspective camera, without breaking the economic life

## What changed in the actual game

The current Godot city uses an overhead orthographic/isometric camera; it can give a false impression that the game is a 2D board despite its existing true native walkable 3D geometry, animated skinned avatars and interiors. This increment makes the world view player-selectable:

- **F8** or the **Camera** button under Settings toggles between the original `Camera3D.PROJECTION_ORTHOGONAL` and real `Camera3D.PROJECTION_PERSPECTIVE`. This is NOT an image filter, fake screenshot, cutscene, or replacement scene.
- The original isometric angle remains the **default** for existing/older save files, including those without any `camera_mode` field. A true perspective projection uses native Godot FOV 54°, world-space distance-based wheel zoom and familiar Q/R yaw, while the existing orthographic zoom is preserved independently.
- Inside actually entered 3D rooms, the perspective camera moves closer; switching to orthographic uses the familiar 13.5 room width. On leaving, the chosen angle and original outdoor zoom resume.
- The choice survives real canonical `LifeState` save/reload and is stored **per district** under the existing `exploration_hubs` map, alongside location, room, yaw, exterior zoom and physical-world visit. Old saves use the default rather than requiring a migration or reset.
- Camera changes never edit wages, date, focus, any character's memories, institutions, financial accounts, business stock, NPC opportunities, transport costs, location or other game stats. All movement, collision, click-to-walk rays and 3D interactions continue through the existing native game.
- All settings can be used without getting trapped in a modal; character motion and graphics-quality settings remain separate. This is an optional view and may not be a good choice for every player; it is never silently forced.
- No new licensed artwork or font/audio samples were introduced.

## Source verification

- `godot/scripts/world_camera_modes.gd`: actual native camera projection/framing, per-mode bounded zoom, saved diagnostics.
- `godot/scripts/free_roam.gd`: F8 and right-side options control, per-hub saved camera state, independent indoor/outdoor framing.
- `tests/native_stage41_camera_modes.gd`: official Godot check of previous isometric default, native perspective mode/FOV, finite saved resources, zoom, independent indoor/outdoor space, preserving original orthographic view on return, stored preference and actual reload.
- `tests/visual_stage41_camera_modes.gd`: requires true 1280×800 software Mesa screenshots from the *same actual 3D city* in both projections, for Harbor Works and Newsroom, and checks 2,800+ real world pixels change **outside the UI area**. The test explicitly rejects a camera toggle that merely changed a button label.

Native source acceptance is registered in the normal **manual-only** Godot smoke workflow and the existing local `--stage41` runner. Both run with zero GitHub Actions minutes on a local machine:
```bash
bash tools/bootstrap_godot_472_local.sh --stage41
```

**Checkpoint status:** new code written, not yet verified by official Godot/Mesa on this branch. Do not merge until the focused native/runtime gate passes. The next human playtest must check that the perspective view actually improves the sense of scale, keeps the player visible near tall walls, and behaves correctly with controller/clicking. Camera collision avoidance, character acting, mature architecture/textures, consumer PC frame rates and full Stage 41 graphics remain unfinished.
