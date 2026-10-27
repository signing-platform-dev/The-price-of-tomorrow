extends SceneTree
## Stage 30: paid FIFO physical-stock provenance and noncash gross margin.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(reason: String) -> void:
	push_error("STAGE30 FAIL: "+reason)
	quit(1)

func _verify() -> void:
	var life := LifeState.new()
	life.new_game("STAGE30-FIFO","working")
	life.travel("market")
	life.s["stats"]["money"] = 4000
	var initial_cash: int = int(life.s["stats"]["money"])
	var initial_rng: int = int(life.s["seed"])
	var buy_quote: Dictionary = TradeCounterQuote.preview(life,"buy_basic")
	var buy_cost: int = int(buy_quote["cash_cost"])
	var buy: String = life.street_action("buy_basic")
	var saved: Dictionary = MarketStockCost.snapshot(life)
	var account: Dictionary = MarketStockCost.record(life)
	if not buy.contains("Eight goods bundles bought") or \
			int(life.s["street"]["inventory"]["basic"]) != 8 or \
			int(life.s["stats"]["money"]) != initial_cash-buy_cost or \
			int(life.s["seed"]) != initial_rng or \
			int(saved["known_owned_units"]) != 8 or \
			int(saved["known_owned_cost"]) != buy_cost or \
			int(saved["unknown_owned_units"]) != 0 or \
			account["basic"].size() != 1:
		_fail("True cash purchase did not conserve paid stock and exact acquisition cost.")
		return
	var before_look: String = JSON.stringify(life.s)
	var read_only: Dictionary = MarketStockCost.snapshot(life)
	if JSON.stringify(life.s) != before_look or \
			not bool(read_only.get("not_a_cash_balance",false)):
		_fail("Simply inspecting purchase costs mutated saved finances or ownership.")
		return
	life.save_game()
	var loaded := LifeState.new()
	if int(MarketStockCost.snapshot(loaded)["known_owned_cost"]) != buy_cost or \
			int(MarketStockCost.snapshot(loaded)["known_owned_units"]) != 8:
		_fail("Cost provenance did not survive an actual saved-life reload.")
		return
	# The canonical sale chooses customer demand with the original two RNG
	# draws. Cost consumption changes neither RNG draw nor sale receipts.
	var before_sale_cash: int = int(life.s["stats"]["money"])
	var before_sale_seed: int = int(life.s["seed"])
	var original: LifeState = LifeState.new()
	original.s = life.s.duplicate(true)
	var sold_before: int = int(life.s["street"]["units_sold"])
	var market_sale: String = life.street_action("sell")
	var baseline_sale: String = original.street_action("sell")
	var true_units: int = int(life.s["street"]["units_sold"])-sold_before
	var last: Dictionary = MarketStockCost.snapshot(life)["last_sale"]
	var cash_receipts: int = int(life.s["stats"]["money"])-before_sale_cash
	if not market_sale.contains("Sold") or baseline_sale != market_sale or \
			int(life.s["seed"]) == before_sale_seed or \
			int(last.get("units",-1)) != true_units or \
			int(last.get("known_cost",0)) <= 0 or \
			int(last.get("receipts",-1)) != cash_receipts or \
			not bool(last.get("cost_complete",false)) or \
			int(last.get("gross_margin",0)) != cash_receipts-int(last["known_cost"]) or \
			bool(last.get("gross_margin_is_net_profit",true)) or \
			int(life.s["street"]["inventory"]["basic"]) != 8-true_units:
		_fail("Genuine sales did not consume owned FIFO cost without changing existing receipts, stock or RNG.")
		return
	# A second differently priced batch must stay behind the earlier lot
	# until all older goods have physically sold; exact batch costs add up.
	var basis := LifeState.new()
	basis.new_game("STAGE30-LAYERED-COST","working")
	basis.travel("market")
	basis.s["stats"]["money"] = 9000
	basis.street_action("buy_basic")
	var first_cost: int = int(MarketStockCost.record(basis)["basic"][0]["cost"])
	basis.s["economy"]["price_index"] = 1.70
	basis.s["focus"] = 5
	var second_price: int = int(TradeCounterQuote.preview(basis,"buy_basic")["cash_cost"])
	basis.street_action("buy_basic")
	var lots: Array = MarketStockCost.record(basis)["basic"]
	if lots.size() != 2 or int(lots[0]["cost"]) != first_cost or \
			int(lots[1]["cost"]) != second_price:
		_fail("Separate purchases at different prices were flattened into fictional average cost.")
		return
	var layered_rng: int = int(basis.s["seed"])
	MarketStockCost.prepare(basis)
	basis.s["street"]["inventory"]["basic"] = int(basis.s["street"]["inventory"]["basic"])-8
	var taken: Dictionary = MarketStockCost.consume(basis,8,0,"sale",400)
	if int(taken.get("known_cost",-1)) != first_cost or \
			int(taken.get("unknown_units",-1)) != 0 or \
			MarketStockCost.record(basis)["basic"].size() != 1 or \
			int(MarketStockCost.record(basis)["basic"][0]["cost"]) != second_price or \
			int(basis.s["seed"]) != layered_rng:
		_fail("FIFO cost valuation changed original paid batch order or added RNG draws.")
		return
	# Three separate months of physical stock are not required; the already
	# existing canonical four-week spoilage uses owned units and removes
	# their acquisition cost without making a second cash transaction.
	var spoils := LifeState.new()
	spoils.new_game("STAGE30-SPOILAGE","working")
	spoils.travel("market")
	spoils.s["stats"]["money"] = 9000
	spoils.street_action("buy_basic")
	spoils.s["focus"] = 5
	spoils.street_action("buy_basic")
	for i in range(3):
		spoils.end_week()
	var waste: Dictionary = MarketStockCost.snapshot(spoils)
	var last_waste: Dictionary = waste.get("last_waste",{})
	if int(spoils.s["week"]) != 4 or \
			int(last_waste.get("units",-1)) != 1 or \
			int(last_waste.get("known_cost",0)) < 1 or \
			int(waste["lifetime_known_cost_spoiled"]) != int(last_waste["known_cost"]) or \
			int(last_waste.get("receipts",-1)) != 0:
		_fail("Unavoidable physical spoilage was booked as free stock, lost money or a sale.")
		return
	# Older save: stock already belongs to the player, but historic costs
	# cannot be reconstructed from a short cash ledger. Mark it UNKNOWN.
	var legacy := LifeState.new()
	legacy.s = life.s.duplicate(true)
	legacy.s["street"]["inventory"]["basic"] = 3
	legacy.s["street"]["inventory"]["quality"] = 0
	legacy.s["street"].erase("stock_cost_basis")
	var legacy_cash: int = int(legacy.s["stats"]["money"])
	var legacy_seed: int = int(legacy.s["seed"])
	legacy._migrate_street()
	var unknown: Dictionary = MarketStockCost.snapshot(legacy)
	if int(unknown["unknown_owned_units"]) != 3 or \
			int(unknown["known_owned_cost"]) != 0 or \
			int(legacy.s["stats"]["money"]) != legacy_cash or \
			int(legacy.s["seed"]) != legacy_seed:
		_fail("Migrating owned historic stock fabricated acquisition cash or a cost basis.")
		return
	legacy.s["focus"] = 5
	legacy.street_action("sell")
	var incomplete: Dictionary = MarketStockCost.snapshot(legacy)["last_sale"]
	if int(incomplete.get("unknown_units",0)) == 0 or \
			bool(incomplete.get("cost_complete",true)) or \
			int(MarketStockCost.snapshot(legacy)["verified_sale_count"]) != 0:
		_fail("Selling unknown-cost legacy goods was misreported as fully verified gross margin.")
		return
	# An invalid old subledger must be quarantined as unknown, never as a
	# guessed purchase price or refunded invoice.
	var damaged := LifeState.new()
	damaged.s = basis.s.duplicate(true)
	damaged.s["street"]["stock_cost_basis"]["basic"] = [{"qty":9,"cost":"guess","id":-7}]
	var prior_money: int = int(damaged.s["stats"]["money"])
	var physical: String = JSON.stringify(damaged.s["street"]["inventory"])
	MarketStockCost.migrate(damaged.s["street"])
	var preserved: Dictionary = MarketStockCost.snapshot(damaged)
	if not bool(preserved.get("contains_disputed_prior",false)) or \
			int(preserved["known_owned_cost"]) != 0 or \
			JSON.stringify(damaged.s["street"]["inventory"]) != physical or \
			int(damaged.s["stats"]["money"]) != prior_money:
		_fail("Corrupt historical cost records fabricated stock value or altered paid inventory.")
		return
	# Deferred cooperative stock: deposit + balance together become actual
	# acquisition cost ON DELIVERY, never when a promise is signed.
	var deferred := LifeState.new()
	deferred.new_game("STAGE30-PAID-FORWARD","working")
	deferred.travel("market")
	deferred.s["stats"]["money"] = 3000
	deferred.street_action("join_coop")
	var terms: Dictionary = deferred.forward_order_quote("reserve_quality")
	deferred.forward_order_action("reserve_quality")
	var contracted_cost: int = int(terms.get("total",0))
	var before_delivery: Dictionary = MarketStockCost.snapshot(deferred)
	if int(before_delivery["known_owned_units"]) != 0 or \
			int(before_delivery["known_owned_cost"]) != 0:
		_fail("Forward-order deposit created costed inventory before physical delivery.")
		return
	deferred.end_week()
	deferred.s["stats"]["money"] = 3000
	deferred.end_week()
	var acquired: Dictionary = MarketStockCost.snapshot(deferred)
	if int(acquired["known_owned_units"]) != 8 or \
			int(acquired["known_owned_cost"]) != contracted_cost or \
			int(deferred.s["street"]["inventory"]["quality"]) != 8 or \
			int(acquired["unknown_owned_units"]) != 0:
		_fail("Real forward delivery did not attribute fully paid stock acquisition cost.")
		return
	print("STAGE30 PASS: exact paid FIFO stock, real sale COGS and unknown legacy basis.")
	print("Source cash/RNG conserved; physical spoilage and delayed cooperative lots verified.")
	quit(0)
