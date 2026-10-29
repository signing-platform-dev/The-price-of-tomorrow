# Stage 43 — lived-in six-district exterior architecture, first increment

**Source status:** Stage 43 development branch only. No native Godot or actual rendered QA has been run yet for this increment at the time of authorship. Keep this PR in draft until the exact engine validates.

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

Success must verify 8 images in `artifacts/stage43_facades`. Before any merge, inspect real screenshot differences for façade depth, street cleanliness, legibility, style consistency and visible actual humans. Avoid equating color differences with photorealism.

## Explicitly deferred

Believable 3D adult character silhouettes, faces and clothing, environmental wear/human activity beyond static architecture, realistic ambient acoustic staging, road/street props, animation polish and complete-life campaign readiness are still substantive future production work. This increment is architectural depth, not a finished AAA game.
