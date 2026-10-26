# Stage 7 — Actual Screenshot Review and Rendering Baseline

The first Xvfb/Mesa OpenGL screenshots were inspected on October 26, 2026, and showed **real Godot pixels**, not promotional mockups. The Old Market and Traders' Cooperative were rendered at 1280 × 800 with the canonical controllable hero, shopfronts, signs, props and HUD.

## What visual review found
**Working:** distinct outdoor and indoor spaces, buildings with visible shopfronts/roofs, roads with walkable intersections, characters with visible bodies, contextual prompt, a cooperative interior with furnishings and attendant, unique district styling and enough pixel variation for actual screenshot capture.

**Not yet release quality:** exterior architecture appears intentionally boxy and miniature-like; avatar and NPCs are geometric puppets; road markings are simplified; no realistic surfaces, mature custom human models, authentic neighborhood objects or high-fidelity lighting. World-space names and signs still require accessibility/readability testing. Visually we are **not** equivalent to Big Ambitions yet, and we should not imply otherwise.

**Changes following screenshot inspection:** the initial render had near-white UI words over pale roofs and walls, and an overly washed-out scene. We added a solid dark status header, adjusted outdoor color/ambient/sun contrast, tilted the camera more obliquely, and shortened clipped control labels/increased 3D nameplates. We retained the dark, bordered bottom contextual-interaction panel. Screenshots were regenerated using the same actual engine pipeline and reviewed again.

## Measured CI sample (not consumer hardware)
The second screenshot run (before later caption-size-only tweaks) reported the following through Godot's monitors:
- Software-runner OpenGL compatibility renderer inside GitHub Actions' Xvfb/Mesa.
- Render target: **1280 × 800**; **303 draw calls in the sampled frame**.
- **24 FPS observed in the software renderer sample**, with 0.0453 seconds process-time and 0.00027 seconds physics-time readings in that frame. These samples are **not reliable performance data for a physical gaming PC, phone, or native GPU**.
- New instanced decorations: **588 individual decorative instances** across **4 MultiMesh batches**, plus **42** standalone geometric details and **5** cached material colors.

The first run reported 240 draw calls and 7 FPS on the same category of virtual runner, but the lighting/camera and frame-view differed. **Do not claim an apples-to-apples 7→24 FPS optimization** from that comparison; hardware/software-run timing varies and actual profiling remains undone.

## Screenshots
GitHub Actions -> `Stage 7 rendered visual review (software Mesa)` -> run artifacts -> `godot-stage7-render-review`. The downloadable archive contains:
- `old_market_exterior.png`
- `cooperative_interior.png`
- `metrics.json`

Artifacts are retained for 14 days. GitHub CI and uploaded screenshots are evidence of testable rendering, **not approval of final aesthetics**.

## Acceptance for next stage
Commission or integrate genuinely production-quality licensed 3D assets, retain source provenance in the ledger, measure OpenGL/vulkan target FPS on a real computer, assess Android separately if targeted, make accessible in-world text labels and anti-occlusion camera, and perform actual multi-hour consumer playtesting. An enjoyable self-contained one-life game with economic/political depth remains the Version 1 objective.
