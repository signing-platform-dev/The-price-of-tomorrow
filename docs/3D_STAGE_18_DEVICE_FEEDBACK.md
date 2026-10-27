# 3D Stage 18 — real-device evidence intake, offline feedback and release gate

**Scope completed in code:** a privacy-aware, offline feedback kit distributed beside the actual Windows/Linux Godot 4.7.2 executables, a deterministic report validator/triager, and CI tests. **Scope still open:** collecting human results, physically booting the Windows release, measuring FPS on representative PCs and applying fixes grounded in observed problems. The existence of this milestone does **not** mean Stage 18 human-device acceptance is complete.

## Tester instructions (physical PCs only)

1. In GitHub Actions, open **Stage 18 closed desktop playtest packages + offline feedback** on the relevant trusted commit/PR. Download its artifact and extract the inner platform-specific ZIP; keep the native executable and `.pck` together. The original Stage 17 artifact may expire after 14 days. These artifacts are unsigned test builds, not official consumer installers. Do not disable security controls.
2. On Windows, double-click `ThePriceOfTomorrow.exe`; on Linux launch the executable on a graphical desktop. Record OS/version and chosen graphics profile. CI has **only** clean-folder Linux headless boot proof, not physical Windows GPU validation.
3. Play a real 30–60-minute session, if practical. Reproduce representative economic, relationship and civic outcomes; switch Low/Balanced/High, try camera and reduced-motion settings; verify save/reload.
4. Optionally activate **F7** in game for local sampled FPS and aggregate actions. F7 is off by default, collects no personal data and never transmits it. Inspect any report before sharing; do not share save games.
5. Open the included **`STAGE18_OFFLINE_FEEDBACK.html`** locally in a browser. Enter only observations from that actual device/session, rates only dimensions you evaluated, and include precise steps for bugs. The page has no external scripts, images, analytics, fetch or accounts. It never sends a report. Press **Export JSON** to save it yourself; inspect the file before voluntarily passing it to the development team.

An exported JSON includes only coarse platform/input/graphics, optional non-identifying hardware summary and build SHA, time actually tested, optional observed p10/median FPS, checklist completions, optional six 1–5 ratings, and up to 12 explicit defect descriptions. Email addresses/URLs are blocked; nevertheless **free text is not safe to publish automatically** and volunteers must review it. Attestation is **self-reported**, never cryptographic proof of a real device or a unique individual.

## Developer review, local and offline

```bash
python3 release/stage18_triage.py ./private-feedback --out ./stage18-local-summary.json
python3 -m unittest discover -s tests -p 'test_stage18_triage.py' -v
```

The first command accepts a folder of `*.json` submissions or individual paths, validates report shape/bounds, rejects obviously sensitive links/emails, de-duplicates **byte-identical** files and produces an aggregate with counts, means for *answered* ratings and severity-prioritized opaque issue references. It never prints the volunteer's OS details, filename or free-form issue text. **Preserve original submissions privately for an authorized developer to read/triage individual reproduction steps.** This is a local analysis tool with no network access, not a cloud intake, identity checker or data-anonymization guarantee.

Unit tests intentionally use **synthetic fixtures**, NOT actual human satisfaction scores. Validation rejects absent physical-device self-attestation, nonsensical FPS, overlong issues and malformed metrics. The separate Stage 18 CI checks the Python tests and offline form JavaScript syntax. The existing `desktop-playtest.yml` rebuilds genuine Windows/Linux executables and bundles the new HTML after native tests and Linux export smoke.

## Exit criteria — DO NOT auto-approve

- [ ] A **human tester**, separately from CI, boots a packaged Windows x86_64 build on a physical Windows computer; collect OS/device category, screenshot or other voluntary evidence, reproducible issues, observed FPS and controls verdict.
- [ ] A human tester boots the packaged Linux build on physical representative Linux hardware. Diagnose compositor, GPU and input issues if found.
- [ ] Repeat the market → wages/expenses → NPC follow-up → civic response → save/reload journeys in actual play, and identify blocking, high or confusing behavior.
- [ ] Reproduce and fix **every release-blocking** issue and prioritize high-severity issues based on player harm, with regression tests tied to observed failures.
- [ ] Collect reviewed accessibility and legibility feedback, particularly motion, gamepad/controller support and small-screen UI.
- [ ] Have a human art/editorial/cultural review of adult proportions, costume quality, setting credibility and politically complex NPC writing before claiming final visual/narrative quality.
- [ ] Approve licenses and source manifest, long-life economic balancing, save compatibility and commercial distribution/security requirements in separate explicit human release gates.

**Status:** Stage 18 **testing infrastructure implemented**; Stage 18 **real-device results and acceptance not yet obtained**. Neither a CI green check nor a tester self-attestation automatically approves commercial release. Preserve the one-life, no-morality-meter and canonical consequences requirements while addressing verified feedback.
