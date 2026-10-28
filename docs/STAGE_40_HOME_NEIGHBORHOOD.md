## Genuine native and rendered QA results — 28 October 2026

**Native logic PASSED** in official Godot 4.7.2: strict editor parser/import plus `STAGE38 PASS`, `STAGE39 PASS`, `STAGE40 PASS` and new `STAGE40 HOME PASS`, including actual two-room kit and canonical household money/time. Source [run #40608084218](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40608084218). The first combined runner's rendered exterior and interior also captured successfully, but its third frame failed the initial **color bucket count** acceptance check (not the engine or housing logic).

**Genuine visual rendering PASSED** after checking actual modal visibility and comparing underlying real framebuffer pixels, not merely trusting coarse palette diversity: final [Mesa/Xvfb run #40608669964](https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40608669964), real **1280×800 screenshots of courtyard, household interior, and physical rent/care overlay**, plus 13,086 sampled center pixels actually changed when the real contract opened. The screenshot artifact is attached to the successful run; view it before making aesthetic claims. The UI is a functional mature dark-pane prototype over a **still-simple blockout**, not photorealistic, commercial-ready art.

The two visual-only diagnostics runs between these confirmations initially failed because the script's GDScript global class import step was omitted, and then because an intentionally dark modal had only two coarse color buckets. Both harness errors were fixed. These extra short jobs are a real Actions cost, not free verification. The temporary one-shot workflow has now been **deleted**, test-only PRs closed **unmerged**, and the five permanent workflows left manual-only.

**Still not verified:** physical keyboard/controller hands-on navigation on consumer Windows hardware, visual artistic approval from the user, complete character animation and polished assets, and final commercial lifetime gameplay. The complete Stage 40 city remains unfinished.

# Stage 40 extension — a physical home, not a menu pretending to be a city

**Implementation:** The game now has a fourth navigable native Godot district, `res://godot/scenes/home_roam.tscn`, reached from the main city view or shared-transit stops in the existing three districts. The existing `LifeState.travel_with_cost` remains the only payer: home does not give free travel, restore focus, delete debt, spawn a house, or change a player's background.

## What is actually playable in the source

- A compact low-poly **residential neighborhood** with four differentiated buildings and real exterior collisions. Two have playable furnished physical interiors: **Your Household** and **Neighborhood Housing Records**; the other facades are still closed.
- The avatar can walk outdoors, enter the physically marked doorway to the household, and approach the real ledger table inside (within 2.6 meters). The existing rendering, camera/locomotion/collision, daypart lighting, persistent saved exploration, NPC schedules, accessibility and options reuse the mature Godot market framework. No path may open the home ledger from the street or a distant district.
- The physical home UI shows **actual** occupancy, outstanding rent, eviction count, cash, time and care obligations. It offers exactly five real choices: private tenancy (upfront and weekly money), sharing with relatives (conditional cost relief), voluntarily providing care (irreversible time), returning to ordinary sharing, and paying actual rent arrears. All five **requote and execute** through `LifeState.housing_quote/housing_action` and `HouseholdHousing`; stale or duplicated clicks cannot bypass real time/cash costs or the NPC decision on withdrawing shelter.
- The home street also has an optional *physical testimony board* offering only the family/late-life stories the protagonist really qualifies to hear. The actual existing 3D `DistrictActors` presence of named people continues to follow their canonical NPC schedule; student registrars and municipal supervisors are **not** invented inside the user's home.
- Original procedural household-specific scene dressing and a quiet local opt-in audio bed, with no third-party sound sample and no fake money/inventory.

## Acceptance scripts — zero credit when run locally

```bash
# Requires a clone and pinned Godot 4.7.2 local editor; no GitHub Actions:
bash tools/bootstrap_godot_472_local.sh --stage40
# The manual-only full workflow also includes native_stage40_walkable_home.gd
```

- `tests/native_stage40_walkable_home.gd` asserts a real native scene exists, two furnished interior/differentiated doorways, local-only household ledger, actual voluntary care, personal Mira memories, no duplicate or remote spending, no hidden conversation on close.
- `tests/visual_stage40_home.gd` is a real **Mesa/Xvfb** screenshot check: exterior home, furnished interior and a physically reached home obligations dialogue. It requires OpenGL framebuffer capture; no headless render is represented as a visual check.

**Review boundary:** Both scripts were written and source-registered during this increment. Official Godot 4.7.2 parser/native and Mesa screenshot checks have passed; human art review and physical consumer-device acceptance remain outstanding. Human controls, camera occlusion, sound levels, mobile hardware and production art must be reviewed separately. This stage does **not** claim a huge seamless 3D city or a different interior for every residence.
