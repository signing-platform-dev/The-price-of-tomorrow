extends Node
class_name MarketCameraVisibility
## Stage 9: camera-to-avatar collision ray prevents roofs/façade sections
## from completely blocking the playable character. No x-ray wall hacks.
## Only camera-visible *render* mesh is faded; real collision remains.

var active_mesh: MeshInstance3D
var faded_count := 0
var attempts := 0
var last_hit := ""
const FADE := 0.73

func clear() -> void:
	if is_instance_valid(active_mesh):
		active_mesh.transparency = 0.0
	active_mesh = null
	last_hit = ""

func _candidate_from_body(body: CollisionObject3D) -> MeshInstance3D:
	if body == null:
		return null
	var parent := body.get_parent()
	if parent == null:
		return null
	var name_value := str(body.name)
	if not name_value.ends_with(" Collider"):
		return null
	var original: String = name_value.trim_suffix(" Collider")
	# Only fade building architecture, never furniture, citizens or road.
	var lower := original.to_lower()
	var wall_piece := false
	for token in ["roof","_back","_front","_side","_lintel","_doorbeam"]:
		if lower.contains(token):
			wall_piece = true
			break
	if not wall_piece:
		return null
	var found := parent.get_node_or_null(NodePath(original))
	return found as MeshInstance3D if found is MeshInstance3D else null

func update_camera(camera: Camera3D, avatar: CharacterBody3D) -> void:
	if camera == null or avatar == null or not avatar.is_inside_tree():
		clear()
		return
	attempts += 1
	var target: Vector3 = avatar.global_position + Vector3(0,1.05,0)
	var physics := avatar.get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(camera.global_position,target)
	query.exclude = [avatar.get_rid()]
	var hit: Dictionary = physics.intersect_ray(query)
	var chosen: MeshInstance3D = null
	if not hit.is_empty():
		var collider: Object = hit.get("collider")
		if collider is CollisionObject3D:
			chosen = _candidate_from_body(collider as CollisionObject3D)
	show_through(chosen)

func show_through(chosen: MeshInstance3D) -> void:
	if chosen == active_mesh:
		return
	clear()
	if is_instance_valid(chosen):
		active_mesh = chosen
		active_mesh.transparency = FADE
		last_hit = str(chosen.name)
		faded_count += 1

func diagnostics() -> Dictionary:
	return {"camera_ray_attempts":attempts,
		"fade_transitions":faded_count,"fading":is_instance_valid(active_mesh),
		"occluded_surface":last_hit}
