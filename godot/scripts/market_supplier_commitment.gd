extends RefCounted
class_name MarketSupplierCommitment
## Stage 28: a real forward-stock obligation, not free inventory or passive income.
## One agreed eight-bundle order at a time. The cooperative locks today's
## discounted price in exchange for a nonrefundable 25% deposit. Delivery
## two weeks later requires the remaining balance AFTER household and rent,
## unless the player has voluntarily prepaid it, sacrificing liquid cash NOW.
const UNITS := 8
const LEAD_WEEKS := 2
const DEPOSIT_SHARE := 0.25
const DEFAULT_COOLDOWN_WEEKS := 4
const EXTENSION_FEE_SHARE := 0.12
const EXTENSION_FEE_SHARE_TIGHT := 0.20
const EXTENSION_MIN_FEE := 10
const EXTENSION_MIN_TRUST_TIGHT := 4
const EXTENSION_WEEKS := 1
const BASE_PRICE := {"basic":180,"quality":270}

static func initial() -> Dictionary:
	return {"pending":{}, "next_id":1, "delivered":0,
		"defaulted":0,"cancelled":0,"blocked_until_week":0,
		"quarantined_pending":{},"history":[]}

static func migrate(street: Dictionary) -> void:
	if not street.has("supplier_commitment") or not street["supplier_commitment"] is Dictionary:
		street["supplier_commitment"] = initial()
	var record: Dictionary = street["supplier_commitment"]
	for key in initial():
		if not record.has(key):
			record[key] = initial()[key]
	# Recover missing or malformed historical values without deleting a
	# legitimate saved contract or altering any actual cash/inventory.
	if not record["history"] is Array:
		record["history"] = []
	if not record["quarantined_pending"] is Dictionary:
		record["quarantined_pending"] = {}
	for numeric_key in ["next_id","delivered","defaulted","cancelled","blocked_until_week"]:
		if not record[numeric_key] is int and not record[numeric_key] is float:
			record[numeric_key] = initial()[numeric_key]
	var raw_pending: Variant = record["pending"]
	var invalid: bool = not raw_pending is Dictionary
	if raw_pending is Dictionary and not raw_pending.is_empty():
		for field in ["id","quality","units","price","deposit","balance","due_week"]:
			if not raw_pending.has(field):
				invalid = true
		if not invalid:
			for numeric_field in ["id","units","price","deposit","balance","due_week"]:
				if not (raw_pending[numeric_field] is int or raw_pending[numeric_field] is float):
					invalid = true
			if not raw_pending["quality"] is String:
				invalid = true
		if not invalid:
			if not ["basic","quality"].has(str(raw_pending["quality"])) or \
					int(raw_pending["id"]) < 1 or int(raw_pending["units"]) != UNITS or \
					int(raw_pending["price"]) < 1 or int(raw_pending["deposit"]) < 1 or \
					int(raw_pending["balance"]) < 0 or int(raw_pending["due_week"]) < 1:
				invalid = true
	# Never guess how much a malformed historic contract owes, issue a
	# false credit, or let its old state crash the next weekly settlement.
	# Preserve its original bytes as a disputed record for later review.
	if invalid:
		if record["quarantined_pending"].is_empty():
			record["quarantined_pending"] = {
				"record":raw_pending.duplicate(true) if raw_pending is Dictionary or raw_pending is Array else raw_pending,
				"reason":"Incomplete historic supplier terms require manual reconciliation."}
			record["history"].push_front({"week":0,"text":"A saved supplier contract has incomplete terms. No payment or delivery has been invented; new forward orders are paused until reconciliation."})
		record["pending"] = {}

static func record(state: LifeState) -> Dictionary:
	# Migration lives in LifeState.load_game, not here; read-only quotes must
	# leave the entire canonical life and RNG fingerprint untouched.
	return state.s.get("street",{}).get("supplier_commitment",initial())

static func _price(state: LifeState, quality: String) -> int:
	var index: float = float(state.s["economy"]["price_index"])
	# Same two-stage rounding as the current cooperative counter purchase.
	return roundi(float(roundi(float(BASE_PRICE[quality])*index))*0.88)

## NPC contractor/lender negotiations change REAL local credit conditions.
## No extra randomness is sampled in these free quotes.
static func _credit_terms(state: LifeState) -> String:
	return str(state.s.get("city",{}).get("market_society",{}).get("credit_terms","ordinary"))

static func _extension_fee(state: LifeState, balance: int) -> int:
	var share: float = EXTENSION_FEE_SHARE_TIGHT if _credit_terms(state) == "tight" else EXTENSION_FEE_SHARE
	return maxi(EXTENSION_MIN_FEE,ceili(float(balance)*share))

static func _extension_min_trust(state: LifeState) -> int:
	return EXTENSION_MIN_TRUST_TIGHT if _credit_terms(state) == "tight" else 1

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
	if not record(state).get("quarantined_pending",{}).is_empty():
		return "An incomplete saved supplier contract needs reconciliation. No money or stock was invented; new orders are paused."
	var pending: Dictionary = record(state).get("pending",{})
	if action == "cancel_order":
		if pending.is_empty():
			return "There is no forward order to cancel."
		if int(s["week"]) >= int(pending.get("due_week",0)):
			return "Delivery settlement is already due."
		# A zero remaining balance is binding even in migrated contracts
		# missing the optional early-payment metadata field.
		if int(pending.get("prepaid_balance",0)) > 0 or int(pending.get("balance",0)) <= 0:
			return "A fully prepaid order is binding; its balance cannot be refunded or cancelled."
	elif action == "extend_order":
		if pending.is_empty():
			return "There is no supplier obligation to renegotiate."
		if int(s["week"]) >= int(pending.get("due_week",0)):
			return "The contractual delivery date has arrived."
		if int(pending.get("extension_count",0)) >= 1:
			return "The cooperative permits only one paid extension per contract."
		if int(pending.get("balance",0)) <= 0:
			return "This paid-in-full order cannot be extended for a fee."
		if int(s["week"]) > int(s["street"].get("cooperative_until",0)):
			return "Your cooperative membership has expired; renew before renegotiating."
		var threshold: int = _extension_min_trust(state)
		if int(s["stats"].get("trust",0)) < threshold:
			return "Local %s credit terms require trust %d for a payment extension." % [
				_credit_terms(state),threshold]
		var amendment: int = _extension_fee(state,int(pending["balance"]))
		if int(s["stats"]["money"]) < amendment:
			return "An extension requires NC %d paid today, with no refund." % amendment
	elif action == "prepay_balance":
		if pending.is_empty():
			return "There is no outstanding order to pay ahead."
		if int(s["week"]) >= int(pending.get("due_week",0)):
			return "The delivery week has arrived; prepayment is closed."
		var due: int = int(pending.get("balance",0))
		if due <= 0:
			return "This order has already been paid in full."
		if int(s["stats"]["money"]) < due:
			return "Paying early needs NC %d liquid cash; household and rent bills still follow." % due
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
		"trust":s["stats"].get("trust"),
		"credit_terms":_credit_terms(state),
		"price_index":s["economy"].get("price_index"),
		"cooperative_until":s["street"].get("cooperative_until"),
		"pending":record(state).get("pending",{}).duplicate(true),
		"quarantine":record(state).get("quarantined_pending",{}).duplicate(true),
		"blocked_until":record(state).get("blocked_until_week",0)})

static func quote(state: LifeState, action: String) -> Dictionary:
	if state == null:
		return {"action":action,"allowed":false,"reason":"This life has ended."}
	var reason := availability(state,action)
	var pending: Dictionary = record(state).get("pending",{})
	var reserving: bool = ["reserve_basic","reserve_quality"].has(action)
	var quality := ("basic" if action == "reserve_basic" else "quality") if reserving else str(pending.get("quality",""))
	var total := _price(state,quality) if reserving else int(pending.get("price",0))
	var deposit := maxi(1,ceili(float(total)*DEPOSIT_SHARE)) if reserving else int(pending.get("deposit",0))
	var balance: int = total-deposit if reserving else int(pending.get("balance",0))
	var amendment: int = _extension_fee(state,balance) if action == "extend_order" else 0
	var due_now: int = deposit if reserving else (balance if action == "prepay_balance" else amendment)
	return {"action":action,"allowed":reason == "","reason":reason,
		"signature":signature(state),"week":int(state.s["week"]),
		"cash":int(state.s["stats"]["money"]),"focus":int(state.s["focus"]),
		"quality":quality,
		"units":UNITS,"total":total,"deposit":deposit,"balance":balance,
		"cash_due_now":due_now,
		"extension_fee":amendment,
		"credit_terms":_credit_terms(state),
		"extension_trust_required":_extension_min_trust(state),
		"new_due_week":int(pending.get("due_week",0))+EXTENSION_WEEKS if action == "extend_order" else 0,
		"remaining_after":0 if action == "prepay_balance" else balance,
		"due_week":int(state.s["week"])+LEAD_WEEKS if reserving else int(pending.get("due_week",0)),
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
		message = "You cancelled order #%d. NC %d deposit and NC %d paid extension fees are forfeited; no goods arrived and no further balance is due." % [
			int(cancelled["id"]),int(cancelled["deposit"]),int(cancelled.get("extension_fee_paid",0))]
	elif action == "extend_order":
		var extended: Dictionary = book["pending"]
		var fee: int = _extension_fee(state,int(extended["balance"]))
		s["stats"]["money"] = int(s["stats"]["money"])-fee
		state._ledger("Forward supplier extension fee",-fee)
		extended["due_week"] = int(extended["due_week"])+EXTENSION_WEEKS
		extended["extension_count"] = int(extended.get("extension_count",0))+1
		extended["extension_fee_paid"] = int(extended.get("extension_fee_paid",0))+fee
		message = "You paid NC %d under %s market credit terms to postpone supplier order #%d until Week %d. Its NC %d outstanding balance is unchanged. The fee cannot be refunded, and another extension is unavailable." % [
			fee,_credit_terms(state),int(extended["id"]),int(extended["due_week"]),int(extended["balance"])]
	elif action == "prepay_balance":
		var order: Dictionary = book["pending"]
		var payment: int = int(order["balance"])
		s["stats"]["money"] = int(s["stats"]["money"])-payment
		# This is genuinely paid stock acquisition cash, not income, stock
		# delivery, or debt automatically granted by the cooperative.
		state._ledger("Forward %s stock balance" % str(order["quality"]),-payment)
		order["balance"] = 0
		order["prepaid_balance"] = payment
		order["prepaid_week"] = week
		message = "Paid NC %d early on order #%d. The cash is unavailable for rent or household bills. All %d goods remain with the supplier until Week %d. Full payment is binding and cannot be cancelled." % [
			payment,int(order["id"]),int(order["units"]),int(order["due_week"])]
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
			"balance":int(terms["balance"]),"prepaid_balance":0,"prepaid_week":0,
			"extension_count":0,"extension_fee_paid":0,
			"ordered_week":week,"due_week":week+LEAD_WEEKS}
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
		# Title and inventory transfer only after the original household,
		# stall and supplier payment conditions have ALL been fulfilled.
		# Extension fees are period expenses, not fictitious item value.
		MarketStockCost.prepare(state)
		s["street"]["inventory"][goods] = int(s["street"]["inventory"][goods])+UNITS
		MarketStockCost.add_batch(state,goods,UNITS,int(pending["price"]),
			"forward_order_%d" % id)
		s["street"]["orders"] = int(s["street"]["orders"])+1
		book["delivered"] = int(book["delivered"])+1
		if due > 0:
			state._ledger("Forward %s stock balance" % goods,-due)
		message = "Forward order #%d delivered %d paid %s bundles. %s Sales remain uncertain, and unsold goods can deteriorate." % [
			id,UNITS,goods,("NC %d remaining balance settled today." % due) if due > 0 else "The full balance was prepaid in Week %d; no second charge was made." % int(pending.get("prepaid_week",0))]
	else:
		book["defaulted"] = int(book["defaulted"])+1
		book["blocked_until_week"] = int(s["week"])+DEFAULT_COOLDOWN_WEEKS
		state._effects({"stress":2,"trust":-1})
		message = "Forward order #%d defaulted: NC %d balance unavailable after other bills. No stock delivered. The NC %d deposit is lost, trust suffered, and new forward orders are blocked until Week %d." % [
			id,due,int(pending["deposit"]),int(book["blocked_until_week"])]
	_note(book,int(s["week"]),message)
	state._remember(message,"finance")
	return message
