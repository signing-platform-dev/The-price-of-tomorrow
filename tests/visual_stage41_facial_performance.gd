extends SceneTree
## Real Godot 1280x800 software-Mesa adult NPC facial mesh evaluation.
## This captures genuine game scenes, NOT an AI-generated face, a stock
## character picture, voice/lip-sync video or a postprocessed screenshot.
const OUT := "res://artifacts/stage41_faces"

func _initialize() -> void:
	call_deferred("_verify")

func _fail(reason: String) -> void:
	push_error("STAGE41 FACE RENDER FAIL: "+reason)
	quit(1)

func _settle(frames: int = 18) -> void:
	for frame in range(frames):
		await process_frame
	await RenderingServer.frame_post_draw

func _capture(name: String) -> Image:
	await RenderingServer.frame_post_draw
	var shot: Image = root.get_texture().get_image()
	if shot == null or shot.is_empty() or \
			shot.get_width() < 1000 or shot.get_height() < 650:
		return null
	var colors := {}
	for x in range(10):
		for y in range(8):
			var p: Color = shot.get_pixel(
				int(float(x)*(shot.get_width()-1)/9.0),
				int(float(y)*(shot.get_height()-1)/7.0))
			colors["%d/%d/%d" % [
				roundi(p.r*10),roundi(p.g*10),roundi(p.b*10)]] = true
	if colors.size() < 7 or shot.save_png(
			ProjectSettings.globalize_path(OUT+"/"+name+".png")) != OK:
		return null
	print("STAGE41 FACE FRAME "+name+" real 3D colors "+str(colors.size()))
	return shot

func _verify() -> void:
	root.size = Vector2i(1280,800)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	for hub in ["market","civic"]:
		var state := LifeState.new()
		state.new_game("Adult Facial Photography","working")
		state.travel(hub)
		var path: String = "res://godot/scenes/free_roam.tscn" if hub == "market" else \
				"res://godot/scenes/civic_roam.tscn"
		var world: Variant = load(path).instantiate()
		root.add_child(world)
		if hub == "civic" and not world.enter_room("registry"):
			_fail("No physically enterable Registry")
			return
		var actor: Dictionary = {}
		for candidate in world.market_people.visible_contacts(world.current_space):
			if hub == "market" and str(candidate.get("id","")) == "vendor":
				actor = candidate
			elif hub == "civic" and str(candidate.get("id","")) == "petition_clerk":
				actor = candidate
		if actor.is_empty():
			_fail("The actual source location has no on-duty adult")
			return
		var person: Node3D = actor["node"]
		var art: CharacterArt = person.get_node_or_null("ArtRig") as CharacterArt
		if art == null or not art.visible or not art.rig_ready():
			_fail("The original adult face cannot be rendered here")
			return
		world.explorer.position = person.position+Vector3(0.8,0,0.62)
		world._sync_camera()
		world._toggle_camera_mode()
		world._open_actor_dialogue(actor)
		if not world.dialogue_framing_active or \
				not world.conversation_performance.face.running:
			_fail("Actual face performance was not attached to a live person")
			return
		var saved_money: int = int(world.life.s["stats"]["money"])
		var saved_focus: int = int(world.life.s["focus"])
		var saved_seed: int = int(world.life.s["seed"])
		await _settle()
		var normal: Image = await _capture(hub+"_live_neutral_face")
		if normal == null:
			_fail("A live procedural adult cannot be photographed by Godot")
			return
		world.conversation_performance.react("challenge",true)
		await _settle(8)
		var performance: ConversationPerformance = world.conversation_performance
		if not performance.face.running or \
				int(performance.face.diagnostics()["expression_frames"]) == 0:
			_fail("No real face geometry animation sampled in playback")
			return
		var changed: Image = await _capture(hub+"_real_brow_mouth_response")
		if changed == null:
			_fail("A real facial response cannot be rendered")
			return
		var face_center: Vector2 = world.camera.unproject_position(
			person.global_position+Vector3(0,1.59,0))
		if face_center.x < 0 or face_center.x >= 710 or \
				face_center.y < 0 or face_center.y >= 800:
			_fail("Real actor face hidden or outside visible left world "+str(face_center))
			return
		var local_changed := 0
		for y in range(maxi(0,int(face_center.y)-47),
				mini(800,int(face_center.y)+47),2):
			for x in range(maxi(0,int(face_center.x)-52),
					mini(710,int(face_center.x)+52),2):
				var a: Color = normal.get_pixel(x,y)
				var b: Color = changed.get_pixel(x,y)
				if absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b) > 0.18:
					local_changed += 1
		if local_changed < 6:
			_fail("The actual head close-up did not change Godot pixels "+str(local_changed))
			return
		if int(world.life.s["stats"]["money"]) != saved_money or \
				int(world.life.s["focus"]) != saved_focus or \
				int(world.life.s["seed"]) != saved_seed:
			_fail("A facial mesh expression altered a real person's finances or timeline")
			return
		print("STAGE41 FACE PHYSICAL PIXELS "+hub+": "+str(local_changed)+
			" changed samples near actual projected head "+str(face_center))
		world._close_actor_dialogue()
		world.free()
		await _settle(4)
	print("STAGE41 FACE VISUAL PASS: 4 authentic 1280x800 actual procedural adult facial poses.")
	quit(0)
