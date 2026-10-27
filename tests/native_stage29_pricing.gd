extends SceneTree
## Stage 29: genuine stall-pricing strategy and finite paid-stock sales.
## Source-led economic conservation, original RNG, room distance and 3D UI.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(reason: String) -> void:
	push_error("STAGE29 FAIL: "+reason)
	quit(1)

func _stall_desk(world: Node3D) -> void:
	world.explorer.position = Vector3(-6.30,0.20,-7.25)
	world.explorer.velocity = Vector3.ZERO
	world.call("_sync_camera")
	world.call("_update_proximity")

func _economic_case(original: LifeState, mode: String) -> Dictionary:
	var player := LifeState.new()
	player.s = original.s.duplicate(true)
	player.s["street"]["market_stall"]["pricing"] = mode
	var before_cash: int = int(player.s["stats"]["money"])
	var before_units: int = int(player.s["street"]["units_sold"])
	var before_basic: int = int(player.s["street"]["inventory"]["basic"])
	var before_quality: int = int(player.s["street"]["inventory"]["quality"])
	var start_seed: int = int(player.s["seed"])
	# Independent copy of the original xorshift stream. Counting RNG output
	# like this catches accidental rerolls and verifies exact source receipts.
	var oracle := LifeState.new()
	oracle.s = original.s.duplicate(true)
	var rand_demand: float = oracle._roll()
	var rand_ticket: float = oracle._roll()
	var phase: String = str(original.s["economy"]["phase"])
	var climate: float = 0.79 if phase == "tight" else (1.16 if phase == "expanding" else 1.0)
	var demand: int = clampi(int(floor((3.0+rand_demand*4.0)*climate))+
		1+int(StallEconomy.DEMAND_SHIFTS[mode]),1,7)
	var expected_sold: int = mini(demand,before_basic+before_quality)
	# This fixture has enough basic stock for every possible buyer, so no
	# made-up quality stock or prioritization variance can affect the oracle.
	var cost_factor: float = 0.93 if str(original.s["city"]["market_society"]["credit_terms"]) == "tight" else 1.0
	var expected_income: int = roundi(float(expected_sold*38)*
		float(original.s["economy"]["price_index"])*
		(0.84+rand_ticket*0.24)*cost_factor*float(StallEconomy.PRICE_FACTORS[mode]))
	var receipt: String = player.stall_action("sell_stall")
	var actual_sold: int = int(player.s["street"]["units_sold"])-before_units
	var actual_income: int = int(player.s["stats"]["money"])-before_cash
	return {"mode":mode,"result":receipt,
		"sold":actual_sold,"income":actual_income,
		"expected_sold":expected_sold,"expected_income":expected_income,
		"seed":int(player.s["seed"]),"expected_seed":int(oracle.s["seed"]),
		"start_seed":start_seed,
		"focus_after":int(player.s["focus"]),
		"starting_focus":int(original.s["focus"]),
		"basic_after":int(player.s["street"]["inventory"]["basic"]),
		"quality_after":int(player.s["street"]["inventory"]["quality"]),
		"stock_before":before_basic+before_quality,
		"stock_after":int(player.s["street"]["inventory"]["basic"])+int(player.s["street"]["inventory"]["quality"]),
		"ledger_last":player.s["finance"]["ledger"][0].duplicate(true)}

func _verify() -> void:
	# All price choices require a REAL current physical-lease entitlement.
	var life := LifeState.new()
	life.new_game("STAGE29-ECONOMIC-PRICE","working")
	life.travel("market")
	life.s["stats"]["money"] = 2500
	var unleased_snapshot: String = JSON.stringify(life.s)
	if bool(life.stall_quote("price_premium").get("allowed",true)) or \
			life.stall_action("price_premium").contains("posting") or \
			JSON.stringify(life.s) != unleased_snapshot:
		_fail("An unleased trader changed stall pricing or quote mutated funds/RNG.")
		return
	var lease: String = life.stall_action("lease")
	if not lease.contains("registered") or not bool(StallEconomy.record(life)["active"]):
		_fail("Could not lease an actual stock stall.")
		return
	var base: Dictionary = StallEconomy.record(life)
	if str(base.get("pricing","")) != "standard" or \
			float(StallEconomy.price_factor(life)) != 1.0 or \
			int(StallEconomy.demand_shift(life)) != 0:
		_fail("New leases do not begin with backwards-compatible ordinary prices.")
		return
	var original: String = JSON.stringify(life.s)
	var value_quote: Dictionary = life.stall_quote("price_value")
	if not bool(value_quote.get("allowed",false)) or \
			str(value_quote.get("requested_pricing","")) != "value" or \
			int(value_quote.get("requested_pricing_terms",{}).get("customer_demand_delta",0)) != 1 or \
			JSON.stringify(life.s) != original:
		_fail("Posting VALUE prices lacks a read-only, honest customer tradeoff.")
		return
	var before_cash: int = int(life.s["stats"]["money"])
	var before_focus: int = int(life.s["focus"])
	var before_rng: int = int(life.s["seed"])
	var choice: String = life.stall_action("price_value")
	var pricing: Dictionary = StallEconomy.record(life)
	if not choice.contains("VALUE") or str(pricing.get("pricing","")) != "value" or \
			int(pricing.get("last_pricing_week",0)) != int(life.s["week"]) or \
			int(pricing.get("pricing_changes",0)) != 1 or \
			int(life.s["stats"]["money"]) != before_cash or \
			int(life.s["focus"]) != before_focus-1 or \
			int(life.s["seed"]) != before_rng:
		_fail("VALUE price change did not consume exactly one actual time unit and no cash/RNG.")
		return
	var changed: String = JSON.stringify(life.s)
	if bool(life.stall_quote("price_standard").get("allowed",true)) or \
			bool(life.stall_quote("price_premium").get("allowed",true)) or \
			life.stall_action("price_premium").contains("posting") or \
			JSON.stringify(life.s) != changed:
		_fail("Same-week posted price can be flipped repeatedly for free.")
		return
	life.save_game()
	var restored := LifeState.new()
	if str(StallEconomy.record(restored).get("pricing","")) != "value" or \
			int(StallEconomy.record(restored).get("pricing_changes",0)) != 1:
		_fail("Posted price did not survive finite-life save/reload.")
		return
	# Two existing RNG draws, fixed cost model, stock conservation; price is
	# NOT a free stock, money, customer, or second stochastic draw source.
	var owned := LifeState.new()
	owned.s = life.s.duplicate(true)
	owned.s["focus"] = 5
	owned.s["street"]["inventory"]["basic"] = 16
	owned.s["street"]["inventory"]["quality"] = 16
	owned.s["street"]["market_stall"]["display_priority"] = "basic"
	var outputs := {}
	for mode in ["value","standard","premium"]:
		var result: Dictionary = _economic_case(owned,mode)
		outputs[mode] = result
		if not str(result["result"]).contains("Sold") or \
				int(result["sold"]) != int(result["expected_sold"]) or \
				int(result["income"]) != int(result["expected_income"]) or \
				int(result["seed"]) != int(result["expected_seed"]) or \
				int(result["seed"]) == int(result["start_seed"]) or \
				int(result["starting_focus"])-int(result["focus_after"]) != 1 or \
				int(result["stock_before"])-int(result["stock_after"]) != int(result["sold"]) or \
				int(result["basic_after"]) != 16-int(result["sold"]) or \
				int(result["quality_after"]) != 16 or \
				str(result["ledger_last"].get("text","")) != "Stall receipts" or \
				int(result["ledger_last"].get("amount",0)) != int(result["income"]):
			_fail("Source sale mismatch for %s: money, owned stock or the original RNG is not conserved." % mode)
			return
	if int(outputs["value"]["sold"]) < int(outputs["standard"]["sold"]) or \
			int(outputs["standard"]["sold"]) < int(outputs["premium"]["sold"]) or \
			int(outputs["value"]["seed"]) != int(outputs["premium"]["seed"]):
		_fail("Pricing did not shift willing demand without extra stochastic draws.")
		return
	# Vendor preview is a bound, NOT a synthetic sales transaction.
	owned.s["street"]["market_stall"]["pricing"] = "premium"
	var quote_before: String = JSON.stringify(owned.s)
	var vendor: Dictionary = TradeCounterQuote.preview(owned,"sell")
	if not bool(vendor.get("allowed",false)) or \
			str(vendor.get("posted_pricing","")) != "premium" or \
			int(vendor.get("posted_demand_shift",0)) != -2 or \
			int(vendor.get("possible_units_low",-1)) > int(outputs["premium"]["sold"]) or \
			int(vendor.get("possible_units_high",-1)) < int(outputs["premium"]["sold"]) or \
			JSON.stringify(owned.s) != quote_before:
		_fail("Physical vendor quoted a fictitious volume or consumed random sales before consent.")
		return
	# A true vendor receipt describes THIS selling action, not lifetime
	# historical turnover or imagined profits.
	var receipt_life := LifeState.new()
	receipt_life.s = owned.s.duplicate(true)
	var real_quote: Dictionary = TradeCounterQuote.preview(receipt_life,"sell")
	var real_quote_snapshot: String = JSON.stringify(receipt_life.s)
	receipt_life.street_action("sell")
	var actual_trade: Dictionary = TradeCounterQuote.receipt(real_quote,receipt_life,"settled")
	if str(actual_trade.get("posted_pricing_on_sale","")) != "premium" or \
			int(actual_trade.get("this_sale_units",-1)) != (
				int(receipt_life.s["street"]["units_sold"])-int(real_quote.get("recorded_sales_before",-1))) or \
			int(actual_trade.get("this_sale_receipts",-1)) != (
				int(receipt_life.s["stats"]["money"])-int(real_quote["cash"])) or \
			int(actual_trade.get("this_sale_units",0)) <= 0 or \
			real_quote_snapshot == JSON.stringify(receipt_life.s):
		_fail("Vendor receipt mislabeled lifetime turnover as actual sale money/units.")
		return
	owned.s["street"]["market_stall"]["pricing"] = "standard"
	var standard_vendor: Dictionary = TradeCounterQuote.preview(owned,"sell")
	if str(standard_vendor.get("signature","")) == str(vendor.get("signature","")):
		_fail("Existing vendor contract quote remains replayable after posted prices changed.")
		return
	# No past life can be changed by a newly added save key.
	var legacy := LifeState.new()
	legacy.s = life.s.duplicate(true)
	var money_legacy: int = int(legacy.s["stats"]["money"])
	var stock_legacy: String = JSON.stringify(legacy.s["street"]["inventory"])
	var seed_legacy: int = int(legacy.s["seed"])
	for key in ["pricing","last_pricing_week","pricing_changes"]:
		legacy.s["street"]["market_stall"].erase(key)
	legacy._migrate_street()
	if str(StallEconomy.record(legacy).get("pricing","")) != "standard" or \
			int(legacy.s["stats"]["money"]) != money_legacy or \
			int(legacy.s["seed"]) != seed_legacy or \
			JSON.stringify(legacy.s["street"]["inventory"]) != stock_legacy:
		_fail("Legacy market stalls lost stock/money/seed or received unwanted premium prices.")
		return
	legacy.s["street"]["market_stall"]["pricing"] = "broken-saved-mode"
	StallEconomy.migrate(legacy.s["street"])
	if str(StallEconomy.record(legacy).get("pricing","")) != "standard":
		_fail("Malformed historic posted prices were silently treated as expensive premium sales.")
		return
	# Actual navigable 3D lease desk, source-bound public sign and one-way
	# confirmation: a preview is not a persisted sale policy.
	var scene: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if scene == null:
		_fail("Market 3D scene missing.")
		return
	life.new_game("STAGE29-3D-PRICE","working")
	life.travel("market")
	life.s["stats"]["money"] = 2000
	var world: Node3D = scene.instantiate()
	root.add_child(world)
	for i in range(8):
		await physics_frame
	if world.stall_panel == null or world.stall_sign == null or \
			world.stall_panel.visible:
		_fail("Physical lease desk and posted-prices sign not constructed.")
		return
	world.call("_open_stall_desk")
	if world.stall_panel.visible:
		_fail("Remote customer opened a physical stall kiosk.")
		return
	_stall_desk(world)
	world.call("_open_stall_desk")
	var panel: StallLedgerPanel = world.stall_panel
	panel.call("_choose","lease")
	panel.confirm_button.pressed.emit()
	if not bool(StallEconomy.record(world.life).get("active",false)) or \
			panel.mode != "receipt":
		_fail("The real physical stall rental was not completed.")
		return
	panel.close_button.pressed.emit()
	world.call("_open_stall_desk")
	var before_price: String = JSON.stringify(world.life.s)
	panel.call("_choose","price_premium")
	if panel.mode != "preview" or before_price != JSON.stringify(world.life.s):
		_fail("Actual price preview mutated canonical cash or game state.")
		return
	panel.back_button.pressed.emit()
	if panel.mode != "dashboard" or JSON.stringify(world.life.s) != before_price:
		_fail("Rejecting a price change consumed the player's time or cash.")
		return
	panel.call("_choose","price_premium")
	world.explorer.position = Vector3(0,0.20,4.0)
	panel.confirm_button.pressed.emit()
	if panel.visible or before_price != JSON.stringify(world.life.s):
		_fail("Physical price policy was changed after the player walked away from its kiosk.")
		return
	_stall_desk(world)
	world.call("_open_stall_desk")
	panel.call("_choose","price_premium")
	var cash_now: int = int(world.life.s["stats"]["money"])
	var focus_now: int = int(world.life.s["focus"])
	var rng_now: int = int(world.life.s["seed"])
	panel.confirm_button.pressed.emit()
	var selected: Dictionary = StallEconomy.record(world.life)
	var sign_state: Dictionary = world.stage29_diagnostics()
	if panel.mode != "receipt" or \
			int(world.life.s["stats"]["money"]) != cash_now or \
			int(world.life.s["focus"]) != focus_now-1 or \
			int(world.life.s["seed"]) != rng_now or \
			str(selected.get("pricing","")) != "premium" or \
			not bool(sign_state.get("installed",false)) or \
			not bool(sign_state.get("read_only",false)) or \
			str(sign_state.get("pricing","")) != "premium" or \
			absf(float(sign_state.get("receipt_factor",0.0))-1.22) > 0.0001 or \
			int(sign_state.get("demand_shift",99)) != -2 or \
			not str(world.stall_sign.details.text).contains("PRICE: PREMIUM"):
		_fail("A real signed price policy failed to update the owned public 3D stall sign.")
		return
	var saved_price: String = JSON.stringify(world.life.s)
	panel.confirm_button.pressed.emit()
	world.call("_confirm_stall_action")
	if JSON.stringify(world.life.s) != saved_price:
		_fail("Physical pricing confirmation could be replayed.")
		return
	panel.close_button.pressed.emit()
	world.call("_open_stall_desk")
	panel.call("_choose","price_value")
	if panel.mode != "dashboard" or JSON.stringify(world.life.s) != saved_price:
		_fail("A second pricing change in the same week was not rejected.")
		return
	panel.close_button.pressed.emit()
	world.life.end_week()
	if int(world.life.s["week"]) != 2 or not bool(world.life.stall_quote("price_value").get("allowed",false)):
		_fail("Player cannot reconsider posted price in the following week.")
		return
	world.stall_sign.sync_state(world.life)
	_stall_desk(world)
	world.call("_open_stall_desk")
	panel.call("_choose","price_value")
	panel.confirm_button.pressed.emit()
	if str(StallEconomy.record(world.life).get("pricing","")) != "value" or \
			not str(world.stall_sign.details.text).contains("PRICE: VALUE"):
		_fail("New-week price change failed to persist on the physical 3D notice.")
		return
	panel.close_button.pressed.emit()
	# Pay the EXISTING real source shop for inventory; no fixture stock
	# magically appears in the publicly navigable 3D market.
	var paid_basic_before: int = int(world.life.s["street"]["inventory"]["basic"])
	var cash_before_purchase: int = int(world.life.s["stats"]["money"])
	var purchase: String = world.life.street_action("buy_basic")
	world.market_stock_display.sync_state(world.life)
	var paid_basic_after: int = int(world.life.s["street"]["inventory"]["basic"])
	if not purchase.contains("Eight goods bundles bought") or \
			paid_basic_after != paid_basic_before+8 or \
			int(world.life.s["stats"]["money"]) >= cash_before_purchase or \
			int(world.stage23_diagnostics().get("owned_basic",-1)) != paid_basic_after:
		_fail("Paid shop inventory did not enter the actual 3D stock display.")
		return
	var owned_before_sale: int = paid_basic_after+int(world.life.s["street"]["inventory"]["quality"])
	var sold_before: int = int(world.life.s["street"]["units_sold"])
	var income_before: int = int(world.life.s["stats"]["money"])
	var sale_result: String = world.life.stall_action("sell_stall")
	world.market_stock_display.sync_state(world.life)
	var sold_now: int = int(world.life.s["street"]["units_sold"])-sold_before
	var owned_after_sale: int = int(world.life.s["street"]["inventory"]["basic"])+int(world.life.s["street"]["inventory"]["quality"])
	if not sale_result.contains("VALUE prices") or sold_now < 1 or \
			owned_before_sale-owned_after_sale != sold_now or \
			int(world.life.s["stats"]["money"]) <= income_before or \
			int(world.stage23_diagnostics().get("owned_basic",-1)) != int(world.life.s["street"]["inventory"]["basic"]):
		_fail("Real priced sale failed to conserve paid stock, cash receipts or 3D parcels.")
		return
	# Closing a tenancy leaves owned stock intact but disables all price
	# incentives; there is no ongoing stall-based receipt bonus.
	var owned_before_close: String = JSON.stringify(world.life.s["street"]["inventory"])
	world.life.stall_action("close")
	if StallEconomy.pricing_mode(world.life) != "standard" or \
			bool(StallEconomy.record(world.life).get("active",true)) or \
			JSON.stringify(world.life.s["street"]["inventory"]) != owned_before_close:
		_fail("Closing the stall left an unlicensed price advantage or erased paid stock.")
		return
	world.free()
	print("STAGE29 PASS: posted pricing needs physical lease and finite time.")
	print("Read-only quote, exact two RNG rolls, same stock, correct sales cash, 3D sign.")
	print("Persistence, migration, stale vendor quote, weekly lock, cancellation and closure verified.")
	quit(0)
