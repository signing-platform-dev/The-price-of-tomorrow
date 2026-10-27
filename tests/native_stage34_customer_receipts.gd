extends SceneTree
## Stage 34 — genuine market customer receipts and probabilistic concerns.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(reason: String) -> void:
	push_error("STAGE34 FAIL: "+reason)
	quit(1)

func _verify() -> void:
	var life := LifeState.new()
	life.new_game("STAGE34-REAL-RECEIPTS","working")
	life.travel("market")
	life.s["stats"]["money"] = 5000
	life.stall_action("lease")
	life.street_action("buy_basic")
	life.s["focus"] = 5
	var original: Dictionary = MarketCustomerReceipts.snapshot(life)
	var before: String = JSON.stringify(life.s)
	if int(original.get("total_real_tickets",-1)) != 0 or \
			not original.get("last_real_ticket",{}).is_empty() or \
			JSON.stringify(life.s) != before:
		_fail("Reading an empty customer ledger created synthetic buyers or saved cash.")
		return
	# Find a seed whose EXISTING two-sale RNG rolls trigger one basic
	# buyer concern. The test searches on copies, never the canonical life.
	var eligible_seed := -1
	for candidate in range(1,200):
		var trial := LifeState.new()
		trial.s = life.s.duplicate(true)
		trial.s["seed"] = candidate
		trial._roll()
		if trial._roll() < 0.26:
			eligible_seed = candidate
			break
	if eligible_seed == -1:
		_fail("Cannot find a real sale receipt draw that triggers a consumer question.")
		return
	life.s["seed"] = eligible_seed
	var oracle := LifeState.new()
	oracle.s = life.s.duplicate(true)
	oracle._roll()
	oracle._roll()
	var before_cash: int = int(life.s["stats"]["money"])
	var before_basic: int = int(life.s["street"]["inventory"]["basic"])
	var before_sold: int = int(life.s["street"]["units_sold"])
	var result: String = life.street_action("sell")
	var sold_units: int = int(life.s["street"]["units_sold"])-before_sold
	var sales: Dictionary = MarketCustomerReceipts.snapshot(life)
	var ticket: Dictionary = sales.get("last_real_ticket",{})
	var claim: Dictionary = sales.get("oldest_unresolved",{})
	var paid_cash: int = int(life.s["stats"]["money"])-before_cash
	if not result.contains("Sold") or \
			int(life.s["seed"]) != int(oracle.s["seed"]) or \
			sold_units < 1 or before_basic-int(life.s["street"]["inventory"]["basic"]) != sold_units or \
			int(sales.get("total_real_tickets",0)) != 1 or \
			int(ticket.get("units",0)) != sold_units or \
			int(ticket.get("cash_received",0)) != paid_cash or \
			int(ticket.get("id",0)) != 1 or \
			int(claim.get("id",0)) != 1 or \
			int(claim.get("units",0)) != 1 or \
			int(claim.get("paid_for_unit",0)) <= 0 or \
			int(claim.get("paid_for_unit",0)) > paid_cash:
		_fail("Customer concern was created without a real paid sale or an extra RNG draw.")
		return
	var read: String = JSON.stringify(life.s)
	MarketCustomerReceipts.snapshot(life)
	MarketCustomerReceipts.snapshot(life)
	if JSON.stringify(life.s) != read:
		_fail("Inspecting a real buyer claim mutated stock, money, focus or RNG.")
		return
	life.save_game()
	var saved := LifeState.new()
	if int(MarketCustomerReceipts.snapshot(saved)["last_real_ticket"].get("id",0)) != 1 or \
			int(MarketCustomerReceipts.snapshot(saved)["oldest_unresolved"].get("paid_for_unit",0)) != int(claim["paid_for_unit"]):
		_fail("Actual paid ticket/claim vanished through real finite-life save/load.")
		return
	var past_trust: int = int(life.s["stats"].get("trust",0))
	# Isolate the source-driven delayed objection from unrelated stochastic
	# NPC, household, interest or city effects of a full end_week draw.
	life.s["week"] = 2
	var before_warning: String = JSON.stringify(life.s)
	var next_week_warning: Dictionary = WeekReckoning.preview(life)
	if not bool(next_week_warning.get("allowed",false)) or \
			not bool(next_week_warning.get("buyer_relationship_warning_next",false)) or \
			int(next_week_warning.get("buyer_unanswered_count",0)) != 1 or \
			int(next_week_warning.get("buyer_oldest_claim_id",0)) != 1 or \
			JSON.stringify(life.s) != before_warning:
		_fail("Read-only week preview concealed the buyer's scheduled objection or mutated funds.")
		return
	var first_letter: String = MarketCustomerReceipts.advance_week(life)
	var once: Dictionary = MarketCustomerReceipts.snapshot(life)
	if not first_letter.is_empty() or \
			str(once.get("oldest_unresolved",{}).get("status","")) != "open" or \
			int(life.s["stats"].get("trust",0)) != past_trust:
		_fail("A buyer was wrongfully penalized before two weeks passed.")
		return
	life.s["week"] = 3
	var second_letter: String = MarketCustomerReceipts.advance_week(life)
	var overdue: Dictionary = MarketCustomerReceipts.snapshot(life)
	var after_trust: int = int(life.s["stats"].get("trust",0))
	if not second_letter.contains("ticket #1") or \
			str(overdue.get("oldest_unresolved",{}).get("status","")) != "overdue" or \
			not bool(overdue.get("oldest_unresolved",{}).get("warned",false)) or \
			after_trust != past_trust-1:
		_fail("An actual unresolved buyer's delayed social objection was lost or duplicated.")
		return
	var unchanged: String = JSON.stringify(life.s)
	MarketCustomerReceipts.advance_week(life)
	if JSON.stringify(life.s) != unchanged:
		_fail("Late customer objection charged its social consequence twice in one week.")
		return
	# Older lives have no presumed customers or falsified complaints.
	var legacy := LifeState.new()
	legacy.s = life.s.duplicate(true)
	legacy.s["street"].erase("customer_receipts")
	var prior_money: int = int(legacy.s["stats"]["money"])
	var prior_seed: int = int(legacy.s["seed"])
	legacy._migrate_street()
	if int(MarketCustomerReceipts.snapshot(legacy).get("total_real_tickets",-1)) != 0 or \
			int(MarketCustomerReceipts.snapshot(legacy).get("unresolved_claims",-1)) != 0 or \
			int(legacy.s["stats"]["money"]) != prior_money or \
			int(legacy.s["seed"]) != prior_seed:
		_fail("An older saved game acquired invented sale receipts or buyers.")
		return
	# Verify actual 3D notice uses the saved record, never an invented buyer.
	life.save_game()
	var scene: PackedScene = load("res://godot/scenes/free_roam.tscn")
	var world: Node3D = scene.instantiate()
	root.add_child(world)
	for i in range(8):
		await physics_frame
	var notice: Dictionary = world.stage34_diagnostics()
	var sign: Dictionary = notice.get("3d_notice",{})
	var actual_sales: Dictionary = notice.get("real_sales",{})
	if not bool(sign.get("installed",false)) or \
			not bool(sign.get("read_only",false)) or \
			int(sign.get("collision_shapes",-1)) != 0 or \
			int(actual_sales.get("total_real_tickets",0)) != 1 or \
			not str(sign.get("text","")).contains("PAID TICKET #1") or \
			not str(sign.get("text","")).contains("NOT PROVEN FAULT"):
		_fail("3D market notice misreported actual paid receipts or claimed proven customer fault.")
		return
	world.free()
	print("STAGE34 PASS: paid-sale customer ticket, RNG conservation, save and delayed claims.")
	print("Physical 3D customer notice is source-only. Native testing has completed.")
	quit(0)
