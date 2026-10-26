# The Price of Tomorrow — 3D Stage 6: Original Audiovisual Vertical Slice

## Design choice
Our long-term benchmark remains the **interactive clarity and audiovisual coherence** of Big Ambitions, *not* a claim that our current procedural geometry has that game's commercial-quality art. We refined all three working hubs with more deliberate original visual geometry; players retain fully functioning business, civic, education, stories and time/money effects from Stage 5.

## Implemented changes
- **SceneDressing** (new: `godot/scripts/scene_dressing.gd`) layers an original warm mineral, shaded teal, brass and foliage visual palette atop the already explorable Old Market, Civic Square and Learning Centre. Procedurally constructed market awning stripes, stall goods, roof parapet details, railings, street-edge planters, civic plaza floor inlays and civic mast, and campus study shade/bench structures make the hubs visually differentiated.
- Shared-mesh and shared-material caches avoid cloning mesh and material assets for each repeated trim. This is a small authoring/CPU efficiency step, **not** measured GPU optimization. Original collision and navigation meshes remain unchanged; decorative embellishments are deliberately nonblocking.
- **Dynamic geometric motion** (`godot/scripts/figure_motion.gd`) synchronizes left/right leg and arm swings, subtle torso/head pose and idle breathing with player movement. Stage 4 story pedestrians use the same original helper when moving along Godot NavigationServer3D paths; staff idle subtly and appear off-duty at market dusk. This animates existing primitive human proxies, **not** skinned/rigged commercial humanoids.
- **WorldAudio** (`godot/scripts/world_audio.gd`) generates its own deterministic PCM16 streams inside Godot: unique two-second looping market/civic/campus tonal-environment sketches and short footsteps, confirmation and refusal cues. Streams are built from deterministic math/noise envelopes. Audio generation **never touches the game's economic/political random seed** or player resources. This stage adds no third-party audio files, music or character voices.
- The 3D UI has a **sound OFF/ON** toggle (default **OFF**; explicit opt-in). The preference lives in additive `LifeState.s.audio_preferences`; it carries between hubs. Background audio and UI effects stop when muted. Footsteps are triggered by actual grounded movement. Successful/unsuccessful actor interactions receive distinguishable short sonic feedback.
- Godot's existing light receives enabled directional shadow casting and hub-specific sky/ambient backdrop colors. Final shadows and visibility still require graphical review on real hardware.

## Acceptance
`tests/native_audiovisual_smoke.gd` and the preexisting native Story/Stage 1–5 smoke tests run in GitHub Actions with the official Godot 4.7.2 Linux engine. New acceptance requires: presence of art/audio nodes and >100 decorative pieces in Old Market; a real visual arm/leg pose difference between walking and idle; actual nonempty PCM clip data with correct loop/one-shot flags; disabled-by-default audio, audible-cue call accounting, saved opt-in/opt-out without altering money/time/week; distinct audio/visual scenes in Civic Square and Learning Centre.

Tests do **not** establish convincing animation quality, true device audio speaker audibility, user experience/accessibility, GPU frame rate, controller rumble, or visual parity with a commercial reference. Headless acceptance is correctness evidence only.

## Player walkthrough (PC native Godot)
1. Open `project.godot` in Godot 4.7.2 and run the project.
2. In Explore, enter **Old Market** (or Civic Square / Learning Centre). Use WASD or left analog stick, Shift/L3 run, E/A talk, and Q/R/shoulders orbit camera.
3. Observe custom district facade decoration and animated geometric limbs while walking/running. Approach a trader, job supervisor or clerk to hear interaction feedback **only after toggling Original sound ON**. Walking on ground triggers quiet footstep samples. Each 3D hub has a different original ambient tone.
4. Return to the main life dashboard, travel to another 3D district, and verify the sound preference persists. Original employment, tuition, business, narrative and transportation costs are unchanged.

## Honest unsolved work
- No external production 3D kits, scans, PBR texture libraries, modeled/skeleton-animated human figures, voice acting, finished music tracks, captured street ambience or mature audio mixing.
- No demonstrated Big Ambitions-quality art, genuine visual gameplay QA on PC, FPS benchmarks, performance budgets, or Android native builds.
- Audio ambience is **synthetic tonal demonstration**, not actual market crowds, real bus noise, human voices or a final soundscape. Default-off reduces surprise but doesn't replace global accessibility/mixer settings.
- Original civic/market stylization needs cultural art direction and visual validation. All generated geometries are fictional, not replicas of actual contemporary African buildings.
- More robust occlusion, camera framing indoors, character silhouette consistency, world/texture polish, licensed rigged animation and environmental realism are upcoming multidisciplinary work.

## Next milestone — 3D Stage 7
Perform a **visible, measurable PC vertical-slice review** and build a cohesive production-style environment for *one* hub, with cleared third-party asset provenance if any are introduced. Validate GPU frame time, input/controller ergonomics and audio balance, then optimize objects/draw calls and accessibility before expanding. Prototype content and the serious finite-life narrative must remain connected; do not call V1 finished on simulation smoke tests alone.
