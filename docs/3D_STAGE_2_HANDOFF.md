# The Price of Tomorrow — 3D Stage 2

## What is actually implemented
Native Godot 4.7.2 gained a reusable, all-original low-poly neighborhood environment kit (`godot/scripts/market_kit.gd`). It replaces four monolithic exterior building cubes with differentiated colored storefront shells, modeled doors, windows, canopies/signs, crossings, outdoor seating, planter boxes and pedestrian-friendly fixtures. Three functional public door portals open **separately instantiated, furnished, physically walkable 3D interiors**: Traders' Cooperative, District Council and Community Office.

Each interior has solid floors/walls and furniture collision, a legible raised-isometric camera view (intentionally open ceiling), physical proximity markers for **Exit** and **Use**. The Use action delegates to real market/economy/harbor/people panels in the existing native Godot simulation. No pretend wages, instant transfers or storyline bypass; crossing door portals consumes zero simulation time and zero cash. The life simulation's pre-existing travel charges still apply before entering the neighborhood.

## Player route
Launch the native Godot project, open the **Explore** city tab, choose **ENTER 3D WORLD · EXPLORE OLD MARKET** (the existing travel rule may prevent entry when time/energy are insufficient). Use WASD/arrows/left analog stick to approach a public shopfront's colored door marker. Press E/A or on-screen **Interact**. Walk around the furnished interior, approach its exit marker, press E/A again to return to the original exterior doorway. Interior action markers lead into the old game's actual activity interfaces. Camera orbit is Q/R, controller shoulders, or right-drag; zoom is scroll; Esc/B returns to the existing dashboard.

Three public doors are available. The residential facade is private and not enterable. All wider district routes remain the older illustrated/abstract system, **not** independently built 3D neighborhoods.

## Persistence and compatibility
The Stage 1 `exploration` save record retains its position, yaw and zoom while Stage 2 adds `space` and `outside_position` as optional keys. Older saves without these keys still load in the street. Door transitions and dashboard exit call `LifeState.save_game()`; the room ID and coordinates load on restart. Other life, story, career, family, finances and consequences records are untouched. An encounter or simulation action must still be completed through the preexisting gameplay panels.

## Acceptance
- Project parse/import and native startup in GitHub Actions.
- Existing Stage 5B–5D native checks and Stage 3D-1 native movement check remain active.
- `tests/native_market_interiors_smoke.gd` exercises physical door proximity and activation, movement, collision scene instantiation, persistence across independent scene load, room exit and multi-interior traversal, without altering finances or simulated week.
- Headless tests do not prove attractive graphics, hardware/controller ergonomics, lighting occlusion, scene readability, performance on Android, accessibility or artistic/cultural authenticity.

## Explicitly not yet delivered
Art quality equal to Big Ambitions; professionally modeled character/animations; enterable homes, shops across all districts, physical interior customer/NPC conversations, pathfinding traffic, surface textures, local ambient audio, fully integrated computer/controller UI flow, Android native 3D release or commercial-quality world.

## Next — 3D Stage 3
Build spatially embodied shopkeepers/worker NPCs and a genuinely in-world trade/work/service loop; reuse `LifeState`'s established economy/jobs, make failures visible, track daily schedules and use conversation prompts near actors. Write and run native end-to-end state-transition tests; prioritize reliable interactive gameplay over raw map size.
