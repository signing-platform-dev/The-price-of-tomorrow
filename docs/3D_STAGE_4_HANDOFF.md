# 3D Stage 4 — A market with routes, working hours and independent stakes

## Concrete implementation
- A native Godot `NavigationRegion3D` (`MarketNavigation`) is procedurally populated with shared-vertex `NavigationMesh` polygons. The exterior includes building/stall/bus-shelter/bench/planter/tree clearance exclusions. NPC paths are requested from `NavigationServer3D.map_get_path`. When pathfinding is unavailable or blocked, actors **do not** move via a straight-line fallback through geometry.
- Story characters physically move to **specific market destinations** at midday (short low-poly walking movement), rather than remaining in place with cosmetic sway. Named characters only appear if the original weekly `LifeState.s.npcs` puts them in the market. Doors and interior transitions, player collision and camera remain from earlier stages.
- Three explicit, **abstract** in-market dayparts: Opening → Midday → Dusk. The trading vendor and shift supervisor close at dusk. These are separate from the original game’s weekly action economy: switching dayparts costs **zero** cash and does **not** advance a week or generate wages. This is not a full 24-hour clock.
- Autonomous *weekly* NPC-to-NPC interactions recorded in the canonical `LifeState.s.city.market_society`: Nia + Tarek tighten trade-credit conditions when both visit the market; Mira + Bako form a resident–transport coalition and restore ordinary credit conditions at their joint presence. Existing public-confidence/civic-pressure state changes accompany these scripted meetings. Actual traded-bundle receipts include a modest sales multiplier (0.93 during tight-credit weeks) so the world change is not merely a cosmetic event.
- The unique per-week signal ledger is capped at 20 events and protected against reapplying outcomes in the same week. It does not hand money directly to the player.
- Shift selection saves inside the additive exploration save record; `market_society` migrates into old schema-8 saves without destroying jobs, cash, original story flags or the browser data model.
- In-world HUD shows credit terms and social signals after advancing to a new week.

## How to play
Open the native Godot city tab and **Enter 3D World**. Move with WASD/controller. Press **Market time: Opening / Midday / Dusk** to see people switch destinations and services close at dusk. A week advancement changes the canonical world, including the evolving trade-credit signal that changes actual stock-sale receipts. As before, NPC dialogues and trading operate through the game's existing resource-limited systems.

## Acceptance evidence and limitations
`tests/native_market_society_smoke.gd` and the prior CI suite must pass using the official 4.7.2 Godot runtime. New checks require synchronized NavigationRegion3D, obstacle exclusion, native path generation, measurable pedestrian movement on the navigable surface, staff shift closure, no cash/week exploit from inspecting dayparts, one autonomous event per week, resulting differences in real trade receipts, different week-three NPC coalition, and persisted signal record.

**Not delivered:** physically collision-avoiding crowd agents, traffic, complete pedestrian routes across all six districts, a full hour-by-hour schedule, procedural economy agent decision-making, voice acting, rigged locomotion animation, photo-realistic African streets, finalized novel canon, Android hardware QA, human visual and accessibility playtesting. The two autonomous meetings are authored conditional interactions, not a general-purpose agent society engine.

## Next — 3D Stage 5
Deepen the economics/politics with additional physically navigable work locations, coherent building/workflow access, richer recurring NPC tasks and consequences. Test player travel between more than one meaningful 3D hub before expanding scale. Continue the independent serious literary track and avoid turning the game into a choice-less sandbox.
