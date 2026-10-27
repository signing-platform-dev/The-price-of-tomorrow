extends Node3D
class_name StallOccupancySign
## Physical, source-bound sign attached to the existing Old Market stall.
## Decoration only: no extra collision volume, path blockage or fictional owner.
var status: Label3D
var details: Label3D
var light_mesh: MeshInstance3D
var lit_material: StandardMaterial3D

func construct() -> void:
	name = "TruePlayerStallOccupancy"
	position = Vector3(-7.28,0.0,-8.3)
	var frame := MeshInstance3D.new()
	frame.name = "StallNoticeFrame"
	var plank := BoxMesh.new()
	plank.size = Vector3(2.15,1.24,0.085)
	frame.mesh = plank
	frame.position = Vector3(0,2.55,-0.12)
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color("#244b47")
	dark.roughness = 0.89
	frame.material_override = dark
	add_child(frame)
	light_mesh = MeshInstance3D.new()
	light_mesh.name = "RealLeasePermitLight"
	var bar := BoxMesh.new()
	bar.size = Vector3(2.08,0.065,0.11)
	light_mesh.mesh = bar
	light_mesh.position = Vector3(0,3.16,-0.17)
	lit_material = StandardMaterial3D.new()
	lit_material.albedo_color = Color("#bba57a")
	lit_material.emission_enabled = true
	lit_material.emission = Color("#a9e6c0")
	lit_material.emission_energy_multiplier = 0.0
	light_mesh.material_override = lit_material
	add_child(light_mesh)
	status = Label3D.new()
	status.name = "CanonicalTenancyStatus"
	status.position = Vector3(0,2.77,-0.205)
	status.font_size = 28
	status.pixel_size = 0.0048
	status.modulate = Color("#f8e8c3")
	status.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	status.no_depth_test = false
	add_child(status)
	details = Label3D.new()
	details.name = "CanonicalStallArrears"
	details.position = Vector3(0,2.26,-0.205)
	details.font_size = 24
	details.pixel_size = 0.0045
	details.modulate = Color("#f5d7ab")
	details.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	details.no_depth_test = false
	add_child(details)

func sync_state(life: LifeState) -> void:
	if life == null or status == null:
		return
	var stall: Dictionary = StallEconomy.record(life)
	var active: bool = bool(stall["active"])
	status.text = "PUBLIC MARKET STALL\n" + ("LEASE ACTIVE" if active else "AVAILABLE TO LEASE")
	var due: int = StallEconomy.weekly_rent(float(life.s["economy"]["price_index"]))
	details.text = ("Next week ~NC %d rent" % due if active else "No weekly rent charged") + \
		("\nARREARS NC %d" % int(stall["arrears"]) if int(stall["arrears"]) > 0 else "")
	if active:
		details.text += "\nDISPLAY: " + ("QUALITY FIRST" if str(stall.get("display_priority","basic")) == "quality" else "EVERYDAY FIRST")
		details.text += "\nPRICE: " + str(stall.get("pricing","standard")).to_upper()
	lit_material.emission_energy_multiplier = 1.55 if active else 0.0

func diagnostics() -> Dictionary:
	return {"display":status != null,
		"status":status.text if status != null else "",
		"detail":details.text if details != null else "",
		"price_mode_visual":str(details.text).contains("PRICE: ") if details != null else false,
		"light":lit_material.emission_energy_multiplier if lit_material != null else 0.0,
		"collision_shapes":0}
