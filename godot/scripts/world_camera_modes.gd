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
		orthographic_zoom: float, perspective_distance: float) -> void:
	if camera == null:
		return
	if mode == PERSPECTIVE:
		camera.projection = Camera3D.PROJECTION_PERSPECTIVE
		camera.fov = 54.0
		camera.near = 0.12
		camera.far = 180.0
		var distance: float = clampf(perspective_distance,MIN_DISTANCE,MAX_DISTANCE)
		if indoors:
			distance = minf(distance,11.0)
		# Oblique camera looks at the existing player pivot, not the horizon.
		# Retains the click-to-walk world ray, real collision and yaw.
		camera.position = Vector3(0.0,distance*0.60,distance)
		camera.rotation_degrees = Vector3(-31.0,0.0,0.0)
	else:
		camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		camera.size = clampf(orthographic_zoom,MIN_ORTHO,MAX_ORTHO)
		camera.near = 0.12
		camera.far = 180.0
		camera.position = Vector3(0.0,15.0,25.0)
		camera.rotation_degrees = Vector3(-31.0,0.0,0.0)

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
