# 3D Stage 26 — Time-costed stall merchandising and real demand allocation

## Playable Old Market decision

After purchasing an optional Stage 25 stall lease, walk to its physical public desk. The dashboard now offers **EVERYDAY FIRST** and **QUALITY FIRST** merchandising. A read-only preview explains the opportunity cost; cancel has no effects. Confirming a different layout consumes exactly one of the player's five finite weekly time units. Only one layout change is allowed in each actual week. The choice persists through saves, travel and weekly settlement, and is written on the same 3D occupancy notice. There is no layout choice without a paid active lease.

When the player later makes a genuine market sale, the chosen display priority allocates the *existing stochastic customer demand* to their already owned basic or quality bundles first. Quality-first may realize higher gross receipts on quality stock; everyday-first may move basic stock before its existing spoilage exposure. This is not a price markup, extra customer, guaranteed sale, or automatic revenue. Demand cap, RNG rolls, per-bundle sale prices, credit and inflation factors, purchased stock conservation, one-time sale cost and the Stage 25 rental liability remain unchanged. If only one category is stocked, both layouts sell that category under the same demand.

## Invariants and compatibility

- Every committed layout decision requires the actual Old Market outdoor desk and live consent; moving away or changing the canonical quote invalidates it. Duplicate confirmations cannot spend more time.
- A same-week reversal is forbidden even when the player has remaining focus. A new committed week restores the option, provided the lease survives household costs and rent.
- An inactive/evicted stall cannot grant the quality-first sale allocation. New leases begin everyday-first; existing saves migrate to everyday-first without altering money, arrears, inventory, seed, relationships or the one-finite-life record.
- The physical 3D sign reflects the saved priority. The underlying merchandise meshes continue to represent exact paid-for quantities; rearrangement creates no new stock.
- No new copyrighted or unlicensed art is introduced. This is a deliberately narrow economic/interaction improvement, not a claim of final art, Ghanaian cultural signoff, physical hardware performance, or completed commercial gameplay.

## Verification

`tests/native_stage26_merchandising.gd` boots the real Godot 4.7.2 Old Market and checks the lease gate, no-cost cancellation, out-of-range quote rejection, one real time cost, cash/stock/RNG invariants, repeated confirmation, save/reload, equal demand and RNG between the two strategies, different actual goods allocation, next-week reversal, and old-save migration. It runs in both the native acceptance workflow and the Windows/Linux closed-playtest export workflow. The Mesa/Xvfb render workflow captures the actual 3D stall sign before and after a confirmed layout choice and requires changed pixels. Green CI cannot replace volunteer playtesting or artistic/cultural review.
