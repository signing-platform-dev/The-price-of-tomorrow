extends Node3D
class_name MarketStockDisplay
## Stage 23: actual source-of-truth inventory made visible as 3D goods.
## No speculative items, phantom turnover, free inventory, RNG, or effect
## on the existing market's collision map and physical NavigationMesh.
const MAX_VISIBLE := 24
const PER_TIER := 8
const BAYS := [
	{"id":"basic","label":"EVERYDAY STOCK","position":Vector3(-8.2,0,-8.3),
		"color":Color("#b78c5a"),"strap":Color("#e6d0a3")},
	{"id":"quality","label":"QUALITY STOCK","position":Vector3(8.2,0,-8.3),
		"color":Color("#74917c"),"strap":Color("#ddc1a1")}
]
var quantities := {"basic":0,"quality":0}
var source_week := -1
var source_sales := 0
var source_income := 0
var source_index := 1.0
var visible_counts := {"basic":0,"quality":0}
var risk_next_week := 0
var bay_items: Dictionary = {}
var bay_straps: Dictionary = {}
var bay_labels: Dictionary = {}
var report_label: Label3D
var update_count := 0

func construct() -> void:
	name = "ActualMarketStockIn3D"
	for definition in BAYS:
		var kind: String = str(definition["id"])
		var bay := Node3D.new()
		bay.name = "Stock_" + kind
		bay.position = definition["position"]
		add_child(bay)
		# These are *real* mesh instances on the existing physically solid
		# market-stall countertop; no new colliders and no NavMesh obstacles.
		# One visible bundled parcel represents exactly ONE owned stock unit.
		var basket_mesh := BoxMesh.new()
		basket_mesh.size = Vector3(0.39,0.19,0.31)
		var cloth := StandardMaterial3D.new()
		cloth.albedo_color = definition["color"]
		cloth.roughness = 0.93
		var goods := MultiMesh.new()
		goods.transform_format = MultiMesh.TRANSFORM_3D
		goods.mesh = basket_mesh
		goods.instance_count = MAX_VISIBLE
		goods.visible_instance_count = 0
		var faces := MultiMeshInstance3D.new()
		faces.name = kind.capitalize() + "OwnedBundles"
		faces.multimesh = goods
		faces.material_override = cloth
		bay.add_child(faces)
		bay_items[kind] = faces
		var trim_mesh := BoxMesh.new()
		trim_mesh.size = Vector3(0.41,0.025,0.075)
		var trim_material := StandardMaterial3D.new()
		trim_material.albedo_color = definition["strap"]
		trim_material.roughness = 0.94
		var ties := MultiMesh.new()
		ties.transform_format = MultiMesh.TRANSFORM_3D
		ties.mesh = trim_mesh
		ties.instance_count = MAX_VISIBLE
		ties.visible_instance_count = 0
		var bands := MultiMeshInstance3D.new()
		bands.name = kind.capitalize() + "BundleBindings"
		bands.multimesh = ties
		bands.material_override = trim_material
		bay.add_child(bands)
		bay_straps[kind] = bands
		for index in range(MAX_VISIBLE):
			var row: int = index % PER_TIER
			var tier: int = index / PER_TIER
			var rel := Vector3(-0.76+float(row%4)*0.51,
				1.18+float(tier)*0.23,-0.22+float(row/4)*0.46)
			goods.set_instance_transform(index,Transform3D(Basis.IDENTITY,rel))
			ties.set_instance_transform(index,Transform3D(Basis.IDENTITY,
				rel+Vector3(0,0.116,0)))
		var heading := Label3D.new()
		heading.name = kind.capitalize() + "RealStockSign"
		heading.position = Vector3(0,2.64,0)
		heading.font_size = 32
		heading.pixel_size = 0.005
		heading.modulate = Color("#fff0cd")
		heading.outline_size = 10
		heading.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		heading.no_depth_test = false
		bay.add_child(heading)
		bay_labels[kind] = heading
	report_label = Label3D.new()
	report_label.name = "RealInventoryRiskBillboard"
	report_label.position = Vector3(0,2.9,0)
	report_label.font_size = 31
	report_label.pixel_size = 0.0045
	report_label.outline_size = 9
	report_label.modulate = Color("#f3d9a0")
	report_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	report_label.no_depth_test = false
	add_child(report_label)

func sync_state(life: LifeState) -> void:
	if life == null or bay_items.is_empty():
		return
	var stock: Dictionary = life.s.get("street",{})
	var inventory: Dictionary = stock.get("inventory",{})
	source_week = int(life.s.get("week",1))
	source_income = int(stock.get("sales_income",0))
	source_sales = int(stock.get("units_sold",0))
	source_index = float(life.s.get("economy",{}).get("price_index",1.0))
	for definition in BAYS:
		var id: String = str(definition["id"])
		var owned: int = maxi(0,int(inventory.get(id,0)))
		var shown: int = mini(owned,MAX_VISIBLE)
		quantities[id] = owned
		visible_counts[id] = shown
		var goods: MultiMeshInstance3D = bay_items[id]
		var bindings: MultiMeshInstance3D = bay_straps[id]
		goods.multimesh.visible_instance_count = shown
		bindings.multimesh.visible_instance_count = shown
		var overflow: String = " (first %d shown)" % shown if owned > MAX_VISIBLE else ""
		var label: Label3D = bay_labels[id]
		label.text = str(definition["label"])+"\n%d OWNED BUNDLES%s" % [owned,overflow]
	# The same canonical spoilage code checks basic stock only when
	# the NEXT committed week index is a multiple of four. This is a
	# contingent exposure, not a guaranteed deduction or automatic sale.
	risk_next_week = int(floor(float(quantities["basic"])*0.12)) if \
		(source_week+1)%4 == 0 else 0
	var risk: String = "Next settlement: up to %d everyday bundles may spoil if unsold." % risk_next_week \
		if risk_next_week > 0 else "Unsold goods remain exposed to changing demand."
	report_label.text = "WEEK %d / TRADE EXPOSURE\n%d lifetime bundles sold · NC %d receipts\nPrice index %.2f  /  %s" % [
		source_week,source_sales,source_income,source_index,risk]
	# Put the risk beside the existing physical trading market stall, not
	# on a distant screen overlay that obscures the other districts.
	report_label.position = Vector3(-8.2,3.47,-8.3)
	update_count += 1

func inspect_text() -> String:
	var warning: String = "Up to %d everyday bundles may spoil at the next week settlement if still unsold." % risk_next_week \
		if risk_next_week > 0 else "No next-week scheduled everyday-stock spoilage currently indicated."
	return "PHYSICAL STOCK AUDIT · WEEK %d: %d basic / %d quality bundles owned. %d lifetime units sold for NC %d total receipts; market price index %.2f. %s Purchases and sales require the real trader and time; this inspection is free." % [
		source_week,int(quantities["basic"]),int(quantities["quality"]),
		source_sales,source_income,source_index,warning]


func diagnostics() -> Dictionary:
	return {"installed":not bay_items.is_empty(),
		"week":source_week,"owned_basic":int(quantities["basic"]),
		"owned_quality":int(quantities["quality"]),
		"visible_basic":int(visible_counts["basic"]),
		"visible_quality":int(visible_counts["quality"]),
		"capped_per_type":MAX_VISIBLE,
		"units_sold":source_sales,"receipts":source_income,
		"price_index":source_index,"next_week_basic_risk":risk_next_week,
		"refreshes":update_count,"draw_batches_for_goods":bay_items.size()*2,
		"no_new_collision":true,"economic_side_effects":false}
