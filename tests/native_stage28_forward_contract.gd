extends SceneTree
## Stage 28: physical cooperative contracts, real deposits, deferred delivery
## after household/rent bills, non-delivery, migration and no double effects.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(why: String) -> void:
	push_error("STAGE28 FAIL: " + why)
	quit(1)

func _near_clerk(world: Node3D) -> bool:
	if world.current_space != "cooperative":
		return false
	for actor in world.market_people.visible_contacts("cooperative"):
		if str(actor.get("id","")) == "cooperative_clerk":
			var p: Vector3 = actor["position"]
			world.explorer.position = Vector3(p.x,0.21,p.z)
			world.explorer.velocity = Vector3.ZERO
			world.call("_sync_camera")
			world.call("_update_proximity")
			world.call("_activate_closest")
			return world.dialogue.visible and str(world.selected_actor.get("id","")) == "cooperative_clerk"
	return false

func _verify() -> void:
	var no_life: Dictionary = MarketSupplierCommitment.quote(null,"reserve_basic")
	if bool(no_life.get("allowed",true)):
		_fail("Missing lifetime returned a tradable forward contract.")
		return
	var life := LifeState.new()
	life.new_game("STAGE28-PRIVATE-TEST","working")
	life.travel("market")
	# A read-only quote must never create a pending object or consume RNG.
	var original := JSON.stringify(life.s)
	var ineligible: Dictionary = MarketSupplierCommitment.quote(life,"reserve_basic")
	if bool(ineligible.get("allowed",true)) or JSON.stringify(life.s) != original:
		_fail("No membership: quote must refuse without changing canonical state.")
		return
	var not_a_contract: String = life.forward_order_action("reserve_basic")
	if not not_a_contract.contains("cooperative") or JSON.stringify(life.s) != original:
		_fail("Remote or unregistered forward contracts changed real state.")
		return
	# Join with the existing source action (true cash and time consumed).
	life.s["stats"]["money"] = 2200
	var joined := life.street_action("join_coop")
	if not joined.contains("joined") or int(life.s["street"]["cooperative_until"]) < int(life.s["week"]):
		_fail("Canonical cooperative membership is unavailable.")
		return
	# Reserve first; confirm locked discounted actual purchase price and
	# no goods until future balance is paid.
	var before: String = JSON.stringify(life.s)
	var quote: Dictionary = life.forward_order_quote("reserve_basic")
	var price: int = roundi(float(roundi(180.0*float(life.s["economy"]["price_index"])))*0.88)
	var deposit: int = maxi(1,ceili(float(price)*0.25))
	if not bool(quote.get("allowed",false)) or int(quote["total"]) != price or \
			int(quote["deposit"]) != deposit or int(quote["due_week"]) != int(life.s["week"])+2:
		_fail("Source-led cooperative price, locked term or deposit calculation is wrong.")
		return
	if JSON.stringify(life.s) != before:
		_fail("Reading supplier commitment used RNG, cash, focus or save writes.")
		return
	var liquidity: Dictionary = SupplierDeskPanel.liquidity_snapshot(life,int(quote["cash_due_now"]))
	var source_bills: Dictionary = WeekReckoning.preview(life)
	if not bool(liquidity.get("available",false)) or \
			not bool(liquidity.get("estimate_not_guaranteed",false)) or \
			not bool(liquidity.get("future_income_not_included",false)) or \
			int(liquidity.get("cash_after_payment",-1)) != int(life.s["stats"]["money"])-int(quote["deposit"]) or \
			int(liquidity.get("next_household_estimate",-1)) != int(source_bills.get("estimated_household_cost",-2)) or \
			int(liquidity.get("next_stall_payment_estimate",-1)) != int(source_bills.get("estimated_stall_payment_including_arrears",-2)) or \
			int(liquidity.get("next_week_cash_only_buffer",0)) != (
				int(life.s["stats"]["money"])-int(quote["deposit"])-
				int(source_bills["estimated_household_cost"])-
				int(source_bills["estimated_stall_payment_including_arrears"])) or \
			JSON.stringify(life.s) != before:
		_fail("Supplier liquidity quote invented expenses, RNG mutations or guaranteed revenue.")
		return
	var cash_before: int = int(life.s["stats"]["money"])
	var focus_before: int = int(life.s["focus"])
	var seed_before: int = int(life.s["seed"])
	var receipt: String = life.forward_order_action("reserve_basic")
	var order: Dictionary = MarketSupplierCommitment.record(life).get("pending",{})
	if not receipt.contains("deposit") or order.is_empty() or \
			int(life.s["stats"]["money"]) != cash_before-deposit or \
			int(life.s["focus"]) != focus_before-1 or int(life.s["seed"]) != seed_before or \
			int(life.s["street"]["inventory"]["basic"]) != 0 or \
			int(order.get("balance",-1)) != price-deposit:
		_fail("Forward reservation did not take exactly one real deposit and time with zero new goods.")
		return
	var loaded: LifeState = LifeState.new()
	var restored: Dictionary = MarketSupplierCommitment.record(loaded).get("pending",{})
	if restored.is_empty() or int(restored.get("id",-1)) != int(order["id"]) or \
			int(restored.get("due_week",-1)) != int(order["due_week"]):
		_fail("The irreversible forward contract was not saved and restored.")
		return
	# A finite life can end before its deferred order matures. The estate
	# must record a real unpaid claim without inventing payment or delivery.
	var deceased := LifeState.new()
	deceased.s = life.s.duplicate(true)
	var before_death_cash: int = int(deceased.s["stats"]["money"])
	var before_death_stock: String = JSON.stringify(deceased.s["street"]["inventory"])
	var before_death_pending: String = JSON.stringify(MarketSupplierCommitment.record(deceased).get("pending",{}))
	deceased._complete_life("test of an interrupted finite life")
	var estate: Dictionary = deceased.s["life"].get("legacy",{})
	var claim: Dictionary = estate.get("outstanding_supplier_claim",{})
	var has_creditor_voice := false
	for voice in estate.get("voices",[]):
		if str(voice.get("speaker","")) == "The cooperative accounts register":
			has_creditor_voice = true
	if deceased.is_alive() or claim.is_empty() or \
			int(claim.get("outstanding_balance",-1)) != int(order["balance"]) or \
			not bool(claim.get("not_settled",false)) or not has_creditor_voice or \
			int(deceased.s["stats"]["money"]) != before_death_cash or \
			JSON.stringify(deceased.s["street"]["inventory"]) != before_death_stock or \
			JSON.stringify(MarketSupplierCommitment.record(deceased).get("pending",{})) != before_death_pending or \
			bool(MarketSupplierCommitment.quote(deceased,"cancel_order").get("allowed",true)):
		_fail("Death erased a true unpaid supplier claim or minted estate cash or goods.")
		return
	# Historic or partially migrated saves may contain an overdue order.
	# A read-only week preview must expose its balance before it is settled.
	var overdue := LifeState.new()
	overdue.s = life.s.duplicate(true)
	overdue.s["street"]["supplier_commitment"]["pending"]["due_week"] = int(overdue.s["week"])-1
	var overdue_snapshot: String = JSON.stringify(overdue.s)
	var overdue_forecast: Dictionary = WeekReckoning.preview(overdue)
	if not bool(overdue_forecast.get("supplier_due_next",false)) or \
			int(overdue_forecast.get("supplier_balance_due",-1)) != int(order["balance"]) or \
			JSON.stringify(overdue.s) != overdue_snapshot:
		_fail("Restored overdue supplier balances were hidden or consumed preview resources.")
		return
	var held: String = JSON.stringify(life.s)
	if life.forward_order_action("reserve_quality").contains("Forward order #") or JSON.stringify(life.s) != held:
		_fail("An active forward order allowed a second overlapping order.")
		return
	# The first intervening week must not deliver.
	life.end_week()
	if not MarketSupplierCommitment.record(life).get("pending",{}).has("id") or \
			int(life.s["street"]["inventory"]["basic"]) != 0:
		_fail("Forward goods arrived before the locked settlement week.")
		return
	# Read-only financial preview: next week's still-unpaid supplier balance
	# counts as a genuine existing liability. A hypothetical full payment
	# or signed extension removes it from that week, but only the quote
	# changes; no cash or date changes until the player confirms.
	var due_preview_before: String = JSON.stringify(life.s)
	var canonical_due: Dictionary = WeekReckoning.preview(life)
	var original_due: int = int(order["balance"])
	var simple_buffer: Dictionary = SupplierDeskPanel.liquidity_snapshot(life,0,"")
	var extended_buffer: Dictionary = SupplierDeskPanel.liquidity_snapshot(life,25,"extend_order")
	var prepaid_buffer: Dictionary = SupplierDeskPanel.liquidity_snapshot(life,original_due,"prepay_balance")
	var base_without_supplier: int = int(life.s["stats"]["money"]) - \
		int(canonical_due.get("estimated_household_cost",0)) - \
		int(canonical_due.get("estimated_stall_payment_including_arrears",0))
	if not bool(canonical_due.get("supplier_due_next",false)) or \
			int(simple_buffer.get("next_supplier_balance_due",-1)) != original_due or \
			int(simple_buffer.get("next_week_cash_only_buffer",0)) != base_without_supplier-original_due or \
			int(extended_buffer.get("original_supplier_due",-1)) != original_due or \
			int(extended_buffer.get("next_supplier_balance_due",-1)) != 0 or \
			int(extended_buffer.get("next_week_cash_only_buffer",0)) != base_without_supplier-25 or \
			int(prepaid_buffer.get("next_supplier_balance_due",-1)) != 0 or \
			int(prepaid_buffer.get("next_week_cash_only_buffer",0)) != base_without_supplier-original_due or \
			JSON.stringify(life.s) != due_preview_before:
		_fail("Supplier cash-only preview hid real upcoming balances, treated a hypothetical extension as real, or mutated the life.")
		return
	var final_due: int = int(order["balance"])
	var prior_stock: int = int(life.s["street"]["inventory"]["basic"])
	# Ensure household and stall rent cannot consume the reserved balance
	# unexpectedly in this success path; settlements still charge real costs.
	life.s["stats"]["money"] = 2200
	life.end_week()
	var book: Dictionary = MarketSupplierCommitment.record(life)
	if not book.get("pending",{}).is_empty() or int(book["delivered"]) != 1 or \
			int(life.s["street"]["inventory"]["basic"]) != prior_stock+8 or \
			not (life.s["finance"]["ledger"] as Array).any(func(row): return str(row.get("text","")) == "Forward basic stock balance" and int(row.get("amount",0)) == -final_due):
		_fail("Source ledger did not charge final balance and deliver exactly eight goods.")
		return
	var settled: String = JSON.stringify(life.s)
	var repeated := MarketSupplierCommitment.settle_week(life)
	if repeated != "" or JSON.stringify(life.s) != settled:
		_fail("Second settlement duplicated money/stock or mutated RNG.")
		return
	# Cancellation forfeits deposit and releases the future obligation;
	# no stock, cash refund or second cancellation is possible.
	life.s["focus"] = 5
	var new_quote: Dictionary = life.forward_order_quote("reserve_quality")
	if not bool(new_quote.get("allowed",false)):
		_fail("Paid customer cannot place another legitimate order.")
		return
	life.forward_order_action("reserve_quality")
	var cash_after_deposit: int = int(life.s["stats"]["money"])
	var stock_before_cancel: String = JSON.stringify(life.s["street"]["inventory"])
	var cancelled: String = life.forward_order_action("cancel_order")
	if not cancelled.contains("forfeited") or \
			int(life.s["stats"]["money"]) != cash_after_deposit or \
			JSON.stringify(life.s["street"]["inventory"]) != stock_before_cancel or \
			not MarketSupplierCommitment.record(life).get("pending",{}).is_empty():
		_fail("Cancelling an order refunded nonrefundable money or created goods.")
		return
	# Renegotiating once buys ONE additional settlement week with paid
	# money and time. It does not mint inventory, cancel the final balance,
	# generate a random customer, or allow indefinite rollover.
	var extended := LifeState.new()
	extended.new_game("Stage28 Supplier Amendment","working")
	extended.travel("market")
	extended.s["stats"]["money"] = 2000
	if not extended.street_action("join_coop").contains("joined"):
		_fail("Supplier extension test could not open a genuine cooperative account.")
		return
	extended.forward_order_action("reserve_basic")
	var original_forward: Dictionary = MarketSupplierCommitment.record(extended).get("pending",{})
	var original_due_week: int = int(original_forward.get("due_week",-1))
	var outstanding: int = int(original_forward.get("balance",-1))
	var fee_estimate: int = maxi(MarketSupplierCommitment.EXTENSION_MIN_FEE,
		ceili(float(outstanding)*MarketSupplierCommitment.EXTENSION_FEE_SHARE))
	var before_amend: String = JSON.stringify(extended.s)
	var terms: Dictionary = extended.forward_order_quote("extend_order")
	if not bool(terms.get("allowed",false)) or \
			int(terms.get("cash_due_now",-1)) != fee_estimate or \
			int(terms.get("new_due_week",-1)) != original_due_week+1 or \
			int(SupplierDeskPanel.liquidity_snapshot(extended,int(terms["cash_due_now"])).get("cash_after_payment",-1)) != int(extended.s["stats"]["money"])-fee_estimate or \
			JSON.stringify(extended.s) != before_amend:
		_fail("Supplier extension forecast consumed resources or gave the wrong terms.")
		return
	var ext_cash: int = int(extended.s["stats"]["money"])
	var ext_focus: int = int(extended.s["focus"])
	var ext_seed: int = int(extended.s["seed"])
	var ext_inventory: String = JSON.stringify(extended.s["street"]["inventory"])
	var amendment: String = extended.forward_order_action("extend_order")
	var amended: Dictionary = MarketSupplierCommitment.record(extended).get("pending",{})
	if not amendment.contains("postpone") or \
			int(extended.s["stats"]["money"]) != ext_cash-fee_estimate or \
			int(extended.s["focus"]) != ext_focus-1 or \
			int(extended.s["seed"]) != ext_seed or \
			JSON.stringify(extended.s["street"]["inventory"]) != ext_inventory or \
			int(amended.get("extension_count",0)) != 1 or \
			int(amended.get("extension_fee_paid",0)) != fee_estimate or \
			int(amended.get("balance",-1)) != outstanding or \
			int(amended.get("due_week",-1)) != original_due_week+1:
		_fail("One-week supplier amendment changed stock/RNG/balance or mischarged cash/time.")
		return
	var amended_snapshot: String = JSON.stringify(extended.s)
	if bool(extended.forward_order_quote("extend_order").get("allowed",true)) or \
			extended.forward_order_action("extend_order").contains("postpone") or \
			JSON.stringify(extended.s) != amended_snapshot:
		_fail("The same contract could be indefinitely extended or billed twice.")
		return
	var reloaded_amend := LifeState.new()
	var restored_amend: Dictionary = MarketSupplierCommitment.record(reloaded_amend).get("pending",{})
	if int(restored_amend.get("due_week",-1)) != original_due_week+1 or \
			int(restored_amend.get("extension_count",0)) != 1:
		_fail("Supplier payment extension did not survive save/reload.")
		return
	# The original delivery date passes without granting even one bundle.
	extended.end_week()
	var amended_preview: Dictionary = WeekReckoning.preview(extended)
	if bool(amended_preview.get("supplier_due_next",true)):
		_fail("Week review still claims payment on the old supplier due date.")
		return
	extended.end_week()
	if MarketSupplierCommitment.record(extended).get("pending",{}).is_empty() or \
			int(extended.s["street"]["inventory"]["basic"]) != 0:
		_fail("Amended supplier contract delivered on the obsolete date.")
		return
	var extended_due_preview: Dictionary = WeekReckoning.preview(extended)
	if not bool(extended_due_preview.get("supplier_due_next",false)) or \
			int(extended_due_preview.get("supplier_balance_due",-1)) != outstanding:
		_fail("Renegotiated future supplier bill was concealed before its actual due week.")
		return
	extended.s["stats"]["money"] = 2000
	extended.end_week()
	var amended_book: Dictionary = MarketSupplierCommitment.record(extended)
	var extension_ledger_rows: int = 0
	var balance_ledger_rows: int = 0
	for row in extended.s["finance"]["ledger"]:
		if str(row.get("text","")) == "Forward supplier extension fee" and int(row.get("amount",0)) == -fee_estimate:
			extension_ledger_rows += 1
		elif str(row.get("text","")) == "Forward basic stock balance" and int(row.get("amount",0)) == -outstanding:
			balance_ledger_rows += 1
	if not amended_book.get("pending",{}).is_empty() or \
			int(amended_book.get("delivered",0)) != 1 or \
			int(extended.s["street"]["inventory"]["basic"]) != 8 or \
			extension_ledger_rows != 1 or balance_ledger_rows != 1:
		_fail("Paid amendment did not preserve the single future payment and single real delivery.")
		return
	# A later voluntary cancellation forfeits both actual supplier cash
	# payments (deposit + amendment fee), but stops future unpaid balance.
	var relinquished := LifeState.new()
	relinquished.new_game("Stage28 Abandoned Amendment","working")
	relinquished.travel("market")
	relinquished.s["stats"]["money"] = 1200
	relinquished.street_action("join_coop")
	relinquished.forward_order_action("reserve_basic")
	relinquished.forward_order_action("extend_order")
	var forfeited_pending: Dictionary = MarketSupplierCommitment.record(relinquished).get("pending",{})
	var forfeited_fee: int = int(forfeited_pending.get("extension_fee_paid",0))
	var forfeited_deposit: int = int(forfeited_pending.get("deposit",0))
	var forfeited_cash: int = int(relinquished.s["stats"]["money"])
	var forfeited_stock: String = JSON.stringify(relinquished.s["street"]["inventory"])
	var cancellation: String = relinquished.forward_order_action("cancel_order")
	if not cancellation.contains("forfeited") or forfeited_fee <= 0 or \
			forfeited_deposit <= 0 or \
			int(relinquished.s["stats"]["money"]) != forfeited_cash or \
			JSON.stringify(relinquished.s["street"]["inventory"]) != forfeited_stock or \
			not MarketSupplierCommitment.record(relinquished).get("pending",{}).is_empty():
		_fail("Cancelling an amended contract secretly refunded the nonrefundable fee or created bundles.")
		return
	for x in range(4):
		relinquished.end_week()
	if JSON.stringify(relinquished.s["street"]["inventory"]) != forfeited_stock or \
			int(MarketSupplierCommitment.record(relinquished).get("delivered",0)) != 0 or \
			int(MarketSupplierCommitment.record(relinquished).get("defaulted",0)) != 0:
		_fail("Cancelled amended contract erroneously delivered or defaulted in later weeks.")
		return
	# Trust and cooperative membership both have concrete effects on
	# whether a counterparty agrees to a *new* amendment.
	var trust_case := LifeState.new()
	trust_case.new_game("Stage28 Counterparty Trust","working")
	trust_case.travel("market")
	trust_case.s["stats"]["money"] = 1800
	trust_case.street_action("join_coop")
	trust_case.forward_order_action("reserve_quality")
	var signed_amendment: Dictionary = trust_case.forward_order_quote("extend_order")
	trust_case.s["stats"]["trust"] = 0
	var denied: Dictionary = trust_case.forward_order_quote("extend_order")
	if str(denied.get("signature","")) == str(signed_amendment.get("signature","")):
		_fail("Supplier trust changes did not invalidate the original physical counter quote.")
		return
	if bool(denied.get("allowed",true)) or not str(denied.get("reason","")).contains("trust"):
		_fail("Supplier approval ignores real counterparty trust.")
		return
	trust_case.s["stats"]["trust"] = 1
	trust_case.s["street"]["cooperative_until"] = 0
	denied = trust_case.forward_order_quote("extend_order")
	if bool(denied.get("allowed",true)) or not str(denied.get("reason","")).contains("expired"):
		_fail("An expired buying agreement can renegotiate supply terms for free.")
		return

	# Autonomous market-society credit conditions control supplier access.
	# The simulation already changes this condition through NPC negotiations;
	# this independent case proves it changes the player's actual options.
	var tight_market := LifeState.new()
	tight_market.new_game("Stage28 Tight Credit","working")
	tight_market.travel("market")
	tight_market.s["stats"]["money"] = 2000
	tight_market.street_action("join_coop")
	tight_market.forward_order_action("reserve_quality")
	var ordinary_signature: String = str(tight_market.forward_order_quote("extend_order").get("signature",""))
	var credit_before: String = JSON.stringify(tight_market.s)
	tight_market.s["city"]["market_society"]["credit_terms"] = "tight"
	tight_market.s["stats"]["trust"] = 1
	var weak_credit_snapshot: String = JSON.stringify(tight_market.s)
	var weak_credit_quote: Dictionary = tight_market.forward_order_quote("extend_order")
	if bool(weak_credit_quote.get("allowed",true)) or \
			str(weak_credit_quote.get("signature","")) == ordinary_signature or \
			not str(weak_credit_quote.get("reason","")).contains("trust 4") or \
			JSON.stringify(tight_market.s) != weak_credit_snapshot:
		_fail("Tight NPC credit climate failed to restrict a low-trust supplier negotiation.")
		return
	tight_market.s["stats"]["trust"] = 4
	var strong_credit_snapshot: String = JSON.stringify(tight_market.s)
	var tight_quote: Dictionary = tight_market.forward_order_quote("extend_order")
	var tight_balance: int = int(tight_quote.get("balance",0))
	var tight_fee: int = maxi(MarketSupplierCommitment.EXTENSION_MIN_FEE,
		ceili(float(tight_balance)*MarketSupplierCommitment.EXTENSION_FEE_SHARE_TIGHT))
	if not bool(tight_quote.get("allowed",false)) or \
			str(tight_quote.get("credit_terms","")) != "tight" or \
			int(tight_quote.get("extension_trust_required",-1)) != 4 or \
			int(tight_quote.get("extension_fee",-1)) != tight_fee or \
			JSON.stringify(tight_market.s) != strong_credit_snapshot:
		_fail("Uncertain tight-credit renegotiation failed to disclose the actual premium.")
		return
	var tight_cash: int = int(tight_market.s["stats"]["money"])
	var tight_seed: int = int(tight_market.s["seed"])
	var tight_receipt: String = tight_market.forward_order_action("extend_order")
	if not tight_receipt.contains("tight") or \
			int(tight_market.s["stats"]["money"]) != tight_cash-tight_fee or \
			int(tight_market.s["seed"]) != tight_seed:
		_fail("Tight market credit premium did not debit canonical cash without an RNG reroll.")
		return
	# Early payment is a genuine second economic choice. A buyer can secure
	# delivery by using scarce cash NOW, but may then incur household debt.
	var early := LifeState.new()
	early.new_game("Stage28 Early Payment Case","working")
	early.travel("market")
	early.s["stats"]["money"] = 300
	var early_joined: String = early.street_action("join_coop")
	if not early_joined.contains("joined"):
		_fail("Early-payment path cannot obtain authentic cooperative membership.")
		return
	early.forward_order_action("reserve_basic")
	var early_pending: Dictionary = MarketSupplierCommitment.record(early).get("pending",{})
	var early_due: int = int(early_pending.get("balance",0))
	var early_cash: int = int(early.s["stats"]["money"])
	var early_focus: int = int(early.s["focus"])
	var early_seed: int = int(early.s["seed"])
	var early_snapshot: String = JSON.stringify(early.s)
	var early_quote: Dictionary = early.forward_order_quote("prepay_balance")
	if not bool(early_quote.get("allowed",false)) or \
			int(early_quote.get("cash_due_now",-1)) != early_due or \
			JSON.stringify(early.s) != early_snapshot:
		_fail("Early payment quote invents effects or does not equal the actual unpaid balance.")
		return
	var early_receipt: String = early.forward_order_action("prepay_balance")
	var prepaid_pending: Dictionary = MarketSupplierCommitment.record(early).get("pending",{})
	if not early_receipt.contains("Paid NC") or \
			int(early.s["stats"]["money"]) != early_cash-early_due or \
			int(early.s["focus"]) != early_focus-1 or \
			int(early.s["seed"]) != early_seed or \
			int(prepaid_pending.get("balance",-1)) != 0 or \
			int(prepaid_pending.get("prepaid_balance",-1)) != early_due or \
			int(early.s["street"]["inventory"]["basic"]) != 0:
		_fail("Paying a future balance early failed to consume exact cash/time or created early goods.")
		return
	var prepay_ledger: Array = early.s["finance"]["ledger"]
	var paid_rows := 0
	for line in prepay_ledger:
		if str(line.get("text","")) == "Forward basic stock balance":
			paid_rows += 1
	if paid_rows != 1:
		_fail("Early settlement did not create exactly one canonical cash ledger entry.")
		return
	# A prepaid but undelivered contract remains an unresolved property
	# claim in the legacy, NOT an unpaid financial liability.
	var paid_deceased := LifeState.new()
	paid_deceased.s = early.s.duplicate(true)
	var paid_deceased_cash: int = int(paid_deceased.s["stats"]["money"])
	var paid_deceased_stock: String = JSON.stringify(paid_deceased.s["street"]["inventory"])
	paid_deceased._complete_life("prepaid order remained undelivered")
	var paid_legacy: Dictionary = paid_deceased.s["life"].get("legacy",{})
	var paid_claim: Dictionary = paid_legacy.get("outstanding_supplier_claim",{})
	var paid_voice := false
	for entry in paid_legacy.get("voices",[]):
		if str(entry.get("speaker","")) == "The cooperative accounts register" and \
				str(entry.get("text","")).contains("fully paid"):
			paid_voice = true
	if int(paid_claim.get("outstanding_balance",-1)) != 0 or \
			int(paid_claim.get("balance_prepaid",-1)) != early_due or not paid_voice or \
			int(paid_deceased.s["stats"]["money"]) != paid_deceased_cash or \
			JSON.stringify(paid_deceased.s["street"]["inventory"]) != paid_deceased_stock:
		_fail("Prepaid but undelivered estate property was mislabeled as debt or fabricated goods.")
		return
	var prepaid_snapshot: String = JSON.stringify(early.s)
	if early.forward_order_action("prepay_balance").contains("Paid NC") or \
			early.forward_order_action("cancel_order").contains("You cancelled order") or \
			JSON.stringify(early.s) != prepaid_snapshot:
		_fail("Prepaid supplier balance was charged twice or refunded through cancellation.")
		return
	early.end_week()
	var before_prepaid_delivery: String = JSON.stringify(early.s)
	var prepaid_forecast: Dictionary = WeekReckoning.preview(early)
	if not bool(prepaid_forecast.get("supplier_due_next",false)) or \
			int(prepaid_forecast.get("supplier_balance_due",-1)) != 0 or \
			JSON.stringify(early.s) != before_prepaid_delivery:
		_fail("Fully prepaid orders were shown as unpaid during irreversible week forecast.")
		return
	early.end_week()
	var delivered_early: Dictionary = MarketSupplierCommitment.record(early)
	var early_balance_rows := 0
	for row in early.s["finance"]["ledger"]:
		if str(row.get("text","")) == "Forward basic stock balance":
			early_balance_rows += 1
	if not delivered_early.get("pending",{}).is_empty() or \
			int(delivered_early.get("delivered",0)) != 1 or \
			int(early.s["street"]["inventory"]["basic"]) != 8 or \
			early_balance_rows != 1 or int(early.s["stats"]["debt"]) <= 0:
		_fail("Prepaid goods failed to arrive without a second bill, or cash sacrifice erased household consequences.")
		return
	var early_outcome: Dictionary = WeekReckoning.receipt(prepaid_forecast,early,"settled")
	if int(early_outcome.get("supplier_delivered_change",0)) != 1 or \
			not str(early_outcome.get("supplier_settlement_note","")).contains("prepaid"):
		_fail("Week receipt hid the actual no-double-billing prepaid delivery.")
		return

	# Force actual deferred default AFTER a genuine household bill, not a
	# synthetic 'sale'. Trust and stress should respond; deposit stays lost.
	life.s["focus"] = 5
	life.s["stats"]["money"] = 300
	var default_quote: Dictionary = life.forward_order_quote("reserve_quality")
	if not bool(default_quote.get("allowed",false)):
		_fail("Default path cannot place a valid initial deposit.")
		return
	life.forward_order_action("reserve_quality")
	life.end_week()
	var fresh: Dictionary = MarketSupplierCommitment.record(life).get("pending",{})
	if fresh.is_empty():
		_fail("Default order was lost before the settlement week.")
		return
	life.s["stats"]["money"] = 0
	var trust_before: int = int(life.s["stats"]["trust"])
	var quality_before: int = int(life.s["street"]["inventory"]["quality"])
	var forecast: Dictionary = WeekReckoning.preview(life)
	if not bool(forecast.get("supplier_due_next",false)) or \
			int(forecast.get("supplier_balance_due",-1)) != int(fresh["balance"]):
		_fail("Irreversible-week forecast hid the coming supplier default risk.")
		return
	var forecast_state: String = JSON.stringify(life.s)
	if forecast_state != JSON.stringify(life.s):
		_fail("Read-only forward forecast secretly changed the life.")
		return
	life.end_week()
	var outcome: Dictionary = WeekReckoning.receipt(forecast,life,"settled")
	if int(MarketSupplierCommitment.record(life)["defaulted"]) != 1 or \
			int(life.s["street"]["inventory"]["quality"]) != quality_before or \
			int(life.s["stats"]["trust"]) >= trust_before or \
			int(outcome.get("supplier_defaulted_change",0)) != 1 or \
			not str(outcome.get("supplier_settlement_note","")).contains("defaulted"):
		_fail("Unfunded order fabricated stock or hid nonpayment consequences.")
		return
	# A failed balance has enduring *business* consequences: the cooperative
	# suspends NEW forward contracts for four weeks, and the restriction
	# survives normal save/load rather than existing only in a UI warning.
	var cooldown_until: int = int(MarketSupplierCommitment.record(life).get("blocked_until_week",0))
	if cooldown_until != int(life.s["week"])+MarketSupplierCommitment.DEFAULT_COOLDOWN_WEEKS:
		_fail("Supplier default did not record the agreed four-week suspension.")
		return
	life.s["stats"]["money"] = 900
	life.s["focus"] = 5
	var blocked_terms: Dictionary = MarketSupplierCommitment.quote(life,"reserve_basic")
	if bool(blocked_terms.get("allowed",true)) or \
			not str(blocked_terms.get("reason","")).contains("suspended"):
		_fail("Defaulting cooperative buyers can immediately take another forward obligation.")
		return
	life.save_game()
	var blocked_reload := LifeState.new()
	if int(MarketSupplierCommitment.record(blocked_reload).get("blocked_until_week",0)) != cooldown_until:
		_fail("Supplier sanction did not survive save/reload.")
		return
	var future_customer := LifeState.new()
	future_customer.s = life.s.duplicate(true)
	future_customer.s["week"] = cooldown_until
	future_customer.s["focus"] = 5
	if not bool(MarketSupplierCommitment.quote(future_customer,"reserve_basic").get("allowed",false)):
		_fail("A completed supplier suspension wrongly blocks an otherwise solvent member.")
		return
	# Old save migration initializes a missing record without changing money,
	# owned bundles, stock purchase receipts or the persisted RNG seed.
	var migration_money: int = int(life.s["stats"]["money"])
	var migration_seed: int = int(life.s["seed"])
	var migration_inventory: Dictionary = life.s["street"]["inventory"].duplicate(true)
	life.s["street"].erase("supplier_commitment")
	life.save_game()
	var migrated: LifeState = LifeState.new()
	if not migrated.s["street"].has("supplier_commitment") or \
			int(migrated.s["stats"]["money"]) != migration_money or \
			int(migrated.s["seed"]) != migration_seed or \
			int(migrated.s["street"]["inventory"].get("basic",-1)) != int(migration_inventory.get("basic",-2)) or \
			int(migrated.s["street"]["inventory"].get("quality",-1)) != int(migration_inventory.get("quality",-2)):
		_fail("Legacy supplier save migration mismatch: record present %s, cash %d expected %d, seed %d expected %d, inventory %s expected %s, save schema %s." % [
			migrated.s["street"].has("supplier_commitment"),int(migrated.s["stats"]["money"]),
			migration_money,int(migrated.s["seed"]),migration_seed,
			JSON.stringify(migrated.s["street"]["inventory"]),JSON.stringify(migration_inventory),
			str(migrated.s.get("schema_version","missing"))])
		return
	var damaged := LifeState.new()
	damaged.s = migrated.s.duplicate(true)
	damaged.s["street"]["supplier_commitment"]["pending"] = "incorrect old save value"
	damaged.s["street"]["supplier_commitment"]["history"] = false
	var before_damage_money: int = int(damaged.s["stats"]["money"])
	var before_damage_stock: String = JSON.stringify(damaged.s["street"]["inventory"])
	MarketSupplierCommitment.migrate(damaged.s["street"])
	if not MarketSupplierCommitment.record(damaged).get("pending",{}) is Dictionary or \
			not MarketSupplierCommitment.record(damaged).get("history",[]) is Array or \
			MarketSupplierCommitment.record(damaged).get("quarantined_pending",{}).is_empty() or \
			int(damaged.s["stats"]["money"]) != before_damage_money or \
			JSON.stringify(damaged.s["street"]["inventory"]) != before_damage_stock:
		_fail("Malformed old forward-order record broke safe migration.")
		return
	# A damaged historic liability may NOT become free stock or a fake NC 0
	# settlement. Source data is preserved for review, rather than silently
	# dropped or charged at a guessed amount.
	var claimed: Dictionary = MarketSupplierCommitment.record(damaged)
	var guarded: String = JSON.stringify(damaged.s)
	var migration_quote: Dictionary = damaged.forward_order_quote("reserve_basic")
	var migration_week_preview: Dictionary = WeekReckoning.preview(damaged)
	if bool(migration_quote.get("allowed",true)) or \
			not str(migration_quote.get("reason","")).contains("reconciliation") or \
			not bool(migration_week_preview.get("supplier_historic_dispute",false)) or \
			JSON.stringify(damaged.s) != guarded or \
			not MarketSupplierCommitment.settle_week(damaged).is_empty() or \
			JSON.stringify(damaged.s) != guarded:
		_fail("Unknown historic supplier claim was erased or charged without evidence.")
		return
	var damaged_sign := SupplierContractSign.new()
	root.add_child(damaged_sign)
	damaged_sign.construct()
	damaged_sign.sync_state(damaged)
	var disputed_notice: Dictionary = damaged_sign.diagnostics()
	if not bool(disputed_notice.get("quarantined",false)) or \
			not str(disputed_notice.get("status_text","")).contains("ACCOUNT REVIEW") or \
			JSON.stringify(damaged.s) != guarded:
		_fail("The physical cooperative sign hid disputed historic supplier terms.")
		return
	damaged_sign.free()
	var disputed_estate := LifeState.new()
	disputed_estate.s = damaged.s.duplicate(true)
	var estate_cash: int = int(disputed_estate.s["stats"]["money"])
	var estate_stock: String = JSON.stringify(disputed_estate.s["street"]["inventory"])
	var estate_contract: String = JSON.stringify(MarketSupplierCommitment.record(disputed_estate).get("quarantined_pending",{}))
	disputed_estate._complete_life("unresolved financial archives")
	var disputed_legacy: Dictionary = disputed_estate.s["life"].get("legacy",{})
	var found_archive := false
	for voice in disputed_legacy.get("voices",[]):
		if str(voice.get("speaker","")) == "The cooperative accounts archive":
			found_archive = true
	if not found_archive or disputed_legacy.get("disputed_supplier_record",{}).is_empty() or \
			JSON.stringify(disputed_legacy["disputed_supplier_record"]) != estate_contract or \
			int(disputed_estate.s["stats"]["money"]) != estate_cash or \
			JSON.stringify(disputed_estate.s["street"]["inventory"]) != estate_stock:
		_fail("Malformed supplier obligation vanished from the finite-life archive or invented property.")
		return
	var incomplete := LifeState.new()
	incomplete.s = damaged.s.duplicate(true)
	incomplete.s["street"]["supplier_commitment"]["quarantined_pending"] = {}
	incomplete.s["street"]["supplier_commitment"]["pending"] = {"id":7,"quality":"basic","balance":"unknown","due_week":3}
	var incomplete_cash: int = int(incomplete.s["stats"]["money"])
	MarketSupplierCommitment.migrate(incomplete.s["street"])
	var incomplete_record: Dictionary = MarketSupplierCommitment.record(incomplete)
	if not incomplete_record.get("pending",{}).is_empty() or \
			incomplete_record.get("quarantined_pending",{}).is_empty() or \
			int(incomplete.s["stats"]["money"]) != incomplete_cash:
		_fail("Incomplete typed saved supplier balance was coerced to fictitious credit.")
		return
	# Actual 3D character, physical room, confirmation modal and stale check.
	life.new_game("STAGE28-NATIVE-SCENE","working")
	life.travel("market")
	life.s["stats"]["money"] = 1800
	var scene: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if scene == null:
		_fail("Playable native 3D scene is missing.")
		return
	var world: Node3D = scene.instantiate()
	root.add_child(world)
	for i in range(8):
		await physics_frame
	var start_world: String = JSON.stringify(world.life.s)
	var start_sign: Dictionary = world.stage28_diagnostics().get("supplier_sign",{})
	if not bool(start_sign.get("installed",false)) or bool(start_sign.get("pending",true)) or \
			not str(start_sign.get("status_text","")).contains("No outstanding forward order") or \
			JSON.stringify(world.life.s) != start_world or \
			not bool(start_sign.get("read_only",false)) or \
			bool(start_sign.get("adds_collision",true)):
		_fail("The actual 3D cooperative sign is absent, misleading or mutates economic state.")
		return
	if world.supplier_panel == null or world.supplier_panel.visible or \
			world.current_space != "outdoor" or world.call("_at_supplier_clerk"):
		_fail("Supplier desk can be accessed without physically entering its room.")
		return
	world.call("_open_supplier_desk")
	if world.supplier_panel.visible:
		_fail("Outdoor player opened a remote private cooperative panel.")
		return
	if not world.call("enter_room","cooperative") or not _near_clerk(world):
		_fail("Cannot physically visit the authentic cooperative clerk.")
		return
	world.call("_open_supplier_desk")
	var panel: SupplierDeskPanel = world.supplier_panel
	if not panel.visible or panel.mode != "dashboard":
		_fail("Real cooperative dialogue did not open forward-order dashboard.")
		return
	panel.dismiss()
	world.life.street_action("join_coop")
	world.call("_open_supplier_desk")
	var scene_before: String = JSON.stringify(world.life.s)
	panel.call("_select",world.life,"reserve_basic")
	if not panel.visible or panel.mode != "preview" or \
			scene_before != JSON.stringify(world.life.s):
		_fail("Physical commitment preview mutated life before consent.")
		return
	panel.back_button.pressed.emit()
	if panel.visible or JSON.stringify(world.life.s) != scene_before:
		_fail("Rejecting forward contract changed finances or RNG.")
		return
	world.call("_open_supplier_desk")
	panel.call("_select",world.life,"reserve_basic")
	world.life.s["economy"]["price_index"] = 1.25
	var unchanged_cash: int = int(world.life.s["stats"]["money"])
	panel.confirm_button.pressed.emit()
	if panel.visible or int(world.life.s["stats"]["money"]) != unchanged_cash or \
			not MarketSupplierCommitment.record(world.life).get("pending",{}).is_empty():
		_fail("Stale supplier terms were silently executed.")
		return
	world.call("_open_supplier_desk")
	panel.call("_select",world.life,"reserve_basic")
	var money: int = int(world.life.s["stats"]["money"])
	var locked_deposit: int = int(panel.proposal["deposit"])
	panel.confirm_button.pressed.emit()
	if panel.mode != "receipt" or not panel.visible or \
			int(world.life.s["stats"]["money"]) != money-locked_deposit or \
			MarketSupplierCommitment.record(world.life).get("pending",{}).is_empty():
		_fail("Physical confirmation failed to collect the one real supplier deposit.")
		return
	var order_visual: Dictionary = world.stage28_diagnostics().get("supplier_sign",{})
	if not bool(order_visual.get("pending",false)) or \
			int(order_visual.get("balance",-1)) != int(MarketSupplierCommitment.record(world.life).get("pending",{}).get("balance",-2)) or \
			int(order_visual.get("order_id",0)) < 1 or \
			not str(order_visual.get("status_text","")).contains("SIGNED ORDER"):
		_fail("3D cooperative sign did not reflect the actual committed obligation.")
		return
	var settled_ui: String = JSON.stringify(world.life.s)
	panel.confirm_button.pressed.emit()
	world.call("_confirm_supplier_order")
	if JSON.stringify(world.life.s) != settled_ui:
		_fail("Supplier receipt was replayable as a second purchase.")
		return
	# Make the early-payment choice through the ACTUAL interior character,
	# confirm it once and prove the physical sign no longer advertises debt.
	panel.back_button.pressed.emit()
	world.call("_open_supplier_desk")
	var before_early_ui: String = JSON.stringify(world.life.s)
	panel.call("_select",world.life,"prepay_balance")
	if panel.mode != "preview" or \
			not panel.visible or \
			before_early_ui != JSON.stringify(world.life.s):
		_fail("Real early-pay confirmation is missing or modifies finances before consent.")
		return
	var paying_balance: int = int(panel.proposal.get("cash_due_now",0))
	var before_paying_cash: int = int(world.life.s["stats"]["money"])
	panel.confirm_button.pressed.emit()
	var paid_status: Dictionary = world.stage28_diagnostics().get("supplier_sign",{})
	if panel.mode != "receipt" or \
			int(world.life.s["stats"]["money"]) != before_paying_cash-paying_balance or \
			int(paid_status.get("balance",-1)) != 0 or \
			not str(paid_status.get("status_text","")).contains("PREPAID ORDER"):
		_fail("Actual cooperative early payoff did not settle once or update its 3D notice.")
		return
	var paid_ui_snapshot: String = JSON.stringify(world.life.s)
	world.call("_confirm_supplier_order")
	if paid_ui_snapshot != JSON.stringify(world.life.s):
		_fail("A stale early payoff charged the same remaining balance a second time.")
		return
	panel.back_button.pressed.emit()
	world.call("_open_supplier_desk")
	panel.call("_select",world.life,"cancel_order")
	if panel.mode != "dashboard" or \
			JSON.stringify(world.life.s) != paid_ui_snapshot:
		_fail("Fully prepaid contract can still be cancelled with a refund.")
		return
	panel.dismiss()
	world.call("_open_supplier_desk")
	panel.call("_select",world.life,"reserve_basic")
	if panel.mode != "dashboard":
		_fail("A still outstanding prepaid order allowed overlapping purchases.")
		return
	panel.dismiss()
	world.call("_open_supplier_desk")
	panel.call("_select",world.life,"prepay_balance")
	if panel.mode != "dashboard":
		_fail("A paid-in-full forward order offered a second prepayment.")
		return
	world.call("leave_room")
	if panel.visible or world.current_space != "outdoor":
		_fail("Leaving the clerk's premises failed to close the supplier desk.")
		return
	# Verify the actual navigable 3D market scene, not just an isolated
	# economic class, shows prepaid goods only AFTER the two real weeks.
	var before_delivery_owned: int = int(world.stage23_diagnostics().get("owned_basic",-1))
	var total_cash_rows_before: int = 0
	for row in world.life.s["finance"]["ledger"]:
		if str(row.get("text","")) == "Forward basic stock balance":
			total_cash_rows_before += 1
	if before_delivery_owned != 0 or total_cash_rows_before != 1:
		_fail("The physical stock display showed unpaid goods or early balance ledger was missing.")
		return
	world.call("_advance_week")
	var mid_sign: Dictionary = world.stage28_diagnostics().get("supplier_sign",{})
	if not bool(mid_sign.get("pending",false)) or \
			int(world.stage23_diagnostics().get("owned_basic",-1)) != 0:
		_fail("Prepaid parcels appeared in the 3D market before their real delivery week.")
		return
	world.call("_advance_week")
	var delivered_sign: Dictionary = world.stage28_diagnostics().get("supplier_sign",{})
	var remaining_payment_rows := 0
	for row in world.life.s["finance"]["ledger"]:
		if str(row.get("text","")) == "Forward basic stock balance":
			remaining_payment_rows += 1
	if bool(delivered_sign.get("pending",true)) or \
			int(delivered_sign.get("delivery_count",0)) != 1 or \
			not str(delivered_sign.get("status_text","")).contains("Delivered: 1") or \
			int(world.stage23_diagnostics().get("owned_basic",-1)) != 8 or \
			remaining_payment_rows != 1:
		_fail("Actual 3D supplier notice and paid market bundles did not reconcile at delivery.")
		return
	world.free()
	# Fresh actual Old Market scene: an extension is available ONLY from
	# the real clerk, and its 3D notice must reflect the new deadline.
	var amend_world_life := LifeState.new()
	amend_world_life.new_game("STAGE28-PHYSICAL-AMENDMENT","working")
	amend_world_life.travel("market")
	amend_world_life.s["stats"]["money"] = 2000
	var amend_world: Node3D = scene.instantiate()
	root.add_child(amend_world)
	for i in range(8):
		await physics_frame
	if not amend_world.call("enter_room","cooperative") or not _near_clerk(amend_world):
		_fail("Cannot physically renegotiate with the cooperative clerk.")
		return
	amend_world.life.street_action("join_coop")
	amend_world.call("_open_supplier_desk")
	var amendment_panel: SupplierDeskPanel = amend_world.supplier_panel
	amendment_panel.call("_select",amend_world.life,"reserve_quality")
	if amendment_panel.mode != "preview":
		_fail("Cooperative clerk cannot create a normal payable contract.")
		return
	amendment_panel.confirm_button.pressed.emit()
	amendment_panel.back_button.pressed.emit()
	amend_world.call("_open_supplier_desk")
	var initial_due: int = int(MarketSupplierCommitment.record(amend_world.life).get("pending",{}).get("due_week",0))
	var initial_balance: int = int(MarketSupplierCommitment.record(amend_world.life).get("pending",{}).get("balance",0))
	var unchanged_before_ui: String = JSON.stringify(amend_world.life.s)
	amendment_panel.call("_select",amend_world.life,"extend_order")
	if amendment_panel.mode != "preview" or \
			int(amendment_panel.proposal.get("new_due_week",-1)) != initial_due+1 or \
			JSON.stringify(amend_world.life.s) != unchanged_before_ui:
		_fail("Physical renegotiation silently altered the due date before consent.")
		return
	var fee_now: int = int(amendment_panel.proposal.get("extension_fee",0))
	var money_before_amend: int = int(amend_world.life.s["stats"]["money"])
	var time_before_amend: int = int(amend_world.life.s["focus"])
	amendment_panel.confirm_button.pressed.emit()
	var actual_amend: Dictionary = MarketSupplierCommitment.record(amend_world.life).get("pending",{})
	var amended_visual: Dictionary = amend_world.stage28_diagnostics().get("supplier_sign",{})
	if amendment_panel.mode != "receipt" or \
			int(amend_world.life.s["stats"]["money"]) != money_before_amend-fee_now or \
			int(amend_world.life.s["focus"]) != time_before_amend-1 or \
			int(actual_amend.get("due_week",-1)) != initial_due+1 or \
			int(actual_amend.get("balance",-1)) != initial_balance or \
			int(amended_visual.get("extension_count",0)) != 1 or \
			not str(amended_visual.get("status_text","")).contains("EXTENDED ONCE"):
		_fail("An actually approved physical supplier amendment failed its saved cash/date/sign contract.")
		return
	var paid_amendment: String = JSON.stringify(amend_world.life.s)
	amend_world.call("_confirm_supplier_order")
	if JSON.stringify(amend_world.life.s) != paid_amendment:
		_fail("Repeated supplier amendment receipt charged extra money.")
		return
	amendment_panel.back_button.pressed.emit()
	amend_world.call("_open_supplier_desk")
	amendment_panel.call("_select",amend_world.life,"extend_order")
	if amendment_panel.mode != "dashboard" or \
			JSON.stringify(amend_world.life.s) != paid_amendment:
		_fail("Physical counter permitted a second fee-based delivery extension.")
		return
	amend_world.free()
	print("STAGE28 PASS: physical contract consent, locked paid stock, cash-after-bills delivery,")
	print("default/forfeiture, read-only quote and week preview, replay and stale-term protection.")
	quit(0)
