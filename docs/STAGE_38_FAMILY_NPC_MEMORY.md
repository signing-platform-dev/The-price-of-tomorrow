## Real native acceptance — 28 October 2026

The changed Mira-memory source **has now passed actual Godot 4.7.2 native Stage 38 acceptance**, including the new witnessed/neglected-care assertions, as part of the correctly retested Stage 38–40 integration run: https://github.com/signing-platform-dev/The-price-of-tomorrow/actions/runs/40606372033 . Stage 38's NPC-memory PR #57 has been merged to `main`. Other independent character lives, real home interiors and whole Stage 38 institution/career depth remain incomplete.

# Stage 38 continuation — relatives exist beyond a meter

The earlier Stage 38 native-verified housing implementation already records inflation-indexed lodging costs, unpaid rent, voluntary family care, and relatives' withdrawal of a sharing arrangement. This increment gives **Mira Tesso**, an existing independent cast member, direct knowledge of those decisions.

- Moving into relatives' home records a neutral family agreement, not an automatic relationship reward.
- Actually providing the single allowed care contribution each four-week cycle records a specific memory and alters Mira's personal relationship by +1. The universal `family` statistic is not duplicated.
- Missing a four-week responsibility records a negative witnessed event and personal relationship change of -1; when relatives withdraw the arrangement after two missed cycles, Mira remembers the decision and the direct relationship changes by a further -2.
- Every memory is bounded to the 24 most recent in the established NPC `memories` array, persists in ordinary saved lives, and does not add money, stock, random chance, imaginary wages or a morality meter.
- `tests/native_stage38_housing.gd` now asserts these NPC memories and relation changes alongside the earlier cash, debt and care invariants.

**Acceptance:** implementation is committed in a stacked draft PR, but the updated source and new native assertions have **not** been run through real Godot in this turn. All 40 previous tests passed on the *earlier* merged Stage 38 version; that evidence does not certify this increment. Don't merge before the next bundled native checkpoint.

This is still not the full Stage 38 life/career/institution completion gate.
