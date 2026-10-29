extends Node3D
class_name SourceBlackAdultRig
## Stage43F: real photo-textured Black adults from CC0 MakeHuman, with
## source skinned animation. This is a VISUAL on pre-existing citizens.
## No new NPC/person, job, collision, schedule, money or save property.

const SOURCE_MODELS := {
	"supervisor":"res://godot/assets/african_adults_stage43f/market_vendor_black_adult.glb",
	"municipal_supervisor":"res://godot/assets/african_adults_stage43f/civic_clerk_black_adult.glb"
}

var citizen_id := ""
var model: Node3D
var animation: AnimationPlayer
var ready_to_play := false
var idle_clip := ""
var walk_clip := ""
var run_clip := ""
var active_clip := ""
var body_height := 0.0
var bone_count := 0
var textured_count := 0
var normalizes_to_original_feet := false

func configure(id: String) -> void:
	citizen_id = id

func _walk_model(node: Node, stats: Dictionary) -> void:
	if node is Skeleton3D:
		stats["bones"] = maxi(int(stats["bones"]),
			(node as Skeleton3D).get_bone_count())
	if node is MeshInstance3D:
		var part: MeshInstance3D = node
		if part.mesh != null:
			stats["meshes"] += 1
			for corner in range(8):
				var local_point: Vector3 = to_local(
					part.to_global(part.get_aabb().get_endpoint(corner)))
				stats["min"] = minf(float(stats["min"]),local_point.y)
				stats["max"] = maxf(float(stats["max"]),local_point.y)
				stats["left"] = minf(float(stats["left"]),local_point.x)
				stats["right"] = maxf(float(stats["right"]),local_point.x)
				stats["front"] = minf(float(stats["front"]),local_point.z)
				stats["back"] = maxf(float(stats["back"]),local_point.z)
			for i in range(part.mesh.get_surface_count()):
				var surface: Material = part.get_surface_override_material(i)
				if surface == null:
					surface = part.mesh.surface_get_material(i)
				if surface is BaseMaterial3D and \
						(surface as BaseMaterial3D).albedo_texture != null:
					stats["textured"] += 1
	if node is AnimationPlayer and animation == null:
		animation = node as AnimationPlayer
	for child in node.get_children():
		_walk_model(child,stats)

func _stats() -> Dictionary:
	var data: Dictionary = {"bones":0,"meshes":0,"textured":0,"min":INF,
		"max":-INF,"left":INF,"right":-INF,"front":INF,"back":-INF}
	if model != null:
		_walk_model(model,data)
	return data

func _matching_clip(name: String) -> String:
	if animation == null:
		return ""
	for clip in animation.get_animation_list():
		var lower: String = str(clip).to_lower()
		if lower == name.to_lower() or lower == name.to_lower()+"-loop":
			return str(clip)
	return ""

func construct() -> bool:
	if not SOURCE_MODELS.has(citizen_id):
		return false
	var packed: Resource = load(SOURCE_MODELS[citizen_id])
	if not (packed is PackedScene):
		return false
	model = (packed as PackedScene).instantiate() as Node3D
	if model == null:
		return false
	model.name = "RealAfricanAdult"
	add_child(model)
	# Ara exports are +Y-up, faces +Z; the Godot game uses -Z forward.
	model.rotation.y = PI
	var data: Dictionary = _stats()
	var height: float = float(data["max"])-float(data["min"])
	if height <= 0.05 or int(data["bones"]) < 55 or \
			int(data["textured"]) < 2 or animation == null:
		return false
	if height < 1.40 or height > 2.15:
		var factor: float = 1.72/height
		if factor < 0.1 or factor > 10.0:
			return false
		model.scale = Vector3.ONE*factor
		data = _stats()
		height = float(data["max"])-float(data["min"])
	if height < 1.40 or height > 2.15:
		return false
	# Source binder's feet and horizontal torso centre must be exactly
	# on the ORIGINAL world-space actor anchor, not a nearby duplicate.
	model.position += Vector3(
		-0.5*(float(data["left"])+float(data["right"])),
		-float(data["min"]),
		-0.5*(float(data["front"])+float(data["back"])))
	idle_clip = _matching_clip("Idle")
	walk_clip = _matching_clip("Walk")
	run_clip = _matching_clip("Run")
	if idle_clip.is_empty() or walk_clip.is_empty() or run_clip.is_empty():
		return false
	bone_count = int(data["bones"])
	textured_count = int(data["textured"])
	body_height = height
	normalizes_to_original_feet = true
	ready_to_play = true
	locomotion(false)
	return true

func locomotion(walking: bool, running: bool = false) -> void:
	if not ready_to_play or animation == null:
		return
	var next: String = run_clip if running else (walk_clip if walking else idle_clip)
	if next != active_clip:
		animation.play(next)
		active_clip = next

func diagnostics() -> Dictionary:
	return {"id":citizen_id,"ready":ready_to_play,"source_cc0":true,
		"source_original_texture_surfaces":textured_count,
		"bone_count":bone_count,"height_m":body_height,
		"grounded_at_original_anchor":normalizes_to_original_feet,
		"rotation_corrected_for_godot":model != null and \
			absf(model.rotation.y-PI) < 0.001,
		"animation":active_clip,"animations":["Idle","Walk","Run"],
		"new_citizen":false,"new_collision":false,
		"affects_saved_finances":false}
