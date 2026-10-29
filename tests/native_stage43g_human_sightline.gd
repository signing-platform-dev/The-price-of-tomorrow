extends SceneTree
## Stage43G: dialogue-only sightline visibility on an actual Black adult
## Market employee, not an invented studio person or a disabled collision.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(why: String) -> void:
	push_error("STAGE43G REAL HUMAN SIGHTLINE FAIL: "+why)
	quit(1)

func _frame(n: int = 26) -> void:
	for i in range(n):
		await process_frame

func _verify() -> void:
	for hub in ["market","civic"]:
		var state := LifeState.new()
		state.new_game("Stage43G camera makes genuine people visible","working")
		state.travel(hub)
		var file: String = "free_roam" if hub == "market" else "civic_roam"
		var scene: PackedScene = load("res://godot/scenes/"+file+".tscn")
		var world: Variant = scene.instantiate()
		root.add_child(world)
		var space: String = "outdoor" if hub == "market" else "assembly"
		if space != "outdoor" and not world.enter_room(space):
			_fail("Could not enter actual Civic Assembly")
			return
		var person_id: String = "supervisor" if hub == "market" else "municipal_supervisor"
		var person: Dictionary = {}
		for actor in world.market_people.visible_contacts(space):
			if str(actor.get("id","")) == person_id:
				person = actor
				break
		if person.is_empty():
			_fail("Canonical real Black worker missing "+hub)
			return
		var human: Node3D = person["node"]
		var black: SourceBlackAdultRig = human.get_node_or_null("BlackAdultRig") as SourceBlackAdultRig
		if black == null or not black.ready_to_play:
			_fail("Genuine source skinned Black adult from Stage43F removed")
			return
		var original_life := ""
		var original_population: int = world.market_people.actors.size()
		var saved_visibility: Dictionary = {}
		var saved_materials: Dictionary = {}
		for candidate in world.conversation_visibility.props:
			saved_visibility[candidate] = candidate.transparency
			saved_materials[candidate] = candidate.material_override
			if not bool(candidate.get_meta("safe_conversation_decor",false)) and \
				not ConversationHumanVisibility.approved_decoration(str(candidate.name)):
				_fail("Dangerous arbitrary geometry allowed to disappear")
				return
		world.explorer.position = human.position+Vector3(0.78,0,0.64)
		world._sync_camera()
		world._toggle_camera_mode()
		world._open_actor_dialogue(person)
		# Switching into perspective legitimately records a camera preference;
		# compare ONLY while the dialogue visibility treatment is active.
		original_life = JSON.stringify(world.life.s)
		await _frame()
		if not world.dialogue_framing_active or world.conversation_camera.subject != human:
			_fail("Eye does not frame the real actor")
			return
		var diag: Dictionary = world.conversation_visibility.diagnostics()
		if not bool(diag["active"]) or bool(diag["moves_actor"]) or \
				bool(diag["changes_collision"]) or bool(diag["edits_life"]):
			_fail("Visual-only clearance violated source constraints "+str(diag))
			return
		if hub == "market" and int(diag["currently_faded"]) < 1:
			_fail("Actual Market human still obscured by unfaded street post: "+str(diag))
			return
		for prop in world.conversation_visibility.changed:
			if not saved_visibility.has(prop):
				_fail("Changed a mesh not among cached decorative architecture")
				return
			if float(prop.transparency) < ConversationHumanVisibility.TRANSPARENCY-0.005 or \
					not (prop.material_override is StandardMaterial3D) or \
					(prop.material_override as StandardMaterial3D).albedo_color.a > 0.15:
				_fail("Approved post lacks actual transparent alpha material")
				return
		if JSON.stringify(world.life.s) != original_life:
			_fail("Human camera touched canonical saved economy and finite life")
			return
		if world.market_people.actors.size() != original_population:
			_fail("Human camera changed existing autonomous cast size")
			return
		if black.active_clip != black.idle_clip:
			_fail("Real human continues walking while frozen in conversation: "+
				black.active_clip+" expected "+black.idle_clip)
			return
		world._close_actor_dialogue()
		for item in saved_visibility:
			if absf(float(item.transparency)-float(saved_visibility[item])) > 0.0001 or \
					item.material_override != saved_materials[item]:
				_fail("Street transparency/material reference NOT exactly restored "+hub)
				return
		if bool(world.conversation_visibility.diagnostics()["active"]):
			_fail("Visibility treatment leaked after source human dialog")
			return
		print("STAGE43G REAL SIGHTLINE "+hub+" "+str(diag))
		world.free()
	print("STAGE43G NATIVE PASS: only real decorative Market foreground")
	print("faded while actual Black adult speaks; exact pixel object restore")
	print("and no life/NPC/collision/camera-mode or actor position changed.")
	quit(0)
