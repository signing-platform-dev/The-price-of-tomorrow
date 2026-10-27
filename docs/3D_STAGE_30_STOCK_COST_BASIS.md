# 3D Stage 30 — What the Stock Actually Cost

**Implementation:** `MarketStockCost` binds every real owned parcel to known acquisition outflow or transparently flags an older unit with **unknown** cost. This stage is stacked on unfinished Stage 29 PR #39 and Stage 28 PR #37. The source is written but actual Godot 4.7.2 validation remains pending.

A business may receive NC 250 in sales but still lose money if its stock cost more than its takings, rent accumulated and household bills followed. Prior stages showed receipts and inventory; Stage 30 now keeps **physical inventory cost** separate from cash flow.

## Real source rules

- The canonical immediate `buy_basic` and `buy_quality` actions create batches of exactly eight genuinely purchased bundles; each is stored as an ordered FIFO cost lot with the **actual payment charged**, including current index/cooperative discount.
- A Stage 28 forward contract creates **no owned goods and no cost lot** when its deposit is signed, its balance is prepaid or its delivery is extended. When and **only when** the real weekly settlement has succeeded and goods enter inventory, the full original purchase price becomes a cost lot. The paid extension fee is not silently capitalized into stock.
- The existing market sale still uses the **same two RNG draws**, its original finite time cost, the Stage 26 merchandising priority and Stage 29 value/standard/premium prices. Only bundles actually sold leave the cost lots. Sold cost is **noncash COGS** and is NOT charged a second time to the finance cash ledger.
- Stage 4 existing physical spoilage also removes parcels from FIFO cost lots; these become **write-off costs**, not imaginary sales or refunded payments. Future unsold inventory remains exposed.
- FIFO records preserve each true paid acquisition batch. When a partial lot sells, the original batch cost is apportioned using integer arithmetic, and any remainder stays attached to its final parcel; aggregate paid value is conserved.
- Older saves already containing owned stock but lacking acquisition receipts receive `unknown_* = preexisting owned count`, **not** fictitious free-stock pricing or guessed unit values. Unknown-cost parcels sell first as older inventory; if any are in the same sale, displayed total gross contribution is **not verified**. Damaged cost metadata is archived rather than accepted as factual.
- The player's ordinary finite-life cash, debt, wages, rent and purchases are untouched by **reading** this subledger. Verified contribution = **sale receipts − verified acquisition COGS** on fully attributable sales; it is **NOT profit** because stall overhead, household spending, taxes and other obligations are not all deducted.

## Source and acceptance

New `godot/scripts/market_stock_cost.gd`, source integrations in `life_state.gd` and `market_supplier_commitment.gd`, plus native `tests/native_stage30_fifo_stock_cost.gd`.

Tests assert exact paid batch cost, save/load persistence, FIFO across different buying prices, actual sale stock/receipt/RNG conservation, physical spoilage cost without extra money, older unknown-cost stock, corrupted metadata preservation, and delayed cooperative acquisition on real successful delivery.

**No native engine tests are claimed passed merely because scripts were committed.** All GitHub Actions gates remain **manually dispatched** after the 2,000-minute quota alert. A local Godot 4.7.2 binary can run the stage acceptance without GitHub Actions billing. Source-level review is not a release gate.

## Future Stage 31 integration

Stage 31 turns the noncash acquisition subledger into a real physical stall stocktake and understandable shop-floor margin display, clearly separating **sales receipts**, **known merchandise costs**, **stock at risk**, **unknown prior-cost records** and **rent**. No audit is allowed to fabricate cash, customers or previously unknown costs.
