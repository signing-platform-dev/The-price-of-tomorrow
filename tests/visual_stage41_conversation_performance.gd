extends SceneTree
## Genuine software-Mesa evidence, NOT AI-generated faces or screenshots.
## Measures actual camera-projected NPC height and real 3D framebuffer.
const OUT := "res://artifacts/stage41_performance"

func _initialize() -> void:
	call_deferred("_verify")

func _fail(why: String) -> void:
	push_error("STAGE41 PERFORMANCE VISUAL FAIL: "+why)
	quit(1)

func _settle() -> void:
	for i in range(25):
		await process_frame
	await RenderingServer.frame_post_draw

func _frame(label: String) -> Image:
	await RenderingServer.frame_post_draw
	var pixels: Image = root.get_texture().get_image()
	if pixels == null or pixels.is_empty() or \
			pixels.get_width() < 1000 or pixels.get_height() < 650:
		return null
	var palettes := {}
	for i in range(12):
		for j in range(9):
			var c: Color = pixels.get_pixel(
				int(float(i)*(pixels.get_width()-1)/11.0),
				int(float(j)*(pixels.get_height()-1)/8.0))
			palettes["%d:%d:%d" % [
				roundi(c.r*11.0),roundi(c.g*11.0),roundi(c.b*11.0)]] = true
	if palettes.size() < 7:
		return null
	if pixels.save_png(ProjectSettings.globalize_path(OUT+"/"+label+".png")) != OK:
		return null
	print("STAGE41 PERFORMANCE FRAME: "+label)
	return pixels

func _body_height(camera: Camera3D, actor: Node3D) -> float:
	return camera.unproject_position(actor.global_position+
		Vector3(0,1.90,0)).distance_to(
		camera.unproject_position(actor.global_position+Vector3(0,0.05,0)))

func _verify() -> void:
	root.size = Vector2i(1280,800)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	for hub in ["market","civic"]:
		var life := LifeState.new()
		life.new_game("True Human Performance","working")
		life.travel(hub)
		var path := "res://godot/scenes/free_roam.tscn" if hub == "market" else \
			"res://godot/scenes/civic_roam.tscn"
		var scene: PackedScene = load(path)
		if scene == null:
			_fail("Missing actual adult's live district "+hub)
			return
		var world: Variant = scene.instantiate()
		root.add_child(world)
		if hub == "civic" and not world.enter_room("registry"):
			_fail("Cannot enter real Civic registry")
			return
		var actor: Dictionary = {}
		for a in world.market_people.visible_contacts(world.current_space):
			if hub == "market" and str(a.get("id","")) == "vendor":
				actor = a
				break
			if hub == "civic" and str(a.get("id","")) == "petition_clerk":
				actor = a
				break
		if actor.is_empty():
			_fail("No real physically present clerk "+hub)
			return
		var person: Node3D = actor["node"]
		world.explorer.position = person.position+Vector3(0.80,0.0,0.62)
		world._sync_camera()
		world._toggle_camera_mode()
		var saved_cash: int = int(world.life.s["stats"]["money"])
		var saved_focus: int = int(world.life.s["focus"])
		var saved_week: int = int(world.life.s["week"])
		await _settle()
		var wide_height: float = _body_height(world.camera,person)
		var before: Image = await _frame(hub+"_real_person_before")
		if before == null:
			_fail("Cannot render original real citizen")
			return
		world._open_actor_dialogue(actor)
		if not world.dialogue_framing_active or not world.conversation_performance.active:
			_fail("Real dialogue did not open on genuine actor")
			return
		await _settle()
		var close_height: float = _body_height(world.camera,person)
		var close: Image = await _frame(hub+"_closer_actual_conversation")
		if close == null:
			_fail("Cannot render camera framing with actor and live UI")
			return
		var different := 0
		for y in range(178,653,5):
			for x in range(40,610,5):
				var a: Color = before.get_pixel(x,y)
				var b: Color = close.get_pixel(x,y)
				if absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b) > 0.23:
					different += 1
		# This is a test of real person size in frame, NOT just pixels
		# from moving a dark dialogue panel.
		if different < 800 or close_height < wide_height*1.30:
			_fail("Person is not actually closer after dialog: "+hub+
				" scene samples "+str(different)+" height "+str(wide_height)+
				" -> "+str(close_height))
			return
		var projected: Vector2 = world.camera.unproject_position(
			person.global_position+Vector3(0,1.0,0))
		if projected.x < 15.0 or projected.x > 660.0 or \
				projected.y < 95.0 or projected.y > 715.0:
			_fail("The real person left the visible left-of-panel conversation space: "+str(projected))
			return
		var art: CharacterArt = person.get_node_or_null("ArtRig") as CharacterArt
		if art != null and art.visible:
			world.conversation_performance.react("listen",true)
			world.conversation_performance.advance(0.30)
			await _settle()
			if await _frame(hub+"_actual_reaction_gesture") == null:
				_fail("Real animated gesture could not render")
				return
		if int(world.life.s["stats"]["money"]) != saved_cash or \
				int(world.life.s["focus"]) != saved_focus or \
				int(world.life.s["week"]) != saved_week:
			_fail("Cinematic physical scene charged real time or cash")
			return
		print("STAGE41 PERFORMANCE PIXELS "+hub+": "+str(different)+
			" scene, real NPC height "+str(wide_height)+" to "+str(close_height))
		world._close_actor_dialogue()
		world.free()
		await _settle()
	print("STAGE41 PERFORMANCE VISUAL PASS: actually larger live Market/Civic NPCs and rendered response postures.")
	quit(0)
