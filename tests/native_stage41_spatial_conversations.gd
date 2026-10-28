extends SceneTree
## Stage 41: physical actor-scene composition using genuine living NPC
## nodes. No portrait assets, made-up citizens or economic state changes.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(reason: String) -> void:
	push_error("STAGE41 CONVERSATION FRAME FAIL: "+reason)
	quit(1)

func _find_vendor(world: Variant) -> Dictionary:
	for contact in world.market_people.visible_contacts("outdoor"):
		if str(contact.get("id","")) == "vendor":
			return contact
	return {}

func _verify() -> void:
	var state := LifeState.new()
	state.new_game("Physically Witnessed Conversation","working")
	state.travel("market")
	var packed: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if packed == null:
		_fail("Original real 3D market scene missing")
		return
	var world: Variant = packed.instantiate()
	root.add_child(world)
	var vendor: Dictionary = _find_vendor(world)
	if vendor.is_empty() or not is_instance_valid(vendor.get("node")):
		_fail("The actual market scene has no real visible NPC node")
		return
	var living: Node3D = vendor["node"]
	world.explorer.position = living.position+Vector3(0.75,0,0.65)
	world._sync_camera()
	var yaw: float = living.rotation.y
	var cash_before: int = int(world.life.s["stats"]["money"])
	var focus_before: int = int(world.life.s["focus"])
	var seed_before: int = int(world.life.s["seed"])
	var week_before: int = int(world.life.s["week"])
	world._toggle_camera_mode()
	if world.camera.projection != Camera3D.PROJECTION_PERSPECTIVE:
		_fail("Previous Stage41 real native perspective is unavailable")
		return
	var save_before: String = JSON.stringify(world.life.s)
	world._open_actor_dialogue(vendor)
	var frame: Dictionary = world.stage41_conversation_frame_diagnostics()
	if not world.dialogue.visible or not bool(frame["focused"]) or \
			not bool(frame["has_real_subject"]) or \
			not bool(frame["panel_right_aligned"]) or \
			str(frame["subject_id"]) != "vendor" or \
			not is_equal_approx(world.dialogue.anchor_left,0.52) or \
			JSON.stringify(world.life.s) != save_before:
		_fail("A genuine nearby market contact did not get a read-only world-space conversation")
		return
	var target: Vector3 = world.conversation_camera.framed_local_target(
		world.explorer,world.camera_pivot)
	if target.distance_to(world.explorer.position+Vector3(0,0.45,0)) < 1.10:
		_fail("The camera did not shift to place real actors beside the modal")
		return
	world._process(0.19)
	if world.camera_pivot.position.distance_to(target) > 0.25:
		_fail("Actual live camera pivot failed to frame the physically present NPC")
		return
	var performed_before: String = JSON.stringify(world.life.s)
	world._close_actor_dialogue()
	if world.dialogue.visible or world.dialogue_framing_active or \
			not is_equal_approx(world.dialogue.anchor_left,0.22) or \
			not is_equal_approx(world.dialogue.anchor_right,0.78) or \
			not is_equal_approx(living.rotation.y,yaw) or \
			JSON.stringify(world.life.s) != performed_before:
		_fail("Closing conversation failed to restore camera/layout/actor orientation without costs")
		return
	# A bad actor record or a remote screenshot must not create an
	# imaginary portrait to pass a native story test.
	var forged: Dictionary = vendor.duplicate()
	forged["node"] = null
	world._open_actor_dialogue(forged)
	if world.dialogue_framing_active or \
			world.conversation_camera.diagnostics()["has_real_subject"]:
		_fail("A nonexisting citizen was framed as if physically present")
		return
	world._close_actor_dialogue()
	# Existing familiar orthographic controls must keep old centered UI.
	world._toggle_camera_mode()
	world._open_actor_dialogue(vendor)
	if world.dialogue_framing_active or world.dialogue.anchor_left > 0.23:
		_fail("Perspective-focused composition leaked into legacy orthographic gameplay")
		return
	world._close_actor_dialogue()
	if int(world.life.s["stats"]["money"]) != cash_before or \
			int(world.life.s["focus"]) != focus_before or \
			int(world.life.s["week"]) != week_before or \
			int(world.life.s["seed"]) != seed_before:
		_fail("Simply viewing a genuine NPC face changed a canonical finite life")
		return
	world.free()
	print("STAGE41 CONVERSATION FRAME PASS: physical living NPC camera, readable")
	print("side dialogue, restore orientation, no forged NPC, old isometric view,")
	print("zero cash, focus, week or random-seed change.")
	quit(0)
