extends Node3D
class_name DistrictFacadeDetail
## Stage 43: restrained human-scale visual depth for the genuine SIX walkable
## districts. Source-authored geometry only, deliberately non-colliding.
## DO NOT invent playable doors, inventory, government authority or routes.
## All box meshes/materials are reused within this optional graphics layer.

const HUBS := ["market","civic","campus","home","harbor","press"]
const SITES := [
	Vector3(-14.0,0.0,-14.0),Vector3(14.0,0.0,-14.0),
	Vector3(-14.0,0.0,14.0),Vector3(14.0,0.0,14.0)
]
const PAINT := {
	"market":["#b79d79","#d6bf97","#6b6251","#7e806b"],
	"civic":["#b5bdb4","#e0d8c2","#526d6b","#899186"],
	"campus":["#bba889","#d9c9a8","#617769","#777964"],
	"home":["#b69b86","#d4bca6","#666c60","#8f856f"],
	"harbor":["#939a91","#c4bfae","#515c5d","#77726b"],
	"press":["#b29c87","#d9c6aa","#575958","#83766b"]
}

var hub: String = ""
var piece_count: int = 0
var site_count: int = 0
var signature_count: int = 0
var mesh_cache: Dictionary = {}
var mat_cache: Dictionary = {}

func build(district: String) -> void:
	assert(HUBS.has(district),"Only lived districts can have facade dressing")
	if not HUBS.has(district):
		return
	for child in get_children():
		remove_child(child)
		child.queue_free()
	hub = district
	piece_count = 0
	site_count = 0
	signature_count = 0
	var colors: Array = PAINT[district]
	for index in range(SITES.size()):
		var p: Vector3 = SITES[index]
		_baseline(p,index,colors)
		_signature(p,index,colors)
		site_count += 1

func _color(hex: String) -> Color:
	return Color(hex)

func _material(tint: Color) -> StandardMaterial3D:
	var key: String = tint.to_html()
	if mat_cache.has(key):
		return mat_cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.roughness = 0.91
	m.metallic = 0.02
	mat_cache[key] = m
	return m

func _shape(dimensions: Vector3) -> BoxMesh:
	var key: String = str(dimensions)
	if mesh_cache.has(key):
		return mesh_cache[key]
	var m := BoxMesh.new()
	m.size = dimensions
	mesh_cache[key] = m
	return m

func _face(site: Vector3, x: float, y: float, outward: float) -> Vector3:
	# Front of both northern buildings faces +Z; southern ones face -Z.
	# This matches the actual MarketKit doors and never assumes extra doors.
	var direction: float = 1.0 if site.z < 0.0 else -1.0
	return Vector3(site.x+x,y,site.z+direction*(4.50+outward))

func _box(label: String, pos: Vector3, dimensions: Vector3, tint: Color) -> void:
	var part := MeshInstance3D.new()
	part.name = label
	part.mesh = _shape(dimensions)
	part.material_override = _material(tint)
	part.position = pos
	add_child(part)
	piece_count += 1

func _baseline(site: Vector3, index: int, colors: Array) -> void:
	var plaster: Color = _color(colors[0])
	var lime: Color = _color(colors[1])
	var metal: Color = _color(colors[2])
	var repair: Color = _color(colors[3])
	# Deep window reveals frame the actual existing glazed panes at ±3.05,
	# rather than painting opaque rectangles over Stage 41 daypart glow.
	for x in [-3.05,3.05]:
		for side in [-1.0,1.0]:
			_box("Deep window jamb",_face(site,x+side*0.93,2.25,0.35),
				Vector3(0.16,1.70,0.13),metal)
		for y in [1.42,3.08]:
			_box("Window relief course",_face(site,x,y,0.36),
				Vector3(1.98,0.12,0.16),lime)
		_box("Projecting rain sill",_face(site,x,1.39,0.50),
			Vector3(2.12,0.10,0.36),plaster)
		# A staggered shading lip reduces the painted-on window silhouette.
		_box("Window sun lip",_face(site,x,3.31,0.67),
			Vector3(2.26,0.11,0.58),lime)
	# Actual gutters/downpipes visually explain weather stains and depth.
	_box("Continuous rain gutter",_face(site,0.0,4.76,0.50),
		Vector3(9.25,0.16,0.21),metal)
	for edge in [-4.68,4.68]:
		_box("Rainwater downpipe",_face(site,edge,2.48,0.45),
			Vector3(0.11,4.25,0.12),metal)
		_box("Drain shoe",_face(site,edge,0.36,0.59),
			Vector3(0.18,0.48,0.30),metal)
	# Modest, individual plaster repairs avoid four factory-identical walls.
	var left: bool = index % 2 == 0
	var patch_x: float = -2.17 if left else 2.20
	_box("Retouched mineral plaster",_face(site,patch_x,0.82,0.25),
		Vector3(0.80,0.46,0.055),repair)
	_box("Old lime wash repair",_face(site,-patch_x,3.92,0.23),
		Vector3(0.57,0.39,0.048),plaster.darkened(0.08))
	# A lower, narrow stone plinth at the extreme wall ends only:
	# the 2.14 m actual entrance/threshold is never cosmetically closed.
	for edge in [-3.9,3.9]:
		_box("Low rain splash plinth",_face(site,edge,0.23,0.30),
			Vector3(1.8,0.45,0.11),plaster.darkened(0.17))

func _signature(site: Vector3, index: int, colors: Array) -> void:
	var warm: Color = _color(colors[1])
	var iron: Color = _color(colors[2])
	var weather: Color = _color(colors[3])
	match hub:
		"market":
			# Low, heavy cloth valance below the existing real exterior porch.
			# This does not fabricate stock or another stall owner.
			for n in range(5):
				var px: float = -1.55+float(n)*0.78
				_box("Market woven shade seam",_face(site,px,3.09,1.41),
					Vector3(0.51,0.11,0.18),
					warm if n%2==0 else weather)
				signature_count += 1
		"civic":
			# Public door is unchanged; a restrained pair of vertical reveals
			# gives a recognizable institutional approach without false seals.
			for x in [-1.45,1.45]:
				_box("Civic pilaster",_face(site,x,1.76,0.44),
					Vector3(0.25,2.74,0.21),warm)
				signature_count += 1
		"campus":
			# Practical high-level cross-ventilation, not fantasy glass towers.
			for n in range(4):
				_box("Campus cross-ventilation blade",
					_face(site,-1.07+float(n)*0.69,3.66,0.39),
					Vector3(0.48,0.15,0.16),iron)
				signature_count += 1
		"home":
			# Above eye height: household privacy and protection from sun.
			for n in range(6):
				_box("Residential shade louver",
					_face(site,-1.6+float(n)*0.65,3.75,0.36),
					Vector3(0.15,0.68,0.12),weather)
				signature_count += 1
		"harbor":
			# Visible workshop grilles, but the real doors are still owned
			# solely by HarborPressKit and cannot be bypassed.
			for n in range(4):
				_box("Harbor industrial lintel blade",
					_face(site,-1.6+float(n)*1.05,3.64,0.38),
					Vector3(0.72,0.19,0.18),iron)
				signature_count += 1
		"press":
			# Corrected-print notice casing is generic; no fabricated news.
			for x in [-1.65,1.65]:
				_box("Press notice frame",_face(site,x,1.72,0.40),
					Vector3(0.89,0.86,0.09),warm)
				_box("Press notice edge",_face(site,x,1.20,0.48),
					Vector3(1.05,0.09,0.16),iron)
				signature_count += 2

func diagnostics() -> Dictionary:
	return {
		"hub":hub,"buildings":site_count,"decorative_meshes":piece_count,
		"district_specific_parts":signature_count,
		"shared_box_shapes":mesh_cache.size(),"shared_materials":mat_cache.size(),
		"physics_colliders":_count_colliders(),"interactables":0,
		"alters_life":false
	}

func _count_colliders() -> int:
	var count: int = 0
	for child in get_children():
		if child is CollisionObject3D or child is CollisionShape3D:
			count += 1
	return count
