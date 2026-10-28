extends RefCounted
class_name WorldCameraModes
## Two genuine Godot Camera3D projections; no fabricated movie or cutscene.
## Orthographic defaults for compatibility; perspective is player-optional.
const ORTHOGRAPHIC := "isometric"
const PERSPECTIVE := "perspective"
const MIN_ORTHO := 11.0
const MAX_ORTHO := 34.0
const MIN_DISTANCE := 9.0
const MAX_DISTANCE := 25.0

static func valid_mode(value: String) -> bool:
	return value == ORTHOGRAPHIC or value == PERSPECTIVE

static func apply(camera: Camera3D, mode: String, indoors: bool,
		orthographic_zoom: float, perspective_distance: float,
		close_follow: bool = false) -> void:
	if camera == null:
		return
	if mode == PERSPECTIVE:
		camera.projection = Camera3D.PROJECTION_PERSPECTIVE
		camera.fov = 54.0
		camera.near = 0.12
		camera.far = 180.0
		var distance: float = clampf(perspective_distance,MIN_DISTANCE,MAX_DISTANCE)
		if close_follow:
			# A character-scale, offset-shoulder look instead of the former
			# high and distant isometric-like perspective.
			camera.fov = 61.0
			camera.position = follow_offset(distance,indoors)
			camera.rotation_degrees = Vector3(-26.0,-7.0,0.0)
		else:
			if indoors:
				distance = minf(distance,11.0)
			camera.position = Vector3(0.0,distance*0.60,distance)
			camera.rotation_degrees = Vector3(-31.0,0.0,0.0)
	else:
		camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		camera.size = clampf(orthographic_zoom,MIN_ORTHO,MAX_ORTHO)
		camera.near = 0.12
		camera.far = 180.0
		camera.position = Vector3(0.0,15.0,25.0)
		camera.rotation_degrees = Vector3(-31.0,0.0,0.0)

static func follow_offset(distance: float, indoors: bool) -> Vector3:
	var near: float = clampf(distance*0.51,5.3,8.0)
	if indoors:
		near = minf(near,5.45)
	return Vector3(0.82,near*0.48,near)


static func adjusted_zoom(mode: String, current: float, steps: float) -> float:
	# Same mouse wheel but different native control: world-units distance
	# for perspective, orthographic view width for isometric.
	if mode == PERSPECTIVE:
		return clampf(current+steps*1.0,MIN_DISTANCE,MAX_DISTANCE)
	return clampf(current+steps*1.5,MIN_ORTHO,MAX_ORTHO)

static func diagnostics(camera: Camera3D, mode: String,
		orthographic_zoom: float, perspective_distance: float) -> Dictionary:
	return {
		"mode":mode,
		"actual_projection":int(camera.projection) if camera != null else -1,
		"native_fov":camera.fov if camera != null else 0.0,
		"orthographic_zoom":orthographic_zoom,
		"perspective_distance":perspective_distance,
		"projection_is_genuine":camera != null and (
			camera.projection == Camera3D.PROJECTION_PERSPECTIVE
				if mode == PERSPECTIVE else
			camera.projection == Camera3D.PROJECTION_ORTHOGONAL)
	}
