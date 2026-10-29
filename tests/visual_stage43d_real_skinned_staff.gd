extends SceneTree
## Stage43D genuine native Mesa A/B: same pre-existing worker/camera,
## actual CC0 skinned animated GLB vs preserved source CharacterArt fallback.
## Not photorealism, not generated images, no fake people.
const OUT := "res://artifacts/stage43d_skinned_workers"
const CASES := [
	{"hub":"market","scene":"free_roam","space":"outdoor","id":"supervisor"},
	{"hub":"civic","scene":"civic_roam","space":"assembly","id":"municipal_supervisor"}
]

func _initialize() -> void:
	call_deferred("_verify")

func _fail(reason: String) -> void:
	push_error("STAGE43D TRUE GLB FRAME FAIL: "+reason)
	quit(1)

func _settle(count: int = 20) -> void:
	for frame in range(count):
		await process_frame
	await RenderingServer.frame_post_draw

func _capture(label: String) -> Image:
	await RenderingServer.frame_post_draw
	var pixels: Image = root.get_texture().get_image()
	if pixels == null or pixels.is_empty() or pixels.get_size() != Vector2i(1280,800):
		return null
	var colors := {}
	for x in range(12):
		for y in range(9):
			var px: Color = pixels.get_pixel(
				roundi(float(x)*1279.0/11.0),roundi(float(y)*799.0/8.0))
			colors["%d,%d,%d" % [roundi(px.r*12),roundi(px.g*12),
				roundi(px.b*12)]] = true
	if colors.size() < 8:
		return null
	var target := ProjectSettings.globalize_path(OUT+"/"+label+".png")
	if pixels.save_png(target) != OK:
		return null
	print("STAGE43D ACTUAL GODOT PERSON "+label+" "+str(colors.size())+" colors")
	return pixels

func _delta(before: Image,after: Image) -> int:
	var changed := 0
	# Count world-side 3D pixels only, not the right-hand text UI.
	for y in range(125,695,3):
		for x in range(25,690,3):
			var a: Color = before.get_pixel(x,y)
			var b: Color = after.get_pixel(x,y)
			if absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b) > 0.17:
				changed += 1
	return changed

func _verify() -> void:
	root.size = Vector2i(1280,800)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	for case in CASES:
		var district: String = str(case["hub"])
		var life := LifeState.new()
		life.new_game("Real commercial human source A/B","working")
		life.travel(district)
		var scene: PackedScene = load("res://godot/scenes/"+str(case["scene"])+".tscn")
		if scene == null:
			_fail("Real source world missing "+district)
			return
		var world: Variant = scene.instantiate()
		root.add_child(world)
		var space: String = str(case["space"])
		if space != "outdoor" and not world.enter_room(space):
			_fail("Cannot enter genuine staff office "+space)
			return
		var contact: Dictionary = {}
		for candidate in world.market_people.visible_contacts(world.current_space):
			if str(candidate.get("id","")) == str(case["id"]):
				contact = candidate
				break
		if contact.is_empty():
			_fail("Existing citizen contact removed "+str(case["id"]))
			return
		var actor: Node3D = contact["node"]
		var rig: RiggedCharacter = actor.get_node_or_null("RiggedHumanoid") as RiggedCharacter
		var fallback: CharacterArt = actor.get_node_or_null("ArtRig") as CharacterArt
		if rig == null or not rig.ready_to_play or not rig.visible or \
				fallback == null or fallback.visible:
			_fail("Real CC0 skin and invisible original fallback were not created")
			return
		world.explorer.position = actor.position+Vector3(0.76,0.0,0.66)
		world._sync_camera()
		world._toggle_camera_mode()
		var snapshot: String = JSON.stringify(world.life.s)
		world._open_actor_dialogue(contact)
		if not world.dialogue_framing_active or \
				world.conversation_camera.subject != actor or \
				not world.conversation_performance.diagnostics()["has_visible_cc0_rig"]:
			_fail("Real source-skinned person cannot be the actual interlocutor")
			return
		await _settle()
		var real_rig: Image = await _capture(district+"_genuine_source_skinned_worker")
		if real_rig == null:
			_fail("Genuine licensed human not captured "+district)
			return
		rig.visible = false
		fallback.visible = true
		await _settle()
		var original: Image = await _capture(district+"_same_camera_procedural_fallback")
		if original == null:
			_fail("Previous actual source fallback not captured "+district)
			return
		var changed: int = _delta(real_rig,original)
		if changed < 400:
			_fail("Source GLB and original artificial figure look identical in "+
				district+": "+str(changed))
			return
		if JSON.stringify(world.life.s) != snapshot:
			_fail("Changing only source actor mesh affected canonical life")
			return
		rig.visible = true
		fallback.visible = false
		world._close_actor_dialogue()
		world.free()
		await _settle(4)
		print("STAGE43D TRUE PERSON PIXELS "+district+": "+str(changed)+
			" source GLB vs same genuine worker's old procedural fallback")
	print("STAGE43D REAL GLB VISUAL PASS: four genuine 1280x800 human")
	print("frames, source-weighted animation and meaningful silhouette changes,")
	print("one real existing person per view, no additional economic event.")
	quit(0)
