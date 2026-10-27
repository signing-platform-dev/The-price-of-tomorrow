# Stage 32 — One Real Worker, One Real Employer

**Implementation candidate** — stacked on Stage 31 PR #41 (and unfinished #40, #39, #37). This is not a claimed tested or shipped release.

A shop is not simply a price list. A person who hires help assumes real financial and human obligations. In Old Market the shopkeeper can choose between two applicants at the **physical leased-stall kiosk**: Esi Agyeman, for NC 65 base weekly wage, or Kwame Asante, for NC 82. Each has a distinct perspective on why reliable pay and experience matter. Only **one employee** can have an active contract; the choice consumes one finite time unit and hires no customers, creates no goods and produces no passive income.

The contract is saved in the same finite-life economy. The actual 3D assistant appears at the stall only when the employment and stall are active. A named worker can no longer be replaced by repeatedly clicking a button, and a hiring quote can be declined or invalidated by walking away.

## Payroll and opportunity cost

The employee's indexed weekly wages fall due **starting the week after hiring**, after the normal household bill and stall rent, and **before any remaining deferred supplier payment**. Full payment is a real cash deduction with a canonical source ledger entry; repeated settlement in the same week is idempotent. The employee's payroll never creates sales, profits, customers or extra stock.

If salary cannot be paid in full, the complete amount remains **owed** (without a fictional "paid" ledger line). Two consecutive missed wage payments trigger a worker's decision to **withdraw labour**. Unpaid claims **remain on the employer's books** after the person leaves; the player cannot simply hire a replacement until old unpaid wages are settled. Wage settlement has a real cash/time cost and no new sales.

The owner can also voluntarily end employment only with available cash to pay **all outstanding wages plus one-half of the current indexed weekly wage** as documented separation compensation. This is an intentionally simplified fictional contract term, **not a claim about any country's labor law**. Closing or losing the leased stall ends future employment but cannot erase overdue compensation.

The irreversible Week Reckoning preview explicitly flags payroll, and the actual receipt distinguishes paid salaries, increased arrears and exits. The finite-life legacy records the human worker's unresolved wage claim, not a fictitious estate payout.

## Actual files and tests

- `godot/scripts/stall_workforce.gd`: saved single-employee contract, candidate differences, wage quotes, payroll settlement, arrears, resignation, separation and persisted history.
- `godot/scripts/market_worker_presence.gd`: actual hired person appears at the physical 3D stall, using project-native character art.
- `godot/scripts/stall_ledger_panel.gd` and `free_roam.gd`: physical consent, rejection, stale-quote defense, snapshots and true in-world visibility.
- `godot/scripts/life_state.gd`: employee save migration and payment order relative to rent/suppliers; unresolved finite-life worker perspective.
- `godot/scripts/week_reckoning.gd` and `week_reckoning_panel.gd`: source-backed forecast and actual payroll statement.
- `tests/native_stage32_worker_contracts.gd`: includes real no-lease denial, read-only quotes, one worker, save/load, exact payroll, no twice-week charge, two unpaid weeks, voluntary/forced endings, wage claims, dying life and 3D desk distance.

**The test source exists but has NOT been executed under Godot 4.7.2.** Do not merge this branch or infer native, rendered, AI or desktop export success from static code review. Original GitHub Actions are manually dispatched to protect the exhausted October quota. The local `tools/validate_stage28_local.sh` script can run native acceptance with an actual engine without GitHub Actions minutes; cloud environments may charge separately.

### Stage 33 dependency

Stage 33 will make the employee's week-to-week working conditions materially affect real customer service and merchandise care, and allow the worker to refuse unreasonable workloads. It must not create a new moral score, passive wages or guaranteed business profits.
