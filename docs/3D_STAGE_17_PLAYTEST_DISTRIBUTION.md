# 3D Stage 17 — Actual Native Desktop Playtest Packaging and Voluntary Evidence

**Milestone:** the first explicitly packaged closed-volunteer desktop build. This is **not** a new district, a commercial release or a claim that the game now matches Big Ambitions in visual design. Stage 16 had already merged; this stage changes how testers can obtain and evaluate the existing game.

## Deliverables built from original Godot 4.7.2 release templates

The independent `.github/workflows/desktop-playtest.yml` workflow downloads the exact official Godot 4.7.2 Linux editor and **official 4.7.2 desktop export templates**, imports the actual character GLB/Kenney OBJ assets and parses all GDScript, then exports two genuine playable native desktop binaries:

- **Linux x86_64:** `ThePriceOfTomorrow.x86_64` and `ThePriceOfTomorrow.pck`
- **Windows x86_64:** `ThePriceOfTomorrow.exe` and `ThePriceOfTomorrow.pck`

Both are stored inside separate ZIP bundles, each containing `README_PLAYTEST.md` and `PLAYTEST_BUILD_MANIFEST.json`. The exporter explicitly includes `data/*.json` files, since `LifeState` and authored NPC dialogue use `FileAccess` at runtime, not just imported Godot resources.

The packaging workflow validates Linux ELF, Windows PE and both GDPC PCK signatures, creates exact SHA-256 hashes, and **boots the exported Linux executable from a separate clean folder without the source checkout**, for 40 headless frames. The Windows executable has **not** been executed on a Windows desktop or digitally signed: that is an open manual QA gate.

**Build evidence (GitHub Actions PR #25, run 40453440079):**
- Linux executable: 73,519,416 bytes; Linux PCK: 1,095,820 bytes.
- Windows executable: 109,127,680 bytes; Windows PCK: 1,095,820 bytes.
- Linux ZIP SHA-256 `d412c6b80c32135201030eef61f842325fd92c2abaad4fb796263d869ae14fb5`
- Windows ZIP SHA-256 `bd114ae641552d9b0626d1312c1544bd27919014a8df917ed8a8a1fa7f9cf1bc`
- The official engine source artifact and export templates used no proprietary game asset download during the exported executable's startup. These are reproducible, unsigned tester artifacts, not store-installers.

## New opt-in in-game F7 local tester recorder
`godot/scripts/playtest_session.gd` creates a **disabled-by-default** volunteer recorder. It is activated explicitly with **F7** or the corresponding game Settings button, and toggled off with F7 to save a local JSON report at `user://tpt_stage17_playtest_report.json`.

It collects **only** broad successful action category counts (market/employment/conversation/civic/learning/other), real weeks advanced, elapsed active test seconds and capped observed frame-rate samples (p10, median). Each action is counted only after actual canonical focus, money, stock or contacts change. The session's opt-in state can survive leaving/re-entering a 3D hub via a separate local open-session JSON, without altering career, time, stock, NPC memories or the underlying saved life.

**Privacy:** no player name, story transcript, financial amount, personal address, contact details, online tracking ID or HTTP upload is written. The report stays local; testers decide whether to share it. When no human feedback has been collected it explicitly states `has_human_engagement_review=false`; automated checks are not passed off as genuine user evaluation.

## Automated acceptance
`tests/native_stage17_playtest_acceptance.gd`, in the main Godot 4.7.2 native CI gate, boots the real 3D Old Market, verifies the recorder is OFF by default, explicitly turns it on, samples controlled FPS values to verify p10/median, completes a **real vendor purchase and sale**, advances a real week, saves/restores the opted-in recorder through a new scene instance, and verifies no player name, NPC dialogue, financial amount or sensitive record can leak into the generated JSON. Earlier 3D/street/civic/narrative tests still run.

The existing separate rendered/Mesa screenshot CI has NOT become a real-hardware FPS measurement, and stage-17 native export smoke does not test human enjoyment.

## Human acceptance checklist — still open
A real volunteer should install the Windows or Linux package on suitable physical target hardware and complete a 30–60-minute session. Record at least: OS/build, optional CPU/GPU/RAM, renderer quality, gamepad/keyboard usability, FPS p10/median using F5 or F7, whether the market purchase/sale/expenses made sense, NPC credibility and repeated dialogue, civic petition timing, transport, save/reload, audio, accessibility, UI legibility, crashes and any unexplained financial jump. Ask for an enjoyment score with explanatory comments. **Do not conclude those values from CI numbers**.

See `release/PLAYTEST_README.md` (included in every exported ZIP) and `docs/STAGE17_VOLUNTEER_REPORT.md`. The project still lacks professional licensed/culturally art-directed final models/rigged garments, final long-form balancing and external release QA.

## What comes next
**Stage 18:** review human device/session evidence as it arrives; prioritize fixes proven by player observation, measure performance on representative Windows/Linux hardware, refine adult art/costumes and decision UX, then rerun native package/visual/finite-life checks. Stage count is a development plan, not a numerical promise that commercial quality will arrive after one more stage.
