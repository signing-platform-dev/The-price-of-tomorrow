extends Node3D
class_name CitizenApproach
## Stage 21: clicking a physically visible 3D citizen creates a real NavMesh
## approach route. It NEVER opens dialogue, consumes time, changes relations,
## teleports, or moves an autonomous NPC for the player's convenience.
const PICK_RADIUS := 29.0
const SPEAK_RADIUS := 2.25
const TARGET_SHIFT_THRESHOLD := 1.25
const RETARGET_INTERVAL := 0.65
const CANDIDATE_RADII := [1.05,1.45,1.90]

var avatar: CharacterBody3D
var camera: Camera3D
var region: MarketNavigation
var people: MarketActors
var walker: PlayerWalkNavigator
var current_id := ""
var current_name := ""
var current_node: Node3D
var status := "idle"
var last_known := Vector3.ZERO
var retarget_elapsed := 0.0
var attempted_routes := 0
var reached_count := 0
var interest_marker: MeshInstance3D
var interest_label: Label3D

func setup(player: CharacterBody3D, view: Camera3D,
		navigation: MarketNavigation, residents: MarketActors, walking: PlayerWalkNavigator) -> void:
	avatar = player
	camera = view
	region = navigation
	people = residents
	walker = walking
	interest_marker = MeshInstance3D.new()
	interest_marker.name = "PhysicalCitizenFocus"
	var ring_mesh := CylinderMesh.new()
	ring_mesh.top_radius = 0.65
	ring_mesh.bottom_radius = 0.65
	ring_mesh.height = 0.026
	interest_marker.mesh = ring_mesh
	var ring_material := StandardMaterial3D.new()
	ring_material.albedo_color = Color("#ebbf79")
	ring_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	interest_marker.material_override = ring_material
	interest_marker.visible = false
	add_child(interest_marker)
	interest_label = Label3D.new()
	interest_label.name = "PhysicalCitizenFocusLabel"
	interest_label.position = Vector3(0,2.55,0)
	interest_label.font_size = 27
	interest_label.pixel_size = 0.005
	interest_label.outline_size = 9
	interest_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	interest_label.modulate = Color("#ffe6b5")
	interest_label.visible = false
	add_child(interest_label)

func _contacts() -> Array[Dictionary]:
	if people == null:
		return []
	return people.visible_contacts("outdoor")

func _same_contact() -> Dictionary:
	if current_id == "" or current_node == null or not is_instance_valid(current_node):
		return {}
	for person in _contacts():
		if str(person.get("id","")) == current_id and person.get("node") == current_node:
			return person
	return {}

func _target_position() -> Vector3:
	return current_node.global_position if is_instance_valid(current_node) else Vector3.ZERO

func in_reach() -> bool:
	if avatar == null or _same_contact().is_empty():
		return false
	var p: Vector3 = _target_position()
	return Vector2(avatar.position.x,avatar.position.z).distance_to(Vector2(p.x,p.z)) <= SPEAK_RADIUS

func usable_contact() -> Dictionary:
	return _same_contact() if in_reach() else {}

func screen_pick(screen_point: Vector2, space_state: PhysicsDirectSpaceState3D) -> Dictionary:
	if camera == null or avatar == null:
		return {}
	var viewport_rect: Rect2 = camera.get_viewport().get_visible_rect()
	if not viewport_rect.has_point(screen_point):
		return {}
	var best: Dictionary = {}
	var min_error: float = PICK_RADIUS
	for person in _contacts():
		var node: Node3D = person.get("node")
		if not is_instance_valid(node) or not node.visible:
			continue
		var foot: Vector3 = node.global_position+Vector3(0,0.75,0)
		var shoulder: Vector3 = node.global_position+Vector3(0,1.94,0)
		if camera.is_position_behind(shoulder):
			continue
		var low: Vector2 = camera.unproject_position(foot)
		var high: Vector2 = camera.unproject_position(shoulder)
		# Project onto the visible physical body segment, not its giant
		# floating name label: picking hidden residents is disallowed.
		var span: Vector2 = high-low
		var fraction: float = clampf((screen_point-low).dot(span)/
			maxf(1.0,span.length_squared()),0.0,1.0)
		var projected: Vector2 = low+span*fraction
		var error: float = projected.distance_to(screen_point)
		if error >= min_error:
			continue
		var sight: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
			camera.global_position,shoulder)
		sight.exclude = [avatar.get_rid()]
		var hit: Dictionary = space_state.intersect_ray(sight)
		if not hit.is_empty():
			var actual_hit: Vector3 = hit.get("position",Vector3.ZERO)
			if camera.global_position.distance_to(actual_hit) < \
					camera.global_position.distance_to(shoulder)-0.4:
				continue
		best = person
		min_error = error
	return best

func begin(person: Dictionary) -> bool:
	if avatar == null or region == null or walker == null or \
			str(person.get("kind","")) != "actor" or \
			str(person.get("space","")) != "outdoor":
		return false
	var actor_id: String = str(person.get("id",""))
	var node: Node3D = person.get("node")
	if actor_id == "" or not is_instance_valid(node) or not node.visible:
		return false
	# Only a currently visible, on-duty, same-instance actor can be chosen.
	var live := false
	for offered in _contacts():
		if str(offered.get("id","")) == actor_id and offered.get("node") == node:
			live = true
			break
	if not live:
		return false
	clear("replaced")
	current_id = actor_id
	current_name = str(person.get("name","Resident"))
	current_node = node
	last_known = node.global_position
	interest_marker.visible = true
	interest_label.visible = true
	_update_indicator()
	if in_reach():
		status = "within_reach"
		reached_count += 1
		return true
	if not _plan_near(node.global_position):
		clear("unreachable")
		return false
	return true

func _plan_near(position: Vector3) -> bool:
	if avatar == null or walker == null or region == null:
		return false
	var toward: Vector2 = Vector2(avatar.position.x-position.x,
		avatar.position.z-position.z)
	if toward.length_squared() < 0.01:
		toward = Vector2.RIGHT
	else:
		toward = toward.normalized()
	# Prefer standing on the player's side. The eight directions also
	# allow a route around booths/benches, without snapping into buildings.
	var directions: Array[Vector2] = [
		toward,toward.rotated(PI/4.0),toward.rotated(-PI/4.0),
		toward.rotated(PI/2.0),toward.rotated(-PI/2.0),
		-toward,toward.rotated(3.0*PI/4.0),toward.rotated(-3.0*PI/4.0)]
	for radius in CANDIDATE_RADII:
		for direction in directions:
			var point := Vector3(position.x+direction.x*float(radius),
				avatar.position.y,position.z+direction.y*float(radius))
			if not region.is_walkable(point):
				continue
			attempted_routes += 1
			if walker.request(avatar.position,point):
				status = "approaching"
				last_known = position
				_update_indicator()
				return true
	return false

func _update_indicator() -> void:
	if current_id == "" or not is_instance_valid(current_node):
		return
	var pos: Vector3 = current_node.global_position
	interest_marker.position = Vector3(pos.x,0.17,pos.z)
	interest_label.position = Vector3(pos.x,2.75,pos.z)
	interest_label.text = (
		"E / A · Speak to " if status == "within_reach"
		else "Approaching · " ) + current_name

func update_approach(delta: float) -> void:
	if current_id == "":
		return
	if _same_contact().is_empty():
		clear("contact_departed")
		return
	if in_reach():
		if status != "within_reach":
			reached_count += 1
		status = "within_reach"
		if walker != null and (walker.active or walker.pending):
			walker.stop("within_speaking_distance")
		_update_indicator()
		return
	if walker == null or (not walker.active and not walker.pending):
		# A completed old waypoint is not a license to teleport/speak.
		clear("path_ended_before_contact")
		return
	retarget_elapsed += delta
	if retarget_elapsed < RETARGET_INTERVAL:
		_update_indicator()
		return
	retarget_elapsed = 0.0
	var current: Vector3 = _target_position()
	if Vector2(current.x,current.z).distance_to(
			Vector2(last_known.x,last_known.z)) >= TARGET_SHIFT_THRESHOLD:
		if not _plan_near(current):
			clear("moving_contact_unreachable")
			return
	_update_indicator()

func clear(reason: String = "cancelled") -> void:
	if current_id != "" and walker != null and (walker.active or walker.pending):
		walker.stop(reason)
	current_id = ""
	current_name = ""
	current_node = null
	status = reason
	retarget_elapsed = 0.0
	if interest_marker != null:
		interest_marker.visible = false
	if interest_label != null:
		interest_label.visible = false

func diagnostics() -> Dictionary:
	return {"tracking":current_id != "", "target":current_id,
		"status":status, "in_reach":in_reach(), "route_attempts":attempted_routes,
		"reached_count":reached_count,
		"marker_visible":interest_marker != null and interest_marker.visible,
		"automatic_dialogue":false,"automatic_economic_changes":false}
