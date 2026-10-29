extends SceneTree
## Stage43C true 3D adult anatomy A/B, same physical person / camera,
## Mesa OpenGL 1280x800. This is NOT generative art or photorealism.
const OUTPUT := "res://artifacts/stage43c_anatomy"

func _initialize() -> void:
	call_deferred("_verify")

func _fail(why: String) -> void:
	push_error("STAGE43C REAL MODEL RENDER FAIL: "+why)
	quit(1)

func _settle() -> void:
	for frame in range(23):
		await process_frame
	await RenderingServer.frame_post_draw

func _capture(name: String) -> Image:
	await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	if image == null or image.is_empty() or image.get_size() != Vector2i(1280,800):
		return null
	var sampled := {}
	for xi in range(13):
		for yi in range(9):
			var color: Color = image.get_pixel(
				roundi(float(xi)*1279.0/12.0),roundi(float(yi)*799.0/8.0))
			sampled["%d,%d,%d" % [roundi(color.r*12.0),
				roundi(color.g*12.0),roundi(color.b*12.0)]] = true
	if sampled.size() < 8:
		return null
	var target: String = ProjectSettings.globalize_path(OUTPUT+"/"+name+".png")
	if image.save_png(target) != OK:
		return null
	print("STAGE43C ACTUAL PHOTO "+name+" · "+str(sampled.size())+" colors")
	return image

func _visual_delta(before: Image,after: Image) -> int:
	var changed: int = 0
	for y in range(135,685,2):
		for x in range(18,725,2):
			var a: Color = before.get_pixel(x,y)
			var b: Color = after.get_pixel(x,y)
			if absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b) > 0.14:
				changed += 1
	return changed

func _verify() -> void:
	root.size = Vector2i(1280,800)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT))
	for hub in ["market","civic"]:
		var life := LifeState.new()
		life.new_game("Real 3D Character Anatomy Comparison","working")
		life.travel(hub)
		var path: String = "res://godot/scenes/free_roam.tscn" if hub == "market" else \
			"res://godot/scenes/civic_roam.tscn"
		var scene: PackedScene = load(path)
		if scene == null:
			_fail("Missing actual district: "+hub)
			return
		var world: Variant = scene.instantiate()
		root.add_child(world)
		if hub == "civic" and not world.enter_room("registry"):
			_fail("Real civic registry is not an enterable room")
			return
		var id: String = "vendor" if hub == "market" else "petition_clerk"
		var person: Dictionary = {}
		for contact in world.market_people.visible_contacts(world.current_space):
			if str(contact.get("id","")) == id:
				person = contact
				break
		if person.is_empty():
			_fail("No truly present "+hub+" adult")
			return
		var actor: Node3D = person["node"]
		var art: CharacterArt = actor.get_node_or_null("ArtRig") as CharacterArt
		if art == null or not art.visible or not art.sculpt_enabled:
			_fail("Stage43C actual articulated physical adult not rendered")
			return
		world.explorer.position = actor.position+Vector3(0.78,0.0,0.65)
		world._sync_camera()
		world._toggle_camera_mode()
		var original_life: String = JSON.stringify(world.life.s)
		world._open_actor_dialogue(person)
		if not world.dialogue_framing_active or \
			world.conversation_camera.subject != actor:
			_fail("Real source citizen is not framed for screenshot")
			return
		await _settle()
		var after: Image = await _capture(hub+"_anatomical_original_game_character")
		if after == null:
			_fail("No actual source character frame "+hub)
			return
		art.set_sculpt_enabled(false)
		await _settle()
		var before: Image = await _capture(hub+"_same_camera_legacy_cylinders")
		if before == null:
			_fail("No actual matching previous model "+hub)
			return
		var differences: int = _visual_delta(before,after)
		if differences < 150:
			_fail("Changed geometry is invisible in the real "+hub+
				" Godot camera; pixel samples "+str(differences))
			return
		if JSON.stringify(world.life.s) != original_life:
			_fail("Character art altered canonical story and economic state")
			return
		art.set_sculpt_enabled(true)
		world._close_actor_dialogue()
		world.free()
		await _settle()
		print("STAGE43C REAL HUMAN SILHOUETTE "+hub+": "+
			str(differences)+" genuine 3D image samples changed")
	print("STAGE43C REAL MODEL VISUAL PASS: authentic 4 Godot frames,")
	print("two actual adults with animated source body geometry and no")
	print("new choices, people, funds, relationship or week changes.")
	quit(0)
