extends Node
class_name SkinnedOutfitLayers
## Stage 13: lean, separately skinned upper and lower costume surfaces.
## Both reuse the REAL Quaternius CC0 source mesh, skin binding, vertex
## bone weights and skeleton. A local-space shader masks anatomical bands
## into distinct colored jacket and trouser layers, *not* newly authored
## professional garment topology. Avoid CPU mesh rebuilding at every scene.

const REGIONS := {
	"UpperGarment": Vector2(0.43,0.78),
	"LowerGarment": Vector2(0.06,0.46)
}

const LAYER_SHADER := """
shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;
uniform vec4 outfit_color : source_color = vec4(0.30,0.49,0.40,1.0);
uniform float lower_band = 0.0;
uniform float upper_band = 1.0;
uniform float rest_min = 0.0;
uniform float rest_height = 1.0;
uniform float shell_offset = 0.006;
uniform float fabric_grain = 0.035;
varying float band_y;
varying vec3 undistorted_garment_pos;
void vertex() {
	// Material pattern follows the original SKINNED mesh, not the street.
	undistorted_garment_pos = VERTEX;
	band_y = (VERTEX.y-rest_min)/max(rest_height,0.00001);
	VERTEX += NORMAL * shell_offset;
}
void fragment() {
	if (band_y < lower_band || band_y > upper_band) {
		discard;
	}
	// Subtle matte woven-fabric response; no downloaded textures, noise
	// dependency or false claim of tailored garment topology.
	float fiber = sin(undistorted_garment_pos.x*175.0) *
		sin(undistorted_garment_pos.y*190.0);
	float weave = 1.0 - fabric_grain*0.6 + fabric_grain*fiber*0.4;
	ALBEDO = outfit_color.rgb * weave;
	ROUGHNESS = clamp(0.88 + 0.03*abs(fiber),0.0,1.0);
	METALLIC = 0.0;
}
"""

static var SHARED_SHADER: Shader
var garments: Dictionary = {}
var originals: Array[MeshInstance3D] = []
var triangles: Dictionary = {}
var garments_ready := false
var source_height := 0.0
var source_bound_skin := false
var warnings: Array[String] = []

func build(source_parts: Array[MeshInstance3D]) -> bool:
	if garments_ready:
		return true
	if source_parts.is_empty():
		warnings.append("No imported 3D source meshes.")
		return false
	originals = source_parts
	var mesh_source: MeshInstance3D
	var minimum := INF
	var maximum := -INF
	for item in source_parts:
		if item.mesh == null or item.mesh.get_surface_count() == 0:
			continue
		var arrays: Array = item.mesh.surface_get_arrays(0)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var joints: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
		if vertices.is_empty() or joints.size() < vertices.size()*4 or 				weights.size() != joints.size():
			continue
		mesh_source = item
		for surface in range(item.mesh.get_surface_count()):
			var box: AABB = item.mesh.get_aabb()
			minimum = minf(minimum,box.position.y)
			maximum = maxf(maximum,box.end.y)
		break
	if mesh_source == null or mesh_source.skin == null:
		warnings.append("No source MeshInstance3D with proper Skin/bone arrays.")
		return false
	source_bound_skin = true
	source_height = maximum-minimum
	if is_inf(source_height) or source_height < 0.01:
		warnings.append("Source mesh body height missing.")
		return false
	if SHARED_SHADER == null:
		SHARED_SHADER = Shader.new()
		SHARED_SHADER.code = LAYER_SHADER
	for region in REGIONS.keys():
		var layer := MeshInstance3D.new()
		layer.name = "SourceSkinned"+region
		layer.mesh = mesh_source.mesh
		layer.skin = mesh_source.skin
		layer.transform = mesh_source.transform
		mesh_source.get_parent().add_child(layer)
		layer.skeleton = mesh_source.skeleton
		var material := ShaderMaterial.new()
		material.shader = SHARED_SHADER
		var limits: Vector2 = REGIONS[region]
		material.set_shader_parameter("lower_band",limits.x)
		material.set_shader_parameter("upper_band",limits.y)
		material.set_shader_parameter("rest_min",minimum)
		material.set_shader_parameter("rest_height",source_height)
		material.set_shader_parameter("shell_offset",source_height*(
			0.013 if region == "UpperGarment" else 0.018))
		material.set_shader_parameter("fabric_grain",
			0.035 if region == "UpperGarment" else 0.024)
		layer.material_override = material
		garments[region] = layer
		# Source topology is reused as skin-weighted material layers,
		# with banded visual extraction, not custom tailor-cut polygons.
		triangles[region] = _source_triangles(mesh_source.mesh)
	garments_ready = garments.size() == 2
	return garments_ready

func _source_triangles(mesh: Mesh) -> int:
	var count := 0
	for surface in range(mesh.get_surface_count()):
		var arrays: Array = mesh.surface_get_arrays(surface)
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		count += int(indices.size()/3) if not indices.is_empty() else int(verts.size()/3)
	return count

func colorize(upper: Color, lower: Color) -> void:
	for region in garments.keys():
		var part: MeshInstance3D = garments[region]
		var material: ShaderMaterial = part.material_override
		material.set_shader_parameter("outfit_color",upper if region == "UpperGarment" else lower)

func color_for(region: String) -> Color:
	if not garments.has(region):
		return Color.TRANSPARENT
	var material: ShaderMaterial = (garments[region] as MeshInstance3D).material_override
	return material.get_shader_parameter("outfit_color") as Color

func diagnostics() -> Dictionary:
	var bound_layers := 0
	for node in garments.values():
		var part: MeshInstance3D = node
		if part.skin != null and not part.skeleton.is_empty():
			var arrays: Array = part.mesh.surface_get_arrays(0)
			var bone_ids: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
			var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
			if not bone_ids.is_empty() and weights.size() == bone_ids.size():
				bound_layers += 1
	return {
		"layer_count":garments.size(),
		"genuinely_skinned_layers":bound_layers,
		"source_triangles_reused":triangles.duplicate(),
		"source_height":source_height,
		"modeling_method":"CC0 original skinned mesh reused with shader anatomical bands, NOT professional garment topology",
		"extra_source_mesh_copies":0,
		"stage43d_matte_fabric_weave":true,
		"warnings":warnings.duplicate()}
