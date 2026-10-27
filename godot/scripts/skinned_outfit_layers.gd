extends Node
class_name SkinnedOutfitLayers
## Stage 13: true secondary SKINNED mesh surfaces built from the licensed
## source humanoid's own vertex triangles and exact bone-weight streams.
## Original, conservative geometric tailoring. Not a professional costume kit.
## No source model, animation, or proprietary rig is redistributed anew.
const REGIONS := {
	"UpperGarment": Vector2(0.45,0.77),
	"LowerGarment": Vector2(0.06,0.46)
}
const OFFSETS := {"UpperGarment":0.009,"LowerGarment":0.012}

## Reuse one immutable generated mesh per body zone across all copies of the
## identical imported CC0 humanoid; leave each actor's Skin/material separate.
static var SHARED_SHELL_MESHES: Dictionary = {}

var garments: Dictionary = {}
var originals: Array[MeshInstance3D] = []
var triangles: Dictionary = {}
var garments_ready := false
var source_height := 0.0
var warnings: Array[String] = []

func build(source_parts: Array[MeshInstance3D]) -> bool:
	if garments_ready:
		return true
	if source_parts.is_empty():
		warnings.append("No imported humanoid mesh available.")
		return false
	originals = source_parts
	var ymin := INF
	var ymax := -INF
	for part in source_parts:
		if part.mesh == null:
			continue
		var box := part.mesh.get_aabb()
		ymin = minf(ymin,box.position.y)
		ymax = maxf(ymax,box.end.y)
	source_height = ymax-ymin
	if is_inf(source_height) or source_height < 0.05:
		warnings.append("Source skinned mesh has invalid body height.")
		return false
	for region in REGIONS.keys():
		var built_mesh := ArrayMesh.new()
		var count := 0
		var template: MeshInstance3D = source_parts[0]
		if SHARED_SHELL_MESHES.has(region):
			var cache: Dictionary = SHARED_SHELL_MESHES[region]
			built_mesh = cache["mesh"]
			count = int(cache["triangles"])
		else:
			for part in source_parts:
				if part.mesh == null:
					continue
				for surface in range(part.mesh.get_surface_count()):
					var data: Array = part.mesh.surface_get_arrays(surface)
					if data.size() <= Mesh.ARRAY_WEIGHTS:
						continue
					var verts: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
					var normals: PackedVector3Array = data[Mesh.ARRAY_NORMAL]
					var joints: PackedInt32Array = data[Mesh.ARRAY_BONES]
					var weights: PackedFloat32Array = data[Mesh.ARRAY_WEIGHTS]
					var faces: PackedInt32Array = data[Mesh.ARRAY_INDEX]
					if verts.is_empty() or joints.is_empty() or weights.is_empty():
						continue
					if normals.size() != verts.size():
						continue
					var influences: int = int(joints.size()/verts.size())
					if influences != 4 and influences != 8:
						continue
					if weights.size() != joints.size():
						continue
					var lower: float = (REGIONS[region] as Vector2).x
					var upper: float = (REGIONS[region] as Vector2).y
					var coords := PackedVector3Array()
					var out_normal := PackedVector3Array()
					var out_joints := PackedInt32Array()
					var out_weights := PackedFloat32Array()
					var face_count := faces.size() if not faces.is_empty() else verts.size()
					for idx in range(0,face_count-2,3):
						var ids := [
							faces[idx] if not faces.is_empty() else idx,
							faces[idx+1] if not faces.is_empty() else idx+1,
							faces[idx+2] if not faces.is_empty() else idx+2
						]
						var allowed := true
						for vertex_id in ids:
							var ny := (verts[vertex_id].y-ymin)/source_height
							if ny < lower or ny > upper:
								allowed = false
								break
						if not allowed:
							continue
						for vertex_id in ids:
							var displacement: Vector3 = normals[vertex_id].normalized() * (
								float(OFFSETS[region])*source_height)
							coords.append(verts[vertex_id]+displacement)
							out_normal.append(normals[vertex_id])
							for b in range(influences):
								out_joints.append(joints[vertex_id*influences+b])
								out_weights.append(weights[vertex_id*influences+b])
						count += 1
					if coords.size() < 3:
						continue
					var layout: Array = []
					layout.resize(Mesh.ARRAY_MAX)
					layout[Mesh.ARRAY_VERTEX] = coords
					layout[Mesh.ARRAY_NORMAL] = out_normal
					layout[Mesh.ARRAY_BONES] = out_joints
					layout[Mesh.ARRAY_WEIGHTS] = out_weights
					var flags := Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS if influences == 8 else 0
					built_mesh.add_surface_from_arrays(
						Mesh.PRIMITIVE_TRIANGLES,layout,[],{},flags)
					template = part
			if built_mesh.get_surface_count() > 0:
				SHARED_SHELL_MESHES[region] = {"mesh":built_mesh,"triangles":count}
		if built_mesh.get_surface_count() < 1 or template == null:
			warnings.append("Body region has no usable skinned triangles: "+region)
			continue
		var layer := MeshInstance3D.new()
		layer.name = "Fitted"+region
		layer.mesh = built_mesh
		# Match source mesh's transform, Skeleton3D node path and imported
		# Skin binding. Do not make these layers rigid BoneAttachment props.
		layer.transform = template.transform
		layer.skin = template.skin
		template.get_parent().add_child(layer)
		layer.skeleton = template.skeleton
		layer.material_override = _material(Color("#4f7367"))
		garments[region] = layer
		triangles[region] = count
	garments_ready = garments.has("UpperGarment") and garments.has("LowerGarment")
	return garments_ready

func _material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.93
	m.metallic = 0.01
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

func colorize(upper: Color, lower: Color) -> void:
	if garments.has("UpperGarment"):
		var shirt: MeshInstance3D = garments["UpperGarment"]
		shirt.material_override = _material(upper)
	if garments.has("LowerGarment"):
		var trousers: MeshInstance3D = garments["LowerGarment"]
		trousers.material_override = _material(lower)

func diagnostics() -> Dictionary:
	var real_weighted_layers := 0
	for item in garments.values():
		var instance: MeshInstance3D = item
		if instance.skin != null and instance.mesh != null:
			var arrays: Array = instance.mesh.surface_get_arrays(0)
			if not (arrays[Mesh.ARRAY_BONES] as PackedInt32Array).is_empty() and 					not (arrays[Mesh.ARRAY_WEIGHTS] as PackedFloat32Array).is_empty():
				real_weighted_layers += 1
	return {"layer_count":garments.size(),
		"genuinely_skinned_layers":real_weighted_layers,
		"triangle_counts":triangles.duplicate(),
		"source_height":source_height,
		"modeling_method":"source-topology-based original shell extraction; unfinished geometric tailoring",
		"warnings":warnings.duplicate()}
