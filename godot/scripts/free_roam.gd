extends Node3D
## 3D Stage 10: directly integrated licensed Kenney CC0 market art and genuine polygon meshes.
## Procedural geometry and a simple avatar are temporary original placeholders.
## All life, economic and narrative data remain in the existing LifeState save.
const MAIN_SCENE := "res://godot/scenes/main.tscn"
@export var hub_id: String = "market"
const WALK_SPEED := 4.6
const RUN_SPEED := 6.9
const GRAVITY := 22.0

var life: LifeState
var life_threads: LifeThreads
var conversations: NpcConversations
var social_aftermath: SocialAftermath
var city_echo_panel: CityEchoPanel
var city_echo_button: Button
var conversation_feedback := ""
var thread_panel: LifeThreadsPanel
var thread_button: Button
var kit: MarketKit
var market_navigation: MarketNavigation
var market_people: MarketActors
var market_footfall: MarketFootfall
var daypart_lighting: DistrictDaypartLighting
var dressing: SceneDressing
var market_quality: MarketQuality
var kenney_models: KenneyMarketSet
var market_surfaces: MarketSurfacePass
var market_bulletin: MarketBulletin
var market_stock_display: MarketStockDisplay
var market_cost_board: MarketCostBoard
var customer_notice: MarketCustomerNotice
var hired_worker: MarketWorkerPresence
var stall_sign: StallOccupancySign
var stall_panel: StallLedgerPanel
var visibility_controller: MarketCameraVisibility
var visibility_elapsed := 0.0
var graphics_profile := "Balanced"
var reduced_motion := false
var graphics_button: Button
var settings_toggle: Button
var settings_open := false
var motion_button: Button
var wardrobe_button: Button
var metrics_button: Button
var metrics_line: Label
var metrics: DeviceMetrics
var playtest: PlaytestSession
var playtest_button: Button
var metrics_elapsed := 0.0
var outdoor_camera_zoom := 22.0
var camera_ortho_zoom := 22.0
var camera_perspective_distance := 14.0
var camera_mode := WorldCameraModes.ORTHOGRAPHIC
var camera_mode_button: Button
var close_follow_enabled := false
var close_follow_button: Button
var camera_clearance := CameraClearance.new()
var clearance_elapsed := 0.0
var proximity_elapsed := 0.0
var soundtrack: WorldAudio
var sound_button: Button
var stride_clock := 0.0
var actual_foot_motion := false
var footstep_cooldown := 0.0
var shift_button: Button
var week_button: Button
var week_reckoning_panel: WeekReckoningPanel
var trade_panel: TradeDecisionPanel
var supplier_panel: SupplierDeskPanel
var supplier_contract_sign: SupplierContractSign
var trade_contact_id := ""
var player_walk: PlayerWalkNavigator
var citizen_approach: CitizenApproach
var pending_walk_screen := Vector2(-1,-1)
var dialogue: PanelContainer
var dialogue_body: VBoxContainer
var resource_line: Label
var outcome_line: Label
var selected_actor: Dictionary = {}
var conversation_camera := SpatialConversationCamera.new()
var conversation_visibility := ConversationHumanVisibility.new()
var conversation_performance := ConversationPerformance.new()
var dialogue_framing_active := false
var conversation_frame_elapsed := 0.0
# UI-only visibility snapshot. Closing any dialogue restores exactly the prior
# visible controls, including an already-open settings stack.
var conversation_ui_snapshot: Array[Dictionary] = []
# A physical noticeboard is an encounter, not a fast-travel menu. Its
# live narrative remains in the canonical finite-life event engine.
var archive_dialogue_open := false
var press_dialogue_open := false
var press_desk_result := ""
var housing_dialogue_open := false
var housing_last_outcome := ""
var story_board_open := false
var story_event_id := ""
var story_outcome := ""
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
var waypoint_labels: Array[Dictionary] = []
# World-space mini-labels were illegible in true 1280x800 Mesa captures.
# A proximity-only screen-space route legend avoids crowded 3D text.
var route_directory_panel: PanelContainer
var route_directory_label: Label
var route_directory_visible := false

func _ready() -> void:
	_register_controls()
	life = LifeState.new()
	if str(life.s.get("district", "")) != hub_id or not life.is_alive():
		# The old save and entry gate cannot be bypassed to gain free travel.
		get_tree().call_deferred("change_scene_to_file", MAIN_SCENE)
		return
	life_threads = LifeThreads.new(life)
	conversations = NpcConversations.new(life)
	social_aftermath = SocialAftermath.new(life)
	social_aftermath.initialize()
	life_threads.refresh()
	_create_environment()
	_create_market()
	dressing = SceneDressing.new()
	dressing.name = "OriginalSceneDressing"
	add_child(dressing)
	dressing.dress(hub_id)
	if hub_id == "market":
		market_quality = MarketQuality.new()
		market_quality.name = "BatchedMarketQuality"
		add_child(market_quality)
		market_quality.build()
		kenney_models = KenneyMarketSet.new()
		kenney_models.name = "KenneyLicensedMarketArt"
		add_child(kenney_models)
		kenney_models.construct()
		market_surfaces = MarketSurfacePass.new()
		market_surfaces.name = "OriginalMarketMaterialPass"
		add_child(market_surfaces)
		market_surfaces.apply_to(self)
		market_bulletin = MarketBulletin.new()
		market_bulletin.name = "LivingTradeBulletin"
		add_child(market_bulletin)
		market_bulletin.construct()
		market_bulletin.sync_state(life)
		market_stock_display = MarketStockDisplay.new()
		add_child(market_stock_display)
		market_stock_display.construct()
		market_stock_display.sync_state(life)
		stall_sign = StallOccupancySign.new()
		add_child(stall_sign)
		stall_sign.construct()
		stall_sign.sync_state(life)
		market_cost_board = MarketCostBoard.new()
		add_child(market_cost_board)
		market_cost_board.construct()
		market_cost_board.sync_state(life)
		customer_notice = MarketCustomerNotice.new()
		add_child(customer_notice)
		customer_notice.construct()
		customer_notice.sync_state(life)
		hired_worker = MarketWorkerPresence.new()
		add_child(hired_worker)
		hired_worker.construct()
		hired_worker.sync_state(life)
		supplier_contract_sign = SupplierContractSign.new()
		add_child(supplier_contract_sign)
		supplier_contract_sign.construct()
		supplier_contract_sign.sync_state(life)
	market_navigation = MarketNavigation.new() if hub_id == "market" else DistrictNavigation.new()
	market_navigation.name = "MarketNavigation"
	add_child(market_navigation)
	market_navigation.build()
	if hub_id == "market":
		market_people = MarketActors.new()
	else:
		var assigned := DistrictActors.new()
		assigned.hub_id = hub_id
		market_people = assigned
	market_people.name = "MarketPeople"
	add_child(market_people)
	market_people.set_navigation(market_navigation)
	market_people.refresh(life)
	market_people.set_shift(int(_saved_hub_state().get("shift",0)))
	if hub_id == "market":
		market_footfall = MarketFootfall.new()
		market_footfall.name = "NonEconomicMarketFootfall"
		add_child(market_footfall)
		market_footfall.construct()
		market_footfall.set_shift(market_people.shift_index)
	daypart_lighting = DistrictDaypartLighting.new()
	add_child(daypart_lighting)
	daypart_lighting.construct(hub_id,
		get_node("Atmosphere") as WorldEnvironment,
		get_node("Sun") as DirectionalLight3D)
	_create_explorer()
	_create_camera()
	# Stage43G only caches eligible NONCOLLIDING decorative street furniture.
	conversation_visibility.bind(dressing,market_quality)
	player_walk = PlayerWalkNavigator.new()
	player_walk.name = "OutdoorPhysicalClickToWalk"
	add_child(player_walk)
	player_walk.setup(market_navigation,explorer)
	citizen_approach = CitizenApproach.new()
	citizen_approach.name = "VisibleCitizenApproach"
	add_child(citizen_approach)
	citizen_approach.setup(explorer,camera,market_navigation,market_people,player_walk)
	visibility_controller = MarketCameraVisibility.new()
	visibility_controller.name = "CameraOcclusionGuard"
	add_child(visibility_controller)
	soundtrack = WorldAudio.new()
	soundtrack.name = "OriginalSoundscape"
	add_child(soundtrack)
	soundtrack.setup(hub_id,bool(life.s.get("audio_preferences",{}).get("enabled",false)))
	metrics = DeviceMetrics.new()
	metrics.name = "LocalPerformanceRecorder"
	add_child(metrics)
	playtest = PlaytestSession.new()
	playtest.name = "OptInLocalPlaytest"
	add_child(playtest)
	playtest.restore()
	var visual_preferences: Dictionary = life.s.get("visual_preferences",{})
	graphics_profile = str(visual_preferences.get("profile","Balanced"))
	reduced_motion = bool(visual_preferences.get("reduced_motion",false))
	if market_footfall != null:
		market_footfall.set_reduced_motion(reduced_motion)
	_apply_quality_preset()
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
	var palette := {
		"market":Color("#789893"),
		"civic":Color("#859fa0"),
		"campus":Color("#8a9b88"),
		"home":Color("#918e7d"),
		"harbor":Color("#78949a"),
		"press":Color("#8c918b")
	}
	environment.background_color = palette.get(hub_id,Color("#a2b9b0"))
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#d2d0b9")
	environment.ambient_light_energy = 0.48
	sky.environment = environment
	add_child(sky)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-53, -25, 0)
	sun.light_energy = 0.76
	sun.light_color = Color("#ffebce")
	sun.shadow_enabled = true
	add_child(sun)
	var earth: Color = Color("#78827e") if hub_id == "harbor" else (
		Color("#b1a48e") if hub_id == "press" else Color("#85987a"))
	var street: Color = Color("#47575b") if hub_id == "harbor" else (
		Color("#69675d") if hub_id == "press" else Color("#5d6664"))
	var walking: Color = Color("#aab6ad") if hub_id == "harbor" else (
		Color("#d2bea5") if hub_id == "press" else Color("#c4b9a0"))
	_block("Ground", Vector3(0, -0.23, 0), Vector3(52, 0.45, 52), earth, true)
	_block("NorthSouthRoad", Vector3(0, 0.02, 0), Vector3(6.4, 0.025, 45), street)
	_block("EastWestRoad", Vector3(0, 0.035, 0), Vector3(45, 0.026, 6.4), street)
	# Separating the intersections from pavements makes this a true movement space.
	for x in [-4.0, 4.0]:
		_block("LongPavement", Vector3(x, 0.045, 0), Vector3(1.3, 0.07, 43), walking)
	for z in [-4.0, 4.0]:
		_block("CrossPavement", Vector3(0, 0.046, z), Vector3(43, 0.065, 1.3), walking)
	for n in range(-17, 18, 5):
		_block("RoadMark", Vector3(0, 0.06, float(n)), Vector3(0.14, 0.02, 2.0), Color("#dcd5b1"))
		_block("RoadMark", Vector3(float(n), 0.066, 0), Vector3(2.0, 0.02, 0.14), Color("#dcd5b1"))
	# A small neighborhood boundary; no giant, empty GTA-style open world.
	for x in [-24.0, 24.0]:
		_block("Boundary", Vector3(x, 0.55, 0), Vector3(0.3, 1.1, 48), Color("#607362"), true)
	for z in [-24.0, 24.0]:
		_block("Boundary", Vector3(0, 0.55, z), Vector3(48, 1.1, 0.3), Color("#607362"), true)
	_add_distinct_district_surfaces()


func _add_distinct_district_surfaces() -> void:
	# These are intentionally light non-colliding, original render meshes:
	# they change silhouette and ground material while preserving the
	# long-verified pedestrian map and collision/interchange positions.
	if hub_id == "harbor":
		# Only the far western edge is water. No avatar swimming implied.
		_block("Port tidal basin",Vector3(-22.9,-0.01,0.0),
			Vector3(2.1,0.035,44.0),Color("#315966"))
		_block("Quay edge",Vector3(-21.3,0.075,0.0),
			Vector3(0.48,0.10,42.0),Color("#ae9d78"))
		for z in [-17.0,-10.0,10.0,17.0]:
			_block("Industrial berth warning",Vector3(-20.6,0.078,z),
				Vector3(1.25,0.02,0.22),Color("#dbb66e"))
	elif hub_id == "press":
		# A muted cobblestone newsroom ward; paints never create
		# false routes, jobs or collectible items.
		for x in [-17.0,-11.0,11.0,17.0]:
			for z in [-6.5,6.5]:
				_block("Newspaper ward paving",Vector3(x,0.081,z),
					Vector3(3.9,0.03,0.24),Color("#d4c5ae"))
		for n in range(4):
			_block("Pedestrian crossing stripe",Vector3(-2.1+float(n)*1.4,
				0.082,-6.9),Vector3(0.68,0.02,1.20),Color("#ebddc7"))


func _create_market() -> void:
	if ["harbor","press"].has(hub_id):
		_create_harbor_press_hub()
		return
	if hub_id == "home":
		_create_home_hub()
		return
	if hub_id != "market":
		_create_district_hub()
		return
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
	# A nearby physical market inspection costs no weekly action points.
	# Actual buying/selling still requires approaching the trader.
	hotspots.append({"kind":"stock_inspect","space":"outdoor",
		"label":"Inspect owned stock and spoilage exposure",
		"position":Vector3(-5.85,0.0,-6.35)})
	# Stage 25: a distinct physical marker at the actual goods display.
	hotspots.append({"kind":"stall_desk","space":"outdoor",
		"label":"Manage public market stall lease and weekly rent",
		"position":Vector3(-6.3,0.0,-7.25)})
	_hotspot("Jobs and enterprises", Vector3(5.2, 0, -9.0), "economy", Color("#d8d1a5"))
	_hotspot("Council hearing", Vector3(7.3, 0, -4.0), "harbor", Color("#b9d9c3"))
	_hotspot("Talk to residents", Vector3(7.7, 0, 7.5), "people", Color("#9fd0b8"))
	_hotspot("Community noticeboard", Vector3(-5.0, 0, 8.2), "power", Color("#e2bda6"))
	_make_story_board_marker(Vector3(-3.3,0.0,6.5),"Witness records · real choices")
	_hotspot("The city crossroads", Vector3(0, 0, -2.0), "city", Color("#c5cabb"))
	_create_transit_points()

func _create_home_hub() -> void:
	kit = HomeKit.new()
	kit.name = "WalkableHomeNeighborhood"
	add_child(kit)
	kit.construct()
	for portal in kit.entrances:
		hotspots.append(portal)
	# This is also a physical library of local testimony, not a
	# teleport to distant witnesses or instant family care.
	_make_story_board_marker(Vector3(-3.0,0.0,2.0),
		"Family testimonies · witnessed decisions")
	_create_transit_points()


func _create_harbor_press_hub() -> void:
	var local_kit := HarborPressKit.new()
	local_kit.hub_id = hub_id
	kit = local_kit
	kit.name = "IndustryPressDistrictKit"
	add_child(kit)
	kit.construct()
	for portal in kit.entrances:
		hotspots.append(portal)
	_make_story_board_marker(Vector3(-3.0,0.0,2.0),
		"Harbor testimony · actual evidence" if hub_id == "harbor" else
		"Independent reporting · later life evidence")
	_create_transit_points()


func _create_district_hub() -> void:
	var district_kit := DistrictKit.new()
	district_kit.hub_id = hub_id
	kit = district_kit
	kit.name = "DistrictEnvironmentKit"
	add_child(kit)
	kit.construct()
	for portal in kit.entrances:
		hotspots.append(portal)
	if hub_id == "civic":
		_hotspot("Public consultation board", Vector3(-5.3,0,4.2), "power",Color("#d8cbaa"))
		_make_story_board_marker(Vector3(-3.0,0.0,2.0),"Council testimony · real choices")
		_hotspot("The corridor dispute", Vector3(5.25,0,6.4), "harbor",Color("#a4bdc0"))
	else:
		_hotspot("Career and study options", Vector3(-5.4,0,5.3), "economy",Color("#d3c18e"))
		_hotspot("Course opportunities", Vector3(5.35,0,6.2), "status",Color("#9eb6a2"))
	_create_transit_points()

func _create_transit_points() -> void:
	# Passengers must stand at the physical shared-transport interchange.
	# Fare, focus, and route connectivity are evaluated by LifeState.
	var reachable := ["market","civic","campus","home","harbor","press"]
	var destinations: Array[String] = []
	for id in reachable:
		if id != hub_id:
			destinations.append(id)
	for i in range(destinations.size()):
		var id: String = destinations[i]
		var position_3d := Vector3((float(i)-float(destinations.size()-1)*0.5)*3.5,0,11.8)
		hotspots.append({"label":"Shared transport → " + district_label(id),
			"kind":"district_travel","space":"outdoor","position":position_3d,
			"destination":id})
		_block("Interchange marker",position_3d+Vector3(0,0.07,0),
			Vector3(0.62,0.12,0.62),Color("#f3d194"))
		_sphere("Interchange lantern",position_3d+Vector3(0,1.0,0),0.24,Color("#f3d194"))
		var sign := Label3D.new()
		# Keep world-space text to a route NUMBER. The readable destination
		# name is already in the proximity HUD and physical route directory.
		sign.text = "%02d" % (i+1)
		sign.position = position_3d + Vector3(0,1.8,0)
		sign.font_size = 68
		sign.pixel_size = 0.0085
		sign.outline_size = 12
		sign.outline_modulate = Color("#15221f")
		sign.no_depth_test = false
		sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		add_child(sign)
		waypoint_labels.append({"node":sign,"position":position_3d,"space":"outdoor"})

func district_label(id: String) -> String:
	return {"market":"Old Market","civic":"Civic Square",
		"campus":"Learning Centre","home":"Your Neighborhood",
		"harbor":"Harbor Works","press":"Independent Newsroom"}.get(id,"Unknown place")

func _scene_for_district(id: String) -> String:
	if id == "market":
		return "res://godot/scenes/free_roam.tscn"
	if id == "civic":
		return "res://godot/scenes/civic_roam.tscn"
	if id == "campus":
		return "res://godot/scenes/campus_roam.tscn"
	if id == "home":
		return "res://godot/scenes/home_roam.tscn"
	if id == "harbor":
		return "res://godot/scenes/harbor_roam.tscn"
	if id == "press":
		return "res://godot/scenes/press_roam.tscn"
	return ""

func travel_to_3d_district(destination: String) -> String:
	if trade_panel != null and trade_panel.visible:
		trade_panel.dismiss()
		trade_contact_id = ""
	if citizen_approach != null:
		citizen_approach.clear("transport")
	if player_walk != null:
		player_walk.stop("transport")
	# Guard: physical interaction only, no free travel or teleport exploit.
	if current_space != "outdoor" or explorer == null or life == null:
		return "Travel from the shared transport interchange outside."
	var target_scene := _scene_for_district(destination)
	if target_scene == "" or destination == hub_id:
		return "This route does not operate."
	var close_enough := false
	for point in hotspots:
		if str(point.get("kind","")) == "district_travel" and 				str(point.get("destination","")) == destination and 				explorer.position.distance_to(point["position"]) < 2.6:
			close_enough = true
	if not close_enough:
		return "Approach the shared transport stop before boarding."
	_save_exploration()
	var outcome: String = life.travel_with_cost(destination,true)
	if not outcome.begins_with("Journey completed"):
		if soundtrack != null:
			soundtrack.cue("decline")
		return outcome
	_close_actor_dialogue()
	if soundtrack != null:
		soundtrack.cue("confirm")
	var issue: Error = get_tree().change_scene_to_file(target_scene)
	if issue != OK:
		# Travel is already charged by the canonical engine; never pretend
		# transition completed when the native scene fails to load.
		return "Transport charged, but the destination did not open. Your life is saved."
	return outcome

func _saved_hub_state() -> Dictionary:
	var all_hubs: Dictionary = life.s.get("exploration_hubs",{})
	if all_hubs.has(hub_id):
		return all_hubs[hub_id]
	var legacy: Dictionary = life.s.get("exploration",{})
	return legacy if str(legacy.get("district","")) == hub_id else {}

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
	sign.name = "WaypointLabel"
	sign.font_size = 26
	sign.pixel_size = 0.004
	sign.position = location + Vector3(0, 1.67, 0)
	sign.no_depth_test = false
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(sign)
	waypoint_labels.append({"node":sign,"position":location,"space":"outdoor"})

func _make_story_board_marker(point: Vector3, description: String) -> void:
	# World-space signage and a near-ground interaction point: no fake
	# teleport, no scene switching, no invisible instant dialogue.
	_hotspot(description,point,"chronicle",Color("#d0aa75"))
	hotspots[hotspots.size()-1]["kind"] = "story_board"
	hotspots[hotspots.size()-1]["space"] = "outdoor"
	_block("Physical case-file noticeboard",point+Vector3(0,1.05,0),
		Vector3(1.45,1.28,0.14),Color("#6b5745"),true)
	_block("Paper records on public board",point+Vector3(0,1.02,0.085),
		Vector3(1.20,0.96,0.027),Color("#e6d2af"))

func _create_explorer() -> void:
	explorer = CharacterBody3D.new()
	explorer.name = "Explorer"
	explorer.floor_snap_length = 0.3
	var previous: Dictionary = _saved_hub_state()
	var saved_space: String = str(previous.get("space", "outdoor"))
	outdoor_camera_zoom = clampf(float(previous.get("exterior_zoom",
		previous.get("zoom",22.0))),11.0,34.0)
	camera_mode = str(previous.get("camera_mode",WorldCameraModes.ORTHOGRAPHIC))
	if not WorldCameraModes.valid_mode(camera_mode):
		camera_mode = WorldCameraModes.ORTHOGRAPHIC
	camera_ortho_zoom = clampf(float(previous.get("zoom",outdoor_camera_zoom)),
		WorldCameraModes.MIN_ORTHO,WorldCameraModes.MAX_ORTHO)
	camera_perspective_distance = clampf(float(previous.get("perspective_distance",14.0)),
		WorldCameraModes.MIN_DISTANCE,WorldCameraModes.MAX_DISTANCE)
	close_follow_enabled = bool(previous.get("close_follow",false))
	var old_outside: Array = previous.get("outside_position", [0.0, 0.2, 4.7])
	if old_outside.size() == 3:
		outside_position = Vector3(clampf(float(old_outside[0]), -19.5, 19.5),0.2,
			clampf(float(old_outside[2]), -19.5, 19.5))
	var coordinates: Array = previous.get("position", [0.0, 0.2, 4.7])
	if kit.has_room(saved_space):
		current_space = saved_space
		var safe_spawn: Vector3 = kit.room_spawn(saved_space)
		if coordinates.size() == 3 and str(previous.get("district", "")) == hub_id:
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
	# Keep old primitives hidden for save compatibility and historic native
	# regression checks; show the original articulated adult presentation.
	var actor_art := CharacterArt.new()
	actor_art.build("player",true,"resident")
	explorer.add_child(actor_art)
	# Imported Quaternius genuine skinned mesh + 8 professionally authored
	# animation clips. Original clothed body remains a fallback and still
	# supports legacy articulation tests.
	var licensed := RiggedCharacter.new()
	licensed.name = "RiggedHumanoid"
	licensed.configure("player","resident",
		str(life.s.get("visual_preferences",{}).get("avatar_style","Everyday")))
	explorer.add_child(licensed)
	if licensed.construct():
		actor_art.visible = false
		licensed.locomotion(false,false)
	for existing in explorer.get_children():
		if existing is MeshInstance3D:
			existing.visible = false

func _explorer_mesh(item_name: String, shape_mesh: Mesh, local_position: Vector3, tint: Color) -> void:
	var part := MeshInstance3D.new()
	part.name = item_name + "_" + str(explorer.get_child_count())
	part.mesh = shape_mesh
	part.position = local_position
	part.material_override = _material(tint)
	explorer.add_child(part)

func _create_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.name = "CameraRig"
	camera_pivot.position = explorer.position
	camera_pivot.rotation.y = float(_saved_hub_state().get("yaw",0.0))
	add_child(camera_pivot)
	camera = Camera3D.new()
	camera.name = "IsometricCamera"
	if current_space != "outdoor" and not _saved_hub_state().has("zoom"):
		camera_ortho_zoom = 13.5
	WorldCameraModes.apply(camera,camera_mode,current_space != "outdoor",
		camera_ortho_zoom,camera_perspective_distance,close_follow_enabled)
	camera.current = true
	camera_pivot.add_child(camera)

func _apply_camera_mode() -> void:
	WorldCameraModes.apply(camera,camera_mode,current_space != "outdoor",
		camera_ortho_zoom,camera_perspective_distance,close_follow_enabled)


func _refresh_camera_clearance() -> void:
	if camera == null or explorer == null or camera_pivot == null:
		return
	if camera_mode != WorldCameraModes.PERSPECTIVE or not close_follow_enabled:
		return
	var target: Vector3 = WorldCameraModes.follow_offset(
		camera_perspective_distance,current_space != "outdoor")
	camera_clearance.update(camera_pivot,camera,explorer,target)


func _toggle_close_follow() -> void:
	# F9 is separate from F8: the old saved projection switch retains
	# its exact two-state behavior and older tests.
	if camera == null or life == null or not life.is_alive() or \
			camera_mode != WorldCameraModes.PERSPECTIVE:
		return
	if (dialogue != null and dialogue.visible) or \
			(week_reckoning_panel != null and week_reckoning_panel.visible) or \
			(stall_panel != null and stall_panel.visible) or \
			(trade_panel != null and trade_panel.visible) or \
			(supplier_panel != null and supplier_panel.visible):
		return
	close_follow_enabled = not close_follow_enabled
	_apply_camera_mode()
	_update_close_follow_caption()
	_save_exploration()
	if outcome_line != null:
		outcome_line.text = ("Close character camera ON — walls block the camera, not the player."
			if close_follow_enabled else "Original wide perspective restored.")


func _update_close_follow_caption() -> void:
	if close_follow_button == null:
		return
	close_follow_button.text = "Close follow: %s [F9]" % (
		"ON" if close_follow_enabled else "OFF")
	close_follow_button.disabled = camera_mode != WorldCameraModes.PERSPECTIVE


func stage41_follow_diagnostics() -> Dictionary:
	return {"mode":camera_mode,"close_follow":close_follow_enabled,
		"actual_projection":camera.projection if camera != null else -1,
		"eye_local":camera.position if camera != null else Vector3.ZERO,
		"occlusion":camera_clearance.diagnostics(),
		"saved_close_follow":bool(life.s.get("exploration_hubs",{}).get(
			hub_id,{}).get("close_follow",false)) if life != null else false,
		"no_economic_effect":true}


func _adjust_camera_zoom(step: float) -> void:
	if camera == null:
		return
	if camera_mode == WorldCameraModes.PERSPECTIVE:
		camera_perspective_distance = WorldCameraModes.adjusted_zoom(
			camera_mode,camera_perspective_distance,step)
	else:
		camera_ortho_zoom = WorldCameraModes.adjusted_zoom(
			camera_mode,camera_ortho_zoom,step)
		if current_space == "outdoor":
			outdoor_camera_zoom = camera_ortho_zoom
	_apply_camera_mode()


func _toggle_camera_mode() -> void:
	if camera == null or life == null or not life.is_alive():
		return
	if (dialogue != null and dialogue.visible) or \
			(week_reckoning_panel != null and week_reckoning_panel.visible) or \
			(trade_panel != null and trade_panel.visible) or \
			(stall_panel != null and stall_panel.visible) or \
			(supplier_panel != null and supplier_panel.visible):
		return
	camera_mode = WorldCameraModes.ORTHOGRAPHIC if \
		camera_mode == WorldCameraModes.PERSPECTIVE else WorldCameraModes.PERSPECTIVE
	_apply_camera_mode()
	_update_camera_caption()
	_update_close_follow_caption()
	_save_exploration()
	if outcome_line != null:
		outcome_line.text = "Camera: %s. Original movement, paid travel, collision and time are unchanged." % (
			"Perspective" if camera_mode == WorldCameraModes.PERSPECTIVE else "Isometric")


func _update_camera_caption() -> void:
	if camera_mode_button != null:
		camera_mode_button.text = "Camera: %s [F8]" % (
			"Perspective" if camera_mode == WorldCameraModes.PERSPECTIVE else "Isometric")


func stage41_camera_diagnostics() -> Dictionary:
	var result: Dictionary = WorldCameraModes.diagnostics(camera,camera_mode,
		camera_ortho_zoom,camera_perspective_distance)
	result["district"] = hub_id
	result["space"] = current_space
	result["saved_mode"] = str(life.s.get("exploration_hubs",{}).get(
		hub_id,{}).get("camera_mode","")) if life != null else ""
	result["read_only_diagnostics"] = true
	return result


func _create_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "FreeRoamHUD"
	add_child(layer)
	var canvas := Control.new()
	canvas.name = "Interface"
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(canvas)
	# Real screenshot QA showed pale buildings behind white status text.
	# A readable dark glass header is UI, not an imported image.
	var header_back := ColorRect.new()
	header_back.name = "LegibleStatusBackdrop"
	header_back.color = Color(0.055,0.12,0.115,0.92)
	header_back.anchor_right = 1.0
	header_back.offset_top = 0
	header_back.offset_bottom = 108.0
	header_back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(header_back)
	var title := Label.new()
	title.position = Vector2(24, 12)
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color("#fff0d4"))
	title.text = "THE PRICE OF TOMORROW  /  OLD MARKET"
	space_title = title
	canvas.add_child(title)
	_refresh_space_title()
	var detail := Label.new()
	detail.name = "WorldMovementHint"
	detail.position = Vector2(26, 43)
	detail.add_theme_font_size_override("font_size", 14)
	detail.add_theme_color_override("font_color", Color.WHITE)
	detail.text = "WASD / stick: move  •  Click ground: walk  •  Q/R: orbit  •  E / A: interact"
	canvas.add_child(detail)
	resource_line = Label.new()
	resource_line.position = Vector2(26, 73)
	resource_line.add_theme_font_size_override("font_size", 15)
	resource_line.add_theme_color_override("font_color", Color("#fff0d4"))
	canvas.add_child(resource_line)
	_refresh_resource_line()
	thread_button = Button.new()
	thread_button.name = "LifeThreadShortcut"
	thread_button.text = "Life threads  [F2]"
	thread_button.offset_left = 18.0
	thread_button.offset_right = 286.0
	thread_button.offset_top = 115.0
	thread_button.offset_bottom = 155.0
	thread_button.pressed.connect(_toggle_life_threads)
	canvas.add_child(thread_button)
	thread_panel = LifeThreadsPanel.new()
	thread_panel.construct()
	thread_panel.selected.connect(_choose_life_thread)
	thread_panel.dismissed.connect(_toggle_life_threads)
	canvas.add_child(thread_panel)
	_update_life_thread_hud()
	city_echo_button = Button.new()
	city_echo_button.name = "CityEchoShortcut"
	city_echo_button.text = "City echoes  [F4]"
	city_echo_button.offset_left = 299.0
	city_echo_button.offset_right = 525.0
	city_echo_button.offset_top = 115.0
	city_echo_button.offset_bottom = 155.0
	city_echo_button.pressed.connect(_toggle_city_echoes)
	canvas.add_child(city_echo_button)
	city_echo_panel = CityEchoPanel.new()
	city_echo_panel.construct()
	city_echo_panel.dismissed.connect(_toggle_city_echoes)
	canvas.add_child(city_echo_panel)
	city_echo_panel.update_entries(social_aftermath)
	var exit_button := Button.new()
	exit_button.name = "WorldExitShortcut"
	exit_button.text = "Back to life dashboard  [Esc / B]"
	exit_button.anchor_left = 1.0
	exit_button.anchor_right = 1.0
	exit_button.offset_left = -312
	exit_button.offset_right = -21
	exit_button.offset_top = 10
	exit_button.offset_bottom = 54
	exit_button.pressed.connect(_leave_world)
	canvas.add_child(exit_button)
	week_button = Button.new()
	week_button.name = "WeekDecisionButton"
	week_button.text = "Advance week · Costs & NPCs"
	week_button.anchor_left = 1.0
	week_button.anchor_right = 1.0
	week_button.offset_left = -380
	week_button.offset_right = -21
	week_button.offset_top = 63
	week_button.offset_bottom = 103
	week_button.pressed.connect(_request_week_advance)
	canvas.add_child(week_button)
	shift_button = Button.new()
	shift_button.anchor_left = 1.0
	shift_button.anchor_right = 1.0
	shift_button.offset_left = -280
	shift_button.offset_right = -21
	shift_button.offset_top = 114
	shift_button.offset_bottom = 154
	shift_button.pressed.connect(_change_market_shift)
	canvas.add_child(shift_button)
	_update_shift_caption()
	settings_toggle = Button.new()
	settings_toggle.anchor_left = 1.0
	settings_toggle.anchor_right = 1.0
	settings_toggle.offset_left = -280
	settings_toggle.offset_right = -21
	settings_toggle.offset_top = 161
	settings_toggle.offset_bottom = 201
	settings_toggle.pressed.connect(_toggle_options_panel)
	canvas.add_child(settings_toggle)
	sound_button = Button.new()
	sound_button.anchor_left = 1.0
	sound_button.anchor_right = 1.0
	sound_button.offset_left = -270
	sound_button.offset_right = -21
	sound_button.offset_top = 208
	sound_button.offset_bottom = 246
	sound_button.pressed.connect(_toggle_original_sound)
	canvas.add_child(sound_button)
	_update_sound_caption()
	graphics_button = Button.new()
	graphics_button.anchor_left = 1.0
	graphics_button.anchor_right = 1.0
	graphics_button.offset_left = -280
	graphics_button.offset_right = -21
	graphics_button.offset_top = 253
	graphics_button.offset_bottom = 291
	graphics_button.pressed.connect(_cycle_graphics_profile)
	canvas.add_child(graphics_button)
	_update_graphics_caption()
	metrics_button = Button.new()
	metrics_button.anchor_left = 1.0
	metrics_button.anchor_right = 1.0
	metrics_button.offset_left = -280
	metrics_button.offset_right = -21
	metrics_button.offset_top = 298
	metrics_button.offset_bottom = 336
	metrics_button.pressed.connect(_toggle_device_capture)
	canvas.add_child(metrics_button)
	_update_metrics_caption()
	motion_button = Button.new()
	motion_button.anchor_left = 1.0
	motion_button.anchor_right = 1.0
	motion_button.offset_left = -280
	motion_button.offset_right = -21
	motion_button.offset_top = 343
	motion_button.offset_bottom = 381
	motion_button.pressed.connect(_toggle_reduced_motion)
	canvas.add_child(motion_button)
	_update_motion_caption()
	wardrobe_button = Button.new()
	wardrobe_button.anchor_left = 1.0
	wardrobe_button.anchor_right = 1.0
	wardrobe_button.offset_left = -280
	wardrobe_button.offset_right = -21
	wardrobe_button.offset_top = 388
	wardrobe_button.offset_bottom = 426
	wardrobe_button.pressed.connect(_cycle_avatar_style)
	canvas.add_child(wardrobe_button)
	_update_wardrobe_caption()
	playtest_button = Button.new()
	playtest_button.name = "PlaytestRecordControl"
	playtest_button.anchor_left = 1.0
	playtest_button.anchor_right = 1.0
	playtest_button.offset_left = -280
	playtest_button.offset_right = -21
	playtest_button.offset_top = 433
	playtest_button.offset_bottom = 471
	playtest_button.pressed.connect(_toggle_playtest_recording)
	canvas.add_child(playtest_button)
	_update_playtest_caption()
	camera_mode_button = Button.new()
	camera_mode_button.name = "NativeProjectionToggle"
	camera_mode_button.anchor_left = 1.0
	camera_mode_button.anchor_right = 1.0
	camera_mode_button.offset_left = -280
	camera_mode_button.offset_right = -21
	camera_mode_button.offset_top = 478
	camera_mode_button.offset_bottom = 516
	camera_mode_button.pressed.connect(_toggle_camera_mode)
	canvas.add_child(camera_mode_button)
	_update_camera_caption()
	close_follow_button = Button.new()
	close_follow_button.name = "CloseCharacterCameraToggle"
	close_follow_button.anchor_left = 1.0
	close_follow_button.anchor_right = 1.0
	close_follow_button.offset_left = -280
	close_follow_button.offset_right = -21
	close_follow_button.offset_top = 519
	close_follow_button.offset_bottom = 557
	close_follow_button.pressed.connect(_toggle_close_follow)
	canvas.add_child(close_follow_button)
	_update_close_follow_caption()
	metrics_line = Label.new()
	metrics_line.name = "DiagnosticStatus"
	metrics_line.anchor_left = 1.0
	metrics_line.anchor_right = 1.0
	metrics_line.offset_left = -305
	metrics_line.offset_right = -21
	metrics_line.offset_top = 562
	metrics_line.offset_bottom = 598
	metrics_line.add_theme_color_override("font_color",Color("#fff1d6"))
	metrics_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	metrics_line.add_theme_font_size_override("font_size",13)
	canvas.add_child(metrics_line)
	_update_options_visibility()
	_create_route_directory(canvas)
	var panel := PanelContainer.new()
	panel.name = "WorldInteractionHint"
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.08,0.14,0.13,0.93)
	panel_style.border_color = Color("#d7bc83")
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(12)
	panel_style.content_margin_left = 15.0
	panel_style.content_margin_right = 15.0
	panel_style.content_margin_top = 11.0
	panel_style.content_margin_bottom = 11.0
	panel.add_theme_stylebox_override("panel",panel_style)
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
	outcome_line = Label.new()
	outcome_line.anchor_top = 1.0
	outcome_line.anchor_bottom = 1.0
	outcome_line.anchor_left = 0.09
	outcome_line.anchor_right = 0.91
	outcome_line.offset_top = -146
	outcome_line.offset_bottom = -112
	outcome_line.add_theme_color_override("font_color", Color("#fff0d4"))
	outcome_line.add_theme_font_size_override("font_size", 17)
	outcome_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	outcome_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	canvas.add_child(outcome_line)
	_create_actor_dialogue(canvas)
	week_reckoning_panel = WeekReckoningPanel.new()
	canvas.add_child(week_reckoning_panel)
	week_reckoning_panel.construct()
	week_reckoning_panel.confirmed.connect(_confirm_week_advance)
	stall_panel = StallLedgerPanel.new()
	canvas.add_child(stall_panel)
	stall_panel.construct()
	stall_panel.set_meta("canonical_life",life)
	stall_panel.committed.connect(_confirm_stall_action)
	trade_panel = TradeDecisionPanel.new()
	canvas.add_child(trade_panel)
	trade_panel.construct()
	trade_panel.confirmed.connect(_confirm_trade_action)
	supplier_panel = SupplierDeskPanel.new()
	canvas.add_child(supplier_panel)
	supplier_panel.construct()
	supplier_panel.confirmed.connect(_confirm_supplier_order)

func _physics_process(delta: float) -> void:
	if explorer == null:
		return
	if stall_panel != null and stall_panel.visible:
		pending_walk_screen = Vector2(-1,-1)
		if Input.is_action_just_pressed("tpt_exit"):
			stall_panel.dismiss()
		return
	if supplier_panel != null and supplier_panel.visible:
		pending_walk_screen = Vector2(-1,-1)
		if Input.is_action_just_pressed("tpt_exit"):
			supplier_panel.dismiss()
		return
	if trade_panel != null and trade_panel.visible:
		pending_walk_screen = Vector2(-1,-1)
		if Input.is_action_just_pressed("tpt_exit"):
			trade_panel.dismiss()
		return
	if week_reckoning_panel != null and week_reckoning_panel.visible:
		pending_walk_screen = Vector2(-1,-1)
		if Input.is_action_just_pressed("tpt_exit"):
			week_reckoning_panel.dismiss()
		return
	if dialogue != null and dialogue.visible:
		pending_walk_screen = Vector2(-1,-1)
		if Input.is_action_just_pressed("tpt_exit"):
			_close_actor_dialogue()
		return
	if pending_walk_screen.x >= 0.0:
		var queued_screen: Vector2 = pending_walk_screen
		pending_walk_screen = Vector2(-1,-1)
		_request_click_walking(queued_screen)
	var axes := Input.get_vector("tpt_left", "tpt_right", "tpt_forward", "tpt_back")
	if axes.length_squared() > 0.02 and citizen_approach != null and \
			citizen_approach.current_id != "":
		citizen_approach.clear("manual_override")
	var travel_direction := Vector3(axes.x, 0, axes.y).rotated(Vector3.UP, camera_pivot.rotation.y)
	if player_walk != null and current_space == "outdoor":
		if axes.length_squared() > 0.02:
			if player_walk.active or player_walk.pending:
				player_walk.stop("manual_override")
		elif player_walk.active:
			travel_direction = player_walk.heading(explorer.position)
	if travel_direction.length_squared() > 1.0:
		travel_direction = travel_direction.normalized()
	var speed: float = RUN_SPEED if Input.is_action_pressed("tpt_run") else WALK_SPEED
	explorer.velocity.x = travel_direction.x * speed
	explorer.velocity.z = travel_direction.z * speed
	if explorer.is_on_floor():
		explorer.velocity.y = -0.2
	else:
		explorer.velocity.y -= GRAVITY * delta
	var before_physical_move: Vector3 = explorer.position
	explorer.move_and_slide()
	# Animate true actual ground displacement, not keys held against a
	# solid wall. The real CC0 rig already owns its authored walk/run clips.
	var horizontal_step: float = Vector2(explorer.position.x,
		explorer.position.z).distance_to(Vector2(
		before_physical_move.x,before_physical_move.z))
	actual_foot_motion = horizontal_step > maxf(0.001,0.12*delta) and \
		explorer.is_on_floor()
	if player_walk != null and player_walk.active:
		player_walk.report_movement(before_physical_move,explorer.position,delta)
	if citizen_approach != null:
		citizen_approach.update_approach(delta)
	var walking: bool = actual_foot_motion
	footstep_cooldown = maxf(0.0,footstep_cooldown - delta)
	if walking and footstep_cooldown <= 0.0:
		if soundtrack != null:
			soundtrack.cue("footstep")
		footstep_cooldown = 0.31 if speed > WALK_SPEED else 0.45
	if not walking:
		footstep_cooldown = 0.0
	if travel_direction.length_squared() > 0.02:
		var facing := atan2(-travel_direction.x, -travel_direction.z)
		explorer.rotation.y = lerp_angle(explorer.rotation.y, facing, minf(1.0, 10.0 * delta))
	proximity_elapsed += delta
	if proximity_elapsed >= 0.085:
		proximity_elapsed = 0.0
		_update_proximity()
	if Input.is_action_just_pressed("tpt_interact"):
		_update_proximity()
		_activate_closest()
	if Input.is_action_just_pressed("tpt_exit"):
		_leave_world()
	camera_pivot.rotation.y += Input.get_axis("tpt_orbit_left", "tpt_orbit_right") * delta * 1.6

func _process(delta: float) -> void:
	if playtest != null and playtest.active:
		playtest.tick(delta,Performance.get_monitor(Performance.TIME_FPS))
	if metrics != null:
		metrics_elapsed += delta
		if metrics_elapsed >= 0.25:
			metrics_elapsed = 0.0
			if metrics.active:
				metrics.sample_once()
			if metrics_line != null:
				var fps_value: int = roundi(Performance.get_monitor(Performance.TIME_FPS))
				metrics_line.text = "FPS %d · %s%s" % [
					fps_value,graphics_profile," · RECORDING" if metrics.active else ""]
	if explorer != null:
		stride_clock += delta
		var moving: bool = actual_foot_motion and \
			(dialogue == null or not dialogue.visible) and \
			(week_reckoning_panel == null or not week_reckoning_panel.visible) and \
			(trade_panel == null or not trade_panel.visible) and \
			(stall_panel == null or not stall_panel.visible) and \
			(supplier_panel == null or not supplier_panel.visible)
		FigureMotion.animate(explorer,stride_clock,moving and not reduced_motion,
			1.4 if Input.is_action_pressed("tpt_run") else 1.0)
	if market_people != null and explorer != null and life != null and life.is_alive() and 			(dialogue == null or not dialogue.visible) and \
			(week_reckoning_panel == null or not week_reckoning_panel.visible) and \
			(trade_panel == null or not trade_panel.visible) and \
			(stall_panel == null or not stall_panel.visible):
		market_people.advance(delta)
		if market_footfall != null:
			market_footfall.advance(delta)
	if dialogue_framing_active:
		if not _conversation_subject_still_here():
			_close_actor_dialogue()
		else:
			conversation_performance.advance(delta,reduced_motion)
	if explorer != null and camera_pivot != null:
		var desired: Vector3 = explorer.position + Vector3(0,0.45,0)
		if dialogue_framing_active and dialogue != null and dialogue.visible and \
				camera_mode == WorldCameraModes.PERSPECTIVE:
			desired = conversation_camera.framed_local_target(explorer,camera_pivot)
		camera_pivot.position = desired if reduced_motion else camera_pivot.position.lerp(
			desired,minf(1.0,delta*7.0))
		if camera_mode == WorldCameraModes.PERSPECTIVE and \
				(close_follow_enabled or dialogue_framing_active):
			clearance_elapsed += delta
			if clearance_elapsed >= 0.055:
				clearance_elapsed = 0.0
				if dialogue_framing_active:
					_refresh_conversation_eye()
				else:
					_refresh_camera_clearance()
		visibility_elapsed += delta
		if visibility_elapsed >= 0.12:
			visibility_elapsed = 0.0
			if visibility_controller != null:
				visibility_controller.update_camera(camera,explorer)

func _unhandled_input(event: InputEvent) -> void:
	if supplier_panel != null and supplier_panel.visible:
		return
	if trade_panel != null and trade_panel.visible:
		return
	if stall_panel != null and stall_panel.visible:
		return
	if week_reckoning_panel != null and week_reckoning_panel.visible:
		return
	_unhandled_key_accessibility(event)
	if camera == null:
		return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT and \
				(dialogue == null or not dialogue.visible):
			# Physics space is queried on the next physics tick, never from input.
			pending_walk_screen = event.position
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_adjust_camera_zoom(-1.0)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_adjust_camera_zoom(1.0)
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		camera_pivot.rotation.y -= event.relative.x * 0.008

func _request_click_walking(screen_point: Vector2) -> bool:
	# Do not use a projected ground plane: players must click a real
	# collision-enabled floor rather than hidden space behind a solid wall.
	if camera == null or explorer == null or player_walk == null or \
			current_space != "outdoor" or life == null or not life.is_alive() or \
			(dialogue != null and dialogue.visible) or \
			(week_reckoning_panel != null and week_reckoning_panel.visible):
		return false
	# Actor hit-testing uses the actual visible body segment and a real
	# occlusion ray before the ordinary Stage 20 ground-walking click.
	if citizen_approach != null:
		var selected: Dictionary = citizen_approach.screen_pick(
			screen_point,get_world_3d().direct_space_state)
		if not selected.is_empty():
			return _request_actor_approach(selected)
	var origin: Vector3 = camera.project_ray_origin(screen_point)
	var ray_direction: Vector3 = camera.project_ray_normal(screen_point)
	var ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		origin,origin+ray_direction*150.0)
	var collision: Dictionary = get_world_3d().direct_space_state.intersect_ray(ray)
	if collision.is_empty() or str((collision.get("collider") as Node).name) != "Ground Collision":
		return false
	var surface_normal: Vector3 = collision.get("normal",Vector3.ZERO)
	if surface_normal.y < 0.85:
		return false
	var spot: Vector3 = collision.get("position",Vector3.ZERO)
	return _request_world_walk(spot)


func _request_actor_approach(actor: Dictionary) -> bool:
	if current_space != "outdoor" or citizen_approach == null or life == null or \
			not life.is_alive() or (dialogue != null and dialogue.visible) or \
			(week_reckoning_panel != null and week_reckoning_panel.visible):
		return false
	var accepted: bool = citizen_approach.begin(actor)
	if outcome_line != null:
		outcome_line.text = ("Approaching %s in the world. Press E / A when nearby; no conversation starts automatically." % [
			str(actor.get("name","citizen"))]) if accepted else \
			"No safe public path to this contact right now. Move closer and try again."
	_update_proximity()
	return accepted


func stage21_diagnostics() -> Dictionary:
	return citizen_approach.diagnostics() if citizen_approach != null else {}


func _request_world_walk(location: Vector3) -> bool:
	# Canonical internal entry used by both real mouse ray and native tests.
	if player_walk == null or explorer == null or life == null or not life.is_alive() or \
			current_space != "outdoor" or \
			(dialogue != null and dialogue.visible) or \
			(week_reckoning_panel != null and week_reckoning_panel.visible):
		return false
	if citizen_approach != null and citizen_approach.current_id != "":
		citizen_approach.clear("ground_destination")
	var accepted: bool = player_walk.request(explorer.position,location)
	if accepted and outcome_line != null:
		outcome_line.text = "Walking to marked location. WASD / stick cancels the route; E interacts only when nearby."
	return accepted


func stage20_diagnostics() -> Dictionary:
	return player_walk.diagnostics() if player_walk != null else {}


func _update_proximity() -> void:
	var previous_label: String = str(closest.get("label", ""))
	closest = {}
	var nearest := 2.6
	var candidates: Array[Dictionary] = hotspots.duplicate()
	if market_people != null:
		candidates.append_array(market_people.visible_contacts(current_space))
	for marker in candidates:
		if str(marker.get("space", "outdoor")) != current_space:
			continue
		var p: Vector3 = marker["position"]
		var dist := Vector2(explorer.position.x, explorer.position.z).distance_to(Vector2(p.x, p.z))
		if dist < nearest:
			nearest = dist
			closest = marker
	# A deliberate click on a citizen always keeps the SAME specific
	# person selected for E/A, even beside another nearer staff member.
	if citizen_approach != null:
		var chosen: Dictionary = citizen_approach.usable_contact()
		if not chosen.is_empty():
			closest = chosen
	_update_wayfinding_labels()
	if market_people != null and explorer != null:
		market_people.update_nameplates(explorer.global_position,current_space,
			dialogue != null and dialogue.visible)
	_update_route_directory()
	if prompt != null and interact_button != null:
		interact_button.disabled = closest.is_empty()
		if closest.is_empty():
			if previous_label != "":
				prompt.text = "Explore the neighborhood. Approach a colored marker to interact."
		else:
			prompt.text = str(closest["label"]) + "   •   E / A to interact"

func _activate_closest() -> void:
	# Reconfirm current live actor position. No NPC is auto-contacted from
	# a previously clicked screen coordinate or stale staff shift.
	if citizen_approach != null and citizen_approach.current_id != "":
		var focused: Dictionary = citizen_approach.usable_contact()
		if not focused.is_empty():
			closest = focused
	if closest.is_empty():
		return
	var kind: String = str(closest.get("kind", "activity"))
	if kind == "actor":
		if soundtrack != null:
			soundtrack.cue("confirm")
		_open_actor_dialogue(closest)
	elif kind == "stall_desk" and hub_id == "market":
		_open_stall_desk()
	elif kind == "story_board":
		_open_world_story_board()
	elif kind == "housing_desk":
		_open_housing_desk()
	elif kind == "harbor_archive":
		_open_harbor_archive()
	elif kind == "press_desk":
		_open_press_desk()
	elif kind == "stock_inspect" and market_stock_display != null:
		market_stock_display.sync_state(life)
		if outcome_line != null:
			outcome_line.text = market_stock_display.inspect_text()
	elif kind == "district_travel":
		var result: String = travel_to_3d_district(str(closest.get("destination","")))
		if outcome_line != null:
			outcome_line.text = result
		_refresh_resource_line()
	elif kind == "enter":
		enter_room(str(closest["destination"]))
	elif kind == "exit":
		leave_room()
	else:
		_go_to_panel(str(closest.get("tab", "city")))

func enter_room(room_id: String) -> bool:
	if current_space != "outdoor" or kit == null or not kit.has_room(room_id):
		return false
	if stall_panel != null and stall_panel.visible:
		stall_panel.dismiss()
	_close_actor_dialogue()
	if citizen_approach != null:
		citizen_approach.clear("enter_room")
	if player_walk != null:
		player_walk.stop("enter_room")
	outside_position = explorer.position
	if camera != null and current_space == "outdoor" and \
			camera_mode == WorldCameraModes.ORTHOGRAPHIC:
		outdoor_camera_zoom = camera_ortho_zoom
	current_space = room_id
	if visibility_controller != null:
		visibility_controller.clear()
	explorer.position = kit.room_spawn(room_id)
	if camera != null:
		camera_ortho_zoom = 13.5
		_apply_camera_mode()
	explorer.velocity = Vector3.ZERO
	_sync_camera()
	_save_exploration()
	_refresh_space_title()
	_update_proximity()
	return true

func leave_room() -> bool:
	if current_space == "outdoor":
		return false
	if stall_panel != null and stall_panel.visible:
		stall_panel.dismiss()
	_close_actor_dialogue()
	if citizen_approach != null:
		citizen_approach.clear("leave_room")
	if player_walk != null:
		player_walk.stop("leave_room")
	current_space = "outdoor"
	if visibility_controller != null:
		visibility_controller.clear()
	explorer.position = outside_position
	if camera != null:
		camera_ortho_zoom = outdoor_camera_zoom
		_apply_camera_mode()
	explorer.velocity = Vector3.ZERO
	_sync_camera()
	_save_exploration()
	_refresh_space_title()
	_update_proximity()
	return true

func _sync_camera() -> void:
	if camera_pivot != null:
		camera_pivot.position = explorer.position + Vector3(0, 0.45, 0)
	# Match nameplate visibility to an actual newly positioned avatar even
	# before the slower proximity loop; restores Stage41 close-up behavior.
	if explorer != null and market_people != null:
		market_people.update_nameplates(explorer.global_position,current_space,
			dialogue != null and dialogue.visible)

func _refresh_space_title() -> void:
	if space_title == null:
		return
	if current_space == "outdoor":
		space_title.text = "THE PRICE OF TOMORROW  /  " + district_label(hub_id).to_upper()
	else:
		space_title.text = "THE PRICE OF TOMORROW  /  " + kit.room_name(current_space).to_upper()

func _save_exploration(requested_tab: String = "") -> void:
	if life == null or explorer == null or camera == null:
		return
	var location: Vector3 = explorer.position
	var view: Dictionary = {
		"district": hub_id,
		"space": current_space,
		"position": [location.x, location.y, location.z],
		"outside_position": [outside_position.x, outside_position.y, outside_position.z],
		"yaw": camera_pivot.rotation.y,
		"zoom": camera_ortho_zoom,
		"exterior_zoom": outdoor_camera_zoom,
		"camera_mode": camera_mode,
		"perspective_distance": camera_perspective_distance,
		"close_follow": close_follow_enabled,
		"shift": market_people.shift_index if market_people != null else 0
	}
	if requested_tab != "":
		view["requested_tab"] = requested_tab
	# Store each neighborhood's last doorway/room/camera separately. This
	# migrates legacy market-only exploration without a destructive reset.
	var all_hubs: Dictionary = life.s.get("exploration_hubs",{})
	var saved: Dictionary = view.duplicate(true)
	saved.erase("requested_tab")
	all_hubs[hub_id] = saved
	life.s["exploration_hubs"] = all_hubs
	life.s["exploration"] = view
	life.save_game()

func _go_to_panel(tab: String) -> void:
	# Portals and activity hotspots feed the same original economic/political life.
	_leave_world(tab)

func _leave_world(return_tab: String = "city") -> void:
	if life == null or explorer == null:
		return
	if stall_panel != null and stall_panel.visible:
		stall_panel.dismiss()
	if citizen_approach != null:
		citizen_approach.clear("leaving_hub")
	if player_walk != null:
		player_walk.stop("leaving_hub")
	if metrics != null and metrics.active:
		metrics.finish_and_save()
	if playtest != null and playtest.active:
		playtest._save_open()
	if visibility_controller != null:
		visibility_controller.clear()
	_close_actor_dialogue()
	_save_exploration(return_tab)
	get_tree().change_scene_to_file(MAIN_SCENE)

func hotspot_count() -> int:
	return hotspots.size()

func interior_count() -> int:
	if kit == null:
		return 0
	return kit.interiors.size()


func _create_actor_dialogue(canvas: Control) -> void:
	dialogue = PanelContainer.new()
	var dialog_style := StyleBoxFlat.new()
	dialog_style.bg_color = Color(0.07,0.13,0.12,0.97)
	dialog_style.border_color = Color("#dabf87")
	dialog_style.set_border_width_all(2)
	dialog_style.set_corner_radius_all(12)
	dialog_style.set_content_margin_all(22.0)
	dialogue.add_theme_stylebox_override("panel",dialog_style)
	dialogue.name = "WorldConversation"
	dialogue.anchor_left = 0.22
	dialogue.anchor_right = 0.78
	dialogue.anchor_top = 0.17
	dialogue.anchor_bottom = 0.78
	dialogue.offset_left = 0
	dialogue.offset_right = 0
	dialogue.offset_top = 0
	dialogue.offset_bottom = 0
	dialogue.visible = false
	canvas.add_child(dialogue)
	# This fires synchronously for ALL actor, evidence and newsroom dialogues.
	# Do not wait for an 85ms walking/proximity tick to conceal transport UI.
	dialogue.visibility_changed.connect(_sync_conversation_ui)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dialogue.add_child(scroll)
	dialogue_body = VBoxContainer.new()
	dialogue_body.custom_minimum_size = Vector2(470,0)
	dialogue_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dialogue_body.add_theme_constant_override("separation", 9)
	scroll.add_child(dialogue_body)
	# Real viewport resize updates both the regular story layout and the
	# actual nearby-citizen camera panel, without changing a saved life.
	get_viewport().size_changed.connect(_apply_dialogue_layout)
	_apply_dialogue_layout()


func _apply_dialogue_layout() -> void:
	_layout_dialogue_for_viewport(get_viewport().get_visible_rect().size)


func _layout_dialogue_for_viewport(screen: Vector2) -> void:
	if dialogue == null or dialogue_body == null:
		return
	# On wide desktop displays retain the Stage41 verified real-actor/
	# right-side choice composition exactly. As space contracts, favour
	# complete readable decisions over a tiny panel or missing consequences.
	# These branches change presentation ONLY; the 3D citizen, camera,
	# actual actor/choice and canonical life continue to exist.
	var wide: bool = screen.x >= 1180.0 and screen.y >= 680.0
	var medium: bool = screen.x >= 1000.0 and screen.y >= 650.0
	if dialogue_framing_active and wide:
		dialogue.anchor_left = 0.52
		dialogue.anchor_right = 0.98
		dialogue.anchor_top = 0.15
		dialogue.anchor_bottom = 0.85
		dialogue_body.custom_minimum_size = Vector2.ZERO
	elif dialogue_framing_active and medium:
		dialogue.anchor_left = 0.46
		dialogue.anchor_right = 0.98
		dialogue.anchor_top = 0.17
		dialogue.anchor_bottom = 0.91
		dialogue_body.custom_minimum_size = Vector2.ZERO
	elif wide:
		dialogue.anchor_left = 0.22
		dialogue.anchor_right = 0.78
		dialogue.anchor_top = 0.17
		dialogue.anchor_bottom = 0.78
		dialogue_body.custom_minimum_size = Vector2(470,0)
	elif medium:
		dialogue.anchor_left = 0.16
		dialogue.anchor_right = 0.84
		dialogue.anchor_top = 0.17
		dialogue.anchor_bottom = 0.90
		dialogue_body.custom_minimum_size = Vector2.ZERO
	else:
		# Narrow viewports still display the actual world behind the dialog;
		# reserve the top cash/time strip and a visible outer screen margin.
		dialogue.anchor_left = 0.06
		dialogue.anchor_right = 0.94
		dialogue.anchor_top = 0.0
		dialogue.anchor_bottom = 1.0
		dialogue_body.custom_minimum_size = Vector2.ZERO
	# Reset stale offsets after a mode/viewport change before applying
	# narrow-screen safe areas. The ScrollContainer remains vertical.
	dialogue.offset_left = 0.0
	dialogue.offset_right = 0.0
	dialogue.offset_top = 0.0
	dialogue.offset_bottom = 0.0
	if not wide and not medium:
		dialogue.offset_top = maxf(104.0,minf(132.0,screen.y*0.19))
		dialogue.offset_bottom = -20.0


func stage42_responsive_dialogue_diagnostics() -> Dictionary:
	return {"focused":dialogue_framing_active,
		"anchors":Vector4(dialogue.anchor_left,dialogue.anchor_top,
			dialogue.anchor_right,dialogue.anchor_bottom),
		"top_margin":dialogue.offset_top,
		"bottom_margin":dialogue.offset_bottom,
		"body_min_width":dialogue_body.custom_minimum_size.x,
		"viewport":get_viewport().get_visible_rect().size,
		"read_only":true}


func _conversation_chrome_nodes() -> Array[Control]:
	var nodes: Array[Control] = []
	for ui in [thread_button,city_echo_button,week_button,shift_button,
			settings_toggle,sound_button,graphics_button,metrics_button,
			motion_button,wardrobe_button,playtest_button,camera_mode_button,
			close_follow_button,metrics_line,outcome_line]:
		if ui is Control and is_instance_valid(ui):
			nodes.append(ui)
	for name in ["WorldMovementHint","WorldExitShortcut","WorldInteractionHint"]:
		var ui: Control = get_node_or_null("FreeRoamHUD/Interface/"+name) as Control
		if ui != null:
			nodes.append(ui)
	return nodes


func _sync_conversation_ui() -> void:
	if dialogue == null:
		return
	if dialogue.visible:
		if conversation_ui_snapshot.is_empty():
			for ui in _conversation_chrome_nodes():
				conversation_ui_snapshot.append({"node":ui,"was_visible":ui.visible})
				ui.visible = false
	else:
		for entry in conversation_ui_snapshot:
			var ui: Variant = entry.get("node")
			if ui is Control and is_instance_valid(ui):
				ui.visible = bool(entry.get("was_visible",false))
		conversation_ui_snapshot.clear()
	# A transit overlay is not part of a face-to-face conversation.
	# Enforce suppression/restoration in the same frame, even if movement
	# is paused by the modal. No routes or money/time state are changed.
	_update_route_directory()
	# Remove world-space labels immediately, before movement resumes.
	if market_people != null and explorer != null:
		market_people.update_nameplates(explorer.global_position,current_space,
			dialogue.visible)


func stage42_conversation_ui_diagnostics() -> Dictionary:
	var panel: Control = get_node_or_null(
		"FreeRoamHUD/Interface/WorldInteractionHint") as Control
	return {"dialogue_open":dialogue != null and dialogue.visible,
		"hidden_chrome":conversation_ui_snapshot.size(),
		"transit_overlay_visible":route_directory_panel != null and route_directory_panel.visible,
		"interaction_hint_visible":panel != null and panel.visible,
		"real_hub":hub_id,"read_only":true}


func _dialogue_label(body: String, heading: bool = false) -> void:
	var label := Label.new()
	label.text = body
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 22 if heading else 15)
	label.add_theme_color_override("font_color", Color("#f2e4c6"))
	dialogue_body.add_child(label)

func _style_dialogue_choice(button: Button) -> void:
	# Long NPC forecasts and contractual restrictions must be readable inside
	# the narrow perspective panel, not force horizontal overflow or silently
	# truncate consequences. These are cosmetic changes to real choices.
	button.clip_text = true
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size = Vector2(0, 64)
	button.add_theme_font_size_override("font_size", 15)
	button.add_theme_color_override("font_color", Color("#f5ead7"))
	button.add_theme_color_override("font_disabled_color", Color("#b9b6ac"))
	for state in ["normal","hover","pressed","disabled","focus"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#263d37") if state == "normal" else (
			Color("#35564a") if state == "hover" else (
			Color("#182c28") if state == "pressed" else (
			Color("#293431") if state == "disabled" else Color.TRANSPARENT)))
		style.border_color = Color("#d8bd87") if state == "focus" else (
			Color("#957f5e") if state != "disabled" else Color("#626862"))
		style.set_border_width_all(2 if state == "focus" else 1)
		style.set_corner_radius_all(8)
		style.content_margin_left = 12.0
		style.content_margin_right = 12.0
		style.content_margin_top = 10.0
		style.content_margin_bottom = 10.0
		button.add_theme_stylebox_override(state,style)


func _dialogue_button(body: String, action: String, disabled: bool = false) -> void:
	var button := Button.new()
	button.text = body
	_style_dialogue_choice(button)
	button.disabled = disabled
	if action == "supplier_desk":
		button.pressed.connect(_open_supplier_desk)
	elif TradeCounterQuote.ACTIONS.has(action):
		button.pressed.connect(_request_trade_action.bind(action))
	else:
		button.pressed.connect(_choose_actor_action.bind(action))
	dialogue_body.add_child(button)

func _at_stall_desk() -> bool:
	if life == null or not life.is_alive() or hub_id != "market" or \
			current_space != "outdoor" or explorer == null:
		return false
	for point in hotspots:
		if str(point.get("kind","")) == "stall_desk":
			var where: Vector3 = point["position"]
			return Vector2(explorer.position.x,explorer.position.z).distance_to(
				Vector2(where.x,where.z)) < 2.60
	return false


func _open_stall_desk() -> void:
	if not _at_stall_desk() or stall_panel == null or \
			(supplier_panel != null and supplier_panel.visible) or \
			(trade_panel != null and trade_panel.visible) or \
			(week_reckoning_panel != null and week_reckoning_panel.visible):
		return
	_close_actor_dialogue()
	if citizen_approach != null:
		citizen_approach.clear("stall_desk")
	if player_walk != null:
		player_walk.stop("stall_desk")
	stall_panel.show_dashboard(life)


func _confirm_stall_action() -> void:
	if stall_panel == null or not stall_panel.visible or stall_panel.mode != "preview":
		return
	var proposal: Dictionary = stall_panel.pending.duplicate(true)
	var op: String = str(proposal.get("action",""))
	var is_workforce: bool = StallWorkforce.ACTIONS.has(op)
	var is_remedy: bool = MarketCustomerReceipts.REMEDY_ACTIONS.has(op)
	var fresh: Dictionary = MarketCustomerReceipts.quote(life,op) if is_remedy else (
		StallWorkforce.quote(life,op) if is_workforce else StallEconomy.quote(life,op))
	if not _at_stall_desk() or \
			str(fresh.get("signature","")) != str(proposal.get("signature","")) or \
			not bool(fresh.get("allowed",false)) or \
			(trade_panel != null and trade_panel.visible) or \
			(week_reckoning_panel != null and week_reckoning_panel.visible):
		stall_panel.dismiss()
		if outcome_line != null:
			outcome_line.text = "The lease, price or location changed; return to the physical stall desk for new terms."
		return
	# Exactly one real LifeState action, and exactly one financial receipt.
	stall_panel.dismiss()
	var outcome: String = MarketCustomerReceipts.execute(life,op) if is_remedy else (
		life.workforce_action(op) if is_workforce else life.stall_action(op))
	if stall_sign != null:
		stall_sign.sync_state(life)
	if market_stock_display != null:
		market_stock_display.sync_state(life)
	if market_bulletin != null:
		market_bulletin.sync_state(life)
	if market_cost_board != null:
		market_cost_board.sync_state(life)
	if customer_notice != null:
		customer_notice.sync_state(life)
	if hired_worker != null:
		hired_worker.sync_state(life)
	if outcome_line != null:
		outcome_line.text = outcome
	_refresh_resource_line()
	_update_life_thread_hud()
	stall_panel.show_receipt(life,proposal,outcome)


func stage25_diagnostics() -> Dictionary:
	return {"sign":stall_sign.diagnostics() if stall_sign != null else {},
		"stall":StallEconomy.record(life).duplicate(true) if life != null else {},
		"panel_visible":stall_panel != null and stall_panel.visible,
		"panel_mode":stall_panel.mode if stall_panel != null else ""}



func stage35_diagnostics() -> Dictionary:
	if life == null:
		return {"installed":false}
	return {"claims":MarketCustomerReceipts.snapshot(life),
		"customer_notice":customer_notice.diagnostics() if customer_notice != null else {},
		"service_desk":stall_panel != null,
		"read_only":true}


func stage34_diagnostics() -> Dictionary:
	if life == null:
		return {"installed":false}
	return {"real_sales":MarketCustomerReceipts.snapshot(life),
		"3d_notice":customer_notice.diagnostics() if customer_notice != null else {},
		"read_only":true}


func stage33_diagnostics() -> Dictionary:
	if life == null:
		return {"installed":false}
	var worker: Dictionary = StallWorkforce.snapshot(life)
	return {"installed":hired_worker != null and stall_panel != null,
		"actual_worker":worker,
		"physical_presence":hired_worker.diagnostics() if hired_worker != null else {},
		"counter_customer_bonus":StallWorkforce.customer_service_bonus(life),
		"stockcare_loss_multiplier":StallWorkforce.spoilage_multiplier(life),
		"finite_time_remaining":int(life.s.get("focus",0)),
		"read_only":true}


func stage32_diagnostics() -> Dictionary:
	if life == null:
		return {"installed":false}
	return {"worker":StallWorkforce.snapshot(life),
		"presence":hired_worker.diagnostics() if hired_worker != null else {},
		"physical_counter":stall_panel != null,
		"read_only":true}


func stage31_diagnostics() -> Dictionary:
	if life == null:
		return {"installed":false}
	var cost: Dictionary = MarketStockCost.snapshot(life)
	var stall: Dictionary = StallEconomy.record(life)
	return {"installed":market_cost_board != null,
		"board":market_cost_board.diagnostics() if market_cost_board != null else {},
		"stock_basis":cost,
		"audit":stall.get("last_stocktake",{}).duplicate(true),
		"audit_week":int(stall.get("last_stocktake_week",0)),
		"audit_count":int(stall.get("stocktakes",0)),
		"read_only":true}


func stage29_diagnostics() -> Dictionary:
	# Read-only native QA of the ACTUAL leased-stall sign and saved posted
	# price strategy. Never returns speculative sales or a profit forecast.
	if life == null:
		return {"installed":false}
	var stall: Dictionary = StallEconomy.record(life)
	return {"installed":stall_sign != null,
		"active":bool(stall.get("active",false)),
		"pricing":StallEconomy.pricing_mode(life),
		"receipt_factor":StallEconomy.price_factor(life),
		"demand_shift":StallEconomy.demand_shift(life),
		"last_pricing_week":int(stall.get("last_pricing_week",0)),
		"changes":int(stall.get("pricing_changes",0)),
		"sign":stall_sign.diagnostics() if stall_sign != null else {},
		"owned_basic":int(life.s["street"]["inventory"].get("basic",0)),
		"owned_quality":int(life.s["street"]["inventory"].get("quality",0)),
		"read_only":true}


func _request_trade_action(action: String) -> void:
	# Only the *current* physical vendor/cooperative clerk may quote.
	if not TradeCounterQuote.ACTIONS.has(action) or selected_actor.is_empty() or \
			life == null or trade_panel == null or not life.is_alive() or \
			(supplier_panel != null and supplier_panel.visible) or \
			(dialogue == null or not dialogue.visible) or \
			(week_reckoning_panel != null and week_reckoning_panel.visible):
		return
	if trade_panel.visible:
		return
	var eligible: bool = str(selected_actor.get("actor_kind","")) == "trade" and \
			((str(selected_actor.get("id","")) == "vendor" and \
			["buy_basic","sell"].has(action)) or \
			(str(selected_actor.get("id","")) == "cooperative_clerk" and \
			["buy_quality","sell","join_coop"].has(action)))
	if not eligible:
		return
	var contact_position: Vector3 = selected_actor.get("position",Vector3.ZERO)
	if str(selected_actor.get("space","")) != current_space or \
			Vector2(explorer.position.x,explorer.position.z).distance_to(
			Vector2(contact_position.x,contact_position.z)) > 2.8:
		return
	var preview: Dictionary = TradeCounterQuote.preview(life,action)
	if not bool(preview.get("allowed",false)):
		if outcome_line != null:
			outcome_line.text = str(preview.get("reason","Trade unavailable."))
		_render_actor_dialogue()
		return
	trade_contact_id = str(selected_actor.get("id",""))
	trade_panel.show_preview(preview)


func _confirm_trade_action() -> void:
	if trade_panel == null or not trade_panel.visible or trade_panel.mode != "preview":
		return
	var quote: Dictionary = trade_panel.preview_data.duplicate(true)
	# Stale quotes never execute; recheck the FULL canonical economic
	# fingerprint and live staff position before calling the source action.
	var action: String = str(quote.get("action",""))
	var same_counter: bool = not selected_actor.is_empty() and \
			str(selected_actor.get("id","")) == trade_contact_id and \
			str(selected_actor.get("actor_kind","")) == "trade" and \
			str(selected_actor.get("space","")) == current_space
	var point: Vector3 = selected_actor.get("position",Vector3.ZERO)
	var still_here: bool = explorer != null and \
			Vector2(explorer.position.x,explorer.position.z).distance_to(
			Vector2(point.x,point.z)) <= 2.8
	var fresh: Dictionary = TradeCounterQuote.preview(life,action)
	if not same_counter or not still_here or not bool(fresh.get("allowed",false)) or \
			str(fresh.get("signature","")) != str(quote.get("signature","")) or \
			str(selected_actor.get("id","")) != trade_contact_id:
		trade_panel.dismiss()
		trade_contact_id = ""
		if outcome_line != null:
			outcome_line.text = "Trade terms or availability changed. Review a fresh counter quote before committing."
		if dialogue != null and dialogue.visible:
			_render_actor_dialogue()
		return
	trade_panel.dismiss()
	trade_contact_id = ""
	# Exactly one existing LifeState.street_action executes by way of the
	# unchanged physical _choose_actor_action / perform_world_action gates.
	_choose_actor_action(action)
	var outcome: String = outcome_line.text if outcome_line != null else ""
	trade_panel.show_receipt(TradeCounterQuote.receipt(quote,life,outcome))


func _at_supplier_clerk() -> bool:
	if life == null or not life.is_alive() or hub_id != "market" or \
			current_space != "cooperative" or explorer == null or \
			dialogue == null or not dialogue.visible or selected_actor.is_empty():
		return false
	if str(selected_actor.get("id","")) != "cooperative_clerk" or \
			str(selected_actor.get("actor_kind","")) != "trade" or \
			str(selected_actor.get("space","")) != current_space:
		return false
	var position: Vector3 = selected_actor.get("position",Vector3.ZERO)
	return Vector2(explorer.position.x,explorer.position.z).distance_to(
		Vector2(position.x,position.z)) <= 2.8

func _open_supplier_desk() -> void:
	if not _at_supplier_clerk() or supplier_panel == null or \
			(week_reckoning_panel != null and week_reckoning_panel.visible) or \
			(trade_panel != null and trade_panel.visible) or \
			(stall_panel != null and stall_panel.visible):
		return
	if citizen_approach != null:
		citizen_approach.clear("supplier_desk")
	if player_walk != null:
		player_walk.stop("supplier_desk")
	supplier_panel.show_dashboard(life)

func _confirm_supplier_order() -> void:
	if supplier_panel == null or not supplier_panel.visible or supplier_panel.mode != "preview":
		return
	var quoted: Dictionary = supplier_panel.proposal.duplicate(true)
	var action: String = str(quoted.get("action",""))
	var fresh: Dictionary = MarketSupplierCommitment.quote(life,action)
	if not _at_supplier_clerk() or not bool(fresh.get("allowed",false)) or \
			str(fresh.get("signature","")) != str(quoted.get("signature","")) or \
			(week_reckoning_panel != null and week_reckoning_panel.visible) or \
			(trade_panel != null and trade_panel.visible) or \
			(stall_panel != null and stall_panel.visible):
		supplier_panel.dismiss()
		if outcome_line != null:
			outcome_line.text = "Supplier cash, time, membership or location changed. Obtain a fresh contract quote."
		return
	# Disarm before the only irreversible canonical state write.
	supplier_panel.dismiss()
	var response: String = life.forward_order_action(action)
	if outcome_line != null:
		outcome_line.text = response
	if soundtrack != null:
		soundtrack.cue("confirm")
	if supplier_contract_sign != null:
		supplier_contract_sign.sync_state(life)
	_refresh_resource_line()
	_update_life_thread_hud()
	supplier_panel.show_receipt(life,quoted,response)

func stage28_diagnostics() -> Dictionary:
	return {"supplier_sign":supplier_contract_sign.diagnostics() if supplier_contract_sign != null else {},
		"supplier_panel_visible":supplier_panel != null and supplier_panel.visible,
		"mode":supplier_panel.mode if supplier_panel != null else "",
		"pending":MarketSupplierCommitment.record(life).get("pending",{}).duplicate(true) if life != null else {}}


func stage24_diagnostics() -> Dictionary:
	return {"installed":trade_panel != null,
		"visible":trade_panel != null and trade_panel.visible,
		"mode":trade_panel.mode if trade_panel != null else "",
		"active_quote":trade_panel.preview_data.duplicate(true) if trade_panel != null else {}}


func _open_actor_dialogue(actor: Dictionary) -> void:
	if str(actor.get("kind","")) != "actor" or life == null or not life.is_alive():
		return
	if citizen_approach != null:
		citizen_approach.clear("interaction")
	if player_walk != null:
		player_walk.stop("interaction")
	selected_actor = actor.duplicate()
	conversation_feedback = ""
	if thread_panel != null:
		thread_panel.visible = false
	if city_echo_panel != null:
		city_echo_panel.visible = false
	dialogue.visible = true
	# Never fabricate a character view from a dialog name. The 3D focus
	# can only use a nearby, visible, on-duty SceneTree citizen.
	_begin_spatial_dialogue_frame(actor)
	_render_actor_dialogue()


func _conversation_subject_still_here() -> bool:
	if not dialogue_framing_active or not conversation_camera.active or \
			life == null or not life.is_alive() or market_people == null or \
			explorer == null or dialogue == null or not dialogue.visible:
		return false
	var person: Node3D = conversation_camera.subject
	if not is_instance_valid(person) or not person.is_inside_tree() or \
			not person.visible or str(selected_actor.get("space","outdoor")) != current_space:
		return false
	if Vector2(person.global_position.x,person.global_position.z).distance_to(
			Vector2(explorer.global_position.x,explorer.global_position.z)) > 3.1:
		return false
	# A living NPC who moved to another canonical district or a clerk
	# whose shift ended cannot leave a stale, chargeable dialog behind.
	var alive_in_shift := false
	for candidate in market_people.visible_contacts(current_space):
		if str(candidate.get("id","")) == str(selected_actor.get("id","")) and \
				candidate.get("node") == person:
			alive_in_shift = true
			break
	if not alive_in_shift:
		return false
	var real_npc_id: String = str(selected_actor.get("npc_id",""))
	if real_npc_id != "" and str(life.s.get("npcs",{}).get(
			real_npc_id,{}).get("district","")) != hub_id:
		return false
	return true


func _refresh_conversation_eye() -> void:
	if not dialogue_framing_active or camera == null or explorer == null:
		return
	var target_eye := Vector3(0.54,2.45,4.70)
	camera_clearance.update(camera_pivot,camera,explorer,target_eye)
	# Stage43G: never obscure the real source human behind decorative posts.
	conversation_visibility.update()


func _begin_spatial_dialogue_frame(actor: Dictionary) -> void:
	_end_spatial_dialogue_frame()
	if camera_mode != WorldCameraModes.PERSPECTIVE or explorer == null or \
			dialogue == null:
		return
	if not conversation_camera.begin(actor,explorer,hub_id,current_space):
		return
	# The original NPC's walking scheduler pauses during dialogue; its
	# imported skinned human also has to stop the WALK clip explicitly.
	# Otherwise the real person moonwalks in place while speaking.
	var source_actor: SourceBlackAdultRig = conversation_camera.subject.get_node_or_null(
		"BlackAdultRig") as SourceBlackAdultRig
	if source_actor != null and source_actor.ready_to_play:
		source_actor.locomotion(false)
	dialogue_framing_active = true
	conversation_performance.begin(actor)
	camera.fov = 57.0
	camera.rotation_degrees = Vector3(-19.0,-5.0,0)
	_refresh_conversation_eye()
	conversation_visibility.begin(conversation_camera.subject,camera)
	# Adapt the source-backed choices to the live viewport while preserving
	# the same real-world person and camera on wide screens.
	_apply_dialogue_layout()


func _end_spatial_dialogue_frame() -> void:
	var had_frame: bool = dialogue_framing_active
	conversation_visibility.clear()
	conversation_performance.end()
	conversation_camera.end()
	dialogue_framing_active = false
	if had_frame and camera != null:
		_apply_camera_mode()
	if dialogue != null and dialogue_body != null:
		_apply_dialogue_layout()


func stage41_conversation_frame_diagnostics() -> Dictionary:
	var result: Dictionary = conversation_camera.diagnostics()
	result["focused"] = dialogue_framing_active
	result["gesture"] = conversation_performance.diagnostics()
	result["closer_eye"] = camera.position if camera != null else Vector3.ZERO
	result["real_subject_in_range"] = _conversation_subject_still_here() if dialogue_framing_active else false
	result["real_hub"] = hub_id
	result["real_space"] = current_space
	result["panel_right_aligned"] = dialogue != null and dialogue.anchor_left > 0.5
	result["cash"] = int(life.s.get("stats",{}).get("money",0)) if life != null else 0
	result["focus"] = int(life.s.get("focus",0)) if life != null else 0
	return result


func _close_actor_dialogue() -> void:
	_end_spatial_dialogue_frame()
	archive_dialogue_open = false
	press_dialogue_open = false
	press_desk_result = ""
	housing_dialogue_open = false
	housing_last_outcome = ""
	# Walking away from an unfinished conversation is permitted; it may
	# not leave a hidden active_event blocking later weeks.
	if story_board_open and story_event_id != "" and life != null and \
			str(life.s.get("active_event","")) == story_event_id:
		life.leave_event()
	story_event_id = ""
	story_board_open = false
	story_outcome = ""
	if trade_panel != null and trade_panel.visible:
		trade_panel.dismiss()
	if supplier_panel != null and supplier_panel.visible:
		supplier_panel.dismiss()
	trade_contact_id = ""
	selected_actor = {}
	if dialogue != null:
		dialogue.visible = false

func _at_industry_desk(kind: String, expected_hub: String,
		expected_room: String) -> bool:
	if life == null or not life.is_alive() or explorer == null or \
			hub_id != expected_hub or current_space != expected_room or \
			str(life.s.get("district","")) != hub_id:
		return false
	for point in hotspots:
		if str(point.get("kind","")) != kind or \
				str(point.get("space","")) != current_space:
			continue
		var position: Vector3 = point.get("position",Vector3.ZERO)
		if Vector2(explorer.position.x,explorer.position.z).distance_to(
				Vector2(position.x,position.z)) <= 2.6:
			return true
	return false


func _can_open_industry_desk() -> bool:
	return dialogue != null and not dialogue.visible and \
		(week_reckoning_panel == null or not week_reckoning_panel.visible) and \
		(stall_panel == null or not stall_panel.visible) and \
		(trade_panel == null or not trade_panel.visible) and \
		(supplier_panel == null or not supplier_panel.visible)


func _open_harbor_archive() -> void:
	if not _at_industry_desk("harbor_archive","harbor","union_archive") or \
			not _can_open_industry_desk():
		return
	if citizen_approach != null:
		citizen_approach.clear("harbor_archive")
	if player_walk != null:
		player_walk.stop("harbor_archive")
	selected_actor = {}
	archive_dialogue_open = true
	dialogue.visible = true
	_render_harbor_archive()


func _render_harbor_archive() -> void:
	if not archive_dialogue_open or dialogue == null or not dialogue.visible:
		return
	for node in dialogue_body.get_children():
		dialogue_body.remove_child(node)
		node.queue_free()
	_dialogue_label("HARBOR WORKS / WHAT THE DOCUMENTS SHOW",true)
	_dialogue_label("Reading the actual files costs no time or money. Access is limited by when the record was published and which evidence this life actually uncovered; no missing record is fabricated.")
	var chapter: Dictionary = life.current_harbor_chapter()
	if not chapter.is_empty():
		_dialogue_label("The current public crisis: "+str(chapter.get("title","")),true)
		_dialogue_label(str(chapter.get("description","")))
	var outcome_id: String = str(life.s["story"].get("outcome",""))
	if outcome_id != "":
		var result: Dictionary = life.harbor.get("outcomes",{}).get(outcome_id,{})
		_dialogue_label("The city's existing resolution: "+str(result.get("title","Disputed")),true)
		_dialogue_label(str(result.get("aftermath","")))
	var records: Array = life.harbor_documents()
	_dialogue_label("Documents this life can actually read: %d" % records.size(),true)
	for doc in records:
		_dialogue_label(str(doc.get("title","Untitled"))+
			" · "+str(doc.get("source","Source withheld")),true)
		_dialogue_label(str(doc.get("body","")))
	_story_button("Close these records; return to the room",_close_actor_dialogue)


func _open_press_desk() -> void:
	if not _at_industry_desk("press_desk","press","newsroom") or \
			not _can_open_industry_desk():
		return
	if str(life.s.get("active_event","")) != "":
		if outcome_line != null:
			outcome_line.text = "Finish or leave your current story before working."
		return
	if citizen_approach != null:
		citizen_approach.clear("press_desk")
	if player_walk != null:
		player_walk.stop("press_desk")
	selected_actor = {}
	press_dialogue_open = true
	press_desk_result = ""
	dialogue.visible = true
	_render_press_desk()


func _render_press_desk() -> void:
	if not press_dialogue_open or dialogue == null or not dialogue.visible:
		return
	for node in dialogue_body.get_children():
		dialogue_body.remove_child(node)
		node.queue_free()
	_dialogue_label("THE NEWSROOM / THE COST OF PUBLICATION",true)
	var record: Dictionary = life.s["street"]["press"]
	_dialogue_label("Leads %d · verified %d · published %d · corrections owed %d" % [
		int(record.get("raw",0)),int(record.get("verified",0)),
		int(record.get("publications",0)),int(record.get("corrections_due",0))])
	_dialogue_label("Cash NC %d · remaining time %d. Gathering an account does NOT establish truth; premature publication can create debts to real witnesses." % [
		int(life.s["stats"]["money"]),int(life.s["focus"])])
	if press_desk_result != "":
		_dialogue_label("ACTUAL LEDGER / EDITORIAL CONSEQUENCE\n"+press_desk_result)
	for option in [
		{"id":"source","label":"Gather one unverified account"},
		{"id":"verify","label":"Check one account against a second source"},
		{"id":"publish_verified","label":"Publish one verified account"},
		{"id":"publish_early","label":"Publish an unverified account, accepting risks"},
		{"id":"correct","label":"Issue and pay for a correction"}]:
		var operation: String = str(option["id"])
		var reason: String = life.street_availability(operation)
		var caption: String = str(option["label"])+" · 1 time"
		if reason != "":
			caption += " — "+reason
		_story_button(caption,_commit_press_work.bind(operation),reason != "")
	_story_button("Close the newsroom ledger; return to walking",_close_actor_dialogue)


func _commit_press_work(operation: String) -> void:
	# Revalidation is canonical, and requires the player to remain in the
	# real newsroom. Neither this UI nor its read-only preview edits state.
	if not press_dialogue_open or dialogue == null or not dialogue.visible or \
			not _at_industry_desk("press_desk","press","newsroom") or \
			not ["source","verify","publish_verified","publish_early","correct"].has(operation):
		return
	var restriction: String = life.street_availability(operation)
	if restriction != "":
		press_desk_result = restriction
	else:
		press_desk_result = life.street_action(operation)
	_refresh_resource_line()
	_update_life_thread_hud()
	_render_press_desk()


func stage40_industry_diagnostics() -> Dictionary:
	return {"hub":hub_id,"interiors":interior_count(),
		"harbor_desk":_at_industry_desk("harbor_archive","harbor","union_archive"),
		"press_desk":_at_industry_desk("press_desk","press","newsroom"),
		"archive_open":archive_dialogue_open,
		"editor_open":press_dialogue_open,
		"documents":life.harbor_documents().size() if life != null else 0,
		"press_record":life.s.get("street",{}).get("press",{}).duplicate(true) if life != null else {}}


func _at_housing_desk() -> bool:
	if life == null or not life.is_alive() or explorer == null or \
			hub_id != "home" or current_space != "household" or \
			str(life.s.get("district","")) != "home":
		return false
	for point in hotspots:
		if str(point.get("kind","")) != "housing_desk" or \
				str(point.get("space","")) != current_space:
			continue
		var pos: Vector3 = point.get("position",Vector3.ZERO)
		return Vector2(explorer.position.x,explorer.position.z).distance_to(
			Vector2(pos.x,pos.z)) <= 2.6
	return false


func _open_housing_desk() -> void:
	if not _at_housing_desk() or dialogue == null or dialogue.visible or \
			str(life.s.get("active_event","")) != "" or \
			(week_reckoning_panel != null and week_reckoning_panel.visible) or \
			(stall_panel != null and stall_panel.visible) or \
			(trade_panel != null and trade_panel.visible) or \
			(supplier_panel != null and supplier_panel.visible):
		return
	if citizen_approach != null:
		citizen_approach.clear("housing_desk")
	if player_walk != null:
		player_walk.stop("housing_desk")
	selected_actor = {}
	housing_dialogue_open = true
	housing_last_outcome = ""
	dialogue.visible = true
	_render_housing_desk()


func _render_housing_desk() -> void:
	if not housing_dialogue_open or dialogue == null or not dialogue.visible:
		return
	for node in dialogue_body.get_children():
		dialogue_body.remove_child(node)
		node.queue_free()
	_dialogue_label("A HOME WITH OBLIGATIONS",true)
	var record: Dictionary = HouseholdHousing.record(life)
	var mode: String = str(record.get("mode","shared"))
	_dialogue_label("Your home: %s · unpaid rent NC %d · forced moves %d. Cash NC %d · time %d." % [
		mode.to_upper(),int(record.get("arrears",0)),
		int(record.get("evictions",0)),int(life.s["stats"]["money"]),
		int(life.s["focus"])])
	_dialogue_label("Living expenses already include ordinary shelter. Private rent is extra; family sharing lowers those costs but relatives may withdraw after repeated unmet care. Moving cannot erase debt.")
	if mode == "family":
		var contributed: bool = int(record.get("care_last_week",0)) > \
			int(record.get("care_due_last_week",0))
		_dialogue_label("Care this cycle: %s · missed care cycles: %d. An unchosen care action never takes your time." % [
			"GIVEN" if contributed else "NOT YET GIVEN",
			int(record.get("missed_care_cycles",0))])
	if housing_last_outcome != "":
		_dialogue_label("ACTUAL RECORDED RESULT\n"+housing_last_outcome)
	for option in [
		{"id":"move_private","caption":"Lease an independent room"},
		{"id":"share_family","caption":"Ask relatives to share their household"},
		{"id":"provide_care","caption":"Choose one genuine time of family care"},
		{"id":"return_shared","caption":"Return to ordinary shared accommodation"},
		{"id":"settle_arrears","caption":"Settle recorded overdue rent"}]:
		var quote: Dictionary = life.housing_quote(str(option["id"]))
		var caption: String = str(option["caption"])
		if int(quote.get("cash_due_now",0)) > 0:
			caption += " · NC %d today" % int(quote["cash_due_now"])
		caption += " · 1 time"
		if not bool(quote.get("allowed",false)):
			caption += " — "+str(quote.get("reason","Unavailable"))
		_story_button(caption,_commit_housing_decision.bind(str(option["id"])),
			not bool(quote.get("allowed",false)))
	_story_button("Close records / return to your household",_close_actor_dialogue)


func _commit_housing_decision(action: String) -> void:
	# Both the physical desk AND canonical housing eligibility are checked
	# again. A stale UI cannot pay rent remotely or skip other obligations.
	if not housing_dialogue_open or dialogue == null or not dialogue.visible or \
			not _at_housing_desk():
		return
	var updated: Dictionary = life.housing_quote(action)
	if not bool(updated.get("allowed",false)):
		housing_last_outcome = str(updated.get("reason","Conditions changed."))
		_render_housing_desk()
		return
	housing_last_outcome = life.housing_action(action)
	if outcome_line != null:
		outcome_line.text = housing_last_outcome
	if soundtrack != null:
		soundtrack.cue("confirm")
	_refresh_resource_line()
	_update_life_thread_hud()
	_render_housing_desk()


func stage40_home_diagnostics() -> Dictionary:
	var installed := false
	for point in hotspots:
		if str(point.get("kind","")) == "housing_desk":
			installed = true
			break
	return {"hub":hub_id,"interiors":interior_count(),
		"has_housing_desk":installed,
		"near_real_desk":_at_housing_desk(),
		"opened":housing_dialogue_open,"read_only":true,
		"mode":str(HouseholdHousing.record(life).get("mode","shared")) if life != null else ""}


func _world_story_board_point() -> Vector3:
	for point in hotspots:
		if str(point.get("kind","")) == "story_board":
			return point.get("position",Vector3.ZERO)
	return Vector3.ZERO


func _at_world_story_board() -> bool:
	if life == null or not life.is_alive() or explorer == null or \
			current_space != "outdoor" or str(life.s.get("district","")) != hub_id:
		return false
	if not ["market","civic","home","harbor","press"].has(hub_id):
		return false
	for point in hotspots:
		if str(point.get("kind","")) != "story_board":
			continue
		var pos: Vector3 = point.get("position",Vector3.ZERO)
		return Vector2(explorer.position.x,explorer.position.z).distance_to(
			Vector2(pos.x,pos.z)) <= 2.6
	return false


func _available_world_stories() -> Array:
	var found: Array = []
	if life == null or not life.is_alive():
		return found
	for scene in life.available_events():
		# Stage 39's own 16 scenes are offered only when their ACTUAL
		# canonical age, origin, harbor, prerequisite and place gates pass.
		if str(scene.get("arc","")) == "life" and \
				str(scene.get("id","")).begins_with("later_"):
			found.append(scene)
	return found


func _open_world_story_board() -> void:
	if not _at_world_story_board() or dialogue == null or dialogue.visible or \
			(week_reckoning_panel != null and week_reckoning_panel.visible) or \
			(stall_panel != null and stall_panel.visible) or \
			(trade_panel != null and trade_panel.visible) or \
			(supplier_panel != null and supplier_panel.visible):
		return
	if str(life.s.get("active_event","")) != "":
		if outcome_line != null:
			outcome_line.text = "Finish or leave the current unresolved story first."
		return
	if citizen_approach != null:
		citizen_approach.clear("story_board")
	if player_walk != null:
		player_walk.stop("story_board")
	if thread_panel != null:
		thread_panel.visible = false
	if city_echo_panel != null:
		city_echo_panel.visible = false
	selected_actor = {}
	story_event_id = ""
	story_outcome = ""
	story_board_open = true
	dialogue.visible = true
	_render_world_story_board()


func _story_button(label: String, action: Callable, disabled: bool = false) -> void:
	var button := Button.new()
	button.text = label
	_style_dialogue_choice(button)
	button.disabled = disabled
	button.pressed.connect(action)
	dialogue_body.add_child(button)


func _render_world_story_board() -> void:
	if not story_board_open or dialogue == null or not dialogue.visible:
		return
	for node in dialogue_body.get_children():
		dialogue_body.remove_child(node)
		node.queue_free()
	_dialogue_label("RECORDS THAT OUTLIVE THE ROAD",true)
	_dialogue_label("These are situated testimonies, not a quest checklist. Nothing here guarantees money, jobs or a preferred verdict. You have to be present; decisions consume the real lifetime save.")
	if story_outcome != "":
		_dialogue_label("LAST RECORDED CONSEQUENCE\n"+story_outcome)
	if story_event_id == "":
		var offered: Array = _available_world_stories()
		if offered.is_empty():
			_dialogue_label("No new witnessed stories are available here at your present age, history and city outcome. Earlier choices may have closed some paths.")
		for scene in offered:
			_dialogue_label(str(scene.get("title","Untitled"))+" · "+str(scene.get("act",""))+" · age "+str(scene.get("age_min",0))+"–"+str(scene.get("age_max",100)),true)
			_dialogue_label(str(scene.get("body","")).substr(0,230)+"…")
			_story_button("Read and consider this testimony",
				_select_world_story.bind(str(scene["id"])))
	else:
		var event: Dictionary = life.active_event()
		if str(event.get("id","")) != story_event_id:
			_dialogue_label("This file is no longer available. Close the record and inspect the live board again.")
		else:
			_dialogue_label(str(event.get("title","Untitled")),true)
			_dialogue_label(str(event.get("body","")))
			_dialogue_label("One finite lifetime: cash NC %d · time %d." % [
				int(life.s["stats"]["money"]),int(life.s["focus"])])
			for choice in event.get("choices",[]):
				var cost: int = int(choice.get("cost",0))
				var requirements: Dictionary = choice.get("requirements",{})
				var can_choose: bool = life.can_afford(requirements) and \
					int(life.s["focus"]) >= cost
				var caption: String = str(choice.get("text","Consider")) + \
					" — %d time" % cost
				if int(requirements.get("money",0)) > 0:
					caption += " / NC %d required" % int(requirements["money"])
				if not can_choose:
					caption += " (not currently affordable)"
				_story_button(caption,
					_commit_world_story.bind(story_event_id,str(choice["id"])),
					not can_choose)
				if str(choice.get("hint","")) != "":
					_dialogue_label(str(choice["hint"]))
			_story_button("Leave this story unresolved; no choice is made",
				_leave_world_story)
	_story_button("Close records / return to walking",_close_actor_dialogue)


func _select_world_story(id: String) -> void:
	if not story_board_open or not _at_world_story_board() or story_event_id != "":
		return
	var offered: bool = false
	for event in _available_world_stories():
		if str(event.get("id","")) == id:
			offered = true
			break
	if not offered:
		return
	if not life.open_event(id):
		story_outcome = "The chosen testimony is no longer available."
		_render_world_story_board()
		return
	story_event_id = id
	story_outcome = ""
	_render_world_story_board()


func _commit_world_story(event_id: String, choice_id: String) -> void:
	if not story_board_open or not _at_world_story_board() or \
			story_event_id != event_id or str(life.s.get("active_event","")) != event_id:
		return
	# Recheck actual canonical event choice requirements and time in
	# LifeState.event_choice. The board never writes cash or flags itself.
	var result: String = life.event_choice(choice_id)
	if life.s["seen_events"].has(event_id):
		story_event_id = ""
		story_outcome = result
		if soundtrack != null:
			soundtrack.cue("confirm")
		_refresh_resource_line()
		_update_life_thread_hud()
		if outcome_line != null:
			outcome_line.text = "Your choice is now part of this life; it cannot be replayed."
	else:
		story_outcome = result
	_render_world_story_board()


func _leave_world_story() -> void:
	if story_board_open and story_event_id != "" and \
			str(life.s.get("active_event","")) == story_event_id:
		life.leave_event()
	story_event_id = ""
	story_outcome = "No decision was committed. The story can be reconsidered while its conditions remain true."
	_render_world_story_board()


func stage40_story_diagnostics() -> Dictionary:
	return {"real_hub":hub_id,"near_physical_board":_at_world_story_board(),
		"board_visible":story_board_open,"active_id":story_event_id,
		"eligible_story_count":_available_world_stories().size() if life != null else 0,
		"real_week":int(life.s.get("week",0)) if life != null else 0,
		"real_cash":int(life.s.get("stats",{}).get("money",0)) if life != null else 0,
		"read_only":true}


func _render_actor_dialogue() -> void:
	if dialogue == null or not dialogue.visible:
		return
	for control in dialogue_body.get_children():
		dialogue_body.remove_child(control)
		control.queue_free()
	_dialogue_label(str(selected_actor.get("name","Market contact")), true)
	_dialogue_label(str(selected_actor.get("role","")) + " — interaction occurs in this physical location.")
	var kind: String = str(selected_actor.get("actor_kind",""))
	var actions: Array = []
	if kind == "trade":
		actions = ["buy_basic","sell"] if str(selected_actor.get("id","")) == "vendor" else ["buy_quality","sell","join_coop","supplier_desk"]
		_dialogue_label("Inventory: %d basic / %d quality. NC %d in cash. Your available time: %d." % [
			int(life.s["street"]["inventory"]["basic"]),
			int(life.s["street"]["inventory"]["quality"]),
			int(life.s["stats"]["money"]), int(life.s["focus"])])
	elif kind == "work":
		actions = ["apply_market_job","take_market_shift"]
		_dialogue_label("Current job: " + str(life.s["finance"].get("job_id","none")) +
			". Employment and wages use the existing economy. An application may be rejected.")
	elif kind == "civic":
		actions = ["canvass","petition"]
		_dialogue_label("Petition supporters: %d. Completed filings: %d. Every filing uses time and money." % [
			int(life.s["street"]["civic"]["supporters"]),
			int(life.s["street"]["civic"]["petitions"])])
	elif kind == "civic_job":
		actions = ["apply_civic_job","take_civic_shift"]
		_dialogue_label("Municipal employment requires experience and contacts. Applications may fail.")
	elif kind == "education":
		actions = ["learn"]
		_dialogue_label("Evening classes cost NC 100 and two time. Career qualifications matter.")
	elif kind == "accounts_job":
		actions = ["apply_accounts_job","take_accounts_shift"]
		_dialogue_label("Clerical posts require education and experience; wages are earned through actual shifts.")
	elif kind == "person":
		actions = ["listen","request","challenge"]
		var id: String = str(selected_actor.get("npc_id",""))
		var social: Dictionary = conversations.context(id) if conversations != null else {}
		_dialogue_label("“%s”" % str(social.get("opening","")))
		_dialogue_label(str(social.get("conflict","")))
		_dialogue_label("This week: " + str(social.get("context","")))
		_dialogue_label("Relationship: %d (%s). Conversations cost one time unit." % [
			int(social.get("relationship",0)),str(social.get("relationship_word","cautious"))])
		_dialogue_label(str(social.get("last_exchange","No previous exchange.")))
		if social_aftermath != null:
			var independently_observed: String = social_aftermath.facts_for(id)
			if independently_observed != "":
				_dialogue_label(independently_observed)
		if conversation_feedback != "":
			_dialogue_label("CONSEQUENCE RECORDED\n"+conversation_feedback)
		_dialogue_label("Each approach has different risks. Their words are not a promise of cooperation.")
	else:
		_dialogue_label("No service is available from this contact.")
	if not actions.is_empty():
		_dialogue_label("AVAILABLE CHOICES  /  Check the costs and restrictions")
	for action in actions:
		var label_text := _action_display(action)
		var reason := ""
		if ["buy_basic","buy_quality","sell","join_coop","canvass","petition"].has(action):
			reason = life.street_availability(action)
		elif action == "take_market_shift":
			if str(life.s["finance"].get("job_id","")) != "market_assistant":
				reason = "Not employed as a market assistant."
		elif ["take_civic_shift","take_accounts_shift"].has(action):
			var needed: String = "civic_officer" if action == "take_civic_shift" else "accounts_clerk"
			if str(life.s["finance"].get("job_id","")) != needed:
				reason = "Not employed in this position."
		elif action == "learn" and (int(life.s["focus"]) < 2 or not life.can_afford({"money":100})):
			reason = "Need two time units and NC 100."
		elif kind == "person":
			var npc_id := str(selected_actor.get("npc_id",""))
			var detail: Dictionary = conversations.context(npc_id) if conversations != null else {}
			if int(life.s["npcs"][npc_id].get("contact_week",0)) == int(life.s["week"]):
				reason = "You already spoke this week."
			elif int(life.s["focus"]) < 1:
				reason = "No time remaining this week."
			elif action == "request" and bool(detail.get("requires_network_for_favor",false)):
				reason = "Need at least two contacts for a favor."
			if conversations != null:
				label_text += " • " + conversations.forecast(npc_id,action)
		_dialogue_button(label_text + (" — " + reason if reason != "" else ""),action,reason != "")
	var close := Button.new()
	close.text = "Finish conversation / return to walking"
	_style_dialogue_choice(close)
	close.pressed.connect(_close_actor_dialogue)
	dialogue_body.add_child(close)

func _action_display(action: String) -> String:
	var captions := {
		"buy_basic":"Purchase 8 basic stock bundles (NC 180 base)",
		"buy_quality":"Purchase 8 quality bundles (NC 270 base)",
		"sell":"Offer inventory for sale (demand and price vary)",
		"join_coop":"Join cooperative (NC 95 base, 2 time)",
		"supplier_desk":"Forward orders: locked supplier price, deposit and delivery risk",
		"apply_market_job":"Apply for paid market assistant job (1 time)",
		"take_market_shift":"Work a paid shift (2 time + energy)",
		"canvass":"Canvass residents (NC 40 base, 1 time)",
		"petition":"File signed petition (NC 100 base, 2 time, 12 supporters)",
		"apply_civic_job":"Apply for municipal liaison job (1 time)",
		"take_civic_shift":"Work municipal liaison shift (2 time + energy)",
		"learn":"Attend evening classes (NC 100, 2 time)",
		"apply_accounts_job":"Apply for accounts clerk position (1 time)",
		"take_accounts_shift":"Work an accounts clerk shift (2 time + energy)",
		"listen":"Listen and learn (1 time)",
		"request":"Request an introduction (1 time, network required)",
		"challenge":"Challenge the person's account (1 time)"
	}
	return str(captions.get(action,action))

func _choose_actor_action(action: String) -> void:
	var before: Dictionary = life_threads._snapshot() if life_threads != null else {}
	var actor_id: String = str(selected_actor.get("npc_id",""))
	var social_before: Dictionary = conversations.memory_before(actor_id) if conversations != null and actor_id != "" else {}
	var focus_before: int = int(life.s.get("focus",0))
	var money_before: int = int(life.s.get("stats",{}).get("money",0))
	var message: String = perform_world_action(action)
	if dialogue_framing_active:
		# Play a response ONLY after an actual canonical time or money
		# transaction. A failed/misleading action string cannot animate
		# approval, create consent or synthesize an NPC event.
		var truly_executed: bool = (
			int(life.s.get("focus",0)) != focus_before or
			int(life.s.get("stats",{}).get("money",0)) != money_before)
		conversation_performance.react(action,truly_executed and not _action_failed(message))
	if playtest != null and playtest.active and life_threads != null:
		playtest.record_action(action,before,life_threads._snapshot())
		_update_playtest_caption()
	if conversations != null and not social_before.is_empty() and ["listen","request","challenge"].has(action):
		var actual: Dictionary = conversations.record_result(actor_id,action,social_before,message)
		conversation_feedback = conversations.formatted_result(actual)
	if life_threads != null:
		life_threads.action_result(action,actor_id,before,message)
	_update_life_thread_hud()
	# Only real, permitted successful actions get authored activity motion.
	# An animation has no economic effect: money/time was already handled.
	if not _action_failed(message) and [
			"buy_basic","buy_quality","sell","take_market_shift",
			"take_civic_shift","take_accounts_shift","learn",
			"canvass","petition"].has(action):
		var animated_player: RiggedCharacter = explorer.get_node_or_null("RiggedHumanoid")
		if animated_player != null:
			animated_player.play_activity("working",1.45)
	if soundtrack != null:
		soundtrack.cue("decline" if _action_failed(message) else "confirm")
	if outcome_line != null:
		outcome_line.text = message
	if market_bulletin != null:
		market_bulletin.sync_state(life)
	if market_stock_display != null:
		market_stock_display.sync_state(life)
	if stall_sign != null:
		stall_sign.sync_state(life)
	if market_cost_board != null:
		market_cost_board.sync_state(life)
	if customer_notice != null:
		customer_notice.sync_state(life)
	if hired_worker != null:
		hired_worker.sync_state(life)
	_refresh_resource_line()
	if dialogue != null and dialogue.visible:
		_render_actor_dialogue()

func perform_world_action(action: String) -> String:
	# Must be in an opened *physical* dialogue near this particular actor.
	if life == null or not life.is_alive() or selected_actor.is_empty() or 			dialogue == null or not dialogue.visible:
		return "You must approach a real character before interacting."
	if str(selected_actor.get("space","outdoor")) != current_space:
		return "That person is not here."
	var target: Vector3 = selected_actor.get("position", Vector3.ZERO)
	if Vector2(explorer.position.x, explorer.position.z).distance_to(Vector2(target.x,target.z)) > 2.8:
		return "Move closer to the person before interacting."
	var kind: String = str(selected_actor.get("actor_kind",""))
	var actor_id: String = str(selected_actor.get("id",""))
	var response := "This option is not offered by this contact."
	if kind == "trade" and ((actor_id == "vendor" and ["buy_basic","sell"].has(action)) or 			(actor_id == "cooperative_clerk" and ["buy_quality","sell","join_coop"].has(action))):
		response = life.street_action(action)
	elif kind == "work" and actor_id == "supervisor":
		if action == "apply_market_job":
			response = life.apply_job("market_assistant")
		elif action == "take_market_shift":
			if str(life.s["finance"].get("job_id","")) == "market_assistant":
				response = life.work_shift()
			else:
				response = "You have not been hired as a market assistant."
	elif kind == "civic" and actor_id == "petition_clerk" and ["canvass","petition"].has(action):
		response = life.street_action(action)
	elif kind == "civic_job" and actor_id == "municipal_supervisor":
		if action == "apply_civic_job":
			response = life.apply_job("civic_officer")
		elif action == "take_civic_shift":
			response = life.work_shift() if str(life.s["finance"].get("job_id","")) == "civic_officer" else "You are not employed as a municipal liaison."
	elif kind == "education" and actor_id == "registrar" and action == "learn":
		response = life.take_action("learn")
	elif kind == "accounts_job" and actor_id == "accounts_supervisor":
		if action == "apply_accounts_job":
			response = life.apply_job("accounts_clerk")
		elif action == "take_accounts_shift":
			response = life.work_shift() if str(life.s["finance"].get("job_id","")) == "accounts_clerk" else "You are not employed as an accounts clerk."
	elif kind == "person" and ["listen","request","challenge"].has(action):
		var npc_id: String = str(selected_actor.get("npc_id",""))
		if market_people != null and market_people.npc_visible(npc_id) and 				str(life.s["npcs"].get(npc_id,{}).get("district","")) == hub_id:
			response = life.talk_to_npc(npc_id,action)
		else:
			response = "This person has left the market."
	return response

func _refresh_resource_line() -> void:
	if resource_line == null or life == null:
		return
	var local_terms: String = str(life.s.get("city",{}).get("market_society",{}).get("credit_terms","ordinary"))
	if hub_id == "market":
		resource_line.text = "Week %d  •  NC %d  •  Time %d  •  Energy %d  •  Debt NC %d  •  Trade: %s" % [
			int(life.s["week"]),int(life.s["stats"]["money"]),int(life.s["focus"]),
			int(life.s["stats"]["energy"]),int(life.s["stats"]["debt"]),local_terms]
	else:
		resource_line.text = "Week %d  •  NC %d  •  Time %d  •  Energy %d  •  Education %d  •  Civic exp. %d" % [
			int(life.s["week"]),int(life.s["stats"]["money"]),int(life.s["focus"]),
			int(life.s["stats"]["energy"]),int(life.s["stats"]["education"]),
			int(life.s["stats"]["civic_experience"])]

func _request_week_advance() -> void:
	if supplier_panel != null and supplier_panel.visible:
		supplier_panel.dismiss()
	if stall_panel != null and stall_panel.visible:
		stall_panel.dismiss()
	if trade_panel != null and trade_panel.visible:
		trade_panel.dismiss()
	trade_contact_id = ""
	if citizen_approach != null:
		citizen_approach.clear("week_review")
	if player_walk != null:
		player_walk.stop("week_review")
	# Button/controller input never skips this deliberate finite-life choice.
	if life == null or week_reckoning_panel == null or not life.is_alive():
		return
	if dialogue != null and dialogue.visible:
		_close_actor_dialogue()
	if thread_panel != null:
		thread_panel.visible = false
	if city_echo_panel != null:
		city_echo_panel.visible = false
	var estimate: Dictionary = WeekReckoning.preview(life)
	if not bool(estimate.get("allowed",false)):
		if outcome_line != null:
			outcome_line.text = str(estimate.get("reason","Cannot advance yet."))
		return
	week_reckoning_panel.show_forecast(estimate)


func _confirm_week_advance() -> void:
	if week_reckoning_panel == null or not week_reckoning_panel.visible or \
			week_reckoning_panel.mode != "preview":
		return
	# Never act on a stale estimate if game state somehow changed behind UI.
	var estimate: Dictionary = week_reckoning_panel.forecast_data.duplicate(true)
	if life == null or int(life.s.get("week",0)) != int(estimate.get("week_before",-1)):
		week_reckoning_panel.dismiss()
		return
	var fresh: Dictionary = WeekReckoning.preview(life)
	if not bool(fresh.get("allowed",false)):
		week_reckoning_panel.dismiss()
		return
	week_reckoning_panel.dismiss()
	_advance_week()
	# A finished life is routed to its actual saved ending, not reanimated
	# for a pretty modal receipt.
	if life != null and life.is_alive() and week_reckoning_panel != null:
		var outcome: String = outcome_line.text if outcome_line != null else ""
		week_reckoning_panel.show_receipt(WeekReckoning.receipt(estimate,life,outcome))


func stage19_diagnostics() -> Dictionary:
	return {"week_modal":week_reckoning_panel != null,
		"mode":week_reckoning_panel.mode if week_reckoning_panel != null else "",
		"visible":week_reckoning_panel != null and week_reckoning_panel.visible,
		"saved_week":int(life.s.get("week",0)) if life != null else -1,
		"preview":WeekReckoning.preview(life) if life != null else {}}


func _advance_week() -> void:
	if life == null or not life.is_alive():
		return
	_close_actor_dialogue()
	var previous: Dictionary = life_threads._snapshot() if life_threads != null else {}
	var social_previous: Dictionary = social_aftermath.snapshot() if social_aftermath != null else {}
	var message: String = life.end_week()
	if playtest != null and playtest.active:
		playtest.record_week(int(previous.get("week",0)),int(life.s.get("week",0)))
	if social_aftermath != null:
		var echoes: int = social_aftermath.observe_week(social_previous)
		if echoes > 0:
			message += "  %d independently observed changes recorded [F4]." % echoes
		if city_echo_panel != null:
			city_echo_panel.update_entries(social_aftermath)
	if life_threads != null:
		life_threads.week_result(previous,message)
	_update_life_thread_hud()
	market_people.set_shift(0)
	if market_footfall != null:
		market_footfall.set_shift(0)
	if daypart_lighting != null:
		daypart_lighting.sync(market_people.shift_index,graphics_profile)
	_update_shift_caption()
	var society: Dictionary = life.s.get("city",{}).get("market_society",{})
	var signals: Array = society.get("signals",[])
	if not signals.is_empty() and int(signals[0].get("week",0)) == int(life.s["week"]):
		message += "  " + str(signals[0].get("text",""))
	if outcome_line != null:
		outcome_line.text = message
	if market_bulletin != null:
		market_bulletin.sync_state(life)
	if market_stock_display != null:
		market_stock_display.sync_state(life)
	if stall_sign != null:
		stall_sign.sync_state(life)
	if supplier_contract_sign != null:
		supplier_contract_sign.sync_state(life)
	if market_cost_board != null:
		market_cost_board.sync_state(life)
	if customer_notice != null:
		customer_notice.sync_state(life)
	if hired_worker != null:
		hired_worker.sync_state(life)
	_refresh_resource_line()
	if not life.is_alive():
		_leave_world()
		return
	market_people.refresh(life)
	_save_exploration()
	_update_proximity()

func stage23_diagnostics() -> Dictionary:
	return market_stock_display.diagnostics() if market_stock_display != null else {}


func actor_count() -> int:
	return market_people.actors.size() if market_people != null else 0

func _change_market_shift() -> void:
	if supplier_panel != null and supplier_panel.visible:
		supplier_panel.dismiss()
	if market_people == null or not life.is_alive():
		return
	if stall_panel != null and stall_panel.visible:
		stall_panel.dismiss()
	if trade_panel != null and trade_panel.visible:
		trade_panel.dismiss()
	trade_contact_id = ""
	if citizen_approach != null:
		citizen_approach.clear("staff_shift")
	_close_actor_dialogue()
	market_people.set_shift((market_people.shift_index + 1) % 3)
	if market_footfall != null:
		market_footfall.set_shift(market_people.shift_index)
	if daypart_lighting != null:
		daypart_lighting.sync(market_people.shift_index,graphics_profile)
	_update_shift_caption()
	_update_proximity()
	_save_exploration()
	if outcome_line != null:
		outcome_line.text = "Local daypart: %s. Market shifts change where people go, not the weekly income clock." % market_people.shift_name()

func stage22_diagnostics() -> Dictionary:
	return daypart_lighting.info() if daypart_lighting != null else {}


func _update_shift_caption() -> void:
	if shift_button != null and market_people != null:
		shift_button.text = "Local light: " + market_people.shift_name() + "  [switch]"

func _action_failed(reply: String) -> bool:
	var lowered := reply.to_lower()
	for indicator in ["not enough","cannot","unavailable","declined","not employed",
			"not available","do not","requires","not hired","insufficient",
			"unknown","not here","must approach","exhausted","no time"]:
		if lowered.contains(indicator):
			return true
	return false

func _toggle_original_sound() -> void:
	if soundtrack == null or life == null:
		return
	var new_value: bool = not soundtrack.enabled
	soundtrack.set_enabled(new_value)
	life.s["audio_preferences"] = {"enabled":new_value}
	life.save_game()
	_update_sound_caption()
	if new_value:
		soundtrack.cue("confirm")

func _update_sound_caption() -> void:
	if sound_button != null and soundtrack != null:
		sound_button.text = "Original sound: " + soundtrack.sound_status() + "  [toggle]"

func stage7_metrics() -> Dictionary:
	var market_data: Dictionary = {}
	if market_quality != null:
		market_data = market_quality.diagnostics()
	return {"hub":hub_id,"quality":market_data,
		"camera_size":camera.size if camera != null else 0.0,
		"interior_zoom":13.5,
		"proximity_interval_seconds":0.085,
		"physics_frame_cap":Engine.physics_ticks_per_second}

func _apply_quality_preset() -> void:
	if not ["Low","Balanced","High"].has(graphics_profile):
		graphics_profile = "Balanced"
	if dressing != null:
		dressing.visible = graphics_profile != "Low"
	if market_quality != null:
		market_quality.visible = graphics_profile != "Low"
	if kenney_models != null:
		kenney_models.quality_visible(graphics_profile != "Low")
	if market_surfaces != null:
		market_surfaces.set_active(graphics_profile != "Low")
	if daypart_lighting != null and market_people != null:
		daypart_lighting.sync(market_people.shift_index,graphics_profile)
	else:
		var sun: DirectionalLight3D = get_node_or_null("Sun")
		if sun != null:
			sun.shadow_enabled = graphics_profile == "High"

func _save_visual_preferences() -> void:
	if life == null:
		return
	var stored: Dictionary = life.s.get("visual_preferences",{}).duplicate(true)
	stored["profile"] = graphics_profile
	stored["reduced_motion"] = reduced_motion
	var skinned: RiggedCharacter = explorer.get_node_or_null("RiggedHumanoid") if explorer != null else null
	if skinned != null and skinned.costume != null:
		stored["avatar_style"] = skinned.costume.selected
	life.s["visual_preferences"] = stored
	life.save_game()

func _cycle_graphics_profile() -> void:
	var options := ["Low","Balanced","High"]
	var current: int = options.find(graphics_profile)
	graphics_profile = options[(current+1) % options.size()]
	_apply_quality_preset()
	_save_visual_preferences()
	_update_graphics_caption()
	if outcome_line != null:
		outcome_line.text = "Graphics: %s. Low hides decorative geometry and shadows; High enables shadows." % graphics_profile

func _update_graphics_caption() -> void:
	if graphics_button != null:
		graphics_button.text = "Graphics: %s [F3]" % graphics_profile

func _toggle_reduced_motion() -> void:
	reduced_motion = not reduced_motion
	if market_footfall != null:
		market_footfall.set_reduced_motion(reduced_motion)
	_save_visual_preferences()
	_update_motion_caption()
	if outcome_line != null:
		outcome_line.text = "Reduced character/camera motion: " + ("ON" if reduced_motion else "OFF")

func _update_motion_caption() -> void:
	if motion_button != null:
		motion_button.text = "Reduce motion: %s [F6]" % ("ON" if reduced_motion else "OFF")

func _toggle_device_capture() -> void:
	if metrics == null:
		return
	if metrics.active:
		var report: Dictionary = metrics.finish_and_save()
		if outcome_line != null:
			outcome_line.text = "Local performance report saved: %s (%d samples)" % [
				DeviceMetrics.REPORT_FILE,int(report.get("sample_count",0))]
	else:
		metrics.begin(hub_id,graphics_profile)
		if outcome_line != null:
			outcome_line.text = "Recording real-device frame diagnostics. Press F5 again to save locally."
	_update_metrics_caption()
	_update_options_caption()

func _update_metrics_caption() -> void:
	if metrics_button != null:
		metrics_button.text = "Stop metrics [F5]" if metrics != null and metrics.active else "Record device FPS [F5]"

func _unhandled_key_accessibility(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F2:
			_toggle_life_threads()
		elif event.keycode == KEY_F4:
			_toggle_city_echoes()
		elif event.keycode == KEY_F3:
			_cycle_graphics_profile()
		elif event.keycode == KEY_F5:
			_toggle_device_capture()
		elif event.keycode == KEY_F6:
			_toggle_reduced_motion()
		elif event.keycode == KEY_F7:
			_toggle_playtest_recording()
		elif event.keycode == KEY_F8:
			_toggle_camera_mode()
		elif event.keycode == KEY_F9:
			_toggle_close_follow()

func stage8_metrics() -> Dictionary:
	var rig: CharacterArt = explorer.get_node_or_null("ArtRig") if explorer != null else null
	return {"hub":hub_id,"profile":graphics_profile,"reduced_motion":reduced_motion,
		"original_character_parts":rig.parts if rig != null else 0,
		"articulated_character":rig != null and rig.rig_ready(),
		"decor_visible":dressing != null and dressing.visible,
		"market_detail_visible":market_quality != null and market_quality.visible,
		"metrics_recording":metrics != null and metrics.active}

func _toggle_options_panel() -> void:
	settings_open = not settings_open
	_update_options_visibility()

func _update_options_visibility() -> void:
	for ui in [sound_button,graphics_button,metrics_button,motion_button,
			wardrobe_button,playtest_button,camera_mode_button,
			close_follow_button,metrics_line]:
		if ui != null:
			ui.visible = settings_open
	_update_options_caption()

func _update_options_caption() -> void:
	if settings_toggle == null:
		return
	settings_toggle.text = ("Hide options" if settings_open else "Settings") + 			("  • REC" if metrics != null and metrics.active else "")

func _create_route_directory(canvas: Control) -> void:
	route_directory_panel = PanelContainer.new()
	route_directory_panel.name = "PhysicalTransitDirectory"
	route_directory_panel.visible = false
	route_directory_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	route_directory_panel.offset_left = 18.0
	route_directory_panel.offset_top = 182.0
	route_directory_panel.offset_right = 322.0
	route_directory_panel.offset_bottom = 409.0
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06,0.14,0.13,0.96)
	style.border_color = Color("#cbb17c")
	style.set_border_width_all(2)
	style.set_corner_radius_all(9)
	style.set_content_margin_all(14)
	route_directory_panel.add_theme_stylebox_override("panel",style)
	canvas.add_child(route_directory_panel)
	route_directory_label = Label.new()
	route_directory_label.name = "ReadableTransitRoutes"
	route_directory_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	route_directory_label.add_theme_font_size_override("font_size",16)
	route_directory_label.add_theme_color_override("font_color",Color("#fff0d4"))
	route_directory_label.text = ""
	route_directory_panel.add_child(route_directory_label)


func _update_route_directory() -> void:
	if route_directory_panel == null or explorer == null or life == null:
		return
	# A route legend is helpful near the ACTUAL physical interchange,
	# but never allows a remote ride or creates a new shortcut.
	var position := Vector2(explorer.position.x,explorer.position.z)
	var near_stop: bool = current_space == "outdoor" and life.is_alive() and \
		position.distance_to(Vector2(0,11.8)) <= 9.0
	var modal: bool = (dialogue != null and dialogue.visible) or \
		(week_reckoning_panel != null and week_reckoning_panel.visible) or \
		(trade_panel != null and trade_panel.visible) or \
		(stall_panel != null and stall_panel.visible) or \
		(supplier_panel != null and supplier_panel.visible)
	route_directory_visible = near_stop and not modal
	route_directory_panel.visible = route_directory_visible
	if not route_directory_visible:
		return
	var lines: Array[String] = [
		"SHARED RIDES  /  LOCAL ROUTES",
		"Walk to a route marker; press E/A.",
		"Actual fare and time apply."]
	var route_index := 0
	for marker in hotspots:
		if str(marker.get("kind","")) != "district_travel":
			continue
		route_index += 1
		lines.append("%02d   %s" % [
			route_index,district_label(str(marker.get("destination","")))])
	route_directory_label.text = "\n".join(PackedStringArray(lines))


func _stage41_transit_count() -> int:
	var count := 0
	for marker in hotspots:
		if str(marker.get("kind","")) == "district_travel":
			count += 1
	return count


func stage41_readability_diagnostics() -> Dictionary:
	return {"district":hub_id,
		"physical_routes":_stage41_transit_count(),
		"visible_transit_directory":route_directory_visible,
		"route_directory_control":route_directory_panel != null,
		"route_directory_text":route_directory_label.text if route_directory_label != null else "",
		"real_week":int(life.s.get("week",0)) if life != null else 0,
		"read_only":true}


func _update_wayfinding_labels() -> void:
	if explorer == null:
		return
	# Only the closest true route gets a nearby world-space caption.
	# Five tiny simultaneous world labels obscured buildings in Mesa.
	var winner: Label3D
	var nearest := 999999.0
	for entry in waypoint_labels:
		var sign: Label3D = entry.get("node")
		if not is_instance_valid(sign):
			continue
		sign.visible = false
		var point: Vector3 = entry.get("position",Vector3.ZERO)
		var distance: float = Vector2(explorer.position.x,explorer.position.z).distance_to(
			Vector2(point.x,point.z))
		if distance < nearest:
			nearest = distance
			winner = sign
	if winner != null:
		winner.visible = current_space == "outdoor" and nearest >= 1.3 and nearest <= 5.5

func stage9_diagnostics() -> Dictionary:
	return {"hub":hub_id,
		"materials":market_surfaces.diagnostics() if market_surfaces != null else {},
		"bulletin":market_bulletin.canonical_status() if market_bulletin != null else {},
		"occlusion":visibility_controller.diagnostics() if visibility_controller != null else {},
		"player_collision_preserved":_has_player_collision()}

func _has_player_collision() -> bool:
	if explorer == null:
		return false
	for child in explorer.get_children():
		if child is CollisionShape3D and (child as CollisionShape3D).shape != null:
			return true
	return false

func stage10_diagnostics() -> Dictionary:
	return {"hub":hub_id,
		"licensed_asset_scene":kenney_models.diagnostics() if kenney_models != null else {},
		"licensed_assets_visible":kenney_models != null and kenney_models.visible,
		"original_market_neighborhood":kit != null and interior_count() == 3,
		"player_collision_preserved":_has_player_collision(),
		"quality_profile":graphics_profile}

func _cycle_avatar_style() -> void:
	if explorer == null or life == null:
		return
	var rig: RiggedCharacter = explorer.get_node_or_null("RiggedHumanoid")
	if rig == null or not rig.ready_to_play:
		if outcome_line != null:
			outcome_line.text = "The current character has no compatible skinned wardrobe."
		return
	var chosen: String = rig.next_outfit()
	_save_visual_preferences()
	_update_wardrobe_caption()
	if outcome_line != null:
		outcome_line.text = "Outfit accents: %s. Cosmetic only; no expense or status bonus." % chosen

func _update_wardrobe_caption() -> void:
	if wardrobe_button == null:
		return
	var rig: RiggedCharacter = explorer.get_node_or_null("RiggedHumanoid") if explorer != null else null
	var label_value: String = rig.costume.selected if rig != null and rig.costume != null else "Unavailable"
	wardrobe_button.text = "Outfit accents: %s" % label_value

func stage12_diagnostics() -> Dictionary:
	var rig: RiggedCharacter = explorer.get_node_or_null("RiggedHumanoid") if explorer != null else null
	var animated_npcs := 0
	if market_people != null:
		for actor in market_people.actors:
			var npc_root: Node3D = actor.get("node")
			if npc_root != null:
				var native: RiggedCharacter = npc_root.get_node_or_null("RiggedHumanoid")
				if native != null and native.ready_to_play:
					animated_npcs += 1
	return {"player":rig.animation_info() if rig != null else {},
		"wardrobe_button":wardrobe_button != null,
		"player_style_saved":str(life.s.get("visual_preferences",{}).get("avatar_style","Everyday")) if life != null else "",
		"animated_npc_pilots":animated_npcs,
		"real_animation_imported":rig != null and rig.ready_to_play}

func _choose_life_thread(track_id: String) -> void:
	if life_threads == null:
		return
	life_threads.select_track(track_id)
	_update_life_thread_hud()
	if outcome_line != null:
		outcome_line.text = "Life thread: %s. Existing financial and relationship costs still apply." % track_id

func _toggle_life_threads() -> void:
	if thread_panel == null:
		return
	if dialogue != null and dialogue.visible:
		return
	thread_panel.visible = not thread_panel.visible
	if thread_panel.visible and city_echo_panel != null:
		city_echo_panel.visible = false
	_update_life_thread_hud()

func _update_life_thread_hud() -> void:
	if life_threads == null:
		return
	if thread_panel != null:
		thread_panel.show_report(life_threads.guidance())
	if thread_button != null:
		var progress: Dictionary = life_threads.active()
		var caption := "Life threads [F2]"
		if not progress.is_empty():
			caption = "Life thread: %s · %d/3 [F2]" % [
				str(progress.get("track","")),int(progress.get("stage",0))]
		thread_button.text = caption

func stage14_diagnostics() -> Dictionary:
	return {"hub":hub_id,
		"player_choice_journal":life_threads.active() if life_threads != null else {},
		"guided_choice_panel":thread_panel != null,
		"panel_visible":thread_panel != null and thread_panel.visible,
		"real_week":int(life.s.get("week",0)) if life != null else 0,
		"real_cash":int(life.s.get("stats",{}).get("money",0)) if life != null else 0,
		"real_time":int(life.s.get("focus",0)) if life != null else 0}

func stage15_diagnostics() -> Dictionary:
	return {"dialogue_editorial":conversations.diagnostics() if conversations != null else {},
		"visible_feedback":conversation_feedback,
		"selected_actor":str(selected_actor.get("npc_id","")),
		"real_week":int(life.s.get("week",0)) if life != null else 0,
		"real_cash":int(life.s.get("stats",{}).get("money",0)) if life != null else 0,
		"real_focus":int(life.s.get("focus",0)) if life != null else 0}

func _toggle_city_echoes() -> void:
	if city_echo_panel == null:
		return
	if dialogue != null and dialogue.visible:
		return
	city_echo_panel.visible = not city_echo_panel.visible
	if city_echo_panel.visible:
		if thread_panel != null:
			thread_panel.visible = false
		city_echo_panel.update_entries(social_aftermath)

func stage16_diagnostics() -> Dictionary:
	return {"social_witness":social_aftermath.diagnostics() if social_aftermath != null else {},
		"echo_ui_available":city_echo_panel != null,
		"echo_visible":city_echo_panel != null and city_echo_panel.visible,
		"week":int(life.s.get("week",0)) if life != null else 0,
		"cash":int(life.s.get("stats",{}).get("money",0)) if life != null else 0,
		"focus":int(life.s.get("focus",0)) if life != null else 0}

func _toggle_playtest_recording() -> void:
	if playtest == null:
		return
	if playtest.active:
		var result: Dictionary = playtest.finish()
		if outcome_line != null:
			outcome_line.text = "Local playtest report saved to user://tpt_stage17_playtest_report.json (%d FPS samples). No upload." % [
				int(result.get("fps_sample_count",0))]
	else:
		playtest.start(hub_id,graphics_profile)
		if outcome_line != null:
			outcome_line.text = "Local playtest recording ON. No personal names, location or story dialogue collected. F7 to stop/save."
	_update_playtest_caption()

func _update_playtest_caption() -> void:
	if playtest_button != null:
		playtest_button.text = "Stop local test [F7]" if playtest != null and playtest.active else "Record local test [F7]"

func stage17_diagnostics() -> Dictionary:
	return {"hub":hub_id,
		"recorder_present":playtest != null,
		"recorder_active":playtest != null and playtest.active,
		"record_button_present":playtest_button != null,
		"playtest_report":playtest.report() if playtest != null else {}}
