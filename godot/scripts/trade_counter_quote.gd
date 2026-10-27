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
		"cash_cost":price,"price_index":index,"discounted":discounted,
		"phase":str(s.get("economy",{}).get("phase","steady")),
		"credit_terms":str(s.get("city",{}).get("market_society",{}).get("credit_terms","ordinary")),
		"warning":"All later customer demand, receipts and social consequences remain uncertain."}
	if action == "sell":
		# True source RNG determines demand (bounded 1–6), then preferentially
		# exhausts basic goods. No fabricated fixed sale proceeds forecast.
		data["possible_units_low"] = mini(1,basic+quality)
		data["possible_units_high"] = mini(6,basic+quality)
		data["price"] = "Variable: 1–6 units of demand, subject to stock and market conditions."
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
		"actual":true}
