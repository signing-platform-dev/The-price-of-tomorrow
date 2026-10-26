extends Node3D
## 3D Stage 2: traversable Old Market plus three walkable public interiors.
## Procedural geometry and a simple avatar are temporary original placeholders.
## All life, economic and narrative data remain in the existing LifeState save.
const MAIN_SCENE := "res://godot/scenes/main.tscn"
const WALK_SPEED := 4.6
const RUN_SPEED := 6.9
const GRAVITY := 22.0

var life: LifeState
var kit: MarketKit
var current_space := "outdoor"
var outside_position := Vector3(0, 0.2, 4.7)
var space_title: Label
var explorer: CharacterBody3D
var camera_pivot: Node3D
var camera: Camera3D
var prompt: Label
var interact_button: Button
var closest: Dictionary = {}
var hotspots: Array[Dictionary] = []

func _ready() -> void:
	_register_controls()
	life = LifeState.new()
	if str(life.s.get("district", "")) != "market" or not life.is_alive():
		# The old save and entry gate cannot be bypassed to gain free travel.
		get_tree().call_deferred("change_scene_to_file", MAIN_SCENE)
		return
	_create_environment()
	_create_market()
	_create_explorer()
	_create_camera()
	_create_hud()
	_update_proximity()

func _register_controls() -> void:
	_add_key("tpt_forward", KEY_W)
	_add_key("tpt_forward", KEY_UP)
	_add_key("tpt_back", KEY_S)
	_add_key("tpt_back", KEY_DOWN)
	_add_key("tpt_left", KEY_A)
	_add_key("tpt_left", KEY_LEFT)
	_add_key("tpt_right", KEY_D)
	_add_key("tpt_right", KEY_RIGHT)
	_add_key("tpt_run", KEY_SHIFT)
	_add_key("tpt_interact", KEY_E)
	_add_key("tpt_exit", KEY_ESCAPE)
	_add_key("tpt_orbit_left", KEY_Q)
	_add_key("tpt_orbit_right", KEY_R)
	_add_joy_axis("tpt_left", JOY_AXIS_LEFT_X, -1.0)
	_add_joy_axis("tpt_right", JOY_AXIS_LEFT_X, 1.0)
	_add_joy_axis("tpt_forward", JOY_AXIS_LEFT_Y, -1.0)
	_add_joy_axis("tpt_back", JOY_AXIS_LEFT_Y, 1.0)
	_add_joy_button("tpt_interact", JOY_BUTTON_A)
	_add_joy_button("tpt_exit", JOY_BUTTON_B)
	_add_joy_button("tpt_run", JOY_BUTTON_LEFT_STICK)
	_add_joy_button("tpt_orbit_left", JOY_BUTTON_LEFT_SHOULDER)
	_add_joy_button("tpt_orbit_right", JOY_BUTTON_RIGHT_SHOULDER)

func _add_key(action_name: String, key: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name, 0.22)
	var event := InputEventKey.new()
	event.physical_keycode = key
	if not InputMap.action_has_event(action_name, event):
		InputMap.action_add_event(action_name, event)

func _add_joy_axis(action_name: String, axis_index: JoyAxis, direction: float) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name, 0.22)
	var event := InputEventJoypadMotion.new()
	event.axis = axis_index
	event.axis_value = direction
	if not InputMap.action_has_event(action_name, event):
		InputMap.action_add_event(action_name, event)

func _add_joy_button(action_name: String, button: JoyButton) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name, 0.22)
	var event := InputEventJoypadButton.new()
	event.button_index = button
	if not InputMap.action_has_event(action_name, event):
		InputMap.action_add_event(action_name, event)

func _create_environment() -> void:
	var sky := WorldEnvironment.new()
	sky.name = "Atmosphere"
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#9daea4")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#d2d0b9")
	environment.ambient_light_energy = 0.76
	sky.environment = environment
	add_child(sky)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-53, -25, 0)
	sun.light_energy = 1.1
	sun.light_color = Color("#ffebce")
	add_child(sun)
	_block("Ground", Vector3(0, -0.23, 0), Vector3(52, 0.45, 52), Color("#85987a"), true)
	_block("NorthSouthRoad", Vector3(0, 0.02, 0), Vector3(6.4, 0.025, 45), Color("#5d6664"))
	_block("EastWestRoad", Vector3(0, 0.035, 0), Vector3(45, 0.026, 6.4), Color("#5d6664"))
	# Separating the intersections from pavements makes this a true movement space.
	for x in [-4.0, 4.0]:
		_block("LongPavement", Vector3(x, 0.045, 0), Vector3(1.3, 0.07, 43), Color("#c4b9a0"))
	for z in [-4.0, 4.0]:
		_block("CrossPavement", Vector3(0, 0.046, z), Vector3(43, 0.065, 1.3), Color("#c4b9a0"))
	for n in range(-17, 18, 5):
		_block("RoadMark", Vector3(0, 0.06, float(n)), Vector3(0.14, 0.02, 2.0), Color("#dcd5b1"))
		_block("RoadMark", Vector3(float(n), 0.066, 0), Vector3(2.0, 0.02, 0.14), Color("#dcd5b1"))
	# A small neighborhood boundary; no giant, empty GTA-style open world.
	for x in [-24.0, 24.0]:
		_block("Boundary", Vector3(x, 0.55, 0), Vector3(0.3, 1.1, 48), Color("#607362"), true)
	for z in [-24.0, 24.0]:
		_block("Boundary", Vector3(0, 0.55, z), Vector3(48, 1.1, 0.3), Color("#607362"), true)

func _create_market() -> void:
	# A reusable, art-directed kit constructs exteriors and physically walkable
	# interiors. Existing original market stalls, trees and play hotspots remain.
	kit = MarketKit.new()
	kit.name = "MarketEnvironmentKit"
	add_child(kit)
	kit.construct()
	for portal in kit.entrances:
		hotspots.append(portal)
	var teal := Color("#428376")
	var clay := Color("#be825c")
	var dark := Color("#4e6155")
	for x in [-8.2, 8.2]:
		for z in [-8.3, 8.3]:
			_block("Market Stall", Vector3(x, 0.52, z), Vector3(2.5, 1.0, 1.8), Color("#9c7959"), true)
			_block("Stall Canvas", Vector3(x, 2.25, z), Vector3(3.1, 0.16, 2.3), teal if z > 0.0 else clay, true)
			for side in [-1.25, 1.25]:
				_block("Canvas Post", Vector3(x + side, 1.25, z), Vector3(0.10, 2.4, 0.10), dark, true)
	_block("Bus Shelter", Vector3(3.9, 0.65, -7.0), Vector3(1.1, 1.3, 2.7), Color("#d3c6a9"), true)
	_block("Bus Glass", Vector3(3.9, 1.27, -7.0), Vector3(1.13, 0.36, 2.3), Color("#41696f"))
	for x in [-7.4, 7.4]:
		_block("Street Tree Trunk", Vector3(x, 1.0, 16.0), Vector3(0.42, 2.0, 0.42), Color("#6d5640"), true)
		_sphere("Street Tree Crown", Vector3(x, 2.95, 16), 1.32, Color("#4d7963"))
	_hotspot("Trading stalls", Vector3(-5.0, 0, -8.2), "street", Color("#dcba72"))
	_hotspot("Jobs and enterprises", Vector3(5.2, 0, -9.0), "economy", Color("#d8d1a5"))
	_hotspot("Council hearing", Vector3(7.3, 0, -4.0), "harbor", Color("#b9d9c3"))
	_hotspot("Talk to residents", Vector3(7.7, 0, 7.5), "people", Color("#9fd0b8"))
	_hotspot("Community noticeboard", Vector3(-5.0, 0, 8.2), "power", Color("#e2bda6"))
	_hotspot("The city crossroads", Vector3(0, 0, -2.0), "city", Color("#c5cabb"))

func _block(item_name: String, location: Vector3, dimensions: Vector3, color: Color, solid: bool = false) -> void:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	var display := MeshInstance3D.new()
	display.name = item_name
	display.mesh = mesh
	display.material_override = _material(color)
	display.position = location
	add_child(display)
	if solid:
		var static_body := StaticBody3D.new()
		static_body.name = item_name + " Collision"
		static_body.position = location
		var collider := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = dimensions
		collider.shape = shape
		static_body.add_child(collider)
		add_child(static_body)

func _sphere(item_name: String, location: Vector3, radius: float, color: Color) -> void:
	var ball := SphereMesh.new()
	ball.radius = radius
	ball.height = radius * 2.0
	var node := MeshInstance3D.new()
	node.name = item_name
	node.mesh = ball
	node.position = location
	node.material_override = _material(color)
	add_child(node)

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.92
	return material

func _hotspot(label_text: String, location: Vector3, tab: String, tint: Color) -> void:
	hotspots.append({"label":label_text, "position":location, "tab":tab})
	_block("Interaction Plinth", location + Vector3(0, 0.07, 0), Vector3(0.58, 0.13, 0.58), tint)
	_sphere("Interaction Marker", location + Vector3(0, 1.0, 0), 0.20, tint)
	var sign := Label3D.new()
	sign.text = label_text
	sign.font_size = 32
	sign.pixel_size = 0.005
	sign.position = location + Vector3(0, 1.67, 0)
	sign.no_depth_test = true
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(sign)

func _create_explorer() -> void:
	explorer = CharacterBody3D.new()
	explorer.name = "Explorer"
	explorer.floor_snap_length = 0.3
	var previous: Dictionary = life.s.get("exploration", {})
	var saved_space: String = str(previous.get("space", "outdoor"))
	var old_outside: Array = previous.get("outside_position", [0.0, 0.2, 4.7])
	if old_outside.size() == 3:
		outside_position = Vector3(clampf(float(old_outside[0]), -19.5, 19.5),0.2,
			clampf(float(old_outside[2]), -19.5, 19.5))
	var coordinates: Array = previous.get("position", [0.0, 0.2, 4.7])
	if kit.has_room(saved_space):
		current_space = saved_space
		var safe_spawn: Vector3 = kit.room_spawn(saved_space)
		if coordinates.size() == 3 and str(previous.get("district", "")) == "market":
			safe_spawn.x = clampf(float(coordinates[0]), safe_spawn.x - 3.9, safe_spawn.x + 3.9)
			safe_spawn.z = clampf(float(coordinates[2]), -3.6, 3.6)
		explorer.position = safe_spawn
	else:
		current_space = "outdoor"
		if coordinates.size() == 3 and str(previous.get("district", "")) == "market":
			explorer.position = Vector3(clampf(float(coordinates[0]), -19.5, 19.5),0.2,
				clampf(float(coordinates[2]), -19.5, 19.5))
		else:
			explorer.position = Vector3(0, 0.2, 4.7)
		outside_position = explorer.position
	var collider := CollisionShape3D.new()
	collider.position = Vector3(0, 0.89, 0)
	var shape := CapsuleShape3D.new()
	shape.radius = 0.32
	shape.height = 1.7
	collider.shape = shape
	explorer.add_child(collider)
	add_child(explorer)
	# A deliberately simple original avatar: geometry can be replaced by animations later.
	var torso := CylinderMesh.new()
	torso.top_radius = 0.24
	torso.bottom_radius = 0.29
	torso.height = 0.85
	_explorer_mesh("Torso", torso, Vector3(0, 0.96, 0), Color("#f3c98d"))
	var head := SphereMesh.new()
	head.radius = 0.25
	head.height = 0.5
	_explorer_mesh("Head", head, Vector3(0, 1.62, 0), Color("#614431"))
	for x in [-0.13, 0.13]:
		var leg := BoxMesh.new()
		leg.size = Vector3(0.20, 0.6, 0.28)
		_explorer_mesh("Leg", leg, Vector3(x, 0.32, 0), Color("#253c47"))
	for x in [-0.39, 0.39]:
		var arm := BoxMesh.new()
		arm.size = Vector3(0.17, 0.62, 0.22)
		_explorer_mesh("Arm", arm, Vector3(x, 0.97, 0), Color("#614431"))

func _explorer_mesh(item_name: String, shape_mesh: Mesh, local_position: Vector3, tint: Color) -> void:
	var part := MeshInstance3D.new()
	part.name = item_name
	part.mesh = shape_mesh
	part.position = local_position
	part.material_override = _material(tint)
	explorer.add_child(part)

func _create_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.name = "CameraRig"
	camera_pivot.position = explorer.position
	camera_pivot.rotation.y = float(life.s.get("exploration", {}).get("yaw", 0.0))
	add_child(camera_pivot)
	camera = Camera3D.new()
	camera.name = "IsometricCamera"
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = clampf(float(life.s.get("exploration", {}).get("zoom", 22.0)), 11.0, 34.0)
	camera.position = Vector3(0, 15, 18)
	camera.rotation_degrees = Vector3(-40, 0, 0)
	camera.current = true
	camera_pivot.add_child(camera)

func _create_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "FreeRoamHUD"
	add_child(layer)
	var canvas := Control.new()
	canvas.name = "Interface"
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(canvas)
	var title := Label.new()
	title.position = Vector2(24, 19)
	title.add_theme_font_size_override("font_size", 25)
	title.add_theme_color_override("font_color", Color("#fff0d4"))
	title.text = "THE PRICE OF TOMORROW  /  OLD MARKET"
	space_title = title
	canvas.add_child(title)
	_refresh_space_title()
	var detail := Label.new()
	detail.position = Vector2(26, 58)
	detail.add_theme_font_size_override("font_size", 15)
	detail.add_theme_color_override("font_color", Color.WHITE)
	detail.text = "WASD / stick: move   •   Shift / L3: run   •   Q/R / shoulders: orbit   •   Wheel: zoom   •   E / A: enter/interact"
	canvas.add_child(detail)
	var exit_button := Button.new()
	exit_button.text = "Back to life dashboard  [Esc / B]"
	exit_button.anchor_left = 1.0
	exit_button.anchor_right = 1.0
	exit_button.offset_left = -312
	exit_button.offset_right = -21
	exit_button.offset_top = 22
	exit_button.offset_bottom = 69
	exit_button.pressed.connect(_leave_world)
	canvas.add_child(exit_button)
	var panel := PanelContainer.new()
	panel.anchor_top = 1.0
	panel.anchor_bottom = 1.0
	panel.anchor_left = 0.0
	panel.anchor_right = 1.0
	panel.offset_left = 28
	panel.offset_right = -28
	panel.offset_top = -105
	panel.offset_bottom = -22
	canvas.add_child(panel)
	var row := HBoxContainer.new()
	panel.add_child(row)
	prompt = Label.new()
	prompt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prompt.add_theme_font_size_override("font_size", 18)
	prompt.text = "Approach a highlighted point of interest."
	row.add_child(prompt)
	interact_button = Button.new()
	interact_button.text = "Interact  [E / A]"
	interact_button.custom_minimum_size = Vector2(175, 52)
	interact_button.pressed.connect(_activate_closest)
	row.add_child(interact_button)

func _physics_process(delta: float) -> void:
	if explorer == null:
		return
	var axes := Input.get_vector("tpt_left", "tpt_right", "tpt_forward", "tpt_back")
	var travel_direction := Vector3(axes.x, 0, axes.y).rotated(Vector3.UP, camera_pivot.rotation.y)
	if travel_direction.length_squared() > 1.0:
		travel_direction = travel_direction.normalized()
	var speed: float = RUN_SPEED if Input.is_action_pressed("tpt_run") else WALK_SPEED
	explorer.velocity.x = travel_direction.x * speed
	explorer.velocity.z = travel_direction.z * speed
	if explorer.is_on_floor():
		explorer.velocity.y = -0.2
	else:
		explorer.velocity.y -= GRAVITY * delta
	explorer.move_and_slide()
	if travel_direction.length_squared() > 0.02:
		var facing := atan2(-travel_direction.x, -travel_direction.z)
		explorer.rotation.y = lerp_angle(explorer.rotation.y, facing, minf(1.0, 10.0 * delta))
	if Input.is_action_just_pressed("tpt_interact"):
		_activate_closest()
	if Input.is_action_just_pressed("tpt_exit"):
		_leave_world()
	camera_pivot.rotation.y += Input.get_axis("tpt_orbit_left", "tpt_orbit_right") * delta * 1.6
	_update_proximity()

func _process(delta: float) -> void:
	if explorer != null and camera_pivot != null:
		camera_pivot.position = camera_pivot.position.lerp(
				explorer.position + Vector3(0, 0.45, 0), minf(1.0, delta * 7.0))

func _unhandled_input(event: InputEvent) -> void:
	if camera == null:
		return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			camera.size = maxf(11.0, camera.size - 1.5)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			camera.size = minf(34.0, camera.size + 1.5)
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		camera_pivot.rotation.y -= event.relative.x * 0.008

func _update_proximity() -> void:
	var previous_label: String = str(closest.get("label", ""))
	closest = {}
	var nearest := 2.6
	for marker in hotspots:
		if str(marker.get("space", "outdoor")) != current_space:
			continue
		var p: Vector3 = marker["position"]
		var dist := Vector2(explorer.position.x, explorer.position.z).distance_to(Vector2(p.x, p.z))
		if dist < nearest:
			nearest = dist
			closest = marker
	if prompt != null and interact_button != null:
		interact_button.disabled = closest.is_empty()
		if closest.is_empty():
			if previous_label != "":
				prompt.text = "Explore the neighborhood. Approach a colored marker to interact."
		else:
			prompt.text = str(closest["label"]) + "   •   E / A to interact"

func _activate_closest() -> void:
	if closest.is_empty():
		return
	var kind: String = str(closest.get("kind", "activity"))
	if kind == "enter":
		enter_room(str(closest["destination"]))
	elif kind == "exit":
		leave_room()
	else:
		_go_to_panel(str(closest.get("tab", "city")))

func enter_room(room_id: String) -> bool:
	if current_space != "outdoor" or kit == null or not kit.has_room(room_id):
		return false
	outside_position = explorer.position
	current_space = room_id
	explorer.position = kit.room_spawn(room_id)
	explorer.velocity = Vector3.ZERO
	_sync_camera()
	_save_exploration()
	_refresh_space_title()
	_update_proximity()
	return true

func leave_room() -> bool:
	if current_space == "outdoor":
		return false
	current_space = "outdoor"
	explorer.position = outside_position
	explorer.velocity = Vector3.ZERO
	_sync_camera()
	_save_exploration()
	_refresh_space_title()
	_update_proximity()
	return true

func _sync_camera() -> void:
	if camera_pivot != null:
		camera_pivot.position = explorer.position + Vector3(0, 0.45, 0)

func _refresh_space_title() -> void:
	if space_title == null:
		return
	if current_space == "outdoor":
		space_title.text = "THE PRICE OF TOMORROW  /  OLD MARKET"
	else:
		space_title.text = "THE PRICE OF TOMORROW  /  " + kit.room_name(current_space).to_upper()

func _save_exploration(requested_tab: String = "") -> void:
	if life == null or explorer == null or camera == null:
		return
	var location: Vector3 = explorer.position
	var view: Dictionary = {
		"district": "market",
		"space": current_space,
		"position": [location.x, location.y, location.z],
		"outside_position": [outside_position.x, outside_position.y, outside_position.z],
		"yaw": camera_pivot.rotation.y,
		"zoom": camera.size
	}
	if requested_tab != "":
		view["requested_tab"] = requested_tab
	life.s["exploration"] = view
	life.save_game()

func _go_to_panel(tab: String) -> void:
	# Portals and activity hotspots feed the same original economic/political life.
	_leave_world(tab)

func _leave_world(return_tab: String = "city") -> void:
	if life == null or explorer == null:
		return
	_save_exploration(return_tab)
	get_tree().change_scene_to_file(MAIN_SCENE)

func hotspot_count() -> int:
	return hotspots.size()

func interior_count() -> int:
	if kit == null:
		return 0
	return kit.interiors.size()
