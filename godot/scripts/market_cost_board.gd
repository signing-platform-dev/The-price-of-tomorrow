extends Node3D
class_name MarketCostBoard
## Stage 31: visible cost evidence at the player's real Old Market stall.
## Decoration ONLY; zero collision/NavigationMesh impact and zero economy writes.
var backing: MeshInstance3D
var title: Label3D
var detail: Label3D
var board_material: StandardMaterial3D
var evidence: Dictionary = {}
var refreshes := 0

func construct() -> void:
	name = "ActualOldMarketStockCostBoard"
	position = Vector3(-7.28,4.46,-8.34)
	var shape := BoxMesh.new()
	shape.size = Vector3(4.15,1.83,0.075)
	backing = MeshInstance3D.new()
	backing.name = "SourceBackedAccountsFrame"
	backing.mesh = shape
	board_material = StandardMaterial3D.new()
	board_material.albedo_color = Color("#25463b")
	board_material.roughness = 0.92
	backing.material_override = board_material
	add_child(backing)
	title = Label3D.new()
	title.name = "AccountTitle"
	title.position = Vector3(0,0.65,0.075)
	title.font_size = 27
	title.pixel_size = 0.0054
	title.outline_size = 7
	title.modulate = Color("#ffdeb0")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	title.no_depth_test = false
	add_child(title)
	detail = Label3D.new()
	detail.name = "VerifiedStockCostsNotProfit"
	detail.position = Vector3(0,-0.15,0.080)
	detail.font_size = 23
	detail.pixel_size = 0.0047
	detail.outline_size = 5
	detail.modulate = Color("#f1eee1")
	detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	detail.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	detail.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	detail.no_depth_test = false
	add_child(detail)

func sync_state(life: LifeState) -> void:
	if life == null or detail == null:
		return
	var costs: Dictionary = MarketStockCost.snapshot(life)
	var lease: Dictionary = StallEconomy.record(life)
	var last_sale: Dictionary = costs.get("last_sale",{})
	var basic: int = int(life.s["street"]["inventory"].get("basic",0))
	var quality: int = int(life.s["street"]["inventory"].get("quality",0))
	var audit_week: int = int(lease.get("last_stocktake_week",0))
	var older_count: int = int(costs.get("unknown_owned_units",0))
	evidence = {"week":int(life.s["week"]),"basic":basic,"quality":quality,
		"owned_total":basic+quality,
		"known_cost":int(costs.get("known_owned_cost",0)),
		"uncosted_units":older_count,
		"unreconciled":int(costs.get("unreconciled_quantity",0)),
		"unexplained_cost":int(costs.get("unexplained_adjustment_cost",0)),
		"last_audit_week":audit_week,
		"last_sale":last_sale.duplicate(true),
		"read_only":true,"collision_shapes":0}
	title.text = "MARKET STOCK · PAID-COST RECORD"
	var accounting: String = "PAID STOCK COST: NC %d | %d known-cost" % [
		int(costs.get("known_owned_cost",0)),int(costs.get("known_owned_units",0))]
	var missing: String = "UNKNOWN COST: %d legacy units" % older_count
	if int(costs.get("unexplained_adjustment_cost",0)) > 0:
		missing = "UNEXPLAINED NC %d stock loss" % int(costs["unexplained_adjustment_cost"])
	if int(costs.get("unreconciled_quantity",0)) > 0:
		missing = "COUNT UNRECONCILED · AUDIT REQUIRED"
	var sold: String = "No recorded real stock sale yet."
	if not last_sale.is_empty():
		if bool(last_sale.get("cost_complete",false)):
			sold = "LAST SALE NC %d LESS COST NC %d = NC %+d gross" % [
				int(last_sale.get("receipts",0)),int(last_sale.get("known_cost",0)),
				int(last_sale.get("gross_margin",0))]
		else:
			sold = "LAST SALE: NC %d · COST UNKNOWN" % int(last_sale.get("receipts",0))
	var audited: String = "COUNT: W%d · %d basic / %d quality" % [audit_week,basic,quality] if audit_week > 0 else "NO FORMAL COUNT THIS LIFE"
	detail.text = "%s\n%s\n%s\n%s\nNOT NET PROFIT · RENT EXCLUDED" % [
		accounting,missing,sold,audited]
	var uncertain: bool = older_count > 0 or int(costs.get("unreconciled_quantity",0)) > 0 or int(costs.get("unexplained_adjustment_cost",0)) > 0
	board_material.albedo_color = Color("#68513b") if uncertain else Color("#25463b")
	refreshes += 1

func diagnostics() -> Dictionary:
	var result: Dictionary = evidence.duplicate(true)
	result["installed"] = backing != null and title != null and detail != null
	result["text"] = detail.text if detail != null else ""
	result["refreshes"] = refreshes
	return result
