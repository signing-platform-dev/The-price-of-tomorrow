# 3D Stage 31 — A Countable Shop and Understandable Accounts

**Branch:** `stage31-physical-stocktake-accounts`, stacked on Stage 30 PR #40 → Stage 29 PR #39 → Stage 28 PR #37. Code is committed as an implementation candidate, **not native-engine verified**. No production release or playtest binary has been built by this PR.

## Why this matters

In a realistic business, taking NC 200 at the counter does NOT mean the owner made NC 200 profit. Stock may have cost NC 180, rent can still fall due, household bills are separate, and unsold bundles may spoil. Some previous saves contain genuine owned goods with no verifiable original acquisition invoice. A serious simulation should not quietly label all of these parcels as free stock.

Stage 30 implemented the underlying **exact FIFO paid stock cost records**. Stage 31 makes them understandable to the player in the world and adds a real, bounded management action.

### New physical world interaction

At the player's real **leased Old Market stall**, a new original **3D stock cost noticeboard** displays:

- How many basic/quality units the player physically owns.
- The real remaining verified paid stock acquisition cost (noncash inventory value, **not** current spendable money).
- A prominently labelled count of **unknown-cost older stock**, and an unverified warning if cost records do not match the physical count.
- A separate **unexplained stock adjustment** category for physical parcels missing from previously VERIFIED paid cost lots: their historic acquisition cost is preserved as an unexplained adjustment, explicitly **not** counted as sales, known spoilage, or refunded cash. No arbitrary theft or guilt assumption is made.
- The **most recent actual sale**, distinguishing a verified per-sale gross contribution (cash receipts less known merchandise cost) from a sale with unknown historic basis. It says clearly **NOT NET PROFIT**: rent, general overhead, debt service, household costs and other claims are not all included.
- Whether a formal weekly count has been documented, and in which week.

The sign uses no new collision shape, invisible navigation obstacle, RNG, profit injection, or autonomous synthetic customers. It reads the same canonical `LifeState` save as the actual visible physical stock parcels, supplier deliveries, weekly spoilage, and real market sales.

### Real finite-time stocktake

A player who has actually leased the stall may approach the existing **3D rental desk** and select **Count actual owned stock and record known vs unknown costs**. This is a real managerial decision:

1. **Preview** physical units, known verified cost and unknown prior-cost count. Preview and Back cost nothing.
2. Confirm at the desk (approach and fresh signature required). The game consumes **one finite time unit**. It reconciles any present quantity mismatch as **unknown historical cost**, never as money, deliveries, or a fabricated retail sale.
3. A durable snapshot is recorded on the canonical active stall: week, basic count, quality count, exact remaining paid acquisition cost, unknown units, unreconciled quantity. Counted metadata is kept even if the player sells or loses goods after the audit.
4. Exactly **one formal stocktake per week**. Same-week repetitions and replayed confirmations do not create more audits, money or goods. Next week another formal count can be undertaken if the lease remains active.
5. The desk produces an actual audited receipt. The 3D cost board immediately reflects the signed audit. Real prices, stock, time, customer demand, payroll and household spending otherwise behave exactly as before.

Stocktaking is informational, not a magical prevention of spoilage, guaranteed loan approval or automatic market-reputation gain. Those additional features would require their own social/economic implementation.

### Life and legacy, not a profit score

These systems preserve the game's **one finite life**, changing career options, imperfect information, supplier obligations, social realism, real business tradeoffs and opportunity costs. Real profits are **not** approximated from gross income alone; the ledger explicitly distinguishes noncash merchandise COGS from previously paid supplier invoices and recurring obligations. A late or incomplete legacy inventory still belongs to the player while its historic cost remains unknown.

### Code and tests

- New 3D `godot/scripts/market_cost_board.gd`.
- Updated `godot/scripts/market_stock_cost.gd` with per-category counted stock/cost and read-only mismatch detection.
- Updated `godot/scripts/stall_economy.gd` with genuine `stocktake` quote/execute, exact time charge and saved bounded weekly audit.
- Updated `godot/scripts/stall_ledger_panel.gd` with authentic cost history, unknown-cost warnings and a confirmable stocktake action.
- Updated `godot/scripts/free_roam.gd` to install and refresh the 3D display after real commerce, lease changes and week settlement.
- New native `tests/native_stage31_physical_stocktake.gd`. Covers: lease gate, quotation immutability, exact cash/time/RNG conservation, signed audit, duplicate denial, save/load, actual costed sale, uncertain historical stock, genuine physical approach/distance and 3D notice correctness.

### Verification without Actions minutes

GitHub Actions monthly included minutes were reported exhausted; all five Actions workflows remain manually dispatched only. Neither posting commits nor writing native acceptance means the Godot editor tested this implementation.

```bash
# On a computer with the official Godot 4.7.2 engine installed:
GODOT_BIN=/absolute/path/to/godot bash tools/validate_stage28_local.sh --stage30
GODOT_BIN=/absolute/path/to/godot bash tools/validate_stage28_local.sh --stage31
# Both stages in this pair AND earlier prerequisite stages:
GODOT_BIN=/absolute/path/to/godot bash tools/validate_stage28_local.sh --through31
# Include earlier native regression suites:
GODOT_BIN=/absolute/path/to/godot bash tools/validate_stage28_local.sh --full
```

These commands do **not** use GitHub Actions. Running in a Codespace would use separate Codespaces compute/storage quotas or charges; choosing a local machine avoids that separate cloud meter. The 3D notice must also be visually reviewed in a true GPU-enabled Godot environment. Keep these dependent branches **draft and unmerged** until native/runtime verification and economic PR #36 cashbook reconciliation can be completed.

## Deliberate limitation

Physical stocktake checks the actual simulated inventory in the source save and protects against incomplete cost records; it does not spawn a separate stochastic warehouse theft event, external audit, tax calculation, fictitious profit statistic, or hidden RNG draw. This is a solid first serious step toward full accountable shop operations.
