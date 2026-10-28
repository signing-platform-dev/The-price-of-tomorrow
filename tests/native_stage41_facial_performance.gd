extends SceneTree
## Stage41 facial animation tests TRUE Godot mesh geometry on a real
## physical Market adult; nothing may edit an NPC's consent or life state.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(reason: String) -> void:
	push_error("STAGE41 FACE FAIL: "+reason)
	quit(1)

func _visible_vendor(world: Variant) -> Dictionary:
	for person in world.market_people.visible_contacts("outdoor"):
		if str(person.get("id","")) == "vendor":
			return person
	return {}

func _verify() -> void:
	var life := LifeState.new()
	life.new_game("Facial QA Witness","working")
	life.travel("market")
	var packed: PackedScene = load("res://godot/scenes/free_roam.tscn")
	var world: Variant = packed.instantiate()
	root.add_child(world)
	var record: Dictionary = _visible_vendor(world)
	if record.is_empty():
		_fail("No actual living Market seller")
		return
	var person: Node3D = record["node"]
	var model: CharacterArt = person.get_node_or_null("ArtRig") as CharacterArt
	if model == null or not model.visible or not model.rig_ready():
		_fail("The actual procedural adult art rig was not available")
		return
	var saved_seed: int = int(world.life.s["seed"])
	var saved_money: int = int(world.life.s["stats"]["money"])
	var saved_week: int = int(world.life.s["week"])
	var saved_focus: int = int(world.life.s["focus"])
	var original_parts: Array[Dictionary] = []
	for part in model.head.get_children():
		if part is MeshInstance3D and (str(part.name).begins_with("Eye") or \
				str(part.name).begins_with("Brow") or str(part.name) == "Mouth"):
			original_parts.append({"part":part,"scale":part.scale,
				"rotation":part.rotation,"position":part.position})
	if original_parts.size() != 5:
		_fail("Adult face nodes missing expected distinct Eyes/Brows/Mouth; counted "+
			str(original_parts.size())+" in "+str(model.head.get_children().map(
			func(node: Node) -> String: return str(node.name))))
		return
	var lids := 0
	var ears := 0
	for part in model.head.get_children():
		if str(part.name).begins_with("UpperEyelid"):
			lids += 1
		if str(part.name).begins_with("Ear"):
			ears += 1
	if lids != 2 or ears != 2:
		_fail("Original face geometry lacks true native adult eyelid/ear details")
		return
	world.explorer.position = person.position+Vector3(0.75,0.0,0.65)
	world._sync_camera()
	world._toggle_camera_mode()
	world._open_actor_dialogue(record)
	var performance: ConversationPerformance = world.conversation_performance
	if not world.dialogue_framing_active or not performance.active or \
			not performance.face.running:
		_fail("The authentic, physically approached NPC has no live facial driver")
		return
	if performance.face.diagnostics()["real_eye_meshes"] != 2 or \
			performance.face.diagnostics()["real_brow_meshes"] != 2:
		_fail("Real geometry was replaced by decorative text or a fake portrait")
		return
	var eye: MeshInstance3D
	var brow: MeshInstance3D
	var mouth: MeshInstance3D
	for part in model.head.get_children():
		if str(part.name).begins_with("Eye") and eye == null:
			eye = part
		if str(part.name).begins_with("Brow") and brow == null:
			brow = part
		if part.name == "Mouth":
			mouth = part
	var base_eye: Vector3 = eye.scale
	var base_brow: Vector3 = brow.rotation
	var base_mouth: Vector3 = mouth.scale
	# Set a deterministically reachable phase rather than waiting for a
	# random blink or running any background engine time.
	performance.face.elapsed = 2.0*performance.face.blink_period- \
		performance.face.blink_offset-0.04
	performance.face.advance(0.06,"listening",0.0)
	if eye.scale.y >= base_eye.y*0.30 or \
			int(performance.face.diagnostics()["blink_observed_frames"]) < 1:
		_fail("An actual mesh eye never closed visibly during a real blink")
		return
	performance.face.advance(0.24,"listening",0.0)
	if eye.scale.distance_to(base_eye) > 0.0001:
		_fail("Eyelid blink did not reopen to its original adult geometry")
		return
	performance.react("challenge",true)
	performance.advance(0.20)
	if brow.rotation.distance_to(base_brow) < 0.01 or \
			mouth.scale.distance_to(base_mouth) < 0.02 or \
			performance.face.diagnostics()["expression_frames"] < 1:
		_fail("Actual challenge failed to animate real brow/mouth geometry")
		return
	performance.advance(0.10,true)
	if eye.scale.distance_to(base_eye) > 0.0001 or \
			brow.rotation.distance_to(base_brow) > 0.0001 or \
			mouth.scale.distance_to(base_mouth) > 0.0001:
		_fail("Reduced-motion did not restore exact static facial geometry")
		return
	performance.react("request",false)
	if performance.cue != "guarded":
		_fail("Rejected action invented another emotional response")
		return
	world._close_actor_dialogue()
	for entry in original_parts:
		var original: MeshInstance3D = entry["part"]
		if original.scale.distance_to(entry["scale"]) > 0.0001 or \
				original.rotation.distance_to(entry["rotation"]) > 0.0001 or \
				original.position.distance_to(entry["position"]) > 0.0001:
			_fail("Closing a human encounter permanently disfigured the NPC")
			return
	if performance.face.running or \
			int(world.life.s["seed"]) != saved_seed or \
			int(world.life.s["stats"]["money"]) != saved_money or \
			int(world.life.s["week"]) != saved_week or \
			int(world.life.s["focus"]) != saved_focus:
		_fail("Facial performance altered time, cash, seed or kept running")
		return
	world.free()
	print("STAGE41 FACE PASS: real adult 3D eyelids, deterministic actual eye blink,")
	print("real brow/mouth cues, reduced-motion original pose, reversible exit,")
	print("no fake NPC assent or finance/time/seed change.")
	quit(0)
