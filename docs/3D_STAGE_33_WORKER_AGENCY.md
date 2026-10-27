# Stage 33 — Workers Have Agency, Not Just a Payroll Number

**Development source:** `stage33-worker-agency-and-shifts`, stacked on Stage 32 PR #42 → 31 #41 → 30 #40 → 29 #39 → 28 #37. Native Godot 4.7.2 acceptance is written but **not executed**. This is NOT a finished/runnable release claim.

## Real labor decisions in a living African market

Stage 32 let the player hire exactly one Esi Agyeman or Kwame Asante at the actual leased market stall, with genuine inflation-indexed weekly pay, arrears, separation compensation and the employee's ability to leave after two missed wage weeks. A real shopkeeper should have to decide *how they ask a person to work*, not merely whether the wage is affordable.

At the physical **Old Market stall desk**, the player may now post exactly one shift revision per week, costing **one finite time unit** and no fictional setup fee:

| Worker assignment | Actual market consequence | Human/business cost |
|---|---|---|
| **COUNTER** | Esi contributes up to **+1** interested buyer, Kwame up to **+2** on the existing stochastic real sale. Still cannot exceed actual stock or the demand cap. | Repeated counter work increases fatigue +2 per settled week; no guaranteed receipts. |
| **STOCKCARE** | For physical scheduled basic-stock spoilage, Esi reduces the original 12% loss to about **4%**, Kwame to **6%**. A real bundle is preserved only if it otherwise would be lost. | Counter demand bonus disappears, real pay remains due, fatigue rises +1 per week. |
| **PAID REST** | Worker does not provide active counter or stock care. Fatigue falls by **3** at each actual paid week settlement. | Full indexed wages remain payable despite no immediate sales benefit. |

Esi charges NC 65 base weekly wage and is more careful with merchandise; Kwame charges NC 82 and offers more customer service. These are **fictional contract/game-balance values, not national salary claims**. Work support requires a valid existing stall lease, an active one-worker contract, **zero overdue unpaid wages**, and fatigue **below 6**. A worker is NOT required to supply productivity while wages remain unpaid, on scheduled rest, or following an unsafe workload.

Worker self-protection is deliberately concrete rather than a simplistic moral score. After accumulating fatigue 6, the person requests rest and **refuses** new demanding assignments; no service/stockcare multiplier is applied until recovered. The player can choose a full **paid rest** assignment, which reduces accumulated strain each actual week. Continuing to treat an exhausted worker as permanently assigned despite their refusal eventually causes a **voluntary resignation at strain 9**. The contract ends, but any remaining wages **are not erased**.

The same two pre-existing RNG draws determine each sale's demand and cash receipts; staff assistance adds only a bounded number to interested buyers **on the original first draw**. No new spontaneous sale or worker-driven passive business income is created. Stockcare modifies only real scheduled source-spoilage, after normal store and wage settlement; purchased/undelivered goods never materialize from a shift.

An employee who already served an actual sale cannot be reassigned to STOCKCARE later in that same week to claim both benefits. A stale 3D vendor quote obtained before worker scheduling or wage settlement is rejected. The existing physical employee character/label reflects real counter availability, a documented wage strike, a requested rest period, and **paid rest**; the character is not falsely displayed as actively assisting when away.

## Real source implementation

- `godot/scripts/stall_workforce.gd`: saved shift, schedule quotes, individual skill differences, once-weekly scheduling, wage-required work refusal, fatigue, rest, unsafe-rota exit, real payroll history.
- `godot/scripts/life_state.gd`: applies bonus to *only* actual selling attempts and adjusts *only* existing four-week basic-stock spoilage. Two source RNG draws unchanged.
- `godot/scripts/trade_counter_quote.gd` and `trade_decision_panel.gd`: physical read-only vendor quotes incorporate actual worker presence and invalidate stale employee-related quotes.
- `godot/scripts/stall_ledger_panel.gd`: worker's situation, real shifts and actual consequences available at existing 3D employer desk; explicit offer/reject/confirm.
- `godot/scripts/market_worker_presence.gd` and `free_roam.gd`: worker on floor only when actually available for duty; readable in-world rest/strike/refusal signs; read-only diagnostics.
- `godot/scripts/week_reckoning.gd` and `week_reckoning_panel.gd`: impending wages, meaningful current rota and actual fatigue/pay/exit outcomes.
- `tests/native_stage33_worker_agency.gd`: native acceptance for different identities, source RNG and inventory conservation, physically saved shifts, no-double-benefit, actual avoided spoilage, no-pay withdrawal, fatigue/refusal, paid rest, unsustainable-rota resignation, 3D worker visibility, and stale confirmation guards.

## Explicit risk and verification

No human-labor law is represented as a legal recommendation. The game explores **wages, opportunity cost, dignity, customer choices and finite time** using fictional numbers and characters.

Native tests have NOT executed with the actual Godot 4.7.2 engine in this session. Source/structure checks alone are NOT enough to merge. We also need visually inspect the 3D employee figure and UI, confirm device performance, and export desktop builds when build resources permit. The repo remains private and all five Actions workflow triggers remain **manual-only** because the October 2,000-minute included quota was exhausted.

Run on a **local machine with the official Godot 4.7.2 engine** to avoid GitHub Actions minutes:

```bash
GODOT_BIN=/absolute/path/to/Godot_4.7.2 bash tools/validate_stage28_local.sh --pair32-33
# All stacked prerequisites plus both new stages:
GODOT_BIN=/absolute/path/to/Godot_4.7.2 bash tools/validate_stage28_local.sh --through33
# Full historical native smoke suite and Node regression:
GODOT_BIN=/absolute/path/to/Godot_4.7.2 bash tools/validate_stage28_local.sh --full
```

These commands use **no GitHub Actions minutes**, but they consume CPU/memory on the selected computer; hosted Codespaces are a *separately metered* option. None of these tests is being represented as a passed test until actually run. Stage 33 is a **draft stacked PR**, not a merged feature.

## Additional verified source safeguards (native execution still pending)

The cooperative clerk now builds its **read-only cash-only scenario from the actual payroll priority**, not only household bills, stall rent and the future supplier balance. It explicitly subtracts the next genuine wage/arrears payment **before** hypothetical remaining supplier cash, and adjusts only the hypothetical supplier balance when considering a prepayment or extension. No quote pays anyone, increases stock or samples a new RNG draw. The Stage 33 native acceptance source checks exact arithmetic and economic-state immutability.

A worker with **documented unpaid wages now refuses any newly assigned productive rota**, even if the manager tries to rebrand the work from COUNTER to STOCKCARE. The player may still offer REST or settle the real wage debt. The test explicitly verifies that the refused proposal leaves all saved state unchanged.

These are source-level additions to draft PR #43, not a claim that an actual Godot test or rendered playtest ran. Real native Godot 4.7.2 validation remains required.
