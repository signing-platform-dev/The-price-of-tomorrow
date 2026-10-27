# Stage 35 — A Customer Can Return to a Real Business

**Development branch:** `stage35-real-customer-remedies` stacked on Stage 34 PR #44 and unmerged Stages 33–28. This work is a proposed interactive slice of the larger 3D game, **not a released or native-tested product**.

## The ethical and economic problem

A real market customer sometimes has questions about something already paid for. A seller may face a difficult choice: return money the family and staff might need, give up one genuinely owned parcel, or register a disagreement without pretending a customer has been proved dishonest. The sale cannot be undone magically: the business has already used time, bought goods and recorded gross cash turnover.

Stage 34 introduced **actual paid customer ticket numbers** and unanswered claims without inventing buyers or sampling more RNG. Stage 35 adds three irreversible responses at the **same physical Old Market stall desk**, requiring the player to approach it and confirm a fresh quote:

| Response | Canonical economic consequence | Consumer position |
|---|---|---|
| **Refund** | Pay back exactly the original paid receipt share for the complained-about ONE item, deduct cash immediately and enter `Documented customer refund` in the real financial ledger. The old sold item does **not** return to sellable stock. | Claim is settled once; original gross sale history remains factual. |
| **Replace** | Deliver exactly ONE actual currently owned basic/quality parcel of the same kind. Its verified FIFO acquisition cost is written off in a distinct **warranty/consumer remedy** category, never as a new sale, scheduled spoilage or second cash expense. Unknown legacy cost remains labelled UNKNOWN. | Claim is settled once; buyer receives a replacement only if the merchant truly owns one. |
| **Contest** | Record that the seller disagrees; spend one time unit and incur a reputation/trust consequence. There is no refund, free stock or fictional legal decision. | Claim remains unresolved and the merchant can still later offer cash or a genuinely owned replacement. |

Each choice costs **one finite time unit**, even a disagreement. No credit is advanced when cash is missing; a refund is prohibited if the seller cannot afford the original receipt amount. A replacement is prohibited without a real owned item. The originally questioned unit is never duplicated into inventory. A settled claim cannot issue a second refund/replacement or generate passive customer revenue.

The oldest unresolved ticket is served first. A seller cannot simply jump to a newer, cheaper complaint. A pending claim remains even if the player closes their leased stall; there is still a duty to respond. Unsettled customer testimony is preserved in the finite-life legacy as a **question, not a judicial finding, fine or automatically payable debt**.

Stage 34's delayed unanswered-claim pressure remains present. Contesting the buyer's account is not evidence of buyer fraud or proof of wrongdoing by the seller. No simplistic moral score decides the outcome.

## Real 3D experience

The player must stand at the actual `StallLedgerPanel` rental desk in Old Market. A customer-remedy option shows the numbered original ticket, the precise share previously paid and the irreversible cost. **Back** returns to the dashboard without any change. The confirm gate requires the same signed source state and real physical proximity; leaving the desk invalidates it.

The original `MarketCustomerNotice` now reports actual refunds and replacements, and the 3D physically visible merchandise source display decreases by one parcel on genuine replacements. No new collision objects or NavMesh changes were introduced. The seller can see a real receipt afterward and inspect bounded lifetime history in the same save.

## Source authenticity and historic ticket rollover

A newer buyer's demand is **not** automatically payable merely because a saved claim happens to contain a positive number. Before any cash refund, owned-stock replacement or contested-status change, the underlying actual paid ticket must still be present; the ticket must have numeric and internally consistent basic/quality quantities, actual money received, and the **exact** weighted item share matching the claim. Damaged or inconsistent source records are preserved for review and **do not authorize money, stock or a spurious trust penalty**.

The ordinary on-disk receipt history remains bounded at 40 latest tickets, **plus only those original tickets required to support up to four unresolved claims**. Once a claim is resolved, its old ticket becomes eligible for normal history pruning. This prevents an old unpaid buyer from losing all evidence simply because the shop made forty later genuine sales. New native regression cases explicitly check forged amounts, invalid field types, many later actual sales, and lawful one-time restitution.

## Acceptance and verification

New native `tests/native_stage35_customer_remedies.gd` covers both economic branches (cash versus owned item), FIFO cost and true stock conservation, no invented turnover/extra RNG, unaffordable refunds, finality of settlements, contested claims followed by a later remedy, claims after stall closure, finite-life archival consumer voice, and real-world player distance/cancellation/replay defenses.

Native Godot tests, rendered 3D checks and Windows/Linux desktop exports have **not run here**. Test sources are not claims of passed tests. GitHub Actions workflows are **manual `workflow_dispatch` only** following the account's exhausted 2,000-minute allowance. With an official Godot 4.7.2 installation on a local Linux x86_64 computer, the opt-in pinned SHA-256 `tools/bootstrap_godot_472_local.sh` can run `--pair34-35` or `--through35` without starting a GitHub Actions job. A suitable local CPU, storage and initial internet download are required. Codespaces, if used instead, has a separate billing meter.

**Do not merge or release this draft until real native evidence is available and earlier stacked PRs have been validated in order.**
