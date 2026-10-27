extends Node3D
class_name PlayerWalkNavigator
## Stage 20: physical NavMesh-routed player travel inside outdoor hub maps.
## Never teleports, performs interactions or touches the finite-life economy.
## All displacement goes through the existing CharacterBody3D collision physics.
const ARRIVAL_RADIUS := 0.38
const CORNER_RADIUS := 0.30
const STUCK_TIMEOUT := 0.85
var nav: MarketNavigation
var path: PackedVector3Array = PackedVector3Array()
var path_index := 0
var destination := Vector3.ZERO
var active := false
var pending := false
var route_wait_frames := 0
const MAX_ROUTE_WAIT_FRAMES := 45
var status := "idle"
var stuck_seconds := 0.0
var arrival_count := 0
var cancelled_count := 0
var marker: MeshInstance3D
var marker_text: Label3D

func setup(region: MarketNavigation) -> void:
	nav = region
	marker = MeshInstance3D.new()
	marker.name = "PhysicalWalkingDestination"
	var surface := CylinderMesh.new()
	surface.top_radius = 0.45
	surface.bottom_radius = 0.45
	surface.height = 0.035
	marker.mesh = surface
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color("#54d6be")
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	marker.material_override = paint
	marker.visible = false
	add_child(marker)
	marker_text = Label3D.new()
	marker_text.name = "WalkingTargetLabel"
	marker_text.text = "WALK"
	marker_text.font_size = 30
	marker_text.pixel_size = 0.005
	marker_text.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	marker_text.modulate = Color("#f0f8e8")
	marker_text.position = Vector3(0,0.58,0)
	marker_text.visible = false
	add_child(marker_text)

func request(from: Vector3, desired: Vector3) -> bool:
	# Nearest-NavMesh snapping is NOT sufficient. Clicks must be on an
	# actually walkable exterior tile before a route is even queued.
	if nav == null or not nav.is_walkable(desired):
		status = "rejected"
		return false
	if Vector2(from.x,from.z).distance_to(Vector2(desired.x,desired.z)) < ARRIVAL_RADIUS:
		stop("already_there")
		return false
	stop("replaced")
	destination = Vector3(desired.x,from.y,desired.z)
	pending = true
	route_wait_frames = 0
	status = "routing"
	marker.position = Vector3(desired.x,0.155,desired.z)
	marker.visible = true
	marker_text.position = Vector3(desired.x,0.76,desired.z)
	marker_text.text = "ROUTING"
	marker_text.visible = true
	# Map polygon publication is asynchronous inside NavigationServer3D.
	# map_get_iteration_id>0 is not proof that THIS new region is ready;
	# retry briefly via physics frames rather than dropping valid clicks.
	_try_plan(from)
	return true

func _try_plan(from: Vector3) -> void:
	if not pending or nav == null or not nav.nav_ready():
		return
	var proposed: PackedVector3Array = nav.route(from,destination)
	if not nav.valid_path(proposed):
		return
	var start: Vector3 = proposed[0]
	var end: Vector3 = proposed[proposed.size()-1]
	if Vector2(start.x,start.z).distance_to(Vector2(from.x,from.z)) > 1.8 or \
			Vector2(end.x,end.z).distance_to(Vector2(destination.x,destination.z)) > 0.8:
		# A snapped path is not evidence of safe reachability. Keep trying
		# only for a finite budget as the region synchronizes.
		return
	path = proposed
	path_index = 1
	destination = Vector3(end.x,from.y,end.z)
	active = true
	pending = false
	status = "walking"
	stuck_seconds = 0.0
	marker.position = Vector3(end.x,0.155,end.z)
	marker_text.position = Vector3(end.x,0.76,end.z)
	marker_text.text = "WALK"

func _physics_process(_delta: float) -> void:
	if not pending:
		return
	route_wait_frames += 1
	if route_wait_frames >= MAX_ROUTE_WAIT_FRAMES:
		stop("unreachable")
		return
	if get_parent() is Node3D:
		var world: Node3D = get_parent()
		var avatar: CharacterBody3D = world.get("explorer")
		if avatar != null:
			_try_plan(avatar.position)

func heading(current: Vector3) -> Vector3:
	if not active:
		return Vector3.ZERO
	while path_index < path.size():
		var target: Vector3 = path[path_index]
		var flat: Vector3 = Vector3(target.x-current.x,0,target.z-current.z)
		var limit: float = ARRIVAL_RADIUS if path_index == path.size()-1 else CORNER_RADIUS
		if flat.length() <= limit:
			path_index += 1
			continue
		return flat.normalized()
	arrival_count += 1
	stop("arrived")
	return Vector3.ZERO

func report_movement(before: Vector3, after: Vector3, delta: float) -> void:
	if not active:
		return
	var progressed: float = Vector2(before.x,before.z).distance_to(Vector2(after.x,after.z))
	if progressed < 0.007:
		stuck_seconds += maxf(0.0,delta)
	else:
		stuck_seconds = 0.0
	if stuck_seconds >= STUCK_TIMEOUT:
		stop("blocked_by_physics")

func stop(reason: String = "cancelled") -> void:
	if (active or pending) and reason != "arrived":
		cancelled_count += 1
	active = false
	pending = false
	route_wait_frames = 0
	status = reason
	path = PackedVector3Array()
	path_index = 0
	stuck_seconds = 0.0
	if marker != null:
		marker.visible = false
	if marker_text != null:
		marker_text.visible = false

func diagnostics() -> Dictionary:
	return {"active":active,"pending":pending,"wait_frames":route_wait_frames,"status":status,"nav_ready":nav != null and nav.nav_ready(),
		"route_points":path.size(),"waypoint":path_index,
		"arrival_count":arrival_count,"cancellations":cancelled_count,
		"visible_target":marker != null and marker.visible}
