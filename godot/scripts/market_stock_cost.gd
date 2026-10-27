extends RefCounted
class_name MarketStockCost
## Stage 30: actual unit-cost provenance for Old Market owned stock.
## This is a NONCASH cost subledger. Only LifeState buying, authentic
## cooperative delivery, selling and physical spoilage change quantities.
## No RNG, phantom profits, synthetic cash or external bookkeeping APIs.
const KINDS := ["basic","quality"]
const HISTORY_LIMIT := 40

static func initial(inventory: Dictionary = {}) -> Dictionary:
	return {"basic":[],"quality":[],
		"unknown_basic":maxi(0,int(inventory.get("basic",0))),
		"unknown_quality":maxi(0,int(inventory.get("quality",0))),
		"next_lot":1,
		"lifetime_known_cogs":0,"lifetime_unknown_units_sold":0,
		"lifetime_waste_cost":0,"lifetime_unknown_units_wasted":0,
		"lifetime_complete_sale_margin":0,
		"complete_sale_count":0,"last_sale":{},"last_waste":{},
		"unexplained_adjustment_units":0,"unexplained_adjustment_cost":0,
		"lifetime_warranty_cost":0,"lifetime_warranty_unknown_units":0,
		"disputed_prior":{},"history":[]}

static func _valid_lot(lot: Variant) -> bool:
	if not lot is Dictionary:
		return false
	for key in ["qty","cost","id"]:
		if not lot.has(key) or not (lot[key] is int or lot[key] is float):
			return false
	return int(lot["qty"]) > 0 and int(lot["cost"]) >= 0 and int(lot["id"]) > 0

static func migrate(street: Dictionary) -> void:
	var inventory: Dictionary = street.get("inventory",{})
	if not street.has("stock_cost_basis") or not street["stock_cost_basis"] is Dictionary:
		var original: Variant = street.get("stock_cost_basis",null)
		street["stock_cost_basis"] = initial(inventory)
		if original != null:
			street["stock_cost_basis"]["disputed_prior"] = {"raw":str(original)}
		return
	var book: Dictionary = street["stock_cost_basis"]
	var invalid := false
	for kind in KINDS:
		if not book.get(kind,[]) is Array:
			invalid = true
			break
		for lot in book.get(kind,[]):
			if not _valid_lot(lot):
				invalid = true
				break
	if invalid:
		# Older broken metadata is NOT a reason to erase owned goods or
		# assign a fictional purchase price to a previously paid bundle.
		var archived: Dictionary = book.duplicate(true)
		street["stock_cost_basis"] = initial(inventory)
		street["stock_cost_basis"]["disputed_prior"] = archived
		return
	var defaults: Dictionary = initial(inventory)
	for key in defaults:
		if not book.has(key):
			# Some partially migrated saves already contain priced lots;
			# do not count those as uncosted too.
			if str(key).begins_with("unknown_"):
				var kind: String = str(key).trim_prefix("unknown_")
				var accounted := 0
				for lot in book.get(kind,[]):
					accounted += int(lot.get("qty",0))
				book[key] = maxi(0,int(inventory.get(kind,0))-accounted)
			else:
				book[key] = defaults[key]
	for key in ["unknown_basic","unknown_quality","next_lot",
		"lifetime_known_cogs","lifetime_unknown_units_sold",
		"lifetime_waste_cost","lifetime_unknown_units_wasted",
		"lifetime_complete_sale_margin","complete_sale_count",
		"unexplained_adjustment_units","unexplained_adjustment_cost",
		"lifetime_warranty_cost","lifetime_warranty_unknown_units"]:
		if not (book[key] is int or book[key] is float):
			book[key] = 0 if key != "next_lot" else 1
		else:
			book[key] = maxi(1,int(book[key])) if key == "next_lot" else maxi(0,int(book[key]))
	if not book["history"] is Array:
		book["history"] = []
	for key in ["last_sale","last_waste","disputed_prior"]:
		if not book[key] is Dictionary:
			book[key] = {}

static func record(state: LifeState) -> Dictionary:
	var street: Dictionary = state.s["street"]
	migrate(street)
	return street["stock_cost_basis"]

static func _count(book: Dictionary, kind: String) -> int:
	var counted: int = maxi(0,int(book.get("unknown_"+kind,0)))
	for lot in book.get(kind,[]):
		counted += maxi(0,int(lot.get("qty",0)))
	return counted

static func _note(book: Dictionary, week: int, text_value: String) -> void:
	book["history"].push_front({"week":week,"text":text_value})
	if book["history"].size() > HISTORY_LIMIT:
		book["history"].resize(HISTORY_LIMIT)

static func prepare(state: LifeState) -> void:
	# Called ONLY immediately before a real inventory-changing action.
	# Missing cost records are labelled UNKNOWN, never valued at zero.
	var book: Dictionary = record(state)
	var inventory: Dictionary = state.s["street"]["inventory"]
	for kind in KINDS:
		var owned: int = maxi(0,int(inventory.get(kind,0)))
		var counted: int = _count(book,kind)
		var diff: int = owned-counted
		if diff > 0:
			book["unknown_"+kind] = int(book["unknown_"+kind])+diff
			_note(book,int(state.s["week"]),"%d pre-existing %s bundles lack verified acquisition costs; value withheld." % [diff,kind])
		elif diff < 0:
			# An out-of-band stock reduction cannot be silently classified
			# as a paid sale. Remove unknown units first, then costed lots.
			var missing: int = -diff
			var removed_paid_cost: int = 0
			var lose_unknown: int = mini(missing,int(book["unknown_"+kind]))
			book["unknown_"+kind] = int(book["unknown_"+kind])-lose_unknown
			missing -= lose_unknown
			var lots: Array = book[kind]
			while missing > 0 and not lots.is_empty():
				var item: Dictionary = lots[0]
				var qty: int = int(item["qty"])
				var take: int = mini(missing,qty)
				var removed_cost: int = int(item["cost"]) if take == qty else int(floor(float(int(item["cost"]))*float(take)/float(qty)))
				item["qty"] = qty-take
				item["cost"] = int(item["cost"])-removed_cost
				removed_paid_cost += removed_cost
				missing -= take
				if int(item["qty"]) <= 0:
					lots.pop_front()
			book["unexplained_adjustment_units"] = int(book["unexplained_adjustment_units"])-diff
			book["unexplained_adjustment_cost"] = int(book["unexplained_adjustment_cost"])+removed_paid_cost
			_note(book,int(state.s["week"]),"Stock-count mismatch: %d missing %s parcels carry NC %d previously verified acquisition cost; booked as UNEXPLAINED stock adjustment, NOT a sale, cash refund or proven spoilage." % [-diff,kind,removed_paid_cost])

static func add_batch(state: LifeState, kind: String, units: int,
		cost: int, origin: String) -> bool:
	if state == null or not KINDS.has(kind) or units <= 0 or cost < 0:
		return false
	var book: Dictionary = record(state)
	var physical: int = int(state.s["street"]["inventory"].get(kind,0))
	if physical != _count(book,kind)+units:
		_note(book,int(state.s["week"]),"Cost-record warning: %s purchase not attributed until physical owned-stock reconciliation." % kind)
		return false
	var id: int = maxi(1,int(book["next_lot"]))
	book["next_lot"] = id+1
	book[kind].append({"id":id,"week":int(state.s["week"]),
		"qty":units,"cost":cost,"origin":origin})
	_note(book,int(state.s["week"]),"%d %s bundles acquired for NC %d (%s). Cash was already charged by the original action." % [
		units,kind,cost,origin])
	return true

static func _take(book: Dictionary, kind: String, requested: int) -> Dictionary:
	# Consume older, uncosted historic stock first, then costed FIFO lots.
	var remaining: int = maxi(0,requested)
	var unpriced: int = mini(remaining,int(book.get("unknown_"+kind,0)))
	book["unknown_"+kind] = int(book.get("unknown_"+kind,0))-unpriced
	remaining -= unpriced
	var paid_cost := 0
	var lots: Array = book[kind]
	while remaining > 0 and not lots.is_empty():
		var lot: Dictionary = lots[0]
		var available: int = int(lot["qty"])
		var taken: int = mini(available,remaining)
		# Split total paid batch costs proportionally, retaining the final
		# remainder with its last physical parcel. Total never changes.
		var amount: int = int(lot["cost"]) if taken == available else 			int(floor(float(int(lot["cost"]))*float(taken)/float(available)))
		lot["qty"] = available-taken
		lot["cost"] = int(lot["cost"])-amount
		paid_cost += amount
		remaining -= taken
		if int(lot["qty"]) == 0:
			lots.pop_front()
	return {"units":requested-remaining,"known_cost":paid_cost,
		"unknown_units":unpriced,"unmatched_units":remaining}

static func consume(state: LifeState, basic: int, quality: int,
		reason: String, receipts: int = 0) -> Dictionary:
	var book: Dictionary = record(state)
	var consumed_basic: Dictionary = _take(book,"basic",basic)
	var consumed_quality: Dictionary = _take(book,"quality",quality)
	var count: int = int(consumed_basic["units"])+int(consumed_quality["units"])
	var known: int = int(consumed_basic["known_cost"])+int(consumed_quality["known_cost"])
	var unknown: int = int(consumed_basic["unknown_units"])+int(consumed_quality["unknown_units"])
	var unmatched: int = int(consumed_basic["unmatched_units"])+int(consumed_quality["unmatched_units"])
	unknown += unmatched
	var summary := {"week":int(state.s["week"]),"kind":reason,
		"basic":basic,"quality":quality,"units":count,"known_cost":known,
		"unknown_units":unknown,"receipts":receipts,
		"cost_complete":unknown == 0,
		"gross_margin":receipts-known if unknown == 0 else 0,
		"gross_margin_is_net_profit":false}
	if reason == "sale":
		book["last_sale"] = summary
		book["lifetime_known_cogs"] = int(book["lifetime_known_cogs"])+known
		book["lifetime_unknown_units_sold"] = int(book["lifetime_unknown_units_sold"])+unknown
		if unknown == 0:
			book["lifetime_complete_sale_margin"] = int(book["lifetime_complete_sale_margin"])+receipts-known
			book["complete_sale_count"] = int(book["complete_sale_count"])+1
	elif reason == "warranty":
		# Real physical replacement goods left sellable inventory but were
		# never sold again. Do not treat their paid costs as sold COGS,
		# scheduled spoilage, or a second cash payment.
		book["lifetime_warranty_cost"] = int(book["lifetime_warranty_cost"])+known
		book["lifetime_warranty_unknown_units"] = int(book["lifetime_warranty_unknown_units"])+unknown
	elif reason == "waste":
		book["last_waste"] = summary
		book["lifetime_waste_cost"] = int(book["lifetime_waste_cost"])+known
		book["lifetime_unknown_units_wasted"] = int(book["lifetime_unknown_units_wasted"])+unknown
	_note(book,int(state.s["week"]),"%d %s bundles left stock: NC %d VERIFIED cost, %d historic unknown-cost parcels. %s" % [
		count,reason,known,unknown,"Real receipts NC %d." % receipts if reason == "sale" else "No sale or cash recovered."])
	return summary

static func snapshot(state: LifeState) -> Dictionary:
	# Non-mutating AFTER migration; no balancing adjustments from a viewer.
	var book: Dictionary = record(state)
	var valued: int = 0
	var qty_known: int = 0
	var detail: Dictionary = {}
	var physical_difference: int = 0
	for kind in KINDS:
		var type_cost: int = 0
		var type_qty: int = 0
		for lot in book[kind]:
			type_qty += int(lot["qty"])
			type_cost += int(lot["cost"])
		qty_known += type_qty
		valued += type_cost
		var missing_basis: int = maxi(0,int(book.get("unknown_"+kind,0)))
		var owned: int = maxi(0,int(state.s["street"]["inventory"].get(kind,0)))
		var mismatch: int = owned-type_qty-missing_basis
		physical_difference += absi(mismatch)
		detail[kind] = {"owned":owned,"known_units":type_qty,
			"unknown_units":missing_basis,"verified_paid_cost":type_cost,
			"unreconciled_units":mismatch}
	return {"week":int(state.s["week"]),
		"types":detail,
		"unreconciled_quantity":physical_difference,
		"physical_count_agrees_with_basis":physical_difference == 0,
		"known_owned_units":qty_known,
		"unknown_owned_units":int(book["unknown_basic"])+int(book["unknown_quality"]),
		"known_owned_cost":valued,
		"lifetime_known_cost_sold":int(book["lifetime_known_cogs"]),
		"lifetime_known_cost_spoiled":int(book["lifetime_waste_cost"]),
		"lifetime_unknown_units_sold":int(book["lifetime_unknown_units_sold"]),
		"lifetime_unknown_units_spoiled":int(book["lifetime_unknown_units_wasted"]),
		"lifetime_verified_warranty_cost":int(book["lifetime_warranty_cost"]),
		"lifetime_unknown_warranty_units":int(book["lifetime_warranty_unknown_units"]),
		"unexplained_adjustment_units":int(book["unexplained_adjustment_units"]),
		"unexplained_adjustment_cost":int(book["unexplained_adjustment_cost"]),
		"verified_sale_contribution":int(book["lifetime_complete_sale_margin"]),
		"verified_sale_count":int(book["complete_sale_count"]),
		"last_sale":book["last_sale"].duplicate(true),
		"last_waste":book["last_waste"].duplicate(true),
		"contains_disputed_prior":not book["disputed_prior"].is_empty(),
		"not_a_cash_balance":true,"not_net_profit":true}
