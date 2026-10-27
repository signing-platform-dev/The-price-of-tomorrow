extends SceneTree
## Stage 31: real physical shop stocktake, verified stock costs and 3D board.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(why: String) -> void:
	push_error("STAGE31 FAIL: " + why)
	quit(1)

func _desk(world: Node3D) -> void:
	world.explorer.position = Vector3(-6.30,0.20,-7.25)
	world.explorer.velocity = Vector3.ZERO
	world.call("_sync_camera")
	world.call("_update_proximity")

func _verify() -> void:
	var life := LifeState.new()
	life.new_game("STAGE31-STOCKTAKE","working")
	life.travel("market")
	life.s["stats"]["money"] = 4500
	var free_quote: Dictionary = life.stall_quote("stocktake")
	var prior: String = JSON.stringify(life.s)
	if bool(free_quote.get("allowed",true)) or \
			life.stall_action("stocktake").contains("completed") or \
			JSON.stringify(life.s) != prior:
		_fail("Non-tenants may conduct a fake credited shop stocktake.")
		return
	life.stall_action("lease")
	life.street_action("buy_basic")
	life.street_action("buy_quality")
	var record_before: Dictionary = MarketStockCost.snapshot(life)
	var count_before: String = JSON.stringify(life.s)
	var quote: Dictionary = life.stall_quote("stocktake")
	var basis: Dictionary = quote.get("stock_basis",{})
	if not bool(quote.get("allowed",false)) or \
			int(basis.get("known_owned_units",-1)) != 16 or \
			int(basis.get("unknown_owned_units",-1)) != 0 or \
			int(basis.get("known_owned_cost",-1)) != 450 or \
			JSON.stringify(life.s) != count_before:
		_fail("The read-only stock count changed cash, stock, price or provenance.")
		return
	var cash: int = int(life.s["stats"]["money"])
	var focus: int = int(life.s["focus"])
	var seed: int = int(life.s["seed"])
	var items: String = JSON.stringify(life.s["street"]["inventory"])
	var stocktake: String = life.stall_action("stocktake")
	var saved: Dictionary = StallEconomy.record(life)
	var audit: Dictionary = saved.get("last_stocktake",{})
	if not stocktake.contains("Physical stocktake completed") or \
			int(life.s["stats"]["money"]) != cash or \
			int(life.s["focus"]) != focus-1 or \
			int(life.s["seed"]) != seed or \
			JSON.stringify(life.s["street"]["inventory"]) != items or \
			int(saved.get("stocktakes",0)) != 1 or \
			int(audit.get("basic",-1)) != 8 or \
			int(audit.get("quality",-1)) != 8 or \
			int(audit.get("verified_cost",-1)) != 450 or \
			int(audit.get("unknown_units",-1)) != 0:
		_fail("Actual shop stocktake invented financial results, changed stock, or failed to persist the true count.")
		return
	var after: String = JSON.stringify(life.s)
	if bool(life.stall_quote("stocktake").get("allowed",true)) or \
			life.stall_action("stocktake").contains("completed") or \
			JSON.stringify(life.s) != after:
		_fail("Formal stocktake can be repeated for free in the same week.")
		return
	var restored := LifeState.new()
	if int(StallEconomy.record(restored).get("stocktakes",0)) != 1 or \
			int(StallEconomy.record(restored).get("last_stocktake",{}).get("verified_cost",-1)) != 450:
		_fail("Stocktaking did not survive real finite-life save/load.")
		return
	# A stocktake is a counted document, not a guarantee of future
	# holdings: a later real sale uses the original RNG and alters costs.
	life.s["focus"] = 5
	var balance_before: int = int(life.s["stats"]["money"])
	life.stall_action("sell_stall")
	var true_sale: Dictionary = MarketStockCost.snapshot(life)["last_sale"]
	if not bool(true_sale.get("cost_complete",false)) or \
			int(true_sale.get("known_cost",0)) <= 0 or \
			int(true_sale.get("gross_margin",0)) != (
				int(life.s["stats"]["money"])-balance_before-int(true_sale["known_cost"])):
		_fail("Recorded last sale is not rooted in actual cash, FIFO cost and owned bundles.")
		return
	if int(StallEconomy.record(life).get("last_stocktake",{}).get("basic",-1)) != 8:
		_fail("Historical stocktake was rewritten after a later market sale.")
		return
	# External historic inventory cannot acquire free unit costs just by
	# opening a dashboard. A formal reconciliation preserves uncertainty.
	var out_of_band := LifeState.new()
	out_of_band.s = life.s.duplicate(true)
	out_of_band.s["street"]["inventory"]["basic"] = int(out_of_band.s["street"]["inventory"]["basic"])+3
	out_of_band.s["week"] = int(out_of_band.s["week"])+1
	out_of_band.s["focus"] = 5
	var unchanged_cash: int = int(out_of_band.s["stats"]["money"])
	var imbalance: Dictionary = MarketStockCost.snapshot(out_of_band)
	if bool(imbalance.get("physical_count_agrees_with_basis",true)) or \
			int(imbalance.get("unreconciled_quantity",-1)) != 3:
		_fail("The cost dashboard concealed an actual physical quantity mismatch.")
		return
	var mismatch_snapshot: String = JSON.stringify(out_of_band.s)
	var mismatch_quote: Dictionary = out_of_band.stall_quote("stocktake")
	if not bool(mismatch_quote.get("allowed",false)) or \
			JSON.stringify(out_of_band.s) != mismatch_snapshot:
		_fail("Reading a mismatched cost ledger silently invented sales/stock.")
		return
	out_of_band.stall_action("stocktake")
	var adjusted: Dictionary = MarketStockCost.snapshot(out_of_band)
	if not bool(adjusted.get("physical_count_agrees_with_basis",false)) or \
			int(adjusted.get("unknown_owned_units",0)) < 3 or \
			int(out_of_band.s["stats"]["money"]) != unchanged_cash:
		_fail("Source-only stock count fabricated acquisition cost, cash or hidden goods.")
		return
	# A reconciliation can also reveal actual missing merchandise from a
	# VERIFIED paid batch. Its cost must remain on an UNEXPLAINED adjustment
	# record rather than disappearing, becoming revenue, or being mislabeled
	# as the game's scheduled spoilage.
	var missing_paid := LifeState.new()
	missing_paid.s = life.s.duplicate(true)
	missing_paid.s["week"] = int(missing_paid.s["week"])+1
	missing_paid.s["focus"] = 5
	var prior_quality: int = int(missing_paid.s["street"]["inventory"]["quality"])
	missing_paid.s["street"]["inventory"]["quality"] = prior_quality-2
	var observed_money: int = int(missing_paid.s["stats"]["money"])
	var prior_costs: Dictionary = MarketStockCost.snapshot(missing_paid)
	if int(prior_costs.get("unreconciled_quantity",0)) != 2:
		_fail("A known-cost missing physical batch was not detected before stocktake.")
		return
	var recorded_account: Dictionary = MarketStockCost.record(missing_paid)
	var old_cogs: int = int(recorded_account.get("lifetime_known_cogs",0))
	var old_spoil: int = int(recorded_account.get("lifetime_waste_cost",0))
	var audit_done: String = missing_paid.stall_action("stocktake")
	var adjusted_cost: Dictionary = MarketStockCost.snapshot(missing_paid)
	if not audit_done.contains("completed") or \
			int(adjusted_cost.get("unexplained_adjustment_units",-1)) != 2 or \
			int(adjusted_cost.get("unexplained_adjustment_cost",0)) <= 0 or \
			int(MarketStockCost.record(missing_paid).get("lifetime_known_cogs",-1)) != old_cogs or \
			int(MarketStockCost.record(missing_paid).get("lifetime_waste_cost",-1)) != old_spoil or \
			int(missing_paid.s["stats"]["money"]) != observed_money:
		_fail("Missing paid stock was silently forgiven or falsely booked as a real sale/spoilage.")
		return
	# Older lives with stock but no purchase records must have an UNKNOWN
	# gross contribution even when sale receipts were actually paid.
	var old_life := LifeState.new()
	old_life.s = life.s.duplicate(true)
	old_life.s["street"].erase("stock_cost_basis")
	old_life.s["street"]["inventory"]["basic"] = 3
	old_life.s["street"]["inventory"]["quality"] = 0
	old_life._migrate_street()
	var old_board := MarketCostBoard.new()
	root.add_child(old_board)
	old_board.construct()
	var old_before: String = JSON.stringify(old_life.s)
	old_board.sync_state(old_life)
	if int(old_board.diagnostics().get("uncosted_units",-1)) != 3 or \
			not str(old_board.diagnostics().get("text","")).contains("UNKNOWN COST") or \
			JSON.stringify(old_life.s) != old_before:
		_fail("3D costing sign concealed unknown historic acquisition prices.")
		return
	old_board.free()
	# Real Old Market scene: physical kiosk, no remote access, preview
	# consent, actual time deduction, source-bound 3D cost board.
	life.new_game("STAGE31-PHYSICAL-AUDIT","working")
	life.travel("market")
	life.s["stats"]["money"] = 3500
	var scene: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if scene == null:
		_fail("Stage 31 physical Old Market world unavailable.")
		return
	var world: Node3D = scene.instantiate()
	root.add_child(world)
	for i in range(8):
		await physics_frame
	if world.market_cost_board == null or world.stall_panel == null or \
			not bool(world.stage31_diagnostics().get("installed",false)):
		_fail("Physical cost display and rental kiosk were not installed in 3D.")
		return
	var before_remote: String = JSON.stringify(world.life.s)
	world.call("_open_stall_desk")
	if world.stall_panel.visible or JSON.stringify(world.life.s) != before_remote:
		_fail("Remote stock cost audit changed player finances.")
		return
	_desk(world)
	world.call("_open_stall_desk")
	var panel: StallLedgerPanel = world.stall_panel
	if bool(world.life.stall_quote("stocktake").get("allowed",true)):
		_fail("Unleased 3D stall permitted a formal stock count.")
		return
	panel.call("_choose","lease")
	panel.confirm_button.pressed.emit()
	if panel.mode != "receipt" or not bool(StallEconomy.record(world.life).get("active",false)):
		_fail("Physical shop lease was not actually charged.")
		return
	panel.close_button.pressed.emit()
	# Buying uses a REAL canonical transaction, never test-only inventory.
	world.life.street_action("buy_basic")
	world.market_stock_display.sync_state(world.life)
	world.market_cost_board.sync_state(world.life)
	_desk(world)
	world.call("_open_stall_desk")
	var actual_costs: Dictionary = MarketStockCost.snapshot(world.life)
	var untouched: String = JSON.stringify(world.life.s)
	panel.call("_choose","stocktake")
	if panel.mode != "preview" or untouched != JSON.stringify(world.life.s):
		_fail("Real 3D stocktake preview created a saved audit before consent.")
		return
	panel.back_button.pressed.emit()
	if panel.mode != "dashboard" or untouched != JSON.stringify(world.life.s):
		_fail("Rejecting a formal stock count cost time or money.")
		return
	panel.call("_choose","stocktake")
	world.explorer.position = Vector3(0,0.2,4.0)
	panel.confirm_button.pressed.emit()
	if panel.visible or JSON.stringify(world.life.s) != untouched:
		_fail("Moving away from actual shop counter failed to invalidate stocktake.")
		return
	_desk(world)
	world.call("_open_stall_desk")
	panel.call("_choose","stocktake")
	var physical_cash: int = int(world.life.s["stats"]["money"])
	var physical_focus: int = int(world.life.s["focus"])
	var physical_rng: int = int(world.life.s["seed"])
	panel.confirm_button.pressed.emit()
	var real_count: Dictionary = world.stage31_diagnostics()
	var real_board: Dictionary = real_count.get("board",{})
	if panel.mode != "receipt" or \
			int(world.life.s["stats"]["money"]) != physical_cash or \
			int(world.life.s["focus"]) != physical_focus-1 or \
			int(world.life.s["seed"]) != physical_rng or \
			int(real_count.get("audit_count",0)) != 1 or \
			int(real_count.get("audit",{}).get("verified_cost",-1)) != int(actual_costs["known_owned_cost"]) or \
			int(real_board.get("known_cost",-1)) != int(actual_costs["known_owned_cost"]) or \
			not str(real_board.get("text","")).contains("NOT NET PROFIT") or \
			not str(real_board.get("text","")).contains("COUNT: W1") or \
			not bool(real_board.get("read_only",false)) or \
			int(real_board.get("collision_shapes",-1)) != 0:
		_fail("Physical counted stock did not reconcile with time, actual source costs and 3D evidence.")
		return
	var once: String = JSON.stringify(world.life.s)
	panel.confirm_button.pressed.emit()
	world.call("_confirm_stall_action")
	if JSON.stringify(world.life.s) != once:
		_fail("Repeated 3D stocktake confirmation created multiple audits.")
		return
	panel.close_button.pressed.emit()
	world.life.s["focus"] = 5
	var sold_message: String = world.life.stall_action("sell_stall")
	world.market_stock_display.sync_state(world.life)
	world.market_cost_board.sync_state(world.life)
	var true_board: Dictionary = world.market_cost_board.diagnostics()
	if not sold_message.contains("Sold") or \
			int(true_board.get("known_cost",-1)) >= int(real_board.get("known_cost",0)) or \
			not str(true_board.get("text","")).contains("LAST SALE NC ") or \
			int(true_board.get("owned_total",-1)) != (
				int(world.life.s["street"]["inventory"]["basic"])+int(world.life.s["street"]["inventory"]["quality"])):
		_fail("Later real sale did not change physical stock and paid-cost display.")
		return
	world.free()
	print("STAGE31 PASS: real paid-time stocktake and 3D signed cost evidence.")
	print("Unknown historical acquisition costs, cash conservation and verified-not-net margins.")
	print("Physical approach, cancel, distance, replay, weekly lock and save/load verified.")
	quit(0)
