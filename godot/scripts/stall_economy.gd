extends RefCounted
class_name StallEconomy
## Stage 25: optional physical trading-stall occupancy with recurring cash
## costs, arrears and possible closure. No RNG, no hidden passive income.
const REGISTRATION_BASE := 90
const WEEKLY_RENT_BASE := 42
const STALL_BONUS_DEMAND := 1
const EVICTION_MISSED_WEEKS := 2

static func initial() -> Dictionary:
	return {"active":false,"start_week":0,"last_charged_week":0,
		"paid_weeks":0,"missed_weeks":0,"arrears":0,"lifetime_rent":0,
		"lifetime_registration":0,"closed_week":0,"evictions":0,
		"history":[],"display_priority":"basic","last_display_week":0,"display_changes":0}

static func migrate(street: Dictionary) -> void:
	if not street.has("market_stall") or not street["market_stall"] is Dictionary:
		street["market_stall"] = initial()
	var record: Dictionary = street["market_stall"]
	for key in initial():
		if not record.has(key):
			record[key] = initial()[key]

static func record(state: LifeState) -> Dictionary:
	var street: Dictionary = state.s.get("street",{})
	migrate(street)
	return street["market_stall"]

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
		stall["lifetime_rent"] = int(stall["lifetime_rent"])+initial_rent
		stall["lifetime_registration"] = int(stall["lifetime_registration"])+permit
		message = "You registered the stall for NC %d and paid NC %d initial rent. Future weeks charge inflation-indexed rent; demand remains uncertain." % [permit,initial_rent]
	elif operation == "display_quality" or operation == "display_basic":
		var priority: String = "quality" if operation == "display_quality" else "basic"
		stall["display_priority"] = priority
		stall["last_display_week"] = week
		stall["display_changes"] = int(stall["display_changes"])+1
		message = "You spent one time unit rearranging your owned stock: %s first. Total demand is unchanged; this does not guarantee a sale or create goods." % ("quality" if priority == "quality" else "everyday")
	elif operation == "close":
		stall["active"] = false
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
	var totals: Dictionary = {"sales":0,"purchases":0,"registration":0,"rent":0,"cooperative":0,"supplier":0,"payroll":0}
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
