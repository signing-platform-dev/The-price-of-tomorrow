# The Price of Tomorrow — 3D Stage 8: Character Art and Device-Ready Quality Controls

**Status:** implementation and automated acceptance complete only after the native and rendered CI pipelines pass. This stage improves original art and introduces real-device measurement facilities. It **does not** mean commercial-quality graphics, a finished game, or a validated Android/PC frame-rate.

## 1. What is implemented

### Original articulated characters
`godot/scripts/character_art.gd` builds a new original 3D presentation for the playable protagonist and each actually spawned NPC. Adults now have hierarchical shoulder/hip/head pivots, differentiated clothing with a collar/belt/cuffs, shoes, hair, facial features, role items and varied skin/clothing palettes. The look is a mature *stylized low-poly* direction rather than the former visible stick figures.

`FigureMotion.animate()` invokes `ArtRig.pose()` so locomotion and idle motion actually articulate hips/shoulders/head while the NavMesh-based actor routes and the physical collision bodies remain unchanged. The old simple primitives remain **hidden** temporarily to preserve existing regression coverage and can be removed once new rig validation supersedes it. No skinned glTF model, external animation rig, licensed artwork or third-party sound was imported. The production character art is **not** finalized; this is a first original model/rigging convention.

### Configurable real-time visual quality
Each 3D district now supports saved visual presets:
- **Low:** original player and NPC rigs, collisions, navigation, basic buildings and gameplay remain; ornamental SceneDressing and Stage 7 MultiMesh decoration are hidden, with sun shadows disabled.
- **Balanced (new game default):** original Stage 7 environment visual detail shown, shadows disabled; art/audio gameplay unchanged.
- **High:** original visual detail and dynamic directional shadows shown.

Settings are grouped under a collapsible **Settings** control so they no longer blanket the town scene, or accessible directly through **F3**. They persist in the additive `visual_preferences` record across three districts, without spending money/time or changing NPC schedules.

### Reduced-motion mode
The in-world **F6 / Reduce motion** control disables swinging motion on the articulated player model and makes camera follow directly instead of easing. This preference persists and is separate from the existing opt-in sound setting. No blanket accessibility compliance is claimed: keyboard focus, font scaling, narration, contrast and actual controller ergonomics still require human review.

### Local native performance sampling
The **F5 / Record device FPS** button starts and stops an *explicitly user-initiated* measurement of runtime FPS, process time and draw calls. `DeviceMetrics` records at ~4 samples/second (capped at 1,200) and writes `user://tpt_stage8_device_metrics.json` on the user's device. It reports sample count, average, median and p10 FPS, mean draw calls, quality profile, and the running platform/renderer. This is *not* a hidden analytics upload, an online tracker or a remote profiling service.

Because cloud CI uses Xvfb/Mesa software rendering, **only locally collected measurements on a real target desktop/phone can support hardware performance claims**. The `DeviceMetrics` class has an independent regression test with controlled samples to verify its math and report output. No real device measurements have been supplied.

### Actual engine screenshots
The visual-review workflow now takes **four** genuine 1280x800 Godot rendered PNGs in software OpenGL: Old Market exterior, an oblique playable-camera character close-up, a dedicated front-facing portrait of the *actual Godot rig*, and a physically enterable cooperative interior, plus CI runner-labelled JSON metrics. All images must be reviewed by a human; nonblank checks do not establish commercial quality.

### Rights and source-of-truth manifest
`data/art_manifest.json` enumerates actual model/art/sound code and its original-code provenance. It explicitly marks every procedural visual and synthetic sound as **not final-art approved** and lists no imported third-party assets. The Stage 8 native gate fails if manifest rows are missing, their sources do not exist, or placeholder assets falsely claim final commercial clearance.

## 2. What must not be overstated
- **Not Big Ambitions parity:** buildings are procedural, inhabitants remain handmade low-poly models, and animations are procedural pivot movement—not fully skeletal/skinned, cinematic motion-captured actors.
- **Not real-device validated:** no physical Windows/Mac/Linux GPU FPS or Android performance/thermal data collected by this development step.
- **Not commercially approved final art:** culturally grounded location reference, professional model sheets, licensed PBR textures, character rigging and a cohesive released soundtrack remain work.
- **Not gameplay done:** full lifetime balancing and story polish, accessibility, diverse careers, autonomous NPC goals, vehicle simulation, long-form QA and final V1 delivery still remain.
- Performance presets hide nonessential decoration but do not yet implement dynamic LOD, streaming, model instancing for all NPCs, texture compression or a full video settings menu.

## 3. Real-device/human acceptance protocol (still open)
1. Run the native `project.godot` in Godot 4.7.2 on target PC hardware. From Explore, enter Old Market.
2. Inspect the playable adult avatar, at least three named NPCs, their clothing/expressions, animation and pedestrian movement. Check that nearby people and hotspots are still readable and approach/interact works.
3. Test F3 on Low/Balanced/High in exterior and interior, including closing/reopening a saved game. Confirm no career/cash/time change.
4. Test F6 reduced motion and the separate sound toggle with actual speakers/controller. Confirm dialogue and movement remain usable.
5. Start F5 sampling, **walk and interact for at least 60 seconds** in each preset, stop recording and retrieve `user://tpt_stage8_device_metrics.json`. Save results to an external QA log with machine CPU/GPU/RAM/device info voluntarily provided by the tester. Compare p10 FPS, median FPS, visual quality and NPC counts; do **not** substitute Mesa CI scores.
6. Complete a voluntary 30–60 minute mixed market/civic/campus session including transport fare, merchant purchase/sale, classes, two NPC conversations, job shifts, bills and at least six weeks. Save/reload the life. Record defects.
7. Review the four visual-run screenshots for readability, clipping, character proportions, and scene appearance. They are **actual Godot pixels**, not concept art.
8. No commercial release recommendation until gameplay, legal asset provenance, target-hardware performance, accessibility and test-session acceptance are signed off.

## 4. How this advances our plan
Stage 8 provides the reproducible original character-model pathway, user-controlled optimization, motion accessibility and instrumented real-world performance QA needed before purchasing a production art kit. The native CI also includes a 208-week/four-year simulated-life soak checking household expenses, society events, aging and persistence; this is *not* a substitute for human long-form playtesting. The next iteration should replace art placeholders with deliberately selected, rights-cleared professional assets and verify the resulting FPS and 30+ minute gameplay experience on real target hardware. Maintain the finite single-life, morally nonbinary, consequence-rich economy rather than building a flashy but empty 3D map.
