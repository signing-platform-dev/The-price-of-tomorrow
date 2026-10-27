# Stage 34 — Real customers leave records and unresolved questions

**Development source only**. This branch is stacked on Stage 33 #43 (and earlier unfinished branches). No native Godot import, graphics or export tests have been executed in this conversation. The actual Godot acceptance script is `tests/native_stage34_customer_receipts.gd`.

Every genuinely paid `LifeState.street_action("sell")` now records exactly one bounded customer ticket with its real sold basic/quality quantity, real cash receipts and the posted pricing strategy. Cash and parcel quantities remain controlled by the original economic action. Zero sales cannot generate a ticket.

A small subset of buyers can raise a question about the condition of **one actually sold parcel**. The determination reuses the **second existing sale receipt RNG roll**; it never adds a third RNG draw, guarantees a complaint or invents a sale. Every claim has a corresponding historical ticket and a maximum refund share computed from the **actual received ticket amount** and basic/quality receipt weights. It is a **buyer allegation, not a proven defect**. The original sold item was already deducted from market inventory; displaying a claim does not mint a replacement or return it to stock.

Claims remain saved after the stall closes. After two full unsettled weeks a buyer may warn others; the social trust consequence happens once per claim and remains visible, rather than inexplicably vanishing. The system bounds ticket and claim history, separates lifetime actual sales from open matters, and safely migrates old lives with **zero invented customers or receipts**.

A new **3D customer notice at Old Market** displays the most recent real paid ticket and outstanding buyer concerns, with no collision or money-generating scripts. Actual vendor receipts and the physical stall desk also show the same canonical record.

**This stage does not offer fictional automated customer refunds or settle complaints silently.** Stage 35 adds voluntary, materially costly customer remedies at the real physical market desk.

## Native verification and Actions quota

All five CI workflows remain `workflow_dispatch` only to preserve the exhausted Actions-minute quota. Real native source acceptance checks truthful paid receipts, exactly the same original two RNG draws, saved buyer questions, delayed consequences, backwards compatibility and read-only 3D notices. Written tests are **not evidence that Godot has executed them**.

Use the explicit local official-engine bootstrap in `tools/bootstrap_godot_472_local.sh` on a supported Linux machine; it downloads the pinned release only when a person invokes it. No GitHub Actions job is dispatched by this workflow.
