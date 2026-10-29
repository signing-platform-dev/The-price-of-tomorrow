extends SceneTree
## Stage 42: a physically present conversation MUST replace route/navigation
## overlays immediately. Opening/closing is visual-only, restores the exact
## prior HUD (even settings already expanded) and never mutates a finite life.

func _initialize() -> void:
	call_deferred("_verify")

func _fail(reason: String) -> void:
	push_error("STAGE42 CONVERSATION UI FAIL: "+reason)
	quit(1)

func _find_vendor(world: Variant) -> Dictionary:
	for contact in world.market_people.visible_contacts("outdoor"):
		if str(contact.get("id","")) == "vendor":
			return contact
	return {}

func _verify() -> void:
	var start := LifeState.new()
	start.new_game("Stage 42 Screen Focus","working")
	start.travel("market")
	var scene: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if scene == null:
		_fail("Missing native Godot 3D world")
		return
	var world: Variant = scene.instantiate()
	root.add_child(world)
	var vendor: Dictionary = _find_vendor(world)
	if vendor.is_empty() or not (vendor.get("node") is Node3D):
		_fail("No real, present Market vendor")
		return
	var person: Node3D = vendor["node"]
	world.explorer.position = person.position + Vector3(0.75,0.0,0.65)
	world._sync_camera()
	world._toggle_camera_mode()
	world._toggle_options_panel()
	if not world.settings_open or not world.graphics_button.visible:
		_fail("Expanded existing settings should be visible before dialogue")
		return
	var original_save: String = JSON.stringify(world.life.s)
	var exit_control: Control = world.get_node_or_null(
		"FreeRoamHUD/Interface/WorldExitShortcut") as Control
	var movement_hint: Control = world.get_node_or_null(
		"FreeRoamHUD/Interface/WorldMovementHint") as Control
	var interaction_hint: Control = world.get_node_or_null(
		"FreeRoamHUD/Interface/WorldInteractionHint") as Control
	if exit_control == null or movement_hint == null or interaction_hint == null:
		_fail("Named gameplay chrome controls not built")
		return
	# Simulate the specific lingering directory observed in genuine Mesa
	# screenshots: the previous route panel is still visible at the moment
	# an actual actor conversation begins.
	world.route_directory_visible = true
	world.route_directory_panel.visible = true
	world._open_actor_dialogue(vendor)
	var opened: Dictionary = world.stage42_conversation_ui_diagnostics()
	if not world.dialogue.visible or not world.dialogue_framing_active or \
			world.route_directory_panel.visible or world.route_directory_visible or \
			int(opened["hidden_chrome"]) < 10 or \
			exit_control.visible or movement_hint.visible or interaction_hint.visible or \
			world.thread_button.visible or world.city_echo_button.visible or \
			world.week_button.visible or world.shift_button.visible or \
			world.graphics_button.visible or world.settings_toggle.visible or \
			JSON.stringify(world.life.s) != original_save:
		_fail("Same-frame actor dialogue did not remove competing chrome/read-only route overlay")
		return
	world._update_proximity()
	if world.route_directory_panel.visible:
		_fail("Periodic route update broke the active serious conversation")
		return
	world._close_actor_dialogue()
	if world.dialogue.visible or not exit_control.visible or \
			not movement_hint.visible or not interaction_hint.visible or \
			not world.thread_button.visible or not world.city_echo_button.visible or \
			not world.week_button.visible or not world.shift_button.visible or \
			not world.graphics_button.visible or not world.settings_toggle.visible or \
			int(world.stage42_conversation_ui_diagnostics()["hidden_chrome"]) != 0 or \
			JSON.stringify(world.life.s) != original_save:
		_fail("Closing actor dialogue did not restore the original UI and life exactly")
		return
	# The same synchronous path also protects any non-actor modal (archives,
	# newsroom, witnesses), not only the focused vendor camera.
	world._toggle_options_panel()
	world.explorer.position = Vector3(0.0,0.2,10.0)
	world._update_proximity()
	if not world.route_directory_panel.visible or world.graphics_button.visible:
		_fail("Ordinary transit/settings behavior was lost outside dialogue")
		return
	var before_non_actor: String = JSON.stringify(world.life.s)
	world.dialogue.visible = true
	if world.route_directory_panel.visible or interaction_hint.visible or \
			world.settings_toggle.visible:
		_fail("Generic story modal did not immediately suppress the transit UI")
		return
	world.dialogue.visible = false
	if not world.route_directory_panel.visible or not interaction_hint.visible or \
			not world.settings_toggle.visible or world.graphics_button.visible or \
			JSON.stringify(world.life.s) != before_non_actor:
		_fail("Generic story modal did not restore the prior travel HUD and settings state")
		return
	world.free()
	print("STAGE42 CONVERSATION UI PASS: real 3D actor, immediate route suppression,")
	print("exact settings/chrome restoration, non-actor story modals, zero life edits.")
	quit(0)
