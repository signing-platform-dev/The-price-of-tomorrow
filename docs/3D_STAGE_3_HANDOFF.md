# 3D Stage 3 — The Living Market (implementation handoff)

## Delivered
The native Godot Old Market now contains in-world low-poly **service staff** and **named canonical story characters**. Presence of Nia, Tarek, Mira, Bako and other characters is determined by the existing `LifeState.s.npcs[id].district` and two-week-step **weekly** routes; not an invented independent city simulation. The model placeholders idle and pace over short distances without pathfinding. NPCs can depart the market when weeks advance.

Walking near a market trader, shift supervisor, cooperative clerk or named visitor and pressing E/gamepad A opens a modal in the **3D scene**. The player cannot move during the conversation. Returning to walking does not reset or reward anything.

The trade dialogs use the existing canonical `LifeState.street_availability` / `street_action`:
- Buy basic stock at the outdoor stall, buy quality stock/join cooperative indoors.
- Sell stock against demand and price uncertainty. Time, inventory, cash, earned experience, debt accounting and ledger all persist.

The market supervisor uses `LifeState.apply_job("market_assistant")` and `work_shift()`. Job offers can be declined, requirements and cooldowns remain intact, working costs time/energy, and real wages are entered in the original ledger. It does not create a new salary system.

Named NPC contacts use `LifeState.talk_to_npc(id,"listen"/"request"/"challenge")`, respecting district presence, resource constraints and once-per-week contact. Existing relationships, memories and world consequences remain canonical.

An explicit **Next week** button runs the actual weekly LifeState engine: household costs, business recurring returns, NPC agenda transitions and story consequences, then rebuilds the in-world roster. Financial/status HUD shows current NC money, debt, energy and time. Stage 2 physical interiors and location save persist.

## Player path
Native Godot > Explore > Enter 3D World. Walk to trading stall (left side of Old Market) and press E/A to trade. Walk to shift supervisor for work. Named characters may be at the market in different weeks. Enter the traders' cooperative office to see a second service counter. See the on-screen result text and changed wallet/status. Use Next week to progress social schedules, fully accounting for household expenses.

## Automated acceptance
`tests/native_living_market_smoke.gd` checks physical actor proximity, real basic-stock purchase and cash/time debit, deterministic non-zero stock sales, unauthorized role action rejection, Nia interaction memory and contact cooldown, native employment application/paid shift, household expenses on advance, changing NPC routes (Nia leaves/Mira arrives), and persistent cash, stock, job and NPC memories after a new `LifeState` load.

CI also checks project parse/startup and all earlier native regression gates. The existing browser version remains the **2D** interactive simulation and was not silently migrated to 3D.

## Known limitations / next stage
- Character visuals are original built-in Godot low-poly placeholders; no licensed animated humanoid rigs or voice acting.
- NPC motion is short local pacing, **not** obstacle-aware navigation, full daily pathfinding, occupation AI or a multi-city population. Global autonomous agenda changes are driven by the original week engine.
- Market transactions and three conversation approaches are real, but dialogue does not yet have a branching in-world conversation presentation, speech animation, customer queue, interior cashier line or persistent individual object inventory.
- PC graphical playtesting, human gamepad QA, accessible UI review, cultural/art direction and Android profiling are still required.
- **3D Stage 4** should add NavMesh-backed local NPC movement, shift schedules and occupancy rules, more substantive cross-NPC goals and cause-and-effect world signals; do not claim autonomous society from cosmetic motion.
