# Stage 25 — A real, optional market-stall tenancy, ongoing rent and eviction

## Player-facing economic life

At Old Market, reach the **physical public stall desk** (E / gamepad A) beside your actual owned stock. Its 3D permit sign correctly reads AVAILABLE or LEASE ACTIVE and discloses unpaid rent. The foreground dashboard shows current cash, weekly time, goods, rent obligations, missed payments and previous evictions. You may lease, use the occupied stall to offer goods for sale, relinquish the lease, or settle arrears. Every economic action has a read-only quote, an explicit Confirm decision, a cancel with no side effects, and a true post-action cash/time/stock receipt. No automatic income, reward or teleportation.

Renting is an **optional entrepreneurial risk**, not a mandatory tutorial gate or permanent career. The legacy trader still offers real stock buying/selling without a lease. A licensed position can draw *at most one extra customer per attempted sale*, not guarantee trade, revenue or earnings. All actual stock sales continue using the same canonical stochastic `LifeState.street_action("sell")` income computation; no fabricated front-of-stall money, daily bonus or moral score.

- **Registration:** NC90 * current price index, plus NC42 * current price index for the first week's occupancy, with independent rounding. Both deducted immediately and written to the original financial ledger. One finite-life time unit used. Initial rent is paid just once.
- **Later weeks:** Each real, explicitly committed week first calculates household bills as before, then separately charges the *current* inflation-indexed market rent. Charge applies regardless of district, job or player's presence at the market; simply changing local morning/midday/dusk lighting does **not** bill rent. Charge has an exact once-per-week guard.
- **Cash shortfall:** Missing a rent payment never creates cash or silently erases an obligation. A persistent arrears balance accumulates with each unpaid due; two missed rent weeks terminate occupancy, record eviction and adversely affect stress/trust. Owned stock remains yours, and unpaid arrears remain collectible. A landlord is not a magical gift source or debt write-off.
- **Voluntary closure:** Costs one time unit and stops future lease rent. No refund of registration or unused rent; arrears still owed. Settling arrears costs one time unit and real money, but does not restore tenancy. A fresh lease can only begin once arrears have been settled.
- **Save compatibility:** `StallEconomy.initial()` is added to new finite-life states; `_migrate_street()` safely adds missing lease fields to existing saves without wiping inventory, previous career/economy progress or completed lives.
- **One-way week review:** Existing Stage 19 preview now explicitly forecasts separate market rent, arrears and their uncertainty in addition to household bills. The actual settlement receipt lists real stall payments, arrears change and eviction status without claiming forecasted income is guaranteed.
- **Gameplay security:** Market UI requires physically reaching the original kiosk in Old Market, enforces canonical time/cash/event/life/district conditions, checks the financial fingerprint and player position at confirm, cancels on scene/room/week changes, and prevents double confirmation. Leases are never purchased by clicking a webpage-like tab or using an out-of-range trade action.

## Actual implementation

- `godot/scripts/stall_economy.gd`: canonical optional tenancy, quote, once-per-week charge, arrears/eviction and preserve-stock rules.
- `godot/scripts/stall_occupancy_sign.gd`: physically located source-bound original 3D permit marker with status and indexed rental obligations. Does not add physics colliders or obstruct Stage 20/21 navigation.
- `godot/scripts/stall_ledger_panel.gd`: in-world proximity-only player workflow and modal consent; receipt linked to true life changes.
- `godot/scripts/life_state.gd`: owns the actual cash/time changes and first rent, applies ongoing rent on `end_week` and the modest customer-traffic advantage when a legitimate stall is active; never overwrites the existing trade/sale RNG.
- `godot/scripts/free_roam.gd`: physical kiosk, economic UI and real permit status updates after finance changes and week settlement.
- `godot/scripts/week_reckoning.gd`, `week_reckoning_panel.gd`: added explicit additional rental obligations to original weekly consequences.

## CI and remaining gates

`tests/native_stage25_stall_tenancy.gd` boots the actual Godot Old Market and tests an empty stall, location-gated financial decisions, no mutation on cancel, stale price rejection, NC165 true initial indexed registration+rent, exact once-only payment, existing Stage19 week consent, actual ongoing rent and once-per-week guard, genuine missed-payment arrears, eviction after two failures, durable save/load, required arrears settlement before new lease, voluntary closure, and non-destructive migration from an older save. The genuine Mesa Xvfb 3D screenshot suite captures unleased versus actually purchased physical sign, plus forecast versus paid receipt, comparing real changed pixels. Both native Godot smoke and real Linux/Windows export CI include the acceptance. Human physical PC, cultural authenticity, economically sensible balancing and commercial art review are still outstanding.

**Important:** NC are the in-game fictional currency; this is not legal advice regarding real-world leases. A green CI runner cannot certify real-device performance or the commercial-quality visual target.
