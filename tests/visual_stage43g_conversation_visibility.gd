extends SceneTree
## Four genuine same-camera Godot 3D dialogue frames:
## real Market/Civic source Black adult and foreground market post faded A/B.
const OUT := "res://artifacts/stage43g_conversation_visibility"
const CASES := [
	{"hub":"market","scene":"free_roam","space":"outdoor","actor":"supervisor"},
	{"hub":"civic","scene":"civic_roam","space":"assembly","actor":"municipal_supervisor"}
]

func _initialize() -> void:
	call_deferred("_verify")

func _fail(why: String) -> void:
	push_error("STAGE43G ACTUAL SIGHTLINE FRAME FAIL: "+why)
	quit(1)

func _settle(n: int = 22) -> void:
	for i in range(n):
		await process_frame
	await RenderingServer.frame_post_draw

func _capture(label: String) -> Image:
	await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	if image == null or image.is_empty() or image.get_size() != Vector2i(1280,800):
		return null
	if image.save_png(ProjectSettings.globalize_path(OUT+"/"+label+".png")) != OK:
		return null
	return image

func _changed(a: Image,b: Image) -> int:
	var changed := 0
	for y in range(130,690,2):
		for x in range(20,725,2):
			var p: Color = a.get_pixel(x,y)
			var q: Color = b.get_pixel(x,y)
			if absf(p.r-q.r)+absf(p.g-q.g)+absf(p.b-q.b) > 0.12:
				changed += 1
	return changed

func _verify() -> void:
	root.size = Vector2i(1280,800)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	for item in CASES:
		var hub: String = str(item["hub"])
		var life := LifeState.new()
		life.new_game("Stage43G genuine Black-person conversation photograph","working")
		life.travel(hub)
		var world: Variant = load("res://godot/scenes/"+str(item["scene"])+".tscn").instantiate()
		root.add_child(world)
		var space: String = str(item["space"])
		if space != "outdoor" and not world.enter_room(space):
			_fail("Actual municipal assembly missing")
			return
		var contact: Dictionary = {}
		for actor in world.market_people.visible_contacts(space):
			if str(actor.get("id","")) == str(item["actor"]):
				contact = actor
				break
		if contact.is_empty():
			_fail("Actual paid worker disappeared")
			return
		var person: Node3D = contact["node"]
		var appearance: SourceBlackAdultRig = person.get_node_or_null("BlackAdultRig") as SourceBlackAdultRig
		if appearance == null or not appearance.ready_to_play:
			_fail("No actual source-textured Black adult in "+hub)
			return
		world.explorer.position = person.position+Vector3(0.78,0,0.64)
		world._sync_camera()
		world._toggle_camera_mode()
		world._open_actor_dialogue(contact)
		# Camera-mode switch itself is permitted to save visual preferences.
		# Snapshot only AFTER actual dialogue opens, then isolate the aid.
		var before: String = JSON.stringify(world.life.s)
		if not world.dialogue_framing_active or world.conversation_camera.subject != person:
			_fail("Real close-up missing")
			return
		await _settle()
		var observation: Dictionary = world.conversation_visibility.diagnostics()
		if hub == "market" and int(observation["currently_faded"]) < 1:
			_fail("Market obstruction did not fade in REAL rendering "+str(observation))
			return
		var shown: Image = await _capture(hub+"_marker_softened_black_person_visible")
		if shown == null:
			_fail("No real Godot framebuffer with improved Market person")
			return
		world.conversation_visibility.set_visual_aid_enabled(false)
		await _settle(9)
		var original: Image = await _capture(hub+"_original_obstruction_unfaded")
		if original == null:
			_fail("No identical uncorrected camera screenshot")
			return
		var change: int = _changed(shown,original)
		if hub == "market" and change < 20:
			_fail("Market marker alpha did not visibly change real pixels "+str(change))
			return
		if JSON.stringify(world.life.s) != before:
			_fail("Invisible observer or obstruction test changed money/time/job")
			return
		world.conversation_visibility.set_visual_aid_enabled(true)
		await _settle(3)
		world._close_actor_dialogue()
		if int(world.conversation_visibility.diagnostics()["currently_faded"]) != 0:
			_fail("Faded post remained dim after dialogue closure")
			return
		print("STAGE43G ACTUAL HUMAN FRAME "+hub+" actual post pixels "+
			str(change)+" source skinned Black actor still present")
		world.free()
		await _settle(4)
	print("STAGE43G FOUR REAL GODOT SCREENSHOTS PASS: same actual people,")
	print("same scene, same positions, direct before/after decorative post,")
	print("untouched source finances and exact post restore on closure.")
	quit(0)
