extends SceneTree
## Stage42 choice legibility on a real 3D Market conversation.
## This is a source-level native layout-property acceptance, not a human
## display/art sign-off or a guarantee of minimum FPS on actual hardware.

func _initialize() -> void:
	call_deferred("_verify")

func _fail(reason: String) -> void:
	push_error("STAGE42 CHOICE LEGIBILITY FAIL: "+reason)
	quit(1)

func _verify() -> void:
	var start := LifeState.new()
	start.new_game("Stage42 Real Choice Readability","working")
	start.travel("market")
	var scene: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if scene == null:
		_fail("Real Godot Market scene missing")
		return
	var world: Variant = scene.instantiate()
	root.add_child(world)
	var vendor: Dictionary = {}
	for contact in world.market_people.visible_contacts("outdoor"):
		if str(contact.get("id","")) == "vendor":
			vendor = contact
			break
	if vendor.is_empty() or not (vendor.get("node") is Node3D):
		_fail("No physically present market trader")
		return
	var contact: Node3D = vendor["node"]
	world.explorer.position = contact.position+Vector3(0.75,0.0,0.65)
	world._sync_camera()
	world._toggle_camera_mode()
	var before: String = JSON.stringify(world.life.s)
	world._open_actor_dialogue(vendor)
	if not world.dialogue.visible or not world.dialogue_framing_active or \
			not world.dialogue_body.custom_minimum_size.is_equal_approx(Vector2.ZERO):
		_fail("Could not open narrow actual native perspective conversation")
		return
	var labels: int = 0
	var choices: int = 0
	var source_actions: int = 0
	for node in world.dialogue_body.get_children():
		if node is Label:
			labels += 1
		elif node is Button:
			choices += 1
			var button: Button = node
			if not button.clip_text or \
					button.autowrap_mode != TextServer.AUTOWRAP_WORD_SMART or \
					button.custom_minimum_size.y < 62.0 or \
					button.alignment != HORIZONTAL_ALIGNMENT_LEFT or \
					not (button.get_theme_stylebox("normal") is StyleBoxFlat) or \
					not (button.get_theme_stylebox("focus") is StyleBoxFlat):
				_fail("Existing actor choice may overflow, truncate or lack keyboard focus")
				return
			if button.text == "Finish conversation / return to walking":
				pass
			elif button.text != "":
				source_actions += 1
	if choices < 3 or labels < 3 or source_actions != 2:
		_fail("Existing source-backed actions, context or exit option were altered")
		return
	if JSON.stringify(world.life.s) != before:
		_fail("Displaying genuine market choices mutated money/time/inventory")
		return
	world._close_actor_dialogue()
	# Shared story decisions and disabled consequences inherit the same
	# legibility/focus contract without changing their bound Callable.
	world.dialogue.visible = true
	var long_description := "Refuse the public offer because this week's " + \
		"account is unverified and the apparent immediate payment could " + \
		"cause a later correction obligation to a real witness."
	world._story_button(long_description,Callable(world,"_close_actor_dialogue"),true)
	var last: Button = world.dialogue_body.get_child(
		world.dialogue_body.get_child_count()-1) as Button
	if last == null or last.text != long_description or not last.disabled or \
			last.autowrap_mode != TextServer.AUTOWRAP_WORD_SMART or \
			not last.clip_text or last.custom_minimum_size.y < 62.0 or \
			not (last.get_theme_stylebox("disabled") is StyleBoxFlat):
		_fail("Long, disabled source-backed story decisions are not rendered accessibly")
		return
	world._close_actor_dialogue()
	if JSON.stringify(world.life.s) != before:
		_fail("Reading or declining a possible option had canonical consequences")
		return
	world.free()
	print("STAGE42 CHOICE LEGIBILITY PASS: real 3D vendor, existing two economic")
	print("actions unchanged, wrapped/focusable perspective choices and archive")
	print("buttons, no cash, focus, inventory, week or RNG changes.")
	quit(0)
