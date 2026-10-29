extends RefCounted
class_name ConversationHumanVisibility
## Stage 43G: protect the ACTUAL photographed human in a conversation.
## Only opt-in, nonblocking decorative marker meshes may fade between
## the real Camera3D and the actual NPC's head/torso. No x-ray walls,
## furniture, physics collision, NPC motion, player travel or life edits.

const ALLOWED_DECOR := ["Street Marker Post","Street Marker Globe",
	"Market signage pole"]
const TRANSPARENCY := 0.88
const EXTRA_RADIUS := 0.18

var props: Array[MeshInstance3D] = []
var changed: Dictionary = {}
var active_subject: Node3D
var active_camera: Camera3D
var aid_enabled := true
var frame_checks := 0
var transitions := 0
var last_faded: Array[String] = []

static func approved_decoration(name_value: String) -> bool:
	# Godot auto-numbers repeated meshes (Street Marker Post2, Post3…).
	# Prefixes are safe only because this exact allowlist contains no
	# general-purpose wall, citizen, architecture or desk token.
	for title in ALLOWED_DECOR:
		if name_value == title or name_value.begins_with(title):
			return true
	return false

func bind(scene_dressing: Node3D, market_quality: Node3D = null) -> void:
	clear()
	props.clear()
	for parent in [scene_dressing,market_quality]:
		if not is_instance_valid(parent):
			continue
		for child in parent.get_children():
			if not (child is MeshInstance3D):
				continue
			# The real SceneDressing marks source-generated harmless props
			# with semantic metadata BEFORE Godot auto-renames duplicate nodes.
			# The narrow optional source name remains for MarketQuality.
			if bool(child.get_meta("safe_conversation_decor",false)) or \
					approved_decoration(str(child.name)):
				props.append(child as MeshInstance3D)

func begin(person: Node3D, eye: Camera3D) -> void:
	clear()
	if not is_instance_valid(person) or not is_instance_valid(eye):
		return
	active_subject = person
	active_camera = eye
	aid_enabled = true
	update()

func _between_person_and_eye(prop: MeshInstance3D) -> bool:
	if not is_instance_valid(prop) or not prop.visible or \
			not is_instance_valid(active_subject) or \
			not is_instance_valid(active_camera):
		return false
	var start: Vector3 = active_camera.global_position
	var target: Vector3 = active_subject.global_position
	var horizontal: Vector2 = Vector2(target.x-start.x,target.z-start.z)
	var length_squared: float = horizontal.length_squared()
	if length_squared < 0.1:
		return false
	var lo: Vector3 = Vector3(INF,INF,INF)
	var hi: Vector3 = Vector3(-INF,-INF,-INF)
	for endpoint in range(8):
		var corner: Vector3 = prop.to_global(prop.get_aabb().get_endpoint(endpoint))
		lo = Vector3(minf(lo.x,corner.x),minf(lo.y,corner.y),minf(lo.z,corner.z))
		hi = Vector3(maxf(hi.x,corner.x),maxf(hi.y,corner.y),maxf(hi.z,corner.z))
	var center: Vector3 = (lo+hi)*0.5
	var point: Vector2 = Vector2(center.x-start.x,center.z-start.z)
	var along: float = point.dot(horizontal)/length_squared
	if along <= 0.06 or along >= 0.98:
		return false
	var closest: Vector2 = Vector2(start.x,start.z)+horizontal*along
	var lateral: float = closest.distance_to(Vector2(center.x,center.z))
	var radius: float = maxf((hi.x-lo.x)*0.5,(hi.z-lo.z)*0.5)+EXTRA_RADIUS
	if lateral > radius:
		return false
	# Look at the real person's body and head: geometry must overlap
	# at least one of those rays. Avoid fade for roofs/props above face.
	for height in [0.85,1.24,1.69]:
		var ray_y: float = lerpf(start.y,target.y+height,along)
		if ray_y >= lo.y-0.26 and ray_y <= hi.y+0.26:
			return true
	return false

func _restore_piece(prop: MeshInstance3D) -> void:
	if not changed.has(prop):
		return
	var previous: Dictionary = changed[prop]
	if is_instance_valid(prop):
		prop.material_override = previous["material"]
		prop.transparency = float(previous["transparency"])
	changed.erase(prop)

func _soften_piece(prop: MeshInstance3D) -> void:
	if changed.has(prop):
		return
	var source: Material = prop.material_override
	if not (source is StandardMaterial3D):
		return
	# GL Compatibility does not reliably show per-instance transparency.
	# Preserve the exact original material reference and use a PRIVATE
	# copy with genuine alpha blending. Never mutate cached shared materials.
	var glass: StandardMaterial3D = (source as StandardMaterial3D).duplicate() as StandardMaterial3D
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var tint: Color = glass.albedo_color
	tint.a = 0.07
	glass.albedo_color = tint
	changed[prop] = {"transparency":prop.transparency,"material":source}
	prop.material_override = glass
	prop.transparency = maxf(prop.transparency,TRANSPARENCY)
	transitions += 1

func set_visual_aid_enabled(enabled: bool) -> void:
	# Exact same-camera A/B verification, no saved preference or story edit.
	aid_enabled = enabled
	if not aid_enabled:
		for item in changed.keys():
			_restore_piece(item as MeshInstance3D)
		last_faded.clear()
	else:
		update()

func update() -> void:
	if not aid_enabled:
		return
	if not is_instance_valid(active_subject) or \
			not is_instance_valid(active_camera):
		clear()
		return
	frame_checks += 1
	last_faded.clear()
	for prop in props:
		if not is_instance_valid(prop):
			continue
		var should_fade: bool = _between_person_and_eye(prop)
		if should_fade:
			_soften_piece(prop)
			if changed.has(prop):
				last_faded.append(str(prop.name))
		elif changed.has(prop):
			_restore_piece(prop)

func clear() -> void:
	for item in changed.keys():
		_restore_piece(item as MeshInstance3D)
	active_subject = null
	active_camera = null
	aid_enabled = true
	last_faded.clear()

func diagnostics() -> Dictionary:
	return {"active":is_instance_valid(active_subject) and
		is_instance_valid(active_camera),
		"tracked_decor":props.size(),"currently_faded":changed.size(),
		"last_faded_names":last_faded.duplicate(),
		"geometry_checks":frame_checks,"fade_transitions":transitions,
		"aid_enabled":aid_enabled,
		"changes_collision":false,"moves_actor":false,"edits_life":false,
		"allowed_decor_only":true}
