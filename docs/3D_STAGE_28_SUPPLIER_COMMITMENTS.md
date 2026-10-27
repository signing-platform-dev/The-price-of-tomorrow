# Stage 28 — Forward supplier commitments and real business risk

**Scope:** Old Market cooperative members can negotiate and commit to one batch of eight basic or quality bundles with a two-week lead time. This stage deepens a **real existing business** (physical market stock) without introducing invented revenue or passive income. It is not a complete commercial-business operating model or a final 3D art pass.

## What is implemented

- At the **physical cooperative clerk inside the cooperative room**, open a full-screen financial dashboard. Only a nearby currently visible clerk can authorize opening and committing. Quote, cancel and confirmation are separately guarded; a stale quote fails before any money or time moves.
- Existing cooperative membership is required and retains its published 12% buying discount. An order locks **the actual current discounted eight-bundle price**; a 25% rounded-up, nonrefundable deposit consumes one real time unit. At most one unfulfilled contract exists at a time.
- On the **second weekly transition** after signing, the remaining balance is assessed **after household expenses and any real market-stall rent/arrears**, before other stochastic weekly events. If cash covers the balance, exactly eight actually paid bundles enter inventory and the balance is recorded in the canonical finance ledger; otherwise there is **no stock**, the deposit is lost, saved trust/stress are affected, and **new cooperative forward orders are suspended for four weeks**. This restriction is persisted and automatically expires at the stated week. No phantom customers, earnings, RNG quote draws or duplicate settlements.
- Voluntary cancellation before settlement costs one time unit, forfeits the deposit, frees the slot, and terminates the remaining obligation with no refund.
- **New optional liquidity decision:** Before the delivery week, an active buyer may return **physically** to the cooperative clerk and pay the **entire remaining contract balance early**, spending one actual time unit. The paid balance is posted immediately to the true finance ledger and may leave the household short of cash. Inventory does **not** appear until the original due week. Delivery at that date makes **no duplicate charge**. Fully prepaid contracts cannot be cancelled or refunded and still occupy the one-order slot. The clerk's confirmation, 3D wall notice and irreversible week review all distinguish these binding prepaid orders from unpaid future balances.
- **One-time paid amendment:** An unpaid forward order may be extended **once** by one week while the cooperative agreement is active, before the current due week, if the player meets the local cooperative's credit conditions: **ordinary terms require trust ≥1 and a 12% fee; tight terms require trust ≥4 and a 20% fee** (minimum NC 10 in either case). These conditions come from the autonomous contractor/lender market-society simulation, not a new RNG roll. The fee is nonrefundable and must be affordable immediately. This costs **one real time unit** and the amendment itself generates a source-led financial debit. The original stock balance stays due on the new date after priority household/rent bills; no stock is created, and no indefinite rollovers are possible. Voluntary cancellation later forfeits both the original deposit and any paid extension fee. The physical clerk explicitly quotes the changed deadline, the 3D notice indicates the amendment, and the week forecast uses the changed due date.
- The irreversible Week Reckoning panel alerts the player when a deferred balance falls due next week. On settlement, its receipt shows the **actual delivery or default**, not a promised outcome.
- Before confirming any purchase deposit, prepayment, or one-time amendment, the real clerk also displays **illustrative next-week cash-only pressure** after the immediate payment, estimated household costs and actual current stall rent/arrears. This uses the same read-only WeekReckoning preview—not an RNG reroll—and explicitly excludes future income, chance events, and guarantees. Recent source-led contract messages are visible on the scrollable dashboard (latest four entries), not only a lifetime aggregate counter.
- The contract, defaults, cancellations and bounded notes persist in the existing finite-life save and are migrated safely from older saves.
- **The cooperative room now has a real 3D wall notice**, visibly reflecting the player's saved order, outstanding balance, due week, suspension and completed deliveries. It has no collision, no economic writes and is refreshed after authentic commitments and weekly settlement.
- **If the player's finite life ends with an order still pending**, their legacy records the unresolved supplier balance and paid deposit, with a creditor's perspective. If fully prepaid, the same document instead acknowledges an **undelivered paid property claim**, not an unpaid debt. Neither goods nor an estate payment is fabricated, and these claims remain separate from the player's actual cash/debt figure.
- Old saves with an **overdue** open order are also warned before the next irreversible weekly transition (not only orders due on the exact upcoming week).

## Tested invariants

The native Godot Stage 28 acceptance verifies: membership and cash gates, read-only preview, locked discount, exact cash/time accounting, no inventory on deposit, no overlapping orders, delivery at the proper week, unpaid default after priority bills, social penalties, cancellation forfeiture, settlement idempotence, source ledger entries, week preview/receipt, actual 3D clerk proximity, room boundaries, stale quote rejection, modal dismiss and no double charge. The CI smoke and desktop package workflows both invoke it; these must pass before merging.

## Deliberate limits

This is a **one-contract, fixed two-week** pilot, not a simulated nationwide supply-chain or actual customer economy. Delivery is deterministic *if paid*; subsequent real demand and spoilage remain uncertain. The current game's balance can be negative after household expenses, as already governed by LifeState. A business default is not modeled as external collections or legal proceedings. Graphics are existing original UI/pedestrian primitives. Real-device and human playtesting remain outstanding.

## User acceptance checklist

1. Enter Old Market and physically approach the cooperative clerk.
2. Join the cooperative through its existing real-price counter, then open **Forward orders**.
3. Review deposit and remainder; cancel the quote to confirm nothing is charged.
4. Commit one batch. Check actual cash/time decrease but **no immediate stock**.
5. Continue weeks through Week Reckoning; confirm supplier payment warning on the due week.
6. Compare successful delivery, default and voluntary cancellation in separate saves. Sales are not guaranteed.
7. Reserve a separate order and choose **Pay remaining balance EARLY** at the cooperative clerk. Check the immediate cash/time deduction, no immediate parcels, the updated physical **PREPAID ORDER** notice, no refund/cancellation, and delivery in the original week without a second payment. Try paying with only just enough cash for the supplier and observe household shortfall/debt in later weeks.
8. In another save, sign a forward order, then choose **Request ONE extra week** while trust and membership qualify. Check the immediate fee, single-week due-date shift, read-only cashbook expense, preserved unpaid balance, refusal of a second extension, actual delivery on the *new* date, and no inventory on the originally scheduled date.
9. Compare **ordinary** market-society credit with **tight** credit following NPC contractor/lender negotiations: renegotiation must change its exact displayed fee from 12% to 20% and require trust 4 in the tight case. A quote obtained before conditions change must be rejected rather than silently executed at the old rate.

**No real-money payment or production commerce integration is connected.**

## Concurrent accounting integration

The separate compact Phase A market cash-book PR #36 is being prepared to distinguish **actual supplier deposits and paid final balances** from **unpaid forward-contract amounts**. The latter must never be added to settled cash movements. PR #36 must not be merged without its independent native validation, and both PRs must retain the manual-only Actions quota guard. A past GitHub Actions failure in which no job steps started is a billing/runner-blockage signal, **not** an executed Godot test result.

### Local verification without GitHub Actions

For native verification without consuming GitHub Actions minutes, see [`docs/LOCAL_NATIVE_VALIDATION_NO_ACTIONS.md`](LOCAL_NATIVE_VALIDATION_NO_ACTIONS.md) and `bash tools/validate_stage28_local.sh --stage28` with the official Godot 4.7.2 executable installed. The script can also run all repository-native smoke tests (`--full`) on an appropriate local/Codespaces computer; Codespaces has separate usage and billing. **This source branch has not yet passed actual native Godot checks**; status remains draft.
