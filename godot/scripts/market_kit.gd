extends Node3D
class_name MarketKit
## 3D Stage 2 — reusable original low-poly environment kit.
## No remote art, imported models, branded signage or unverifiable asset rights.
## Exterior doors are physical; interacting moves the existing avatar to a furnished,
## genuinely walkable interior while the LifeState economy/story remains unchanged.

const WALL_HEIGHT := 4.65
const ROOM_HEIGHT := 3.75
const ROOM_SIZE := Vector2(10.0, 9.0)

var entrances: Array[Dictionary] = []
var interiors: Dictionary = {}

func construct() -> void:
	# Three walkable interiors are detached from the main map for camera clarity,
	# rather than being disguised as menu-only interactions.
	var sites: Array[Dictionary] = [
		{"id":"cooperative", "name":"Traders' Cooperative", "site":Vector3(-14, 0, -14),
			"room_x":72.0, "front":1.0, "plaster":Color("#c8a47b"),
			"trim":Color("#4f6d61"), "action":"street"},
		{"id":"council", "name":"District Council", "site":Vector3(14, 0, -14),
			"room_x":100.0, "front":1.0, "plaster":Color("#a4b8a4"),
			"trim":Color("#425f62"), "action":"harbor"},
		{"id":"community", "name":"Community Office", "site":Vector3(14, 0, 14),
			"room_x":128.0, "front":-1.0, "plaster":Color("#d5bd90"),
			"trim":Color("#84634b"), "action":"people"}
	]
	for site in sites:
		_make_facade(site, true)
		_make_interior(site)
	_make_facade({"id":"homes", "name":"Private Residences",
		"site":Vector3(-14,0,14), "room_x":0.0, "front":-1.0,
		"plaster":Color("#bc8d76"), "trim":Color("#586e68")}, false)
	_street_furniture()

func _make_facade(site: Dictionary, public_entry: bool) -> void:
	var p: Vector3 = site["site"]
	var front: float = site["front"]
	var plaster: Color = site["plaster"]
	var trim: Color = site["trim"]
	var h: float = WALL_HEIGHT if public_entry else 4.2
	var z_front: float = p.z + front * 4.5
	# Hollow building with actual collision on every wall. The door itself
	# is a solid panel (interaction, not automatically traversable).
	_block(str(site["id"]) + "_floor", p + Vector3(0, 0.06, 0),
		Vector3(9.8, 0.12, 8.9), Color("#a68f70"), true)
	_block(str(site["id"]) + "_back", p + Vector3(0, h * 0.5, -front * 4.5),
		Vector3(10.0, h, 0.26), plaster, true)
	for x in [-4.9, 4.9]:
		_block(str(site["id"]) + "_side", p + Vector3(x, h*0.5, 0),
			Vector3(0.25, h, 9.0), plaster, true)
	for x in [-3.05, 3.05]:
		_block(str(site["id"]) + "_front", Vector3(p.x+x, h*0.5, z_front),
			Vector3(3.9, h, 0.28), plaster, true)
	_block(str(site["id"]) + "_lintel", Vector3(p.x, h-0.55, z_front),
		Vector3(2.2, 1.1, 0.31), trim, true)
	_block(str(site["id"]) + "_door", Vector3(p.x, 1.28, z_front),
		Vector3(2.14, 2.55, 0.22), Color("#5b483d"), true)
	_block(str(site["id"]) + "_handle", Vector3(p.x+0.66, 1.22, z_front+front*0.14),
		Vector3(0.08, 0.20, 0.08), Color("#efd3a0"))
	_block(str(site["id"]) + "_roof", p + Vector3(0, h+0.14, 0),
		Vector3(10.6, 0.28, 9.5), trim, true)
	_block(str(site["id"]) + "_fascia", Vector3(p.x, h-0.03, z_front+front*0.2),
		Vector3(9.9, 0.36, 0.24), Color("#e8c89b"))
	for offset in [-3.05, 3.05]:
		_window(Vector3(p.x+offset, 2.25, z_front+front*0.19), trim, public_entry)
		_block("Upper Slatted Vent", Vector3(p.x+offset, 3.52, z_front+front*0.20),
			Vector3(1.65, 0.18, 0.06), trim)
	# Readable shop labels in the physical space.
	_sign(str(site["name"]), Vector3(p.x, h+0.56, z_front), 49)
	_block("Approach Paving", Vector3(p.x, 0.045, z_front+front*1.35),
		Vector3(3.0, 0.08, 2.6), Color("#cebea1"))
	if public_entry:
		var threshold := Vector3(p.x, 0, z_front + front * 1.4)
		var room_id: String = site["id"]
		entrances.append({"kind":"enter", "space":"outdoor", "label":"Enter " + str(site["name"]),
			"position":threshold, "destination":room_id, "tab":str(site["action"])})
		_marker(threshold, Color("#e6c77e"))
	else:
		_sign("PRIVATE", Vector3(p.x, 2.4, z_front+front*0.28), 24)

func _make_interior(site: Dictionary) -> void:
	var room_id: String = site["id"]
	var x: float = float(site["room_x"])
	var origin := Vector3(x, 0, 0)
	var accent: Color = site["trim"]
	var plaster: Color = site["plaster"]
	interiors[room_id] = {"name":site["name"], "spawn":Vector3(x, 0.2, 2.0),
		"action":site["action"], "origin":origin}
	_block(room_id+"_room_floor", origin+Vector3(0,-0.20,0), Vector3(10,0.4,9),
		Color("#b3a48b"), true)
	# The ceiling remains open so the isometric camera can see inside. Physical
	# wall sections and a 2.2m opening create a real path through the room.
	_block(room_id+"_room_rear", origin+Vector3(0,ROOM_HEIGHT*0.5,-4.5),
		Vector3(10,ROOM_HEIGHT,0.22), plaster, true)
	for side in [-4.9,4.9]:
		_block(room_id+"_room_side", origin+Vector3(side,ROOM_HEIGHT*0.5,0),
			Vector3(0.22,ROOM_HEIGHT,9), plaster, true)
	for side in [-3.05,3.05]:
		_block(room_id+"_room_doorjamb", origin+Vector3(side,ROOM_HEIGHT*0.5,4.5),
			Vector3(3.9,ROOM_HEIGHT,0.22), plaster, true)
	_block(room_id+"_room_doorbeam", origin+Vector3(0,3.25,4.5),
		Vector3(2.2,1.0,0.25), accent, true)
	_block(room_id+"_room_header", origin+Vector3(0,ROOM_HEIGHT+0.10,-4.43),
		Vector3(10.0,0.2,0.23), accent)
	# Proportional furniture keeps a clear central 2.2m circulation aisle.
	_block(room_id+"_main_desk", origin+Vector3(0,0.65,-2.45),
		Vector3(3.4,1.3,1.05), Color("#75614b"), true)
	_block(room_id+"_desk_top", origin+Vector3(0,1.34,-2.45),
		Vector3(3.75,0.15,1.24), Color("#d2b88e"), true)
	for side in [-3.45,3.45]:
		_block(room_id+"_shelf", origin+Vector3(side,0.85,-2.40),
			Vector3(0.72,1.7,2.5), Color("#866748"), true)
		for level in [0.45,1.15]:
			_block(room_id+"_shelf_rail", origin+Vector3(side,level,-2.4),
				Vector3(0.9,0.12,2.53), Color("#dab88b"))
	for side in [-2.5,2.5]:
		_block(room_id+"_bench", origin+Vector3(side,0.33,1.02),
			Vector3(1.45,0.66,0.55), Color("#6a7e6e"), true)
		_block(room_id+"_bench_back", origin+Vector3(side,0.85,1.33),
			Vector3(1.45,0.95,0.12), Color("#4b685a"), true)
	_block(room_id+"_notice", origin+Vector3(0,2.10,-4.34),
		Vector3(2.9,1.15,0.09), Color("#e6d4af"))
	_sign(str(site["name"]).to_upper(), origin+Vector3(0,2.38,-4.24), 28)
	for side in [-4.55,4.55]:
		_block(room_id+"_art_column", origin+Vector3(side,2.5,0),
			Vector3(0.24,2.3,0.32), accent)
	# Distinctive furnishings: documents, supplies or community information.
	if room_id == "cooperative":
		for k in range(4):
			_block("Ledger Bundle", origin+Vector3(-1.2+float(k)*0.78,1.47,-2.45),
				Vector3(0.52,0.12,0.48), Color("#f0dfb4"))
		_block("Inventory Scale", origin+Vector3(2.8,1.10,-0.75),
			Vector3(1.10,0.20,0.80), Color("#8eaa9c"), true)
	elif room_id == "council":
		for k in range(3):
			_block("Council Record", origin+Vector3(-0.9+float(k)*0.9,1.48,-2.45),
				Vector3(0.54,0.15,0.46), Color("#e2e1d1"))
		_block("Public Hearing Board", origin+Vector3(-4.65,2.15,-0.9),
			Vector3(0.15,1.45,2.40), Color("#e9d8ad"))
	else:
		_block("Community Aid Register", origin+Vector3(0,1.48,-2.45),
			Vector3(1.40,0.10,0.74), Color("#f0dcc1"))
		_block("Notice Box", origin+Vector3(4.6,1.40,-1.05),
			Vector3(0.30,0.92,1.10), Color("#8cae99"))
	# Interior exit and real content: no stage-only play economy.
	var exit_point := origin+Vector3(0,0,3.38)
	entrances.append({"kind":"exit", "space":room_id, "label":"Leave " + str(site["name"]),
		"position":exit_point, "destination":"outdoor"})
	_marker(exit_point, Color("#d8be9f"))
	var action_pos := origin+Vector3(0,0,-0.85)
	entrances.append({"kind":"activity", "space":room_id, "label":"Use " + str(site["name"]),
		"position":action_pos, "tab":str(site["action"])})
	_marker(action_pos, Color("#a5d4bd"))

func _street_furniture() -> void:
	for x in [-6.25, 6.25]:
		for z in [-14.4, 14.4]:
			_block("Pavement Bench", Vector3(x,0.43,z),
				Vector3(1.55,0.22,0.55), Color("#b88b64"), true)
			for dx in [-0.5,0.5]:
				_block("Bench Leg", Vector3(x+dx,0.19,z),
					Vector3(0.13,0.4,0.4), Color("#4d635b"))
			_block("Low Planter", Vector3(x-1.6,0.30,z),
				Vector3(0.9,0.6,0.85), Color("#ac8564"), true)
			_ball("Planter Leaves", Vector3(x-1.6,0.85,z),0.5,Color("#5d8366"))
	for z in [-18.0,18.0]:
		for x in [-1.5,1.5]:
			_block("Crosswalk",Vector3(x,0.067,z),Vector3(0.78,0.02,1.12),Color("#e3d9ba"))
	for x in [-18.0,18.0]:
		for z in [-1.5,1.5]:
			_block("Crosswalk",Vector3(x,0.067,z),Vector3(1.12,0.02,0.78),Color("#e3d9ba"))
	# Lamppost lighting geometry: small scope, no runtime shadows per pole.
	for x in [-5.75,5.75]:
		for z in [-17.0,17.0]:
			_block("Streetlight Base",Vector3(x,1.35,z),
				Vector3(0.12,2.7,0.12),Color("#3f4b48"))
			_block("Streetlight Arm",Vector3(x,2.68,z+0.35),
				Vector3(0.12,0.10,0.84),Color("#3f4b48"))
			_block("Streetlight Lantern",Vector3(x,2.61,z+0.70),
				Vector3(0.45,0.14,0.36),Color("#fff1cb"))

func room_spawn(room_id: String) -> Vector3:
	return interiors.get(room_id, {}).get("spawn", Vector3.ZERO)

func has_room(room_id: String) -> bool:
	return interiors.has(room_id)

func room_name(room_id: String) -> String:
	return str(interiors.get(room_id, {}).get("name","Old Market"))

func _window(location: Vector3, trim: Color, has_shutters: bool) -> void:
	_block("Window Reveal", location,Vector3(2.05,1.62,0.07),trim)
	_block("Window Glass", location+Vector3(0,0,0.05),
		Vector3(1.70,1.30,0.06),Color("#91b9af"))
	_block("Mullion", location+Vector3(0,0,0.10),
		Vector3(0.07,1.36,0.06),Color("#e8d8b9"))
	if has_shutters:
		for side in [-1.0,1.0]:
			_block("Shutter",location+Vector3(side,0,0.05),
				Vector3(0.15,1.6,0.12),trim)

func _marker(location: Vector3, tint: Color) -> void:
	_block("Action Plate",location+Vector3(0,0.08,0),
		Vector3(0.75,0.12,0.75),tint)
	_ball("Action Beacon",location+Vector3(0,0.94,0),0.18,tint)

func _sign(message: String, location: Vector3, size: int) -> void:
	var label := Label3D.new()
	label.text = message
	label.font_size = size
	label.pixel_size = 0.005
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.modulate = Color("#fff0d6")
	label.position = location
	add_child(label)

func _ball(title: String, pos: Vector3, radius: float, tint: Color) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	var display := MeshInstance3D.new()
	display.name = title
	display.position = pos
	display.mesh = mesh
	display.material_override = _mat(tint)
	add_child(display)

func _block(title: String, pos: Vector3, dims: Vector3, tint: Color, solid: bool = false) -> void:
	var mesh := BoxMesh.new()
	mesh.size = dims
	var display := MeshInstance3D.new()
	display.name = title
	display.mesh = mesh
	display.position = pos
	display.material_override = _mat(tint)
	add_child(display)
	if solid:
		var body := StaticBody3D.new()
		body.name = title + " Collider"
		body.position = pos
		var collision := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = dims
		collision.shape = box
		body.add_child(collision)
		add_child(body)

func _mat(tint: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = 0.84
	return mat
