# Single controlled 2026-10-27 Godot verification trigger

This marker triggers ONE tightly scoped native CI run on PR opening, on a temporary branch from Stage 38. The dedicated workflow is temporarily installed on main and has a 12-minute hard cap; its only purpose is to check native Godot parser/import, Stage 38, Stage 37 and Stage 35 alongside npm regressions. It does not test real GPU rendering or Windows/Linux exports.

**Do not merge this verification PR.** After results are recorded, close it and remove the temporary workflow. The normal five GitHub workflows must remain manual-only. The marker has no game logic or assets.
