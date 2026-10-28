extends SceneTree
## Stage 41 authentic real CharacterArt gestures, F8/F9 camera regression,
## consent-independent body language, and live NPC availability closure.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(message: String) -> void:
	push_error("STAGE41 PERFORMANCE FAIL: "+message)
	quit(1)

func _find(world: Variant, id: String, space: String = "outdoor") -> Dictionary:
	for actor in world.market_people.visible_contacts(space):
		if str(actor.get("id","")) == id:
			return actor
	return {}

func _verify() -> void:
	var start := LifeState.new()
	start.new_game("Witnessed gestures","working")
	start.travel("market")
	var world: Variant = load("res://godot/scenes/free_roam.tscn").instantiate()
	root.add_child(world)
	var vendor: Dictionary = _find(world,"vendor")
	if vendor.is_empty() or vendor.get("node") == null:
		_fail("Expected a true on-duty Market character")
		return
	var real_person: Node3D = vendor["node"]
	var rig: CharacterArt = real_person.get_node_or_null("ArtRig") as CharacterArt
	if rig == null or not rig.visible or not rig.rig_ready():
		_fail("Actual original procedural adult visual rig unavailable")
		return
	world.explorer.position = real_person.position+Vector3(0.76,0.0,0.68)
	world._sync_camera()
	world._toggle_camera_mode()
	var cash: int = int(world.life.s["stats"]["money"])
	var focus: int = int(world.life.s["focus"])
	var week: int = int(world.life.s["week"])
	var seed: int = int(world.life.s["seed"])
	var yaw: float = real_person.rotation.y
	var original_pitch: Vector3 = rig.head.rotation
	var nameplate: Label3D
	for node in real_person.get_children():
		if node is Label3D:
			nameplate = node
	if nameplate == null or not nameplate.visible:
		_fail("Real contact's navigation nameplate is missing before dialog")
		return
	world._open_actor_dialogue(vendor)
	if nameplate.visible:
		_fail("Oversized floating character nameplate still covers actual close-up")
		return
	var data: Dictionary = world.stage41_conversation_frame_diagnostics()
	if not bool(data["focused"]) or not bool(data["real_subject_in_range"]) or \
			not bool(data["gesture"]["active"]) or \
			not bool(data["gesture"]["has_visible_procedural_art"]) or \
			not is_equal_approx(world.camera.fov,57.0) or \
			world.camera.position.z > 5.1 or \
			world.dialogue.anchor_left < 0.50:
		_fail("Real person dialog did not enable close camera and live procedural gestures")
		return
	world.conversation_performance.advance(0.17)
	if rig.head.rotation.distance_to(original_pitch) < 0.002:
		_fail("Active actually present NPC had no listening head movement")
		return
	world.conversation_performance.react("challenge",true)
	world.conversation_performance.advance(0.24)
	if world.conversation_performance.cue != "guarded" or \
			world.conversation_performance.reaction_count != 1 or \
			absf(rig.left_arm.rotation.x) < 0.06:
		_fail("Physically animated questioning posture not applied to real arms")
		return
	var count: int = world.conversation_performance.reaction_count
	world.conversation_performance.react("request",false)
	if world.conversation_performance.reaction_count != count or \
			world.conversation_performance.cue != "guarded":
		_fail("Declined/forbidden action created a fake successful gesture")
		return
	world.conversation_performance.advance(0.1,true)
	if rig.head.rotation.distance_to(original_pitch) > 0.001 or \
			rig.left_arm.rotation.length() > 0.01:
		_fail("Reduced-motion mode should genuinely restore still visual pose")
		return
	# A shift ending is not a paid action. It MUST invalidate the same
	# living clerk rather than leave stale interactive decisions onscreen.
	world.market_people.set_shift(2)
	world._process(0.17)
	if world.dialogue.visible or world.dialogue_framing_active or \
			world.conversation_performance.active or \
			world.conversation_camera.active or not nameplate.visible or \
			not is_equal_approx(world.camera.fov,54.0) or \
			not is_equal_approx(real_person.rotation.y,yaw):
		_fail("End of staff shift failed to close the no-longer-physical conversation")
		return
	if int(world.life.s["stats"]["money"]) != cash or \
			int(world.life.s["focus"]) != focus or \
			int(world.life.s["week"]) != week or \
			int(world.life.s["seed"]) != seed:
		_fail("Camera or gesture created a false canonical economic/state event")
		return
	# Old isometric and the inherited physical actor restrictions remain.
	world.market_people.set_shift(0)
	world._toggle_camera_mode()
	world._open_actor_dialogue(_find(world,"vendor"))
	if world.dialogue_framing_active or world.conversation_performance.active or \
			world.camera.projection != Camera3D.PROJECTION_ORTHOGONAL:
		_fail("Stage41 gesture runtime leaked into original orthographic layout")
		return
	world._close_actor_dialogue()
	world.free()
	print("STAGE41 PERFORMANCE PASS: real adult articulated gestures, response cues,")
	print("reduced-motion stillness, true closer native perspective, expired-shift")
	print("automatic closure, old isometric compatibility, zero false cash/time.")
	quit(0)
