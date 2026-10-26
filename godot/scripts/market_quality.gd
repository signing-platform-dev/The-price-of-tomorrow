extends Node3D
class_name MarketQuality
## Stage 7: visual quality benchmark built entirely from original geometry.
## Uses MultiMesh batching for hundreds of ground motifs, rather than
## hundreds of individual MeshInstance3D draw objects. Old Market only.
## These features are cosmetic and do not alter traversal collision.

const STRAW := Color("#e9c795")
const TEAL := Color("#326a62")
const CLAY := Color("#b77a57")
const DARK := Color("#4a5751")
const PALE := Color("#d5cab0")
const LEAF := Color("#5a785f")

var batches: Array[MultiMeshInstance3D] = []
var decorative_instances := 0
var scene_nodes := 0
var materials: Dictionary = {}

func build() -> void:
	_sidewalk_motif()
	_crossroad_inlay()
	_stall_marketwares()
	_traffic_details()
	_roof_painted_stripes()

func _mat(col: Color, roughness: float = 0.79) -> StandardMaterial3D:
	var key := col.to_html()
	if materials.has(key):
		return materials[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = roughness
	m.metallic = 0.04
	materials[key] = m
	return m

func _mesh_box(name_value: String, place: Vector3, size_value: Vector3,
		col: Color) -> void:
	var part := MeshInstance3D.new()
	part.name = name_value
	var mesh := BoxMesh.new()
	mesh.size = size_value
	part.mesh = mesh
	part.position = place
	part.material_override = _mat(col)
	add_child(part)
	scene_nodes += 1

func _sphere(name_value: String, place: Vector3, radius: float, col: Color) -> void:
	var part := MeshInstance3D.new()
	part.name = name_value
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	part.mesh = mesh
	part.position = place
	part.material_override = _mat(col)
	add_child(part)
	scene_nodes += 1

func _batch(name_value: String, base_size: Vector3, positions: Array[Vector3],
		palette: Array[Color]) -> void:
	if positions.is_empty():
		return
	var geometry := BoxMesh.new()
	geometry.size = base_size
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.roughness = 0.82
	geometry.material = material
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = geometry
	multi.instance_count = positions.size()
	for i in range(positions.size()):
		var pos: Vector3 = positions[i]
		multi.set_instance_transform(i,Transform3D(Basis.IDENTITY,pos))
		multi.set_instance_color(i,palette[i % palette.size()])
	var draw := MultiMeshInstance3D.new()
	draw.name = name_value
	draw.multimesh = multi
	add_child(draw)
	batches.append(draw)
	decorative_instances += positions.size()
	scene_nodes += 1

func _sidewalk_motif() -> void:
	# Stylized modular sidewalk stones. One GPU instancing batch for
	# hundreds of small motifs across walkable strips. Not collision bodies.
	var slabs: Array[Vector3] = []
	var shades: Array[Color] = [PALE,STRAW,Color("#b6ae93"),Color("#a9b6a3")]
	for side in [-4.47,4.47]:
		for row in range(68):
			var z := -20.0 + float(row) * 0.60
			for offset in [-0.29,0.29]:
				slabs.append(Vector3(side+offset,0.090,z))
	_batch("Batched warm sidewalk paving",Vector3(0.48,0.025,0.50),slabs,shades)

func _crossroad_inlay() -> void:
	var crossing: Array[Vector3] = []
	var grades: Array[Color] = [PALE,Color("#dcc39a"),Color("#adbaa8")]
	for side in [-4.40,4.40]:
		for col in range(68):
			var x := -20.0 + float(col) * 0.60
			for stripe in [-0.22,0.22]:
				# Avoid cluttering the central vehicle carriageway.
				crossing.append(Vector3(x,0.092,side+stripe))
	_batch("Batched crosswalk edge stones",Vector3(0.51,0.018,0.34),crossing,grades)

func _stall_marketwares() -> void:
	for ix in [-8.2,8.2]:
		for iz in [-8.3,8.3]:
			var market_wood := CLAY if iz > 0.0 else TEAL
			_mesh_box("Market woven fascia",
				Vector3(ix,1.42,iz-0.87),Vector3(2.38,0.27,0.08),market_wood)
			_mesh_box("Market awning edge",
				Vector3(ix,2.28,iz-1.12),Vector3(3.02,0.10,0.20),DARK)
			_mesh_box("Market price board",
				Vector3(ix+0.80,1.14,iz-0.92),Vector3(0.52,0.36,0.10),PALE)
			for pos_id in range(3):
				var shift := -0.77 + float(pos_id) * 0.74
				var basket_color := STRAW if pos_id % 2 == 0 else PALE
				_sphere("Woven trade basket",Vector3(ix+shift,1.29,iz+0.1),0.22,basket_color)
			for pos_id in range(2):
				var offset := -0.55 + float(pos_id)*1.10
				_mesh_box("Trade cloth bundle",Vector3(ix+offset,1.21,iz+0.50),
					Vector3(0.47,0.21,0.33),CLAY if pos_id == 0 else TEAL)
	# Modular bus stop shelter texture detail. Only decorative, no extra collision.
	_mesh_box("Bus bench back",Vector3(3.95,0.78,-7.0),
		Vector3(0.15,0.80,2.45),DARK)
	_mesh_box("Bus stop trim",Vector3(3.95,1.67,-7.0),
		Vector3(0.92,0.10,2.68),STRAW)

func _traffic_details() -> void:
	var bollards: Array[Vector3] = []
	var colors: Array[Color] = [TEAL,DARK]
	for row in range(8):
		var z := -18.5+float(row)*5.2
		for side in [-5.60,5.60]:
			bollards.append(Vector3(side,0.34,z))
	_batch("Batched local street bollards",Vector3(0.19,0.69,0.19),
		bollards,colors)
	for side in [-1.0,1.0]:
		for ix in [-18.0,18.0]:
			var bx: float = ix+side*0.5
			_mesh_box("Market signage pole",Vector3(bx,1.18,-5.30),
				Vector3(0.13,2.36,0.13),DARK)
			_mesh_box("Market signage placard",Vector3(bx,2.23,-5.30),
				Vector3(1.24,0.48,0.09),TEAL)

func _roof_painted_stripes() -> void:
	var roofs: Array[Vector3] = []
	var palette: Array[Color] = [TEAL,STRAW,CLAY]
	for x in [-14.0,14.0]:
		for z in [-14.0,14.0]:
			for stripe in range(7):
				roofs.append(Vector3(x-3.45+float(stripe)*1.15,5.38,z))
	_batch("Batched roof material stripes",Vector3(0.51,0.018,8.48),roofs,palette)

func diagnostics() -> Dictionary:
	return {"batch_nodes":batches.size(),
		"batched_instances":decorative_instances,
		"standalone_decor_meshes":scene_nodes - batches.size(),
		"shared_material_count":materials.size()}
