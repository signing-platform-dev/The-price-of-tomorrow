extends SceneTree
## Stage 35: physically consented buyer redress with source cash/stock claims.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(reason: String) -> void:
	push_error("STAGE35 FAIL: "+reason)
	quit(1)

func _at_desk(world: Node3D) -> void:
	world.explorer.position = Vector3(-6.30,0.20,-7.25)
	world.explorer.velocity = Vector3.ZERO
	world.call("_sync_camera")
	world.call("_update_proximity")

func _real_claim() -> LifeState:
	var player := LifeState.new()
	player.new_game("STAGE35-PAID-CUSTOMER","working")
	player.travel("market")
	player.s["stats"]["money"] = 6000
	player.stall_action("lease")
	player.street_action("buy_basic")
	player.s["focus"] = 5
	player.street_action("buy_basic")
	player.s["focus"] = 5
	var sealed_seed := -1
	for candidate in range(1,400):
		var oracle := LifeState.new()
		oracle.s = player.s.duplicate(true)
		oracle.s["seed"] = candidate
		oracle._roll()
		if oracle._roll() < 0.26:
			sealed_seed = candidate
			break
	if sealed_seed == -1:
		return player
	player.s["seed"] = sealed_seed
	player.street_action("sell")
	return player

func _verify() -> void:
	var original: LifeState = _real_claim()
	var source: Dictionary = MarketCustomerReceipts.snapshot(original)
	var old: Dictionary = source.get("oldest_unresolved",{})
	var paid_ticket: Dictionary = source.get("last_real_ticket",{})
	if old.is_empty() or int(old.get("id",-1)) != int(paid_ticket.get("id",0)) or \
			int(old.get("paid_for_unit",0)) < 1 or \
			int(source.get("unresolved_claims",0)) != 1:
		_fail("A consumer claim was fabricated without a single real paid sale.")
		return
	var kind: String = str(old["kind"])
	var refund_amount: int = int(old["paid_for_unit"])
	var untouched: String = JSON.stringify(original.s)
	for action in MarketCustomerReceipts.REMEDY_ACTIONS:
		var quote: Dictionary = MarketCustomerReceipts.quote(original,action)
		if not bool(quote.get("allowed",false)) or \
				int(quote.get("paid_unit_share",0)) != refund_amount or \
				JSON.stringify(original.s) != untouched:
			_fail("Consumer-service preview did not disclose the original genuine paid share or mutated the life.")
			return
	var refund := LifeState.new()
	refund.s = original.s.duplicate(true)
	var refund_cash: int = int(refund.s["stats"]["money"])
	var refund_focus: int = int(refund.s["focus"])
	var refund_seed: int = int(refund.s["seed"])
	var owned_before: String = JSON.stringify(refund.s["street"]["inventory"])
	var source_units: int = int(refund.s["street"]["units_sold"])
	var consumer_response: String = MarketCustomerReceipts.execute(refund,"refund_customer")
	var refunded: Dictionary = MarketCustomerReceipts.snapshot(refund)
	if not consumer_response.contains("refunded exactly NC") or \
			int(refund.s["stats"]["money"]) != refund_cash-refund_amount or \
			int(refund.s["focus"]) != refund_focus-1 or \
			int(refund.s["seed"]) != refund_seed or \
			JSON.stringify(refund.s["street"]["inventory"]) != owned_before or \
			int(refund.s["street"]["units_sold"]) != source_units or \
			int(refunded.get("real_refund_cash_paid",0)) != refund_amount or \
			int(refunded.get("unresolved_claims",-1)) != 0 or \
			int(refunded.get("last_real_ticket",{}).get("cash_received",0)) != int(paid_ticket["cash_received"]):
		_fail("Cash refund minted stock/revenue or failed to deduct the exact actual ticket share.")
		return
	var cashbook_refund := 0
	for line in refund.s["finance"]["ledger"]:
		if str(line.get("text","")) == "Documented customer refund":
			cashbook_refund += int(line.get("amount",0))
	if cashbook_refund != -refund_amount:
		_fail("A real cash refund was not separately ledgered from historic gross receipts.")
		return
	var refunded_state: String = JSON.stringify(refund.s)
	if MarketCustomerReceipts.execute(refund,"refund_customer").contains("refunded") or \
			JSON.stringify(refund.s) != refunded_state:
		_fail("A buyer was paid twice for the same original sold item.")
		return
	# The buyer's claim cannot charge the merchant a refund when cash is
	# unavailable; a refused quote leaves actual business state unchanged.
	var broke := LifeState.new()
	broke.s = original.s.duplicate(true)
	broke.s["stats"]["money"] = refund_amount-1
	var broke_snapshot: String = JSON.stringify(broke.s)
	if bool(MarketCustomerReceipts.quote(broke,"refund_customer").get("allowed",true)) or \
			MarketCustomerReceipts.execute(broke,"refund_customer").contains("refunded") or \
			JSON.stringify(broke.s) != broke_snapshot:
		_fail("Buyer reimbursement extracted funds that do not exist.")
		return
	# Damaged consumer records are claims requiring review, not
	# authorizations to create a free refund, object or trust penalty.
	var damaged := LifeState.new()
	damaged.s = original.s.duplicate(true)
	var damaged_register: Dictionary = MarketCustomerReceipts.record(damaged)
	var malformed_claim: Dictionary = damaged_register["claims"][0]
	malformed_claim["paid_for_unit"] = 0
	var damaged_before: String = JSON.stringify(damaged.s)
	for response in MarketCustomerReceipts.REMEDY_ACTIONS:
		if bool(MarketCustomerReceipts.quote(damaged,response).get("allowed",true)) or \
				MarketCustomerReceipts.execute(damaged,response).contains("ticket #") or \
				JSON.stringify(damaged.s) != damaged_before:
			_fail("Damaged historic buyer record authorized money/stock transfers without a valid sale price.")
			return
	# A forged but plausible historic buyer price must not authorize
	# a real refund or dispense owned replacement merchandise. Only the
	# weighted paid share from the exact original sale ticket is valid.
	var forged := LifeState.new()
	forged.s = original.s.duplicate(true)
	var forged_book: Dictionary = MarketCustomerReceipts.record(forged)
	var forged_row: Dictionary = forged_book["claims"][0]
	forged_row["paid_for_unit"] = int(paid_ticket["cash_received"])
	var fake_original: String = JSON.stringify(forged.s)
	for response in MarketCustomerReceipts.REMEDY_ACTIONS:
		var blocked: Dictionary = MarketCustomerReceipts.quote(forged,response)
		if bool(blocked.get("allowed",true)) or \
				not str(blocked.get("reason","")).contains("conflicts") or \
				JSON.stringify(forged.s) != fake_original:
			_fail("Inflated consumer demand was accepted without the exact original paid sale share.")
			return
	# Malformed recorded invoice types must not be coerced into valid
	# buyer compensation merely because an integer conversion succeeds.
	var typed := LifeState.new()
	typed.s = original.s.duplicate(true)
	var typed_book: Dictionary = MarketCustomerReceipts.record(typed)
	typed_book["claims"][0]["paid_for_unit"] = str(refund_amount)
	var typed_snapshot: String = JSON.stringify(typed.s)
	if bool(MarketCustomerReceipts.quote(typed,"refund_customer").get("allowed",true)) or \
			not MarketCustomerReceipts.execute(typed,"refund_customer").contains("invalid recorded field types") or \
			JSON.stringify(typed.s) != typed_snapshot:
		_fail("Typed historic claim data improperly created a real cash transfer.")
		return
	# Ticket rollover must NEVER erase evidence supporting an unresolved
	# claimant. Forty later real market sales can push old normal tickets
	# off the bounded list, but the old still-open paid ticket stays.
	var rollover := LifeState.new()
	rollover.s = original.s.duplicate(true)
	rollover.s["stats"]["money"] = 30000
	var no_claim_seed := -1
	for candidate in range(1,100):
		var roll_check := LifeState.new()
		roll_check.s = rollover.s.duplicate(true)
		roll_check.s["seed"] = candidate
		roll_check._roll()
		var check_receipt: float = roll_check._roll()
		if check_receipt > 0.30 and check_receipt < 0.85:
			no_claim_seed = candidate
			break
	if no_claim_seed == -1:
		_fail("Cannot find an unchanged market RNG seed without a new question.")
		return
	for i in range(45):
		rollover.s["focus"] = 5
		rollover.street_action("buy_basic")
		rollover.s["focus"] = 5
		rollover.s["seed"] = no_claim_seed
		rollover.street_action("sell")
	var rollover_book: Dictionary = MarketCustomerReceipts.record(rollover)
	var evidence_before: Dictionary = MarketCustomerReceipts.active_claim(rollover)
	if rollover_book["tickets"].size() > MarketCustomerReceipts.MAX_TICKETS+1 or \
			int(rollover_book.get("total_real_tickets",0)) != 46 or \
			int(evidence_before.get("id",0)) != int(old["id"]) or \
			not bool(MarketCustomerReceipts.quote(rollover,"refund_customer").get("allowed",false)):
		_fail("Ticket history rollover destroyed original paid evidence for an unresolved buyer.")
		return
	rollover.s["focus"] = 5
	MarketCustomerReceipts.execute(rollover,"refund_customer")
	if MarketCustomerReceipts.record(rollover)["tickets"].size() != MarketCustomerReceipts.MAX_TICKETS or \
			int(MarketCustomerReceipts.snapshot(rollover).get("unresolved_claims",0)) != 0:
		_fail("Resolved buyer ticket was not safely bounded after genuine refund.")
		return
	# Physical replacement must be one ACTUALLY OWNED parcel and write
	# off its actual paid acquisition cost (separate from sales and spoilage).
	var replace := LifeState.new()
	replace.s = original.s.duplicate(true)
	var replace_cost_before: Dictionary = MarketStockCost.snapshot(replace)
	var replace_money: int = int(replace.s["stats"]["money"])
	var replace_seed: int = int(replace.s["seed"])
	var owned_kind: int = int(replace.s["street"]["inventory"][kind])
	var sold_before: int = int(replace.s["street"]["units_sold"])
	var true_sale_cogs: int = int(replace_cost_before["lifetime_known_cost_sold"])
	var recorded: String = MarketCustomerReceipts.execute(replace,"replace_customer")
	var after_basis: Dictionary = MarketStockCost.snapshot(replace)
	var after_customer: Dictionary = MarketCustomerReceipts.snapshot(replace)
	var last: Dictionary = after_customer.get("last_remedy",{})
	if not recorded.contains("genuinely owned") or \
			int(replace.s["stats"]["money"]) != replace_money or \
			int(replace.s["seed"]) != replace_seed or \
			int(replace.s["street"]["inventory"][kind]) != owned_kind-1 or \
			int(replace.s["street"]["units_sold"]) != sold_before or \
			int(last.get("stock_given",-1)) != 1 or \
			int(last.get("cash_paid",-1)) != 0 or \
			int(after_customer.get("unresolved_claims",-1)) != 0 or \
			int(after_basis.get("lifetime_verified_warranty_cost",-1)) <= 0 or \
			int(after_basis["lifetime_known_cost_sold"]) != true_sale_cogs:
		_fail("A replacement was invented, resold or lost its real paid FIFO basis.")
		return
	var spent: String = JSON.stringify(replace.s)
	if MarketCustomerReceipts.execute(replace,"replace_customer").contains("genuinely owned") or \
			JSON.stringify(replace.s) != spent:
		_fail("A settled claim dispensed another free replacement.")
		return
	# Existing vendor quotes must track the actual buyer-service register.
	# Changing only a complaint status invalidates the quoted snapshot,
	# even when money and physical stock are otherwise unchanged.
	var stale := LifeState.new()
	stale.s = original.s.duplicate(true)
	var pending_sale_quote: Dictionary = TradeCounterQuote.preview(stale,"sell")
	var old_finances: int = int(stale.s["stats"]["money"])
	var old_inventory: String = JSON.stringify(stale.s["street"]["inventory"])
	var altered_register: Dictionary = MarketCustomerReceipts.record(stale)
	var altered_claim: Dictionary = altered_register["claims"][0]
	altered_claim["status"] = "disputed"
	if str(pending_sale_quote.get("signature","")) == str(TradeCounterQuote.preview(stale,"sell").get("signature","")) or \
			int(stale.s["stats"]["money"]) != old_finances or \
			JSON.stringify(stale.s["street"]["inventory"]) != old_inventory:
		_fail("Customer redress state did not invalidate a stale vendor sales quote.")
		return
	# Seller's disagreement is not conclusive fault determination, never
	# a free stock receipt, and customer can request a remedy afterward.
	var dispute := LifeState.new()
	dispute.s = original.s.duplicate(true)
	var trust_before: int = int(dispute.s["stats"]["trust"])
	var cash_before: int = int(dispute.s["stats"]["money"])
	var disputed: String = MarketCustomerReceipts.execute(dispute,"contest_customer")
	if not disputed.contains("disputed") or \
			int(dispute.s["stats"]["trust"]) != trust_before-1 or \
			int(dispute.s["stats"]["money"]) != cash_before or \
			int(MarketCustomerReceipts.snapshot(dispute).get("unresolved_claims",0)) != 1 or \
			str(MarketCustomerReceipts.active_claim(dispute).get("status","")) != "disputed":
		_fail("Seller disagreement improperly erased real consumer history or created profit.")
		return
	var one_time: String = JSON.stringify(dispute.s)
	if bool(MarketCustomerReceipts.quote(dispute,"contest_customer").get("allowed",true)) or \
			JSON.stringify(dispute.s) != one_time:
		_fail("Merchant could contest the same genuine buyer repeatedly.")
		return
	dispute.s["focus"] = 5
	MarketCustomerReceipts.execute(dispute,"refund_customer")
	if int(MarketCustomerReceipts.snapshot(dispute).get("unresolved_claims",-1)) != 0:
		_fail("The player could not make real restitution after disputing a question.")
		return
	# Moving outside Old Market or closing tenancy does not erase an
	# actual paid buyer's concern: the seller still has a redress option.
	var closed := LifeState.new()
	closed.s = original.s.duplicate(true)
	closed.stall_action("close")
	closed.s["focus"] = 5
	var after_close: Dictionary = MarketCustomerReceipts.quote(closed,"refund_customer")
	if not bool(after_close.get("allowed",false)):
		_fail("Closing a stall erased a paid consumer's access to remedy.")
		return
	# Save compatibility: old lives have no alleged buyers, and unsettled
	# claims remain in the finite-life archive with no fictional debt.
	var estate := LifeState.new()
	estate.s = original.s.duplicate(true)
	var estate_cash: int = int(estate.s["stats"]["money"])
	estate._complete_life("unresolved actual buyer question")
	var unfinished: Dictionary = estate.s["life"]["legacy"].get("unresolved_customer_question",{})
	if int(unfinished.get("id",0)) != int(old["id"]) or \
			int(estate.s["stats"]["money"]) != estate_cash:
		_fail("Customer question vanished at death or minted legal debt/estate cash.")
		return
	# Actual physical kiosk: preview can be cancelled or invalidated by
	# walking away; a committed refund changes real cash only once.
	original.save_game()
	var scene: PackedScene = load("res://godot/scenes/free_roam.tscn")
	var world: Node3D = scene.instantiate()
	root.add_child(world)
	for i in range(8):
		await physics_frame
	world.explorer.position = Vector3(-6.30,0.20,-7.25)
	world.explorer.velocity = Vector3.ZERO
	world.call("_sync_camera")
	world.call("_update_proximity")
	world.call("_open_stall_desk")
	var desk: StallLedgerPanel = world.stall_panel
	var before_preview: String = JSON.stringify(world.life.s)
	desk.call("_choose","refund_customer")
	if desk.mode != "preview" or JSON.stringify(world.life.s) != before_preview:
		_fail("Physical customer refund preview secretly transferred real money.")
		return
	desk.back_button.pressed.emit()
	if desk.mode != "dashboard" or JSON.stringify(world.life.s) != before_preview:
		_fail("Rejecting customer remedy had irreversible effects.")
		return
	desk.call("_choose","refund_customer")
	world.explorer.position = Vector3(0,0.20,4.0)
	desk.confirm_button.pressed.emit()
	if desk.visible or JSON.stringify(world.life.s) != before_preview:
		_fail("Remote player could refund a buyer from outside the physical market counter.")
		return
	world.explorer.position = Vector3(-6.30,0.20,-7.25)
	world.explorer.velocity = Vector3.ZERO
	world.call("_sync_camera")
	world.call("_update_proximity")
	world.call("_open_stall_desk")
	desk.call("_choose","refund_customer")
	var once_cash: int = int(world.life.s["stats"]["money"])
	var actual_paid: int = int(MarketCustomerReceipts.active_claim(world.life)["paid_for_unit"])
	desk.confirm_button.pressed.emit()
	var physical: Dictionary = world.stage35_diagnostics()
	var notice: Dictionary = physical.get("customer_notice",{})
	if desk.mode != "receipt" or \
			int(world.life.s["stats"]["money"]) != once_cash-actual_paid or \
			int(physical.get("claims",{}).get("unresolved_claims",-1)) != 0 or \
			int(notice.get("last_remedy",{}).get("cash_paid",-1)) != actual_paid or \
			not str(notice.get("text","")).contains("REFUND") or \
			int(notice.get("collision_shapes",-1)) != 0:
		_fail("The actual 3D customer desk did not deliver the documented real cash refund.")
		return
	var finished: String = JSON.stringify(world.life.s)
	desk.confirm_button.pressed.emit()
	world.call("_confirm_stall_action")
	if JSON.stringify(world.life.s) != finished:
		_fail("Replayed physical customer remedy debited money twice.")
		return
	world.free()
	print("STAGE35 PASS: real paid-ticket refunds and owned FIFO warranty replacements.")
	print("Buyer disputes survive; 3D consent, replay defense and estate evidence verified.")
	quit(0)
