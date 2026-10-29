# Stage 43 — lived-in six-district exterior architecture, first increment

**Status:** Stage 43 first architectural increment implemented and **verified** with official Godot 4.7.2 native/strict import and genuine Mesa OpenGL render in [focused verification #40815268028](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40815268028). Visual art still intentionally modest; this does not certify a completed photorealistic game.

## Why this small, real implementation

The Stage 41 roofline already gives separate identities to Market, Civic, Campus, Home, Harbor and Press. But repeated frontage patterns make all four foreground buildings in each hub feel cut from the same block. Instead of unrealistic "modern" giant glass towers, unlicensed textures or a conceptual illustration, Stage 43 adds subtle architectural detail on the actual source geometry.

### Source changes

- `godot/scripts/district_facade_detail.gd`: new optional `Node3D` built at the existing four canonical ±14 meter sites with the actual front directions. A cached/shared BoxMesh + StandardMaterial3D approach creates deeper window jambs, sills, shading lips, rain gutters and downpipes, muted irregular plaster repairs and low plinths. Windows remain transparent to the existing genuine window light and are not boarded up.
- Actual district signatures: woven shade seams at trading entrances, dignified Registry pilasters, school cross-ventilation blades, residential sun/privacy louvers, Harbor lintel ventilation/grilles and Press notice frames. These elements are intentionally modest and functionally believable, not copied real-world brands or false signage.
- `godot/scripts/scene_dressing.gd` now creates `HumanScaleFacadeWeathering` after the existing Stage41 roofline, using the identical opt-in graphics group. **Low quality hides this art layer.** No fake new buildings, no artificial NPCs, not an extra transition or playable door.
- No new light source/shadow/render pass, collision body, navmesh change, expensive per-frame animation, physics process, cash, time, NPC dialogue, save fields, fares, or movement.
- `tests/native_stage43_facade_realism.gd`: compares all six source district signatures and caches, asserts bounds and no physics, then instantiates every real world scene and checks `LifeState` stays byte-identical.
- `tests/visual_stage43_facade_realism.gd`: captures original **1280×800** Mesa screenshots in Market, Civic, Home and Harbor **with and without only** the Stage43 façade layer, at one camera position; checks tangible difference in actual framebuffer pixels and unchanged real game life. 8 true PNGs if executed successfully.

## Validation

Local official 4.7.2 native checks on an intact branch checkout, Linux x86_64:

```bash
bash tools/bootstrap_godot_472_local.sh --stage43
```

Or pass `GODOT_BIN=/path/to/official/Godot-4.7.2` to `tools/validate_stage28_local.sh --stage43`. This mode executes official editor import, Stage41 architecture regression, Stage42 dialogue regression and the new Stage43 six-district architectural acceptance. `.github/workflows/godot-smoke.yml` includes the Stage43 test but remains manual-dispatch only.

Authentic pixel evidence must be gathered under Mesa Xvfb or another real GPU backend, not with headless/no-framebuffer tests:

```bash
LIBGL_ALWAYS_SOFTWARE=1 GALLIUM_DRIVER=llvmpipe \
  xvfb-run -a -s "-screen 0 1280x800x24" \
  /path/to/official/Godot-4.7.2 --rendering-method gl_compatibility \
  --path . --script res://tests/visual_stage43_facade_realism.gd
```

**Actual result:** all eight 1280×800 PNGs were produced, verified and reviewed; the four source city views changed from the same camera with the façade pass hidden/restored. The test reported **454** sampled changed pixels in Market, **321** Civic, **279** Home and **352** Harbor (sample threshold 180 per hub). This is measurable geometry/render change, **not** a claim of photorealism, higher character fidelity or a player-perceived improvement of that exact magnitude. The captures still show conspicuous low-poly geometry and some tiny background UI text. Actual storefront scale, lights, weathering and 3D NPC presentation require additional art direction.

## Official acceptance evidence — 29 October 2026

[Focused Godot 4.7.2 native + real Mesa run #40815268028](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40815268028): **PASS**.

- Strict project editor asset import and actual GDScript parse: PASS.
- Inherited Stage41 roofline six-district regression: PASS.
- Inherited Stage42 real NPC, transit directory and HUD-conversation regression: PASS.
- New Stage43 six genuinely instantiated world scenes, original building locations, finite-life state, no physics body/trigger and cached drawing resource budget: PASS.
- OpenGL 3.3 Mesa llvmpipe original screenshots, actual 3D A/B in Market/Civic/Home/Harbor, 8 real frames and saved economy unchanged: PASS.
- Original 8-frame ephemeral run artifact: [Stage43 architecture A/B](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40815268028/artifacts/12872086534), expires after 3 days under CI retention policy.

All screenshots were checked visually against the source-only baseline; the detail is real but **subtle**, more like good early environmental dressing than the polished architecture of a production 3D game. This checkpoint does not claim realistic skin/shaders, high-resolution photogrammetry, genuine full PC controller review, performance on low-end hardware or complete campaign consistency.

The temporary PR-triggered focused test workflow is deleted after passing. Permanent CI remains opt-in/manual-only. The bounded hosted verification used GitHub Actions compute; exact billed minutes not independently calculated.

## Explicitly deferred

Believable 3D adult character silhouettes, faces and clothing, environmental wear/human activity beyond static architecture, realistic ambient acoustic staging, road/street props, animation polish and complete-life campaign readiness are still substantive future production work. This increment is architectural depth, not a finished AAA game.
