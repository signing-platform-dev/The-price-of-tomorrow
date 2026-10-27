extends Node
class_name MarketSurfacePass
## Stage 9: original procedural tactile-looking materials, no external
## textures, model packs, photos, copyrighted brands or embedded fonts.
## Procedural maps stay in memory and share one texture per material type.

const DIM := 48
const KIND_PLASTER := "plaster"
const KIND_ROOF := "roof"
const KIND_ROAD := "road"
const KIND_PAVING := "paving"
var texture_atlas: Dictionary = {}
var touched: Array[Dictionary] = []
var shared_materials: Dictionary = {}
var surface_counts: Dictionary = {}
var applied := false

func initialize_atlas() -> void:
	if not texture_atlas.is_empty():
		return
	for kind in [KIND_PLASTER,KIND_ROOF,KIND_ROAD,KIND_PAVING]:
		texture_atlas[kind] = _make_texture(kind)

func _hash2(x: int, y: int, seed_value: int) -> float:
	var a: int = (x * 374761393 + y * 668265263 + seed_value * 1442695041) & 0x7fffffff
	a = (a ^ (a >> 13)) * 1274126177 & 0x7fffffff
	return float(a % 10000) / 10000.0

func _make_texture(kind: String) -> ImageTexture:
	var img := Image.create(DIM,DIM,false,Image.FORMAT_RGBA8)
	var type_seed: int = [KIND_PLASTER,KIND_ROOF,KIND_ROAD,KIND_PAVING].find(kind)+1
	for y in range(DIM):
		for x in range(DIM):
			var grain := _hash2(x,y,type_seed)
			var large := _hash2(floori(float(x)/6.0),floori(float(y)/6.0),type_seed+3)
			var shade: float = 0.89 + 0.12*grain + 0.10*large
			if kind == KIND_PLASTER:
				# Subtle painted stucco, much less uniform than default cubes.
				shade *= 0.97 if (x+y) % 19 == 0 else 1.0
			elif kind == KIND_ROOF:
				# Rhythmic roof-sheeting: stylized, not photo-real roofing.
				var seam := (x % 9 == 0) or (x % 9 == 1)
				shade *= 0.62 if seam else 0.98
			elif kind == KIND_ROAD:
				# Muted asphalt with rare aggregate specks.
				shade *= 1.16 if grain > 0.94 else 0.88
			elif kind == KIND_PAVING:
				var grout: bool = x % 12 == 0 or y % 12 == 0
				shade *= 0.72 if grout else 1.02
			shade = clampf(shade,0.18,1.0)
			img.set_pixel(x,y,Color(shade,shade,shade,1))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

func _classify(title: String) -> String:
	var label := title.to_lower()
	if label.contains("roof") or label.contains("parapet"):
		return KIND_ROOF
	if label == "northsouthroad" or label == "eastwestroad":
		return KIND_ROAD
	if label == "longpavement" or label == "crosspavement" or label.ends_with("_floor"):
		return KIND_PAVING
	for keyword in ["_front","_back","_side","_lintel","_doorjamb","facade","plaster"]:
		if label.contains(keyword):
			return KIND_PLASTER
	return ""

func _eligible(mesh: MeshInstance3D) -> bool:
	if not (mesh.mesh is BoxMesh):
		return false
	# Exterior decoration is managed by its own instancing pass.
	if mesh is MultiMeshInstance3D:
		return false
	return mesh.material_override is StandardMaterial3D

func _material_for(tint: Color, kind: String) -> StandardMaterial3D:
	var key: String = kind+":"+tint.to_html()
	if shared_materials.has(key):
		return shared_materials[key]
	var result := StandardMaterial3D.new()
	result.albedo_color = tint
	result.albedo_texture = texture_atlas[kind]
	result.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	result.uv1_scale = Vector3(3.0,3.0,3.0)
	result.roughness = 0.91 if kind != KIND_ROOF else 0.69
	result.metallic = 0.05 if kind == KIND_ROOF else 0.0
	shared_materials[key] = result
	return result

func apply_to(scene: Node) -> void:
	if applied:
		return
	initialize_atlas()
	applied = true
	_visit(scene)

func _visit(node: Node) -> void:
	if node is MeshInstance3D:
		var display: MeshInstance3D = node
		var style: String = _classify(str(node.name))
		if style != "" and _eligible(display):
			var previous: Material = display.material_override
			var source: StandardMaterial3D = previous as StandardMaterial3D
			display.material_override = _material_for(source.albedo_color,style)
			touched.append({"mesh":display,"previous":previous})
			surface_counts[style] = int(surface_counts.get(style,0))+1
	for child in node.get_children():
		if child != self:
			_visit(child)

func set_active(enabled: bool) -> void:
	for item in touched:
		var mesh: MeshInstance3D = item["mesh"]
		if not is_instance_valid(mesh):
			continue
		if enabled:
			var original: StandardMaterial3D = item["previous"]
			var kind := _classify(str(mesh.name))
			if kind != "":
				mesh.material_override = _material_for(original.albedo_color,kind)
		else:
			mesh.material_override = item["previous"]

func diagnostics() -> Dictionary:
	return {"texture_count":texture_atlas.size(),
		"touched_surfaces":touched.size(),
		"shared_materials":shared_materials.size(),
		"surface_counts":surface_counts.duplicate(true),
		"procedural_pixel_resolution":[DIM,DIM],
		"source":"original deterministic synthesized runtime textures"}
