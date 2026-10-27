extends RefCounted
class_name MarketCustomerReceipts
## Stage 34: source-backed sale tickets and independent buyer complaints.
## No simulated sale, RNG draw, money change, stock transfer or trust effect
## happens when simply reading a ticket. A claim only follows a REAL paid
## sale in LifeState.street_action, using that sale's existing receipt roll.
const MAX_TICKETS := 40
const MAX_CLAIMS := 20
const MAX_NOTES := 36
const MAX_OPEN_CLAIMS := 4
const REMEDY_ACTIONS := ["refund_customer","replace_customer","contest_customer"]

static func initial() -> Dictionary:
	return {"next_ticket":1,"tickets":[],"claims":[],"history":[],
		"total_real_tickets":0,"actual_receipts":0,"claims_raised":0,
		"claims_refunded":0,"claims_replaced":0,"claims_contested":0,
		"refund_cash_paid":0,"verified_replacement_cost":0,
		"unpriced_replacement_units":0,"last_remedy":{},
		"last_ticket_id":0}

static func migrate(street: Dictionary) -> void:
	if not street.has("customer_receipts") or not street["customer_receipts"] is Dictionary:
		street["customer_receipts"] = initial()
	var book: Dictionary = street["customer_receipts"]
	var defaults: Dictionary = initial()
	for key in defaults:
		if not book.has(key):
			book[key] = defaults[key]
	for key in ["tickets","claims","history"]:
		if not book[key] is Array:
			book[key] = []
	for key in ["next_ticket","total_real_tickets","actual_receipts",
			"claims_raised","claims_refunded","claims_replaced","claims_contested",
			"refund_cash_paid","verified_replacement_cost",
			"unpriced_replacement_units","last_ticket_id"]:
		if not (book[key] is int or book[key] is float):
			book[key] = defaults[key]
		book[key] = maxi(1,int(book[key])) if key == "next_ticket" else maxi(0,int(book[key]))

static func record(state: LifeState) -> Dictionary:
	var street: Dictionary = state.s["street"]
	migrate(street)
	return street["customer_receipts"]

static func _note(book: Dictionary, week: int, entry: String) -> void:
	book["history"].push_front({"week":week,"text":entry})
	if book["history"].size() > MAX_NOTES:
		book["history"].resize(MAX_NOTES)

static func _pending(book: Dictionary) -> int:
	var count := 0
	for claim in book["claims"]:
		if claim is Dictionary and not ["refunded","replaced"].has(str(claim.get("status",""))):
			count += 1
	return count

static func _ticket_for_claim(book: Dictionary, claim_id: int) -> Dictionary:
	# A buyer remedy is NEVER authorized from a standalone fabricated
	# liability. The original actual cash receipt must still be recorded.
	for entry in book.get("tickets",[]):
		if entry is Dictionary and int(entry.get("id",0)) == claim_id:
			return entry
	return {}

static func _is_unresolved_ticket(book: Dictionary, ticket_id: int) -> bool:
	for row in book.get("claims",[]):
		if row is Dictionary and int(row.get("id",0)) == ticket_id and \
				not ["refunded","replaced"].has(str(row.get("status",""))):
			return true
	return false

static func _trim_tickets(book: Dictionary) -> void:
	# Keep the latest forty ordinary tickets AND preserve any original
	# cash evidence for up to four simultaneously unresolved buyer claims.
	# Once a claim is settled, its older ticket becomes removable.
	while book["tickets"].size() > MAX_TICKETS:
		var oldest_safe := -1
		for i in range(book["tickets"].size()-1,-1,-1):
			var row: Variant = book["tickets"][i]
			if not row is Dictionary or not _is_unresolved_ticket(book,int(row.get("id",0))):
				oldest_safe = i
				break
		if oldest_safe < 0:
			break
		book["tickets"].remove_at(oldest_safe)

static func active_claim(state: LifeState) -> Dictionary:
	# Resolve the oldest unresolved claim rather than cherry-picking
	# favorable customers. A contested claim remains resolvable later.
	var book: Dictionary = record(state)
	for i in range(book["claims"].size()-1,-1,-1):
		var entry: Variant = book["claims"][i]
		if entry is Dictionary and not ["refunded","replaced"].has(str(entry.get("status",""))):
			return entry.duplicate(true)
	return {}

static func record_actual_sale(state: LifeState, basic: int, quality: int,
		received: int, existing_receipt_roll: float) -> Dictionary:
	if state == null or basic+quality <= 0 or received <= 0:
		return {"recorded":false}
	var book: Dictionary = record(state)
	var id: int = int(book["next_ticket"])
	book["next_ticket"] = id+1
	var units: int = basic+quality
	var ticket: Dictionary = {"id":id,"week":int(state.s["week"]),
		"basic":basic,"quality":quality,"units":units,"cash_received":received,
		"price_posture":StallEconomy.pricing_mode(state),
		"worker_counter_help":StallWorkforce.customer_service_bonus(state),
		"claim_created":false,"not_profit":true}
	book["tickets"].push_front(ticket)
	book["last_ticket_id"] = id
	book["total_real_tickets"] = int(book["total_real_tickets"])+1
	book["actual_receipts"] = int(book["actual_receipts"])+received
	_note(book,int(state.s["week"]),
		"Ticket #%d: %d genuinely sold bundles, NC %d actually received; consumer questions remain possible." % [
			id,units,received])
	# The existing second sale RNG draw already determined realized receipt
	# variation. Reusing it for a low-rate contemporaneous concern does NOT
	# sample another random number, change source sales, invent buyers or
	# guarantee a problem each time. Only one claimed parcel per sale.
	var concern_kind := ""
	if _pending(book) < MAX_OPEN_CLAIMS:
		if basic > 0 and existing_receipt_roll < 0.26:
			concern_kind = "basic"
		elif quality > 0 and existing_receipt_roll > 0.91:
			concern_kind = "quality"
	if concern_kind != "":
		var weight: int = 38*basic+59*quality
		var kind_weight: int = 38 if concern_kind == "basic" else 59
		# This is the recorded per-parcel receipt share, not a fabricated
		# pre-sale sticker price. It cannot exceed the true paid ticket.
		var customer_paid: int = clampi(roundi(float(received)*float(kind_weight)/float(weight)),
			1,received)
		var claim: Dictionary = {"id":id,"week_opened":int(state.s["week"]),
			"kind":concern_kind,"units":1,"paid_for_unit":customer_paid,
			"status":"open","warned":false,"weeks_waited":0,
			"statement":"A buyer has questioned the condition of one %s bundle from paid ticket #%d." % [
				concern_kind,id]}
		book["claims"].push_front(claim)
		# Do not delete a real unresolved buyer claim on history rollover.
		if book["claims"].size() > MAX_CLAIMS:
			for index in range(book["claims"].size()-1,-1,-1):
				if ["refunded","replaced"].has(str(book["claims"][index].get("status",""))):
					book["claims"].remove_at(index)
					break
		ticket["claim_created"] = true
		book["claims_raised"] = int(book["claims_raised"])+1
		_note(book,int(state.s["week"]),
			"Ticket #%d: the actual buyer has lodged a concern about one owned %s bundle. The allegation is NOT yet a proven defect." % [id,concern_kind])
	_trim_tickets(book)
	return {"recorded":true,"ticket_id":id,"paid_receipts":received,
		"units":units,"claim_created":bool(ticket["claim_created"]),
		"new_rng_draws":0}

static func snapshot(state: LifeState) -> Dictionary:
	var book: Dictionary = record(state)
	var latest: Dictionary = {}
	if not book["tickets"].is_empty() and book["tickets"][0] is Dictionary:
		latest = book["tickets"][0].duplicate(true)
	var claim: Dictionary = active_claim(state)
	return {"last_real_ticket":latest,"total_real_tickets":int(book["total_real_tickets"]),
		"actual_sales_receipts":int(book["actual_receipts"]),
		"claims_raised":int(book["claims_raised"]),
		"unresolved_claims":_pending(book),
		"oldest_unresolved":claim,
		"actual_refunds":int(book["claims_refunded"]),
		"actual_replacements":int(book["claims_replaced"]),
		"claims_contested":int(book["claims_contested"]),
		"real_refund_cash_paid":int(book["refund_cash_paid"]),
		"verified_replacement_cost":int(book["verified_replacement_cost"]),
		"unpriced_replacement_units":int(book["unpriced_replacement_units"]),
		"last_remedy":book.get("last_remedy",{}).duplicate(true) if book.get("last_remedy",{}) is Dictionary else {},
		"not_guaranteed_sales":true,"not_proven_defect":true,
		"read_only":true}

static func advance_week(state: LifeState) -> String:
	# A buyer waiting two full weeks sends an objection. This is a
	# delayed relationship consequence, not a fictitious immediate fine.
	var book: Dictionary = record(state)
	var messages: PackedStringArray = PackedStringArray()
	for claim in book["claims"]:
		if not claim is Dictionary:
			continue
		if ["refunded","replaced"].has(str(claim.get("status",""))):
			continue
		var waited: int = maxi(0,int(state.s["week"])-int(claim.get("week_opened",0)))
		claim["weeks_waited"] = waited
		if waited >= 2 and not bool(claim.get("warned",false)):
			claim["warned"] = true
			claim["status"] = "overdue" if str(claim.get("status","")) == "open" else str(claim["status"])
			state._effects({"trust":-1})
			var message: String = "The unanswered customer on ticket #%d has waited %d weeks and warned other traders. The complaint remains open and can still be remedied." % [
				int(claim.get("id",0)),waited]
			_note(book,int(state.s["week"]),message)
			state._remember(message,"finance")
			messages.append(message)
	return " ".join(messages)

## Stage 35 — a materially costly response to a genuine paid buyer claim.
## A question is not conclusive evidence of a defective product. The owner
## can make a real refund, provide owned stock, or record a disagreement.
static func availability(state: LifeState, action: String) -> String:
	if state == null or not state.is_alive():
		return "This finite life has ended."
	if not REMEDY_ACTIONS.has(action):
		return "Unknown customer-service decision."
	if str(state.s.get("district","")) != "market":
		return "Return to the physical Old Market stall desk."
	if str(state.s.get("active_event","")) != "":
		return "Resolve the current conversation before responding."
	if int(state.s.get("focus",0)) < 1:
		return "Customer service requires one remaining finite time unit."
	var claim: Dictionary = active_claim(state)
	if claim.is_empty():
		return "There is no documented unresolved buyer question."
	# Never debit unknown money or dispense merchandise against malformed
	# consumer claims from a damaged older save.
	for field in ["id","units","paid_for_unit"]:
		if not (claim.get(field) is int or claim.get(field) is float):
			return "Historic consumer claim has invalid recorded field types; no cash or goods may be transferred."
	if int(claim.get("id",0)) < 1 or \
			int(claim.get("units",0)) != 1 or \
			int(claim.get("paid_for_unit",0)) < 1 or \
			not ["basic","quality"].has(str(claim.get("kind",""))):
		return "Historic consumer claim terms are incomplete. No cash or goods may be created or charged without reconciliation."
	var original_ticket: Dictionary = _ticket_for_claim(record(state),int(claim["id"]))
	var kind: String = str(claim["kind"])
	if original_ticket.is_empty():
		return "The original actual paid ticket is not available. Keep this unresolved concern for reconciliation, not automatic payment."
	for field in ["id","units","basic","quality","cash_received"]:
		if not (original_ticket.get(field) is int or original_ticket.get(field) is float):
			return "The original buyer ticket has invalid monetary or quantity field types."
	if int(original_ticket.get("cash_received",0)) <= 0 or \
			int(original_ticket.get("units",0)) != (
				int(original_ticket.get("basic",0))+int(original_ticket.get("quality",0))) or \
			int(original_ticket.get(kind,0)) < 1 or \
			int(claim["paid_for_unit"]) > int(original_ticket["cash_received"]):
		return "The original paid ticket cannot verify this historic complaint. Preserve the claim, but do not transfer money or goods until reconciled."
	var original_weight: int = int(original_ticket.get("basic",0))*38+int(original_ticket.get("quality",0))*59
	var unit_weight: int = 38 if kind == "basic" else 59
	if original_weight < 1 or \
			int(claim["paid_for_unit"]) != clampi(roundi(
				float(int(original_ticket["cash_received"]))*float(unit_weight)/float(original_weight)),
				1,int(original_ticket["cash_received"])):
		return "Recorded consumer claim amount conflicts with the actual paid item share. No refund or replacement may be authorized."
	if action == "refund_customer":
		if int(state.s["stats"]["money"]) < int(claim.get("paid_for_unit",0)):
			return "NC %d is required to return the documented paid item share." % int(claim.get("paid_for_unit",0))
	elif action == "replace_customer":
		# 'kind' was validated and declared above; GDScript forbids a
		# duplicate local declaration within the same function.
		if not ["basic","quality"].has(kind):
			return "The claimant's merchandise category cannot be verified."
		if int(state.s["street"]["inventory"].get(kind,0)) < 1:
			return "One genuinely owned %s bundle is required. No replacement can appear from nowhere." % kind
	elif action == "contest_customer" and str(claim.get("status","")) == "disputed":
		return "You have already disputed this claim, but the buyer may still seek remedy."
	return ""

static func signature(state: LifeState) -> String:
	if state == null:
		return ""
	return JSON.stringify({"week":state.s.get("week",0),
		"alive":state.is_alive(),"district":state.s.get("district",""),
		"event":state.s.get("active_event",""),
		"money":state.s["stats"].get("money",0),"focus":state.s.get("focus",0),
		"inventory":state.s["street"].get("inventory",{}).duplicate(true),
		"customer_register":record(state).duplicate(true)})

static func quote(state: LifeState, action: String) -> Dictionary:
	var refusal: String = availability(state,action)
	var concern: Dictionary = active_claim(state)
	var share: int = int(concern.get("paid_for_unit",0))
	return {"action":action,"allowed":refusal == "","reason":refusal,
		"signature":signature(state),"week":int(state.s.get("week",0)),
		"money":int(state.s["stats"].get("money",0)),
		"focus":int(state.s.get("focus",0)),
		"basic":int(state.s["street"]["inventory"].get("basic",0)),
		"quality":int(state.s["street"]["inventory"].get("quality",0)),
		"claim":concern,"paid_unit_share":share,
		"refunded_now":share if action == "refund_customer" else 0,
		"replacement_units":1 if action == "replace_customer" else 0,
		"not_proven_fault":true}

static func execute(state: LifeState, action: String) -> String:
	var denial: String = availability(state,action)
	if denial != "":
		return denial
	var book: Dictionary = record(state)
	var open_claim: Dictionary = active_claim(state)
	var target: Dictionary = {}
	for row in book["claims"]:
		if row is Dictionary and int(row.get("id",-1)) == int(open_claim["id"]):
			target = row
			break
	if target.is_empty():
		return "The claim is no longer in the saved register."
	var id: int = int(target["id"])
	var kind: String = str(target["kind"])
	var amount: int = int(target["paid_for_unit"])
	var week: int = int(state.s["week"])
	var message := ""
	var remedy: Dictionary = {"ticket_id":id,"kind":kind,"week":week,
		"action":action,"cash_paid":0,"stock_given":0,
		"known_stock_cost":0,"unknown_cost_units":0,"not_net_profit":true}
	if action == "refund_customer":
		# Original sold goods do not magically re-enter saleable inventory.
		# Actual cash leaves and is ledgered as a refund; gross historical
		# ticket receipts remain the amount that the buyer originally paid.
		state.s["stats"]["money"] = int(state.s["stats"]["money"])-amount
		state._ledger("Documented customer refund",-amount)
		book["refund_cash_paid"] = int(book["refund_cash_paid"])+amount
		book["claims_refunded"] = int(book["claims_refunded"])+1
		target["status"] = "refunded"
		remedy["cash_paid"] = amount
		message = "Buyer ticket #%d was refunded exactly NC %d for one questioned %s parcel. The old sold item did not become saleable stock." % [
			id,amount,kind]
	elif action == "replace_customer":
		MarketStockCost.prepare(state)
		state.s["street"]["inventory"][kind] = int(state.s["street"]["inventory"][kind])-1
		var basis: Dictionary = MarketStockCost.consume(state,
			1 if kind == "basic" else 0,1 if kind == "quality" else 0,
			"warranty")
		remedy["stock_given"] = 1
		remedy["known_stock_cost"] = int(basis.get("known_cost",0))
		remedy["unknown_cost_units"] = int(basis.get("unknown_units",0))
		book["verified_replacement_cost"] = int(book["verified_replacement_cost"])+int(remedy["known_stock_cost"])
		book["unpriced_replacement_units"] = int(book["unpriced_replacement_units"])+int(remedy["unknown_cost_units"])
		book["claims_replaced"] = int(book["claims_replaced"])+1
		target["status"] = "replaced"
		message = "Buyer ticket #%d received ONE genuinely owned %s replacement. Verified paid acquisition cost NC %d; %d older units had UNKNOWN cost. No extra customer revenue or goods were invented." % [
			id,kind,int(remedy["known_stock_cost"]),int(remedy["unknown_cost_units"])]
	else:
		# Seller's disagreement is not proof that the buyer was dishonest.
		# No money changes; the original question remains in the register.
		book["claims_contested"] = int(book["claims_contested"])+1
		target["status"] = "disputed"
		target["warned"] = true
		state._effects({"trust":-1})
		message = "You disputed ticket #%d. This records only your disagreement, not a court ruling; the buyer's unsettled claim remains and your credibility may suffer." % id
	target["last_response_week"] = week
	target["last_response"] = action
	if action != "contest_customer":
		_trim_tickets(book)
	book["last_remedy"] = remedy.duplicate(true)
	state.s["focus"] = int(state.s["focus"])-1
	_note(book,week,message)
	state._remember(message,"finance")
	state.save_game()
	return message
