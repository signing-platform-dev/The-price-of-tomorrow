extends SceneTree
## Stage 27: original market cash book reconciles canonical ledger, without changing RNG, time or money.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(reason: String) -> void:
	push_error("STAGE37 FAIL: " + reason)
	quit(1)

func _verify() -> void:
	var state := LifeState.new()
	state.new_game("Stage37 Cash Book","working")
	state.travel("market")
	var before: String = JSON.stringify(state.s)
	var empty: Dictionary = StallEconomy.market_books(state)
	if JSON.stringify(state.s) != before or int(empty["market_cash_movement"]) != 0 or not bool(empty["cash_not_profit"]):
		_fail("Opening market books spent money, modified RNG or invented a profit.")
		return
	if state.street_availability("buy_basic") != "":
		_fail("Market test cannot purchase actual stock.")
		return
	var first := state.street_action("buy_basic")
	if not first.contains("Eight goods bundles"):
		_fail("Market test failed to buy actual stock.")
		return
	var lease := state.stall_action("lease")
	if not lease.contains("registered"):
		_fail("Market test failed to lease paid physical stall.")
		return
	var sale := state.stall_action("sell_stall")
	if not sale.contains("Sold"):
		_fail("Market test failed to make actual demand-dependent sale.")
		return
	var snapshot: String = JSON.stringify(state.s)
	var ledger: Array = state.s["finance"]["ledger"]
	var manual: Dictionary = {"sales":0,"purchases":0,"registration":0,"rent":0,"cooperative":0}
	for line in ledger:
		match str(line.get("text","")):
			"Stall receipts":
				manual["sales"] += int(line["amount"])
			"Street: buy_basic","Street: buy_quality":
				manual["purchases"] += int(line["amount"])
			"Market stall registration":
				manual["registration"] += int(line["amount"])
			"First market stall rent","Market stall rent and arrears","Market stall arrears settled":
				manual["rent"] += int(line["amount"])
			"Street: join_coop":
				manual["cooperative"] += int(line["amount"])
	var books: Dictionary = StallEconomy.market_books(state)
	var cash_flow: int = 0
	for kind in manual:
		if int(books["totals"][kind]) != int(manual[kind]):
			_fail("A recorded market debit or credit was invented or excluded: " + kind)
			return
		cash_flow += int(manual[kind])
	if int(books["market_cash_movement"]) != cash_flow or int(books["owned_basic"])+int(books["owned_quality"]) != int(state.s["street"]["inventory"]["basic"])+int(state.s["street"]["inventory"]["quality"]):
		_fail("Market statement cash movement or actual held goods do not reconcile.")
		return
	if JSON.stringify(state.s) != snapshot:
		_fail("A read-only cash report changed saved time, money, stock or random seed.")
		return
	var panel := StallLedgerPanel.new()
	root.add_child(panel)
	panel.construct()
	panel.set_meta("canonical_life",state)
	panel.show_dashboard(state)
	var all_text := ""
	for child in panel.ledger.get_children():
		all_text += str(child.text) + "\n"
	if not all_text.contains("MARKET CASH BOOK") or not all_text.contains("NOT profit") or not all_text.to_lower().contains("unpaid rent") or not all_text.contains("Stall receipts"):
		_fail("The actual 3D stall desk lacks financial warnings or audited cash rows.")
		return
	if JSON.stringify(state.s) != snapshot:
		_fail("Rendering cash book changed canonical state.")
		return
	var legacy := LifeState.new()
	legacy.s = state.s.duplicate(true)
	legacy.s["street"]["market_stall"].erase("display_priority")
	legacy._migrate_street()
	var migrated_snapshot := JSON.stringify(legacy.s)
	var migrated_book: Dictionary = StallEconomy.market_books(legacy)
	var same_manual: bool = true
	for kind in manual:
		if int(migrated_book["totals"].get(kind,1)) != int(manual[kind]):
			same_manual = false
	if not same_manual or JSON.stringify(legacy.s) != migrated_snapshot:
		_fail("Older lives cannot read their canonical market ledger safely.")
		return
	# The canonical ledger is capped, therefore a time window must never
	# falsely present itself as a complete lifetime profit-and-loss statement.
	var capped := LifeState.new()
	capped.s = state.s.duplicate(true)
	for n in range(80):
		capped.s["finance"]["ledger"].append({"week":capped.s["week"]-10,"text":"Stall receipts","amount":900})
	if not bool(StallEconomy.market_books(capped)["ledger_capped"]):
		_fail("The report concealed a bounded history.")
		return
	# Forward orders arrive from the Stage 28 branch. The cash book must
	# recognise only real supplier ledger outflow, separately from an unpaid
	# balance. The exposure is not fictitious revenue or booked expenditure.
	var contract_life := LifeState.new()
	contract_life.s = state.s.duplicate(true)
	contract_life.s["street"]["supplier_commitment"] = {
		"pending":{"id":1,"quality":"quality","balance":186,"due_week":int(state.s["week"])+2,
			"deposit":62},"history":[]}
	contract_life.s["finance"]["ledger"].push_front({"week":int(state.s["week"]),
		"text":"Forward quality stock deposit","amount":-62})
	var contract_snapshot: String = JSON.stringify(contract_life.s)
	var supplier_books: Dictionary = StallEconomy.market_books(contract_life)
	if int(supplier_books["totals"].get("supplier",0)) != -62 or \
			int(supplier_books.get("unpaid_supplier_balance",-1)) != 186 or \
			not bool(supplier_books.get("supplier_contract_pending",false)) or \
			int(supplier_books["market_cash_movement"]) != cash_flow-62 or \
			JSON.stringify(contract_life.s) != contract_snapshot:
		_fail("Future supplier obligations were incorrectly counted as paid cash, or mutated the life.")
		return
	contract_life.s["finance"]["ledger"].push_front({"week":int(state.s["week"]),
		"text":"Forward supplier extension fee","amount":-15})
	var extended_books: Dictionary = StallEconomy.market_books(contract_life)
	if int(extended_books["totals"]["supplier"]) != -77 or \
			int(extended_books["unpaid_supplier_balance"]) != 186 or \
			int(extended_books["market_cash_movement"]) != cash_flow-77:
		_fail("Actual paid supplier amendment was omitted or confused with the future balance.")
		return
	contract_life.s["finance"]["ledger"].push_front({"week":int(state.s["week"]),
		"text":"Forward quality stock balance","amount":-186})
	contract_life.s["street"]["supplier_commitment"]["pending"] = {}
	var delivered_books: Dictionary = StallEconomy.market_books(contract_life)
	if int(delivered_books["totals"]["supplier"]) != -263 or \
			bool(delivered_books["supplier_contract_pending"]) or \
			int(delivered_books["market_cash_movement"]) != cash_flow-263:
		_fail("Final supplier balance not reconciled to actual paid ledger entries.")
		return
	# Stages 32–33 employer wages become real source ledger entries,
	# never an assumed business cash expense before they are actually paid.
	var workforce_life := LifeState.new()
	workforce_life.s = contract_life.s.duplicate(true)
	workforce_life.s["street"]["stall_workforce"] = {"active":false,
		"arrears":125,"name":"Esi Agyeman"}
	var before_wages: String = JSON.stringify(workforce_life.s)
	var unpaid_books: Dictionary = StallEconomy.market_books(workforce_life)
	if int(unpaid_books["unpaid_worker_wages"]) != 125 or \
			int(unpaid_books["totals"]["payroll"]) != 0 or \
			JSON.stringify(workforce_life.s) != before_wages:
		_fail("Worker wage debt incorrectly classified as actual cash payroll.")
		return
	for line in [
		{"week":int(state.s["week"]),"text":"Stall worker payroll and arrears","amount":-65},
		{"week":int(state.s["week"]),"text":"Unpaid stall worker wages settled","amount":-125},
		{"week":int(state.s["week"]),"text":"Stall assistant separation payment","amount":-33}
	]:
		workforce_life.s["finance"]["ledger"].push_front(line)
	workforce_life.s["street"]["stall_workforce"]["arrears"] = 0
	var paid_books: Dictionary = StallEconomy.market_books(workforce_life)
	if int(paid_books["totals"]["payroll"]) != -223 or \
			int(paid_books["unpaid_worker_wages"]) != 0 or \
			int(paid_books["market_cash_movement"]) != cash_flow-263-223:
		_fail("Actual paid worker payroll, wage settlement or separation was excluded or duplicated.")
		return
	# Stage 35: real post-sale refunds are a separate signed CASH outflow.
	# They must never rewrite the original gross sales receipt.
	var refund_life := LifeState.new()
	refund_life.s = state.s.duplicate(true)
	refund_life.s["finance"]["ledger"].push_front({
		"week":int(state.s["week"]),"text":"Documented customer refund","amount":-27})
	var refund_before: String = JSON.stringify(refund_life.s)
	var refund_book: Dictionary = StallEconomy.market_books(refund_life)
	if int(refund_book["totals"].get("customer_refunds",0)) != -27 or \
			int(refund_book["totals"]["sales"]) != int(manual["sales"]) or \
			int(refund_book["market_cash_movement"]) != cash_flow-27 or \
			JSON.stringify(refund_life.s) != refund_before:
		_fail("Actual documented refund missing, counted twice, rewrote paid sales or mutated the life.")
		return
	panel.free()
	print("STAGE37 PASS: real sales/costs cash book, unpaid liabilities, held stock,")
	print("bounded ledger disclaimer, canonical state & RNG untouched, live 3D UI.")
	quit(0)
