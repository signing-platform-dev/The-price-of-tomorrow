extends RefCounted
class_name StallEconomy
## Stage 25: optional physical trading-stall occupancy with recurring cash
## costs, arrears and possible closure. No RNG, no hidden passive income.
const REGISTRATION_BASE := 90
const WEEKLY_RENT_BASE := 42
const STALL_BONUS_DEMAND := 1
const EVICTION_MISSED_WEEKS := 2
# Stage 29: strategic posted price versus customers willing to buy. Original
# standard pricing and two RNG rolls are kept unchanged for older saves.
const PRICE_FACTORS := {"value":0.88,"standard":1.0,"premium":1.22}
const DEMAND_SHIFTS := {"value":1,"standard":0,"premium":-2}
const PRICE_ACTIONS := {"price_value":"value","price_standard":"standard","price_premium":"premium"}

static func initial() -> Dictionary:
	return {"active":false,"start_week":0,"last_charged_week":0,
		"paid_weeks":0,"missed_weeks":0,"arrears":0,"lifetime_rent":0,
		"lifetime_registration":0,"closed_week":0,"evictions":0,
		"history":[],"display_priority":"basic","last_display_week":0,"display_changes":0,
		"pricing":"standard","last_pricing_week":0,"pricing_changes":0,
		"stocktakes":0,"last_stocktake_week":0,"last_stocktake":{}}

static func migrate(street: Dictionary) -> void:
	if not street.has("market_stall") or not street["market_stall"] is Dictionary:
		street["market_stall"] = initial()
	var record: Dictionary = street["market_stall"]
	for key in initial():
		if not record.has(key):
			record[key] = initial()[key]
	if not PRICE_FACTORS.has(str(record.get("pricing","standard"))):
		record["pricing"] = "standard"
	for field in ["last_pricing_week","pricing_changes"]:
		if not record[field] is int and not record[field] is float:
			record[field] = 0

static func record(state: LifeState) -> Dictionary:
	var street: Dictionary = state.s.get("street",{})
	migrate(street)
	return street["market_stall"]

static func pricing_mode(state: LifeState) -> String:
	if state == null:
		return "standard"
	var stall: Dictionary = record(state)
	if not bool(stall.get("active",false)):
		return "standard"
	var mode: String = str(stall.get("pricing","standard"))
	return mode if PRICE_FACTORS.has(mode) else "standard"

static func price_factor(state: LifeState) -> float:
	return float(PRICE_FACTORS[pricing_mode(state)])

static func demand_shift(state: LifeState) -> int:
	return int(DEMAND_SHIFTS[pricing_mode(state)])

static func pricing_terms(state: LifeState, mode: String) -> Dictionary:
	var selected: String = mode if PRICE_FACTORS.has(mode) else "standard"
	return {"mode":selected,"sales_receipt_factor":float(PRICE_FACTORS[selected]),
		"customer_demand_delta":int(DEMAND_SHIFTS[selected]),
		"extra_rng_draws":0,"price_is_guaranteed_sale":false}

static func weekly_rent(index: float) -> int:
	return maxi(1,roundi(float(WEEKLY_RENT_BASE)*index))

static func registration(index: float) -> int:
	return maxi(1,roundi(float(REGISTRATION_BASE)*index))

static func availability(state: LifeState, operation: String) -> String:
	if state == null or not state.is_alive():
		return "This finite life has ended."
	if str(state.s.get("active_event","")) != "":
		return "Resolve the pending event first."
	if str(state.s.get("district","")) != "market":
		return "Visit the physical Old Market stall."
	if int(state.s.get("focus",0)) < 1:
		return "No time remains this week."
	var stall: Dictionary = record(state)
	var money: int = int(state.s["stats"]["money"])
	if operation == "lease":
		if bool(stall["active"]):
			return "This stall is already leased."
		if int(stall["arrears"]) > 0:
			return "Outstanding stall arrears must be settled before a new lease."
		var index: float = float(state.s["economy"]["price_index"])
		var price: int = registration(index)+weekly_rent(index)
		if money < price:
			return "Insufficient NC %d for registration and first week's occupancy." % price
	elif operation == "close":
		if not bool(stall["active"]):
			return "No active stall tenancy to terminate."
		# Voluntarily shutting the leased stall must not silently discard
		# a real employee's wages or their contractual notice compensation.
		# Avoid a circular StallEconomy <-> StallWorkforce class reference:
		# their saved contract is authoritative for this availability gate.
		var employee: Dictionary = state.s.get("street",{}).get("stall_workforce",{})
		if bool(employee.get("active",false)):
			return "End the employee contract and pay agreed notice/wages before voluntarily surrendering this shop."
	elif operation == "settle":
		if int(stall["arrears"]) <= 0:
			return "There are no unpaid stall rent obligations."
		if money < int(stall["arrears"]):
			return "Insufficient cash to settle NC %d in stall arrears." % int(stall["arrears"])
	elif operation == "display_quality" or operation == "display_basic":
		if not bool(stall["active"]):
			return "A current lease is required to arrange this physical stall."
		if int(stall["last_display_week"]) == int(state.s["week"]):
			return "You already rearranged this stall during this week."
		var desired: String = "quality" if operation == "display_quality" else "basic"
		if str(stall["display_priority"]) == desired:
			return "The stall already uses that display priority."
	elif operation == "stocktake":
		if not bool(stall["active"]):
			return "Lease the actual stall before conducting a formal stock count."
		if int(stall.get("last_stocktake_week",0)) == int(state.s["week"]):
			return "A stocktake has already been recorded for this week."
	elif PRICE_ACTIONS.has(operation):
		if not bool(stall["active"]):
			return "You must lease a real stall before choosing posted prices."
		if int(stall.get("last_pricing_week",0)) == int(state.s["week"]):
			return "Posted prices can be revised only once per week."
		var wanted: String = str(PRICE_ACTIONS[operation])
		if str(stall.get("pricing","standard")) == wanted:
			return "These prices are already posted at your stall."
	elif operation == "sell_stall":
		if not bool(stall["active"]):
			return "Lease a physical stall before selling from it."
		if int(state.s["street"]["inventory"]["basic"])+int(state.s["street"]["inventory"]["quality"]) <= 0:
			return "The stall has no owned stock to sell."
	else:
		return "Unknown market tenancy operation."
	return ""

static func quote(state: LifeState, operation: String) -> Dictionary:
	var stall: Dictionary = record(state)
	var index: float = float(state.s["economy"]["price_index"])
	var rent: int = weekly_rent(index)
	var register: int = registration(index)
	return {"action":operation,"allowed":availability(state,operation) == "",
		"reason":availability(state,operation),
		"week":int(state.s["week"]), "rent":rent,
		"registration":register,
		"initial_payment":rent+register,"arrears":int(stall["arrears"]),
		"active":bool(stall["active"]),"missed_weeks":int(stall["missed_weeks"]),
		"lifetime_rent":int(stall["lifetime_rent"]),
		"money":int(state.s["stats"]["money"]),"focus":int(state.s["focus"]),
		"basic":int(state.s["street"]["inventory"]["basic"]),
		"quality":int(state.s["street"]["inventory"]["quality"]),
		"evictions":int(stall["evictions"]),
		"last_charged_week":int(stall["last_charged_week"]),
		"display_priority":str(stall["display_priority"]),
		"pricing":str(stall.get("pricing","standard")),
		"pricing_factor":price_factor(state),
		"pricing_demand_shift":demand_shift(state),
		"requested_pricing":str(PRICE_ACTIONS.get(operation,"")),
		"requested_pricing_terms":pricing_terms(state,str(PRICE_ACTIONS.get(operation,"standard"))),
		"last_pricing_week":int(stall.get("last_pricing_week",0)),
		"pricing_changes":int(stall.get("pricing_changes",0)),
		"stock_basis":MarketStockCost.snapshot(state) if operation == "stocktake" else {},
		"last_stocktake_week":int(stall.get("last_stocktake_week",0)),
		"stocktake_count":int(stall.get("stocktakes",0)),
		"last_display_week":int(stall["last_display_week"]),
		"price_index":index,
		"signature":signature(state),
		"no_guaranteed_income":true}

static func signature(state: LifeState) -> String:
	var s: Dictionary = state.s
	return JSON.stringify({"week":s.get("week"),"money":s["stats"].get("money"),
		"focus":s.get("focus"),"district":s.get("district"),
		"alive":state.is_alive(),"event":s.get("active_event"),
		"stock":s["street"].get("inventory"),"stall":record(state).duplicate(true),
		"cost_basis":MarketStockCost.snapshot(state),
		"index":s["economy"].get("price_index"),
		"phase":s["economy"].get("phase"),
		"credit":s["city"].get("market_society",{}).get("credit_terms")})

static func _record_note(stall: Dictionary, week: int, message: String) -> void:
	stall["history"].push_front({"week":week,"text":message})
	if stall["history"].size() > 36:
		stall["history"].resize(36)

static func execute(state: LifeState, operation: String) -> String:
	var reason: String = availability(state,operation)
	if reason != "":
		return reason
	var s: Dictionary = state.s
	var stall: Dictionary = record(state)
	var week: int = int(s["week"])
	var cost: int = 0
	var message := ""
	if operation == "lease":
		var index: float = float(s["economy"]["price_index"])
		var initial_rent: int = weekly_rent(index)
		var permit: int = registration(index)
		cost = permit+initial_rent
		s["stats"]["money"] = int(s["stats"]["money"])-cost
		state._ledger("Market stall registration",-permit)
		state._ledger("First market stall rent",-initial_rent)
		stall["active"] = true
		stall["start_week"] = week
		stall["last_charged_week"] = week
		stall["paid_weeks"] = int(stall["paid_weeks"])+1
		stall["missed_weeks"] = 0
		stall["display_priority"] = "basic"
		stall["last_display_week"] = 0
		stall["pricing"] = "standard"
		stall["last_pricing_week"] = 0
		stall["lifetime_rent"] = int(stall["lifetime_rent"])+initial_rent
		stall["lifetime_registration"] = int(stall["lifetime_registration"])+permit
		message = "You registered the stall for NC %d and paid NC %d initial rent. Future weeks charge inflation-indexed rent; demand remains uncertain." % [permit,initial_rent]
	elif operation == "display_quality" or operation == "display_basic":
		var priority: String = "quality" if operation == "display_quality" else "basic"
		stall["display_priority"] = priority
		stall["last_display_week"] = week
		stall["display_changes"] = int(stall["display_changes"])+1
		message = "You spent one time unit rearranging your owned stock: %s first. Total demand is unchanged; this does not guarantee a sale or create goods." % ("quality" if priority == "quality" else "everyday")
	elif operation == "stocktake":
		# A genuine inventory count: cost lots reconcile to ACTUAL held
		# stock, never to imaginary deliveries, sale receipts or prices.
		# It uses time, not money, and records an auditable frozen snapshot.
		MarketStockCost.prepare(state)
		var counts: Dictionary = MarketStockCost.snapshot(state)
		stall["last_stocktake_week"] = week
		stall["stocktakes"] = int(stall.get("stocktakes",0))+1
		stall["last_stocktake"] = {
			"week":week,"basic":int(s["street"]["inventory"].get("basic",0)),
			"quality":int(s["street"]["inventory"].get("quality",0)),
			"verified_cost":int(counts.get("known_owned_cost",0)),
			"unknown_units":int(counts.get("unknown_owned_units",0)),
			"unreconciled_units":int(counts.get("unreconciled_quantity",0))}
		message = "Physical stocktake completed: %d everyday and %d quality bundles OWNED; NC %d in verified paid acquisition costs, %d units with unknown historic costs. No stock, customer, money or profit was created." % [
			int(stall["last_stocktake"]["basic"]),int(stall["last_stocktake"]["quality"]),
			int(stall["last_stocktake"]["verified_cost"]),int(stall["last_stocktake"]["unknown_units"])]
	elif PRICE_ACTIONS.has(operation):
		var chosen_mode: String = str(PRICE_ACTIONS[operation])
		stall["pricing"] = chosen_mode
		stall["last_pricing_week"] = week
		stall["pricing_changes"] = int(stall.get("pricing_changes",0))+1
		var terms: Dictionary = pricing_terms(state,chosen_mode)
		message = "You spent one finite time unit posting %s prices: %.0f%% of usual per-unit receipts and %+d interested customers on the SAME demand draw. Only real owned bundles can sell, and no future revenue is guaranteed." % [
			chosen_mode.to_upper(),100.0*float(terms["sales_receipt_factor"]),int(terms["customer_demand_delta"])]
	elif operation == "close":
		stall["active"] = false
		stall["pricing"] = "standard"
		stall["closed_week"] = week
		stall["missed_weeks"] = 0
		message = "You gave up the stall. No future rent is billed; existing unpaid arrears remain owed."
	elif operation == "settle":
		cost = int(stall["arrears"])
		s["stats"]["money"] = int(s["stats"]["money"])-cost
		state._ledger("Market stall arrears settled",-cost)
		stall["arrears"] = 0
		stall["missed_weeks"] = 0
		message = "You cleared NC %d in documented unpaid stall rent. No inventory or income was created." % cost
	else:
		# This route is deliberately separated: lease/close/settle operations
		# never re-sample customer demand; a stall sale uses the unchanged
		# street 'sell' transaction, with only +1 possible demand unit while
		# the lease is active.
		return state.street_action("sell")
	s["focus"] = int(s["focus"])-1
	_record_note(stall,week,message)
	state._remember(message,"career")
	state.save_game()
	return message

static func charge_week(state: LifeState) -> String:
	var stall: Dictionary = record(state)
	var week: int = int(state.s["week"])
	if not bool(stall["active"]) or int(stall["last_charged_week"]) >= week:
		return ""
	var rent: int = weekly_rent(float(state.s["economy"]["price_index"]))
	var due: int = rent+int(stall["arrears"])
	var cash: int = int(state.s["stats"]["money"])
	stall["last_charged_week"] = week
	var message := ""
	if cash >= due:
		state.s["stats"]["money"] = cash-due
		state._ledger("Market stall rent and arrears",-due)
		stall["lifetime_rent"] = int(stall["lifetime_rent"])+due
		stall["paid_weeks"] = int(stall["paid_weeks"])+1
		stall["arrears"] = 0
		stall["missed_weeks"] = 0
		message = "Stall rent and arrears NC %d paid. Ongoing occupancy is not guaranteed income." % due
	else:
		stall["arrears"] = due
		stall["missed_weeks"] = int(stall["missed_weeks"])+1
		message = "Unable to pay NC %d stall obligations; recorded arrears are NC %d." % [
			rent,int(stall["arrears"])]
		if int(stall["missed_weeks"]) >= EVICTION_MISSED_WEEKS:
			stall["active"] = false
			stall["pricing"] = "standard"
			stall["closed_week"] = week
			stall["evictions"] = int(stall["evictions"])+1
			state._effects({"stress":3,"trust":-1})
			message += " Occupancy terminated after repeated missed rent; goods remain yours, and arrears remain owed."
	_record_note(stall,week,message)
	state._remember(message,"finance")
	return message

## Stage 27 / compact Phase A: source-bound, read-only market cash book.
## This is NOT net profit; stock purchased and held is not a settled expense.
static func market_books(state: LifeState, weeks: int = 8) -> Dictionary:
	if state == null:
		return {}
	var to_week: int = int(state.s.get("week",1))
	var from_week: int = maxi(1,to_week-maxi(1,weeks)+1)
	var totals: Dictionary = {"sales":0,"purchases":0,"registration":0,"rent":0,"cooperative":0,"supplier":0,"payroll":0,"customer_refunds":0}
	var entries: Array = []
	var raw_ledger: Array = state.s.get("finance",{}).get("ledger",[])
	for record_line in raw_ledger:
		if not record_line is Dictionary:
			continue
		var at_week: int = int(record_line.get("week",0))
		if at_week < from_week or at_week > to_week:
			continue
		var description: String = str(record_line.get("text",""))
		var kind: String = ""
		match description:
			"Stall receipts":
				kind = "sales"
			"Street: buy_basic","Street: buy_quality":
				kind = "purchases"
			"Market stall registration":
				kind = "registration"
			"First market stall rent","Market stall rent and arrears","Market stall arrears settled":
				kind = "rent"
			"Street: join_coop":
				kind = "cooperative"
			"Documented customer refund":
				kind = "customer_refunds"
			"Stall worker payroll and arrears","Unpaid stall worker wages settled","Stall assistant separation payment":
				kind = "payroll"
		# Stage 28 deposits and final payments are actual supplier cash outflow.
		# Do not treat an outstanding balance as already paid or as profit.
		if description == "Forward supplier extension fee" or (description.begins_with("Forward ") and (description.ends_with(" stock deposit") or description.ends_with(" stock balance"))):
			kind = "supplier"
		if kind == "":
			continue
		var value: int = int(record_line.get("amount",0))
		# Never estimate receipts or invent book entries from current stock.
		totals[kind] = int(totals[kind])+value
		if entries.size() < 8:
			entries.append({"week":at_week,"name":description,"amount":value})
	var cash_movement: int = 0
	for category in totals:
		cash_movement += int(totals[category])
	var street: Dictionary = state.s.get("street",{})
	var inventory: Dictionary = street.get("inventory",{})
	var stall: Dictionary = street.get("market_stall",{})
	var personnel: Dictionary = street.get("stall_workforce",{})
	var supplier: Dictionary = street.get("supplier_commitment",{})
	var pending: Dictionary = supplier.get("pending",{})
	return {"from_week":from_week,"to_week":to_week,"totals":totals,
		"market_cash_movement":cash_movement,"entries":entries,
		"ledger_capped":raw_ledger.size() >= 80,
		"unpaid_arrears":int(stall.get("arrears",0)),
		"unpaid_supplier_balance":int(pending.get("balance",0)),
		"unpaid_worker_wages":int(personnel.get("arrears",0)),
		"worker_contract_active":bool(personnel.get("active",false)),
		"supplier_due_week":int(pending.get("due_week",0)),
		"supplier_order_quality":str(pending.get("quality","")),
		"supplier_contract_pending":not pending.is_empty(),
		"owned_basic":int(inventory.get("basic",0)),
		"owned_quality":int(inventory.get("quality",0)),
		"active_lease":bool(stall.get("active",false)),
		"cash_not_profit":true}
