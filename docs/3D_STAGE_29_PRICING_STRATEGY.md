# 3D Stage 29 — A Real Shopkeeper's Pricing Decision

**Implementation branch:** `stage29-market-pricing-and-real-sales`, stacked on the unfinished Stage 28 supplier-contract branch. **Current status:** Source changes and native acceptance test committed. Real Godot 4.7.2 execution, graphical review and desktop export checks remain **unverified**. Do not publish a production-build or promise profits on this evidence.

## Design goal

A tenant can now decide **what price to post at their actual leased Old Market stall**: attract marginal customers at a lower ticket, keep current pricing, or charge more while losing potential buyers. The player is still operating inside a finite-life cash, rent, household, inventory and relationship economy. There is no free customer income, free stock, permanent career lock or synthetic moral rating.

The three choices are source-of-truth:

| Posted policy | Receipts per unit that actually sells | Potential customer demand adjustment | Key exposure |
|---|---:|---:|---|
| **Value** | 88% of ordinary receipt | +1 interested buyer, subject to cap | Lower revenue per sold bundle |
| **Standard** | Original 100% | None | Original sale behavior |
| **Premium** | 122% of ordinary receipt | −2 interested buyers, subject to floor | More unsold inventory and exposure to spoilage |

All adjustments are **relative to the same pre-existing stochastic draw**. Current economy phase (tight/steady/expanding), cooperative-linked credit terms, existing one-customer licensed-stall bonus, and existing merchandising priority continue to apply. Customer demand is capped between 1 and 7, then limited to genuinely owned goods; no extra RNG call is made. The original second RNG call determines real per-sale receipt variation. Value pricing can sell fewer units than desired when demand is scarce; premium can leave real parcels in place and may earn less total cash despite its per-unit markup.

**No guaranteed sales, profits, account balances or price increases** are displayed. Pricing is a *tradeoff*, not a money exploit.

## Player interaction

1. Travel to **Old Market**, approach the **actual exterior stall rental counter** and pay the original registration fee and first rent. There is no remote screen or free lease.
2. Open the physical stall desk. The source-bound dashboard shows your posted policy, current stock, next rent, unpaid arrears, current display priority and the policy tradeoff.
3. Preview **Post VALUE / STANDARD / PREMIUM prices**. This preview costs nothing. Choose Back to reject; no weekly time, stock, cash, or RNG moves.
4. Confirm while still at the kiosk. Only one canonical `StallEconomy.execute` call writes the chosen policy, consumes **one real time unit** and persists it. No sales happen merely by changing a sign.
5. The **in-world public stall sign** now reads `PRICE: VALUE`, `PRICE: STANDARD` or `PRICE: PREMIUM` from the actual saved life. A vendor's separate sale-quote modal names the live policy and a mathematically bounded possible customer volume, without generating receipts.
6. Actual `sell_stall` uses the existing `LifeState.street_action("sell")` source transaction (and its unchanged stochastic stream), deducts sold goods and credits **only** actual receipts to the saved cash/ledger.
7. You may revise prices **at most once per week**. A repeated click, stale quote, another person's kiosk or a second same-week choice does not change economic state. The next week offers a new decision only while the lease remains active. Closing the stall or being evicted restores standard pricing and removes the leased-stall advantage.

## Relationship with Stages 26 and 28

Stage 26 merchandising decides whether **basic or quality** bundles are sold first; Stage 29 pricing changes how many buyers are interested and the receipt multiplier, not what is owned. Both systems consume actual finite time and can work together, but only owned goods can sell.

Stage 28 cooperative deposits, upfront supplier repayments and one-time paid extensions still carry their real cash, delay and trust consequences. **Signing a supplier agreement never yields immediate stock**; the paid goods must first arrive at the true week settlement. A shopkeeper may choose discounted prices later to liquidate goods before spoilage, but a margin is not promised, because rent, household costs, delivery fees and demand all matter.

## Acceptance required before merge

Added native Godot test `tests/native_stage29_pricing.gd` tests:

- No unleased pricing changes or cash/time/RNG changes from free read-only quotes.
- Exactly one saved policy revision per week, with one real time unit and no immediate cash or stock transfer.
- Standard behavior backwards-compatible; market sales conserve owned inventory and have exactly **two unchanged RNG draws**. The test uses an independent copy of the initial RNG stream to calculate **exact actual sale receipts and customer counts** for all three pricing policies.
- Same RNG seed after each policy under an identical starting state; weak demand cannot become a guaranteed sale.
- Source ledger receipt equals the real cash increase; no stock is minted and the vendor quote matches current policy and cannot be replayed after prices change.
- Original saves without new keys safely restore standard policy, money, owned stock and seed.
- Real 3D kiosk approach, consent/cancel/distance guards, physical posted-pricing sign, and weekly re-selection.
- Closing a tenancy removes pricing benefits without deleting stock.

The **five existing GitHub Actions workflows remain manual-only**. To execute native tests without using GitHub Actions minutes, in a local checkout with the **official Godot 4.7.2** engine installed:

```bash
GODOT_BIN=/absolute/path/to/godot bash tools/validate_stage28_local.sh --both
# Or run the complete native historical regression suite:
GODOT_BIN=/absolute/path/to/godot bash tools/validate_stage28_local.sh --full
```

The script consumes only the CPU and storage of the machine chosen for it. Any Codespaces usage has **separate billing/quotas**. Without real Godot test output, neither Stage 28 nor Stage 29 is marked tested or merged. A real-device, graphical 3D pass and Linux/Windows export verification are separate release gates.

## Deliberate limits

This is an operational pricing pilot, not a finished full-scale shopping mall simulation, complex bargaining AI, machine-learned demand or production-quality storefront artwork. It provides deterministic, testable choices rooted in the **actual** stochastic economic systems already in the game.
