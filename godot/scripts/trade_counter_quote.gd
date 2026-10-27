extends RefCounted
class_name TradeCounterQuote
## Stage 24: deterministic read-only supplier quote / real transaction receipt.
## Never executes canonical trade or RNG. Purchases use exactly the same
## inflation/cooperative rounding as LifeState.street_action.
const ACTIONS := ["buy_basic","buy_quality","sell","join_coop"]
const BASE_PRICES := {"buy_basic":180,"buy_quality":270,"join_coop":95}

static func fingerprint(life: LifeState) -> String:
	if life == null:
		return ""
	var s: Dictionary = life.s
	# Full canonical state includes NPC/finance/economic constraints; transient
	# UI and camera coordinates are deliberately not part of the quote.
	return JSON.stringify({
		"week":s.get("week"),"alive":life.is_alive(),
		"district":s.get("district"),"event":s.get("active_event"),
		"focus":s.get("focus"),"money":s.get("stats",{}).get("money"),
		"stock":s.get("street",{}).get("inventory",{}),
		"stall_pricing":StallEconomy.record(life).duplicate(true),
		"staff_contract":StallWorkforce.snapshot(life),
		"actual_customer_cases":MarketCustomerReceipts.snapshot(life),
		"coop_until":s.get("street",{}).get("cooperative_until"),
		"price_index":s.get("economy",{}).get("price_index"),
		"phase":s.get("economy",{}).get("phase"),
		"credit":s.get("city",{}).get("market_society",{}).get("credit_terms","ordinary")
	})

static func preview(life: LifeState, action: String) -> Dictionary:
	if life == null or not ACTIONS.has(action):
		return {"allowed":false,"reason":"This is not a market-counter action."}
	var s: Dictionary = life.s
	var stock: Dictionary = s.get("street",{})
	var inventory: Dictionary = stock.get("inventory",{})
	var basic: int = int(inventory.get("basic",0))
	var quality: int = int(inventory.get("quality",0))
	var cash: int = int(s.get("stats",{}).get("money",0))
	var focus: int = int(s.get("focus",0))
	var week: int = int(s.get("week",0))
	var index: float = float(s.get("economy",{}).get("price_index",1.0))
	var discounted: bool = week <= int(stock.get("cooperative_until",0))
	var spend: int = 2 if action == "join_coop" else 1
	var listed: int = roundi(float(BASE_PRICES.get(action,0))*index)
	var price: int = roundi(float(listed)*0.88) if discounted and action.begins_with("buy_") else listed
	var eligible: String = life.street_availability(action)
	var data := {"allowed":eligible == "","reason":eligible,
		"action":action,"signature":fingerprint(life),
		"week":week,"cash":cash,"focus":focus,
		"basic":basic,"quality":quality,"time_cost":spend,
		"recorded_sales_before":int(stock.get("units_sold",0)),
		"cash_cost":price,"price_index":index,"discounted":discounted,
		"phase":str(s.get("economy",{}).get("phase","steady")),
		"credit_terms":str(s.get("city",{}).get("market_society",{}).get("credit_terms","ordinary")),
		"warning":"All later customer demand, receipts and social consequences remain uncertain."}
	if action == "sell":
		# Price quotes use mathematically possible customer numbers but do
		# NOT draw the source RNG, invent sale proceeds or guarantee a buyer.
		# Match LifeState's original climate and 1..7 cap exactly.
		var phase: String = str(s["economy"].get("phase","steady"))
		var climate: float = 0.79 if phase == "tight" else (1.16 if phase == "expanding" else 1.0)
		var licensed: bool = bool(StallEconomy.record(life).get("active",false))
		var stall_bonus: int = 1 if licensed else 0
		var price_delta: int = StallEconomy.demand_shift(life)
		var staff_bonus: int = StallWorkforce.customer_service_bonus(life)
		var low_interest: int = clampi(int(floor(3.0*climate))+stall_bonus+price_delta+staff_bonus,1,7)
		var high_interest: int = clampi(int(floor(6.999999*climate))+stall_bonus+price_delta+staff_bonus,1,7)
		data["possible_units_low"] = mini(low_interest,basic+quality)
		data["possible_units_high"] = mini(high_interest,basic+quality)
		data["posted_pricing"] = StallEconomy.pricing_mode(life)
		data["posted_price_factor"] = StallEconomy.price_factor(life)
		data["posted_demand_shift"] = price_delta
		data["worker_service_bonus"] = staff_bonus
		data["worker_role"] = str(StallWorkforce.snapshot(life).get("work_mode","counter"))
		data["worker_withholding_labor"] = bool(StallWorkforce.snapshot(life).get("active",false)) and staff_bonus == 0
		data["price"] = "Variable customers and actual paid-stock sales. No guaranteed cash receipts."
	elif action.begins_with("buy_"):
		data["units_to_receive"] = 8
		data["cash_after_purchase_only"] = cash-price
		data["unit_cost_approx"] = float(price)/8.0
	elif action == "join_coop":
		data["cooperative_week_end"] = week+12
		data["cash_after_fee_only"] = cash-price
	return data

static func receipt(before: Dictionary, life: LifeState, response: String) -> Dictionary:
	if life == null or before.is_empty():
		return {"committed":false}
	var s: Dictionary = life.s
	var inventory: Dictionary = s.get("street",{}).get("inventory",{})
	var old_basic: int = int(before.get("basic",0))
	var old_quality: int = int(before.get("quality",0))
	var old_cash: int = int(before.get("cash",0))
	var old_focus: int = int(before.get("focus",0))
	return {"committed":true,"action":str(before.get("action","")),
		"response":response,"week_before":int(before.get("week",0)),
		"week_after":int(s.get("week",0)),
		"cash_before":old_cash,"cash_after":int(s["stats"]["money"]),
		"cash_delta":int(s["stats"]["money"])-old_cash,
		"focus_before":old_focus,"focus_after":int(s.get("focus",0)),
		"focus_delta":int(s.get("focus",0))-old_focus,
		"basic_before":old_basic,"basic_after":int(inventory.get("basic",0)),
		"quality_before":old_quality,"quality_after":int(inventory.get("quality",0)),
		"units_sold":int(s.get("street",{}).get("units_sold",0)),
		"this_sale_units":maxi(0,int(s.get("street",{}).get("units_sold",0))-int(before.get("recorded_sales_before",0))) if str(before.get("action","")) == "sell" else 0,
		"this_sale_receipts":int(s["stats"]["money"])-old_cash if str(before.get("action","")) == "sell" else 0,
		"posted_pricing_on_sale":str(before.get("posted_pricing","standard")),
		"customer_ticket":MarketCustomerReceipts.snapshot(life).get("last_real_ticket",{}).duplicate(true) if str(before.get("action","")) == "sell" else {},
		"customer_open_claim":MarketCustomerReceipts.snapshot(life).get("oldest_unresolved",{}).duplicate(true) if str(before.get("action","")) == "sell" else {},
		"actual":true}
