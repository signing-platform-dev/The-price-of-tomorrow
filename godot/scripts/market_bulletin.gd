extends Node3D
class_name MarketBulletin
## Stage 9: commerce and social signals become visible in-world, instead
## of only in menus. Text derives strictly from the canonical LifeState.

var notice: Label3D
var subtext: Label3D
var last_week := -1
var last_credit := ""
var last_income := -1

func construct() -> void:
	name = "LivingTradeBulletin"
	position = Vector3(-10.4,0,-5.55)
	var frame := MeshInstance3D.new()
	frame.name = "BulletinFrame"
	var outer := BoxMesh.new()
	outer.size = Vector3(2.95,2.25,0.14)
	frame.mesh = outer
	frame.position = Vector3(0,2.12,0)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color("#725540")
	frame.material_override = wood
	add_child(frame)
	var inset := MeshInstance3D.new()
	inset.name = "ReadableBulletinPanel"
	var surface := BoxMesh.new()
	surface.size = Vector3(2.70,1.98,0.12)
	inset.mesh = surface
	inset.position = Vector3(0,2.13,-0.105)
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color("#183d3b")
	dark.roughness = 0.92
	inset.material_override = dark
	add_child(inset)
	notice = Label3D.new()
	notice.name = "CanonicalMarketPolicy"
	notice.position = Vector3(0,2.37,-0.19)
	notice.font_size = 38
	notice.pixel_size = 0.005
	notice.modulate = Color("#f1dcab")
	notice.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	notice.no_depth_test = false
	add_child(notice)
	subtext = Label3D.new()
	subtext.name = "CanonicalTradeIndex"
	subtext.position = Vector3(0,1.86,-0.19)
	subtext.font_size = 28
	subtext.pixel_size = 0.005
	subtext.modulate = Color("#f6e7cd")
	subtext.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	subtext.no_depth_test = false
	add_child(subtext)

func sync_state(state: LifeState) -> void:
	if notice == null:
		return
	var society: Dictionary = state.s.get("city",{}).get("market_society",{})
	var terms: String = str(society.get("credit_terms","ordinary"))
	var week: int = int(state.s.get("week",1))
	var sales: int = int(state.s.get("street",{}).get("sales_income",0))
	var price_index: float = float(state.s.get("economy",{}).get("price_index",1.0))
	last_week = week
	last_credit = terms
	last_income = sales
	notice.text = "MARKET NOTICE\nWeek %d · %s credit" % [
		week,"TIGHT" if terms == "tight" else "ORDINARY"]
	subtext.text = "Price index %.2f\nRecorded sales NC %d" % [price_index,sales]

func canonical_status() -> Dictionary:
	return {"week":last_week,"credit_terms":last_credit,"sales_income":last_income}
