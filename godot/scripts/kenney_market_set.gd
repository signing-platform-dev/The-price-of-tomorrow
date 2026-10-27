extends Node3D
class_name KenneyMarketSet
## Stage 10: actual authored third-party polygon meshes integrated at runtime.
## Kenney City Kit (Suburban), CC0 1.0, original author Kenney.
## Source and exact upstream blobs: docs/3D_STAGE_10_ASSET_LICENSES.md.
##
## We only add *visual overlays* in safe, deliberately chosen exterior spots.
## Existing MarketKit walls, doors, NavMesh and gameplay triggers remain
## unchanged and retain their genuine physical collision.

const PREFIX := "res://godot/assets/kenney_city_suburban/"
const BUILDING := PREFIX + "building-type-h.obj"
const PLANTER := PREFIX + "planter.obj"
const FENCE := PREFIX + "fence-1x3.obj"
const TREE := PREFIX + "tree-small.obj"
const EXPECTED_COUNT := 4

var loaded_resources: Dictionary = {}
var imported_models := 0
var visual_instances := 0
var initialized := false
var material_cache: Dictionary = {}

func _material(tint: Color) -> StandardMaterial3D:
	var key: String = tint.to_html()
	if material_cache.has(key):
		return material_cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.roughness = 0.76
	m.metallic = 0.01
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	material_cache[key] = m
	return m

func _get_mesh(uri: String) -> Mesh:
	if loaded_resources.has(uri):
		return loaded_resources[uri]
	var source: Resource = load(uri)
	if source is Mesh:
		var model: Mesh = source
		loaded_resources[uri] = model
		imported_models += 1
		return model
	push_warning("Optional CC0 external model unavailable; original procedural building is intact: " + uri)
	return null

func _decorate_model(file: String, title: String, position_3d: Vector3,
		scale_3d: Vector3, tint: Color, yaw_degrees: float = 0.0) -> MeshInstance3D:
	var mesh: Mesh = _get_mesh(file)
	if mesh == null:
		return null
	var part := MeshInstance3D.new()
	part.name = title
	part.mesh = mesh
	part.position = position_3d
	part.scale = scale_3d
	part.rotation_degrees.y = yaw_degrees
	part.material_override = _material(tint)
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	part.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(part)
	visual_instances += 1
	return part

func construct() -> void:
	if initialized:
		return
	initialized = true
	# The residential/private corner's original wall colliders and
	# navigation exclusions remain unchanged. This high-detail exterior
	# adds the source artist's windows, eaves and complex authored topology.
	_decorate_model(BUILDING,"CC0 Kenney Private Residence",
		Vector3(-14.0,0.14,14.0),Vector3(7.15,7.15,7.15),Color("#cba685"),180.0)
	# Small authored landscape accents on existing non-walkable footprints.
	# Never put planters or railings on a public doorway/interchange.
	for z in [-15.4,15.6]:
		_decorate_model(PLANTER,"CC0 Kenney Raised Planter",
			Vector3(-19.0,0.13,z),Vector3(4.1,4.1,4.1),Color("#8a9d7d"))
	for x in [-19.2,-16.2,-13.2]:
		_decorate_model(FENCE,"CC0 Kenney Wrought Fence",
			Vector3(x,0.16,19.2),Vector3(2.15,2.15,2.15),Color("#64746c"))
	for x in [-7.4,7.4]:
		_decorate_model(TREE,"CC0 Kenney Sculpted Tree",
			Vector3(x,0.14,16.0),Vector3(5.6,5.6,5.6),Color("#547762"))
	# All four distinct audited mesh resources are present in the scene.
	# This operation is cosmetic: no new physics bodies or gameplay costs.

func quality_visible(active: bool) -> void:
	visible = active

func diagnostics() -> Dictionary:
	var authored_triangles := 0
	for value in loaded_resources.values():
		var mesh: Mesh = value
		for surf in range(mesh.get_surface_count()):
			var arrays: Array = mesh.surface_get_arrays(surf)
			var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			authored_triangles += int(idx.size()/3) if not idx.is_empty() else int(verts.size()/3)
	return {"author":"Kenney","license":"CC0-1.0",
		"resource_count":imported_models,
		"required_distinct_sources":EXPECTED_COUNT,
		"scene_model_instances":visual_instances,
		"source_mesh_triangle_count":authored_triangles,
		"physics_bodies":_count_physics(self),
		"art_status":"externally authored CC0 low-poly meshes; no animation rig imported"}

func _count_physics(node: Node) -> int:
	var result := 1 if node is CollisionObject3D else 0
	for child in node.get_children():
		result += _count_physics(child)
	return result
