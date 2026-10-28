extends RefCounted
class_name CameraClearance
## True physics-based eye clearance for optional close-follow perspective.
## Unlike a mesh-only x-ray this moves the EYE to this side of an actual
## wall. It never changes the avatar, collision layer, paid travel or NPCs.
const BACKOFF := 0.33
const MIN_DISTANCE := 0.24

var hits := 0
var clear_frames := 0
var last_surface := ""
var last_distance := 0.0

static func solve(pivot: Node3D, avatar: CharacterBody3D,
		desired_local: Vector3) -> Dictionary:
	var result := {"position":desired_local, "blocked":false,
		"hit_name":"", "length":desired_local.length()}
	if pivot == null or avatar == null or not avatar.is_inside_tree() or \
			not pivot.is_inside_tree():
		return result
	var eye_target: Vector3 = avatar.global_position + Vector3(0.0,1.43,0.0)
	var desired_eye: Vector3 = pivot.to_global(desired_local)
	var segment: Vector3 = desired_eye-eye_target
	var full_distance: float = segment.length()
	if full_distance <= MIN_DISTANCE:
		return result
	var ray := PhysicsRayQueryParameters3D.create(eye_target,desired_eye)
	ray.exclude = [avatar.get_rid()]
	ray.collide_with_areas = false
	var collision: Dictionary = avatar.get_world_3d().direct_space_state.intersect_ray(ray)
	if collision.is_empty():
		return result
	var surface: Vector3 = collision.get("position",desired_eye)
	var safe_length: float = clampf(
		eye_target.distance_to(surface)-BACKOFF,MIN_DISTANCE,full_distance)
	var camera_eye: Vector3 = eye_target + segment.normalized()*safe_length
	result["position"] = pivot.to_local(camera_eye)
	result["blocked"] = true
	result["length"] = safe_length
	var object: Object = collision.get("collider")
	result["hit_name"] = str(object.name) if object is Node else "solid surface"
	return result


func update(pivot: Node3D, camera: Camera3D, avatar: CharacterBody3D,
		desired_local: Vector3) -> Dictionary:
	var resolution: Dictionary = solve(pivot,avatar,desired_local)
	if camera == null:
		return resolution
	# Snap inward instead of easing THROUGH a collider. In open streets the
	# original full follow offset is restored with no hidden camera drift.
	camera.position = resolution["position"]
	if bool(resolution["blocked"]):
		hits += 1
		last_surface = str(resolution["hit_name"])
	else:
		clear_frames += 1
		last_surface = ""
	last_distance = float(resolution["length"])
	return resolution


func diagnostics() -> Dictionary:
	return {"hits":hits,"clear_frames":clear_frames,
		"last_surface":last_surface,"camera_distance":last_distance}
