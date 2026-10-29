extends SceneTree
## Stage43F final integration: same canonical Market/Civic worker in the
## existing Godot world with/without the new Black adult. Require actual
## new-person visibility against a separately captured empty background.
const OUT := "res://artifacts/stage43f_integrated_black_workers"
const CASES := [
	{"hub":"market","scene":"free_roam","space":"outdoor","id":"supervisor"},
	{"hub":"civic","scene":"civic_roam","space":"assembly","id":"municipal_supervisor"}
]

func _initialize() -> void:
	call_deferred("_verify")

func _fail(message: String) -> void:
	push_error("STAGE43F INTEGRATED BLACK PEOPLE FAIL: "+message)
	quit(1)

func _settle(frames: int = 19) -> void:
	for n in range(frames):
		await process_frame
	await RenderingServer.frame_post_draw

func _photo(name: String = "") -> Image:
	await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	if image == null or image.is_empty() or image.get_size() != Vector2i(1280,800):
		return null
	if not name.is_empty():
		if image.save_png(ProjectSettings.globalize_path(OUT+"/"+name+".png")) != OK:
			return null
	return image

func _difference(a: Image,b: Image) -> int:
	var pixels := 0
	for y in range(108,710,3):
		for x in range(24,715,3):
			var one: Color = a.get_pixel(x,y)
			var two: Color = b.get_pixel(x,y)
			if (absf(one.r-two.r)+absf(one.g-two.g)+absf(one.b-two.b)) > 0.20:
				pixels += 1
	return pixels

func _verify() -> void:
	root.size = Vector2i(1280,800)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	for entry in CASES:
		var hub: String = str(entry["hub"])
		var state := LifeState.new()
		state.new_game("Original Black adult integration screenshot test","working")
		state.travel(hub)
		var scene: PackedScene = load("res://godot/scenes/"+str(entry["scene"])+".tscn")
		if scene == null:
			_fail("Real playable scene unavailable "+hub)
			return
		var world: Variant = scene.instantiate()
		root.add_child(world)
		var space: String = str(entry["space"])
		if space != "outdoor" and not world.enter_room(space):
			_fail("Physically valid Civic Assembly room inaccessible")
			return
		var person: Dictionary = {}
		for candidate in world.market_people.visible_contacts(space):
			if str(candidate.get("id","")) == str(entry["id"]):
				person = candidate
				break
		if person.is_empty():
			_fail("Original community person missing "+str(entry["id"]))
			return
		var center: Node3D = person["node"]
		var black: SourceBlackAdultRig = center.get_node_or_null("BlackAdultRig") as SourceBlackAdultRig
		var fallback: CharacterArt = center.get_node_or_null("ArtRig") as CharacterArt
		if black == null or not black.ready_to_play or fallback == null or fallback.visible:
			_fail("Real source Black adult not present on original canonical staff")
			return
		world.explorer.position = center.position + Vector3(0.78,0,0.64)
		world._sync_camera()
		world._toggle_camera_mode()
		var original_state: String = JSON.stringify(world.life.s)
		world._open_actor_dialogue(person)
		if not world.dialogue_framing_active or world.conversation_camera.subject != center:
			_fail("Actual source Black worker's close-up is not physically framed")
			return
		await _settle()
		var source: Image = await _photo(hub+"_real_black_worker")
		if source == null:
			_fail("Real source person could not be photographed "+hub)
			return
		black.visible = false
		await _settle(4)
		var empty: Image = await _photo()
		fallback.visible = true
		await _settle()
		var previous: Image = await _photo(hub+"_original_procedural_worker")
		if previous == null or empty == null:
			_fail("No real previous source figure for meaningful comparison")
			return
		var proof: int = _difference(source,empty)
		var change: int = _difference(source,previous)
		if proof < 350 or change < 350:
			_fail("Real Black adult was not visible INSTEAD of disappearing in "+
				hub+"; actual pixels vs empty "+str(proof)+
				", vs original "+str(change))
			return
		if JSON.stringify(world.life.s) != original_state:
			_fail("Original Black person's art changed economy/focus/calendar/NPCs")
			return
		black.visible = true
		fallback.visible = false
		world._close_actor_dialogue()
		world.free()
		await _settle(4)
		print("STAGE43F REAL SOURCE BLACK "+hub+": visible-vs-empty "+str(proof)+
			" changed-vs-original "+str(change)+
			" source animated "+str(black.active_clip) if is_instance_valid(black) else
			"STAGE43F after source cleaned")
	print("STAGE43F INTEGRATION PIXEL PASS: authentic BLACK Market and Civic")
	print("worker in real game, original people and original life unchanged,")
	print("4 source screenshots, explicit no-human negative controls.")
	quit(0)
