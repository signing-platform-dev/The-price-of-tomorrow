# Stage 38 — Housing is a real economic and social choice (source implemented, verification open)

## What actually changed

The earlier life engine already deducted a generic weekly household bill. This stage adds an optional, persistent housing contract **without charging the generic bill twice**. Three states share one finite-life save: ordinary shared accommodation (the previous baseline), a privately leased room (real upfront relocation and extra weekly rent) or living with relatives (lower shared household bills, a voluntary care obligation every fourth week and relatives who can withdraw their offer).

### Actual economy and consequences
- Changing living arrangements requires the **Home** district, one finite `focus` unit, no unresolved event and a living character. The ordinary shared state preserves old saves and prior costs.
- Independent rent: one real non-refundable inflation-indexed relocation fee followed by weekly inflation-indexed premium rent **after normal household expenses and business settlement but before stall rent, payroll or forward supplier stock**. If cash cannot pay, a documented rent arrear accrues. Two missed weeks end occupancy, returning the character to shared accommodation without erasing the debt. The player may explicitly pay down documented arrears at home using actual cash and finite time.
- Relatives' home: a contribution to household costs reduces the existing mandatory weekly bill but **does not award income or inventory**. The player can **choose** to give one genuine focus/time unit toward household care once per four-week cycle, sacrificing work, study, meetings or political action. No time is taken automatically. At each fourth-week settlement relatives remember whether care was given; one neglected cycle harms the family relationship, while two neglected cycles allow them to withdraw housing for at least twelve weeks. A positive family relationship is required to move in, and an invitation cooldown prevents instantly resetting consequences.
- The housing model has no additional RNG, no guaranteed happy outcome and no morality meter. The relatives' response is an explicit, explainable social consequence rather than an arbitrary punitive score.
- On the actual native Godot life screen's **Your life** tab, the player can inspect real obligations, choose lodging and settle rent debt. The 3D week's before/after decision dialog shows housing estimates, actual paid rent, debt changes, eviction, care already contributed, and imminent family obligations. It also records the relatives' independent response to a neglected commitment. A custom navigable home interior is **not** implemented here; the main native life screen is the present entry point.
- Save migration adds only the housing record to older lives and preserves old cash, original ledger, relationships, lifetime and random seed. Housing debt remains part of the saved life when tenancy ends.

## Source and acceptance
- `godot/scripts/household_housing.gd`: authoritative pure source-of-truth housing state, quotes, actions and idempotent weekly settlement.
- `godot/scripts/life_state.gd`: canonical new-game record, old-save migration, week and menu action accessors.
- `godot/scripts/main.gd`: user-visible Home decisions and obligations.
- `godot/scripts/week_reckoning.gd` and `godot/scripts/week_reckoning_panel.gd`: read-only pre-commit estimates and saved actual settlement receipts.
- `tests/native_stage38_housing.gd`: native acceptance written for no-mutating quote, true upfront cash/time, duplicate-settlement idempotence, uninsured rent arrears/eviction, real debt discharge, family relief and player-chosen caregiving, repeated neglect/relative withdrawal, invitation cooldown and legacy save migration. **Writing this file does NOT mean Godot has run.**
- Manual-only native smoke workflow, cheaper desktop export smoke and local no-Actions Godot bootstrap now include this acceptance; no automatic CI trigger has been added.

### Cheapest validation route

```bash
python3 tools/zero_credit_preflight.py --staged
npm test
# On an x86_64 Linux machine with Bash/curl/unzip/sha256sum:
bash tools/bootstrap_godot_472_local.sh --stage38
# After a successful focused test:
bash tools/bootstrap_godot_472_local.sh --through38
```

Those commands do not consume GitHub Actions minutes. If the developer does not have a usable Linux machine, use the organization account's *manual* native `suite: market` workflow selectively, **only after reviewing the budget and testing the highest-risk source first**. All actual native Godot tests, Mesa rendered 3D QA, export packages and external full-life playtesting remain unfinished until executed.

## What remains within the *larger* Stage 38

This is one meaningful, shipped-in-source part of the Stage 38 economy: the true 3D home space, individual named family NPC viewpoints and relationships, institution/education/health entanglement, and richer livelihood/career choices are **still incomplete**. It does not represent commercial V1 readiness or Stage 38 acceptance.
