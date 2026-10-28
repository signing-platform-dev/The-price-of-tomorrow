extends Node3D
class_name DistrictRoofline
## Stage 41: original roof/entry silhouette layer shared by all SIX hubs.
## Cosmetic only: zero collisions, no interactive hotspots, no new economy.
## Cached source-defined materials/box meshes limit low-end PC overhead.

const HUBS := ["market","civic","campus","home","harbor","press"]
const SITES := [
	Vector3(-14.0,0,-14.0),Vector3(14.0,0,-14.0),
	Vector3(-14.0,0,14.0),Vector3(14.0,0,14.0)
]
var hub := ""
var part_count := 0
var site_count := 0
var shared_materials: Dictionary = {}
var shared_shapes: Dictionary = {}

func build(district: String) -> void:
	assert(HUBS.has(district),"Roofline requires one canonical lived district")
	if not HUBS.has(district):
		return
	hub = district
	for child in get_children():
		remove_child(child)
		child.queue_free()
	part_count = 0
	site_count = 0
	var tint: Color = _base_color(district)
	for index in range(SITES.size()):
		var site: Vector3 = SITES[index]
		var is_front: bool = site.z < 0.0
		_roof_frame(site,tint,index)
		if is_front:
			_entry_shade(site,tint,index)
		match district:
			"harbor":
				_industrial_roof(site,index)
			"press":
				_printing_roof(site,index)
			"home":
				_residential_roof(site,index)
			"market":
				_market_roof(site,index)
			"civic":
				_civic_roof(site,index)
			"campus":
				_study_roof(site,index)
		site_count += 1

func _base_color(district: String) -> Color:
	match district:
		"harbor": return Color("#657b7c")
		"press": return Color("#9b785e")
		"home": return Color("#a37d63")
		"market": return Color("#b18d5b")
		"civic": return Color("#96a398")
		"campus": return Color("#819b87")
	return Color("#898c7d")

func _block(name: String, point: Vector3, dimensions: Vector3,
		tint: Color, angle: float = 0.0) -> void:
	# Visual roofline is deliberately not a StaticBody3D. Physical doors,
	# NPC paths, floor, route stops and building collisions stay untouched.
	var shape_id: String = str(dimensions)
	var shape: BoxMesh = shared_shapes.get(shape_id)
	if shape == null:
		shape = BoxMesh.new()
		shape.size = dimensions
		shared_shapes[shape_id] = shape
	var tint_id: String = tint.to_html()
	var material: StandardMaterial3D = shared_materials.get(tint_id)
	if material == null:
		material = StandardMaterial3D.new()
		material.albedo_color = tint
		material.roughness = 0.85
		material.metallic = 0.07 if hub == "harbor" else 0.0
		shared_materials[tint_id] = material
	var piece := MeshInstance3D.new()
	piece.name = name
	piece.mesh = shape
	piece.material_override = material
	piece.position = point
	piece.rotation_degrees.z = angle
	add_child(piece)
	part_count += 1

func _roof_frame(site: Vector3, accent: Color, index: int) -> void:
	# The earlier 10.2 x 9.35 rooftop parapet is approximately y=5.24.
	# This lower, inset roof relief makes a visual silhouette above it.
	var top := site + Vector3(0,5.42,0)
	var edge: Color = accent.lightened(0.16)
	for x in [-4.55,4.55]:
		_block("Roof side cornice",top+Vector3(x,0,0),
			Vector3(0.20,0.27,8.85),accent)
	for z in [-4.1,4.1]:
		_block("Roof cross cornice",top+Vector3(0,0,z),
			Vector3(9.20,0.27,0.21),edge)
	# Asymmetry breaks the repeated four identical large squares.
	var offset: float = -1.75 if index%2 == 0 else 1.75
	_block("Inset roof deck",top+Vector3(offset,0.03,0.1),
		Vector3(3.75,0.10,3.1),accent.darkened(0.28))
	_block("Rooftop light well",top+Vector3(offset,0.13,-0.25),
		Vector3(2.30,0.08,1.65),Color("#445c5a"))

func _entry_shade(site: Vector3, accent: Color, index: int) -> void:
	# An actual external porch/canopy. This has no collision and does not
	# create an entry for closed sites; the original door gate still owns it.
	var z_front: float = site.z + 4.5
	var secondary: Color = accent.lightened(0.23)
	_block("Deep entry canopy",Vector3(site.x,3.20,z_front+0.86),
		Vector3(4.05,0.13,2.05),secondary)
	for side in [-1.82,1.82]:
		_block("Suspended canopy bracket",
			Vector3(site.x+side,3.02,z_front+0.72),
			Vector3(0.13,0.43,0.12),accent.darkened(0.23))
	# Recessed graphic above the true entrance, no giant floating label.
	_block("Door surround relief",Vector3(site.x,2.86,z_front+0.20),
		Vector3(2.62,0.22,0.15),accent.darkened(0.20))
	if index == 1:
		_block("Office sun-breaker",Vector3(site.x+3.82,3.36,z_front+0.23),
			Vector3(0.25,1.85,0.10),secondary)

func _industrial_roof(site: Vector3, index: int) -> void:
	# Three low sawtooth workshop clerestories; no extra crane obstruction.
	var paint := Color("#a6b4ae") if index%2==0 else Color("#a08f73")
	for n in range(3):
		var x: float = site.x-2.55+float(n)*2.55
		_block("Harbor sawtooth ridge",Vector3(x,5.83,site.z+0.9),
			Vector3(0.35,0.66,5.45),paint,17.0)
		_block("Clerestory light strip",Vector3(x+0.32,5.58,site.z+0.9),
			Vector3(0.24,0.24,5.05),Color("#334f57"))
	_block("Warehouse extraction hood",site+Vector3(3.1,5.78,-2.30),
		Vector3(1.10,0.63,1.05),Color("#4c6262"))

func _printing_roof(site: Vector3, index: int) -> void:
	# Independent print rooms, rooftop lights and honest modest machinery.
	for n in range(3):
		var x: float = site.x-2.6+float(n)*2.2
		_block("Press roof skylight frame",Vector3(x,5.58,site.z+1.0),
			Vector3(1.40,0.18,2.30),Color("#514b47"))
		_block("Press roof skylight glass",Vector3(x,5.70,site.z+1.0),
			Vector3(1.18,0.10,2.05),Color("#8fb2a7"))
	var stack_offset: float = 3.10 if index%2==0 else -3.10
	_block("Printing works vent stack",
		site+Vector3(stack_offset,6.10,-2.35),
		Vector3(0.80,1.25,0.80),Color("#766b5e"))
	_block("Vent cap",
		site+Vector3(stack_offset,6.78,-2.35),
		Vector3(1.05,0.12,1.05),Color("#aa9879"))

func _residential_roof(site: Vector3, index: int) -> void:
	# Shared water storage and shade/cooling; explicitly not luxury villas.
	var shade := Color("#cdb38d") if index%2==0 else Color("#93a990")
	for n in range(3):
		_block("Small roof shade timber",site+Vector3(-2.45+float(n)*2.4,
			5.68,0.80),Vector3(0.18,0.14,5.9),shade)
	_block("Household water cistern",site+Vector3(2.65,5.95,-2.1),
		Vector3(1.25,0.90,1.20),Color("#687b70"))
	_block("Water tank lid",site+Vector3(2.65,6.47,-2.1),
		Vector3(1.36,0.10,1.32),Color("#c6baa0"))

func _market_roof(site: Vector3, index: int) -> void:
	# Fabric shade breaks uniform rooftops without implying saleable stock.
	var cloth: Color = Color("#d7ba84") if index%2==0 else Color("#65847a")
	for n in range(4):
		_block("Traders woven roof shade",site+Vector3(-2.8+float(n)*1.85,
			5.67,0.0),Vector3(0.90,0.13,6.9),cloth if n%2==0 else cloth.darkened(0.15))
	_block("Covered storeroom vent",site+Vector3(0,5.90,-2.9),
		Vector3(1.30,0.55,0.68),Color("#b9a487"))

func _civic_roof(site: Vector3, index: int) -> void:
	# Restraint and asymmetry: roof balustrade and modest public lightwell.
	for n in range(4):
		var x: float = site.x-3.1+float(n)*2.1
		_block("Civic roof balustrade",Vector3(x,5.75,site.z-3.95),
			Vector3(0.19,0.65,0.20),Color("#dbd0b3"))
	_block("Civic rainwater canopy",site+Vector3(0,5.70,0.9),
		Vector3(5.5,0.21,2.50),Color("#9aaf9e"))
	if index%2 == 0:
		_block("Public roof lantern",site+Vector3(1.6,6.10,0.9),
			Vector3(1.4,0.65,1.3),Color("#d3c5a3"))

func _study_roof(site: Vector3, index: int) -> void:
	# Reading light wells; these are not fake laboratories or IoT gadgets.
	for n in range(3):
		_block("Reading room high skylight",
			site+Vector3(-2.5+float(n)*2.5,5.67,1.0),
			Vector3(1.75,0.17,3.4),Color("#aec9b5"))
	for k in [-3.15,3.15]:
		_block("Quiet school roof pergola",site+Vector3(k,5.88,-2.5),
			Vector3(0.20,0.68,0.2),Color("#756f56"))

func diagnostics() -> Dictionary:
	return {"hub":hub,"buildings":site_count,
		"decorative_meshes":part_count,
		"shared_materials":shared_materials.size(),
		"shared_box_shapes":shared_shapes.size(),
		"has_physical_colliders":_has_colliders()}

func _has_colliders() -> bool:
	for child in get_children():
		if child is CollisionObject3D:
			return true
	return false
