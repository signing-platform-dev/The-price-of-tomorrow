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

static func initial() -> Dictionary:
	return {"next_ticket":1,"tickets":[],"claims":[],"history":[],
		"total_real_tickets":0,"actual_receipts":0,"claims_raised":0,
		"claims_refunded":0,"claims_replaced":0,"claims_contested":0,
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
			"last_ticket_id"]:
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
	if book["tickets"].size() > MAX_TICKETS:
		book["tickets"].resize(MAX_TICKETS)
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
		if book["claims"].size() > MAX_CLAIMS:
			book["claims"].resize(MAX_CLAIMS)
		ticket["claim_created"] = true
		book["claims_raised"] = int(book["claims_raised"])+1
		_note(book,int(state.s["week"]),
			"Ticket #%d: the actual buyer has lodged a concern about one owned %s bundle. The allegation is NOT yet a proven defect." % [id,concern_kind])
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
