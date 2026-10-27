extends RefCounted
class_name MarketSupplierCommitment
## Stage 28: a real forward-stock obligation, not free inventory or passive income.
## One agreed eight-bundle order at a time. The cooperative locks today's
## discounted price in exchange for a nonrefundable 25% deposit. Delivery
## two weeks later requires the remaining balance AFTER household and rent.
const UNITS := 8
const LEAD_WEEKS := 2
const DEPOSIT_SHARE := 0.25
const DEFAULT_COOLDOWN_WEEKS := 4
const BASE_PRICE := {"basic":180,"quality":270}

static func initial() -> Dictionary:
	return {"pending":{}, "next_id":1, "delivered":0,
		"defaulted":0,"cancelled":0,"blocked_until_week":0,"history":[]}

static func migrate(street: Dictionary) -> void:
	if not street.has("supplier_commitment") or not street["supplier_commitment"] is Dictionary:
		street["supplier_commitment"] = initial()
	var record: Dictionary = street["supplier_commitment"]
	for key in initial():
		if not record.has(key):
			record[key] = initial()[key]
	# Recover missing or malformed historical values without deleting a
	# legitimate saved contract or altering any actual cash/inventory.
	if not record["pending"] is Dictionary:
		record["pending"] = {}
	if not record["history"] is Array:
		record["history"] = []
	for numeric_key in ["next_id","delivered","defaulted","cancelled","blocked_until_week"]:
		if not record[numeric_key] is int and not record[numeric_key] is float:
			record[numeric_key] = initial()[numeric_key]

static func record(state: LifeState) -> Dictionary:
	# Migration lives in LifeState.load_game, not here; read-only quotes must
	# leave the entire canonical life and RNG fingerprint untouched.
	return state.s.get("street",{}).get("supplier_commitment",initial())

static func _price(state: LifeState, quality: String) -> int:
	var index: float = float(state.s["economy"]["price_index"])
	# Same two-stage rounding as the current cooperative counter purchase.
	return roundi(float(roundi(float(BASE_PRICE[quality])*index))*0.88)

static func availability(state: LifeState, action: String) -> String:
	if state == null or not state.is_alive():
		return "This life has ended."
	var s: Dictionary = state.s
	if str(s.get("active_event","")) != "":
		return "Resolve the open event before making a supplier commitment."
	if str(s.get("district","")) != "market":
		return "Visit the Old Market cooperative clerk."
	if int(s.get("focus",0)) < 1:
		return "This decision needs one remaining time unit."
	var pending: Dictionary = record(state).get("pending",{})
	if action == "cancel_order":
		if pending.is_empty():
			return "There is no forward order to cancel."
		if int(s["week"]) >= int(pending.get("due_week",0)):
			return "Delivery settlement is already due."
	elif ["reserve_basic","reserve_quality"].has(action):
		var blocked_until: int = int(record(state).get("blocked_until_week",0))
		if int(s["week"]) < blocked_until:
			return "The cooperative suspended new forward orders until Week %d after an unpaid balance." % blocked_until
		if not pending.is_empty():
			return "Settle or cancel your existing forward order first."
		if int(s["week"]) > int(s["street"].get("cooperative_until",0)):
			return "Join or renew the cooperative before reserving stock."
		var quality := "basic" if action == "reserve_basic" else "quality"
		var deposit := maxi(1,ceili(float(_price(state,quality))*DEPOSIT_SHARE))
		if int(s["stats"]["money"]) < deposit:
			return "The nonrefundable NC %d deposit is not affordable." % deposit
	else:
		return "Unknown forward-order operation."
	return ""

static func signature(state: LifeState) -> String:
	var s: Dictionary = state.s
	return JSON.stringify({"week":s.get("week"),"district":s.get("district"),
		"event":s.get("active_event"),"alive":state.is_alive(),
		"focus":s.get("focus"),"cash":s["stats"].get("money"),
		"price_index":s["economy"].get("price_index"),
		"cooperative_until":s["street"].get("cooperative_until"),
		"pending":record(state).get("pending",{}).duplicate(true),
		"blocked_until":record(state).get("blocked_until_week",0)})

static func quote(state: LifeState, action: String) -> Dictionary:
	if state == null:
		return {"action":action,"allowed":false,"reason":"This life has ended."}
	var reason := availability(state,action)
	var pending: Dictionary = record(state).get("pending",{})
	var quality := "basic" if action == "reserve_basic" else "quality"
	var total := _price(state,quality) if ["reserve_basic","reserve_quality"].has(action) else int(pending.get("price",0))
	var deposit := maxi(1,ceili(float(total)*DEPOSIT_SHARE)) if action != "cancel_order" else int(pending.get("deposit",0))
	return {"action":action,"allowed":reason == "","reason":reason,
		"signature":signature(state),"week":int(state.s["week"]),
		"cash":int(state.s["stats"]["money"]),"focus":int(state.s["focus"]),
		"quality":quality if action != "cancel_order" else str(pending.get("quality","")),
		"units":UNITS,"total":total,"deposit":deposit,"balance":total-deposit,
		"due_week":int(state.s["week"])+LEAD_WEEKS if action != "cancel_order" else int(pending.get("due_week",0)),
		"pending":pending.duplicate(true),
		"blocked_until_week":int(record(state).get("blocked_until_week",0)),
		"no_guaranteed_sale":true,"deposit_nonrefundable":true}

static func _note(book: Dictionary, week: int, message: String) -> void:
	book["history"].push_front({"week":week,"text":message})
	if book["history"].size() > 36:
		book["history"].resize(36)

static func execute(state: LifeState, action: String) -> String:
	var reason := availability(state,action)
	if reason != "":
		return reason
	var s: Dictionary = state.s
	var book: Dictionary = record(state)
	var week: int = int(s["week"])
	var message := ""
	if action == "cancel_order":
		var cancelled: Dictionary = book["pending"]
		book["pending"] = {}
		book["cancelled"] = int(book["cancelled"])+1
		message = "You cancelled order #%d. The NC %d deposit is forfeited; no goods arrived and no further balance is due." % [
			int(cancelled["id"]),int(cancelled["deposit"])]
	else:
		var terms := quote(state,action)
		var deposit: int = int(terms["deposit"])
		var quality: String = str(terms["quality"])
		s["stats"]["money"] = int(s["stats"]["money"])-deposit
		state._ledger("Forward %s stock deposit" % quality,-deposit)
		var number: int = int(book["next_id"])
		book["next_id"] = number+1
		book["pending"] = {"id":number,"quality":quality,"units":UNITS,
			"price":int(terms["total"]),"deposit":deposit,
			"balance":int(terms["balance"]),"ordered_week":week,
			"due_week":week+LEAD_WEEKS}
		message = "Forward order #%d: NC %d nonrefundable deposit paid for %d %s bundles. NC %d falls due in Week %d AFTER normal bills. Without that cash the order fails and the deposit is lost." % [
			number,deposit,UNITS,quality,int(terms["balance"]),week+LEAD_WEEKS]
	s["focus"] = int(s["focus"])-1
	_note(book,week,message)
	state._remember(message,"finance")
	state.save_game()
	return message

static func settle_week(state: LifeState) -> String:
	var s: Dictionary = state.s
	var book: Dictionary = record(state)
	var pending: Dictionary = book.get("pending",{})
	if pending.is_empty() or int(s["week"]) < int(pending.get("due_week",0)):
		return ""
	var due: int = int(pending["balance"])
	var id: int = int(pending["id"])
	var goods: String = str(pending["quality"])
	var message := ""
	# Clearing before any effects makes settlement idempotent if inspected
	# again in the same week, including a resumed historic save.
	book["pending"] = {}
	if int(s["stats"]["money"]) >= due:
		s["stats"]["money"] = int(s["stats"]["money"])-due
		s["street"]["inventory"][goods] = int(s["street"]["inventory"][goods])+UNITS
		s["street"]["orders"] = int(s["street"]["orders"])+1
		book["delivered"] = int(book["delivered"])+1
		state._ledger("Forward %s stock balance" % goods,-due)
		message = "Forward order #%d delivered %d paid %s bundles. NC %d balance settled. Sales remain uncertain, and unsold goods can deteriorate." % [
			id,UNITS,goods,due]
	else:
		book["defaulted"] = int(book["defaulted"])+1
		book["blocked_until_week"] = int(s["week"])+DEFAULT_COOLDOWN_WEEKS
		state._effects({"stress":2,"trust":-1})
		message = "Forward order #%d defaulted: NC %d balance unavailable after other bills. No stock delivered. The NC %d deposit is lost, trust suffered, and new forward orders are blocked until Week %d." % [
			id,due,int(pending["deposit"]),int(book["blocked_until_week"])]
	_note(book,int(s["week"]),message)
	state._remember(message,"finance")
	return message
