## Official native and Mesa verification — 28 October 2026

**Implemented and verified.** The first official Godot 4.7.2 capped run [#40620684143](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40620684143) passed strict editor import and `STAGE41 CAMERA PASS` for native perspective, original isometric default, two independent bounded zoom values, indoor/outdoor framing, actual scene reload and identical saved finance, time, seed and physical X/Z. It captured two genuine Harbor screenshots but failed its first *visual acceptance* because its test classified the avatar naturally settling vertically onto a collision-enabled floor during real-time physics as a teleport. The camera did **not** move the avatar horizontally or change cash/seed/time.

The visual test was fixed to assert actual **horizontal** position separately from gravity. One small visual-only recheck [#40620926563](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40620926563) succeeded: two real native cities × two projections, four actual 1280×800 Godot/Mesa screenshots. Harbor changed **5,560** genuine sampled scene pixels and Newsroom **4,542**; this check excludes the button/status areas, so it is not satisfied by merely editing a UI caption. Files are attached to the successful run. The screenshot comparison is not proof of commercial artistic quality.

**Important visual assessment:** the resulting perspective camera is still elevated and stylized. It genuinely reveals more facade depth and improves street hierarchy, but it is **not yet a close behind-the-shoulder third-person camera**, a cinematic NPC close-up, or a AAA gameplay camera. The top-right HUD and visible labels still crowd parts of the image. The 3D character animation rig and economy were unaffected; controls/camera occlusion still require human consumer-PC testing.

**Credit discipline:** two short, deliberate GitHub Actions jobs were used (one actual native+render, one visual-only after a test-harness correction). Exact organization minutes remaining were not queried. Both temporary marker PRs #74/#75 are closed unmerged, and the one-off automatic workflow was deleted after verification. All five permanent workflows remain **manual-only**.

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

**Checkpoint status:** actual native Godot 4.7.2 and real software-Mesa images now passed. This is a tested functional/camera increment; human visual approval, player-device QA and complete Stage 41 remain outstanding. The next human playtest must check that the perspective view actually improves the sense of scale, keeps the player visible near tall walls, and behaves correctly with controller/clicking. Camera collision avoidance, character acting, mature architecture/textures, consumer PC frame rates and full Stage 41 graphics remain unfinished.
