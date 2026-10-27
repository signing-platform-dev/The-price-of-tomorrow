# 3D Stage 14 — Played-Life Decision Threads, Not a Quest Reward System

## The user-facing experience
After entering any of the three genuine Godot 3D districts, press **F2** or the **Life threads** button. A compact, optional, dismissible decision journal presents three freely switchable paths. They never force a character class, grant free cash/XP, add a moral score or replace the original game. The single-life LifeState continues to own money, obligations, energy, career eligibility, NPC relationship memories, market dynamics, mortality and choices.

### 1. Livelihood: buy → trade → live with the costs
Visit the actual Old Market vendor/cooperative and purchase stock **with actual cash and time**; sell at whatever demand/credit conditions allow, then advance a real week. The journal records the real NC/time differences. Credit tightening caused autonomously by NPCs and weekly household costs still occur normally. A completed journal is a reflective milestone, **not economic success** or a guarantee of profit.

### 2. Civic work: persuasion → petition → response
Travel to Civic Square using the existing paid transport/time system. Collect signatures through the actual `street_action("canvass")` (2–6-ish signatures as governed by the existing world), file a real petition with the required 12 supporters, NC 100 and two time units, and wait for **that petition's unique ID**. About eight weeks later, the independently random council result grants or declines a hearing; either result closes this optional path without creating a fabricated reward. Existing civic pressure, corridor trust and family weekly expenses respond only through the canonical simulation.

### 3. People: relationships cost finite time
Find one genuinely present and available NPC; listen, request or challenge, paying actual time and risking a refusal. Repeat with **another distinct NPC**, not the same one twice, then live through another week as NPCs follow their autonomous schedules. The original `talk_to_npc` determines trust, network, outcomes, and whether a character is available. Dialogue cannot be repeated indefinitely in the same week.

## Architecture / persistence
- `godot/scripts/life_threads.gd`: an optional read-mostly `RefCounted` observer of the existing `LifeState.s` economy, street, civic, week, relation-memory and NPC outcomes. Adds one small `life_thread` save dictionary, with track, fixed start snapshot, petition ID, stage, participant IDs, latest costs, and a **bounded 12-entry actual decision journal**. No external account/telemetry or network requests.
- `godot/scripts/life_threads_panel.gd`: collapsible adult-styled HUD with F2 shortcut, three selectable paths, next genuine opportunity, trade/civic location hints and real cash/time deltas. Hidden by default; hides when a person-to-person 3D conversation starts; doesn't take over native character movement.
- `godot/scripts/free_roam.gd`: calls the observer only after **real** successfully committed physical world actions and after the actual week's household/NPC progression. Returning from the Life dashboard rechecks canonical results. You can switch between paths; selecting one cannot refund a previous investment or reverse the world.
- The civic sequence associates its expected administrative decision with the **specific petition ID** filed while playing that path; an older unrelated response does not count.
- Resetting/dismissing the optional path never deletes canonical transaction/NPC history; it only clears the journal's reference.

## Automated acceptance
`tests/native_stage14_life_threads.gd` conducts a live 3D Old Market vendor purchase, real-demand sale and weekly household bill; checks actual currency and remaining time, journal completion and save-reload; exercises 12-signature real canvassing, filing and a possibly **unfavorable** eight-week civic hearing outcome; and talks to two distinct actual `talk_to_npc` characters, proving one duplicate refusal does not count. The test explicitly verifies track switching grants no money/time and the entire observer remains voluntary. Official Godot 4.7.2 engine CI and older jobs and finances tests remain required.

The software-rendered Godot Xvfb/Mesa pipeline captures actual pixel evidence for (a) the optional life thread selector, (b) the actual inventory/cash/time trade journal after a completed buy and sale at the physical vendor, and (c) the next-week household-cost consequence. Previous 3D evidence remains. This is not a substitute for real GPU, screen reader, controller accessibility, or real-player reaction.

## Remaining limitations
- This is **a guided vertical slice through actual existing gameplay**, not a massive newly authored story campaign. It does not add a guaranteed quest ending, fully acted dialogue, richer interior animation, custom characters, advanced vehicles or a simulated real city.
- The location hints are textual, not dynamically pathfinding GPS markers.
- NPC schedules and macroeconomic randomness can affect outcomes; completion means seeing consequences, not being rewarded for 'goodness.'
- Even with functioning automated action paths, real players must test if options feel consequential, if money/time stress is balanced, whether actions are discoverable without F2, and whether the game is genuinely engaging for a 30–60 minute playthrough. Real Windows/Linux/Android hardware FPS remains unverified.

## Recommended real playtest protocol before expansion
On an actual target PC, complete at least one mixed 30–60 minute simulated-life session using a new save. Try all three paths without resorting to debug travel, watch NPCs refuse/relocate, pursue a job alongside the optional thread, compare total cash before and after bills and risk, revisit a conversation and confirm the refusal/cost rules, save and reload across districts, and exercise native keyboard/controller including F2. Record FPS under Low/Balanced/High using the existing opt-in F5 recorder plus 1–5 subjective scores for decision clarity, enjoyment, economic realism, NPC believability and visual readability. Prioritize player bugs and script writing over map expansion.

## Next stage
3D Stage 15 should improve the most confusing user-tested interaction loops, bridge richer NPC-specific dialogue to actual consequences and feedback, add genuine task animations and camera-readability polish, and integrate professionally designed, rights-cleared commercial art **only after independent review**.
