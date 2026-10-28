extends SceneTree
## Actual Godot/Xvfb/Mesa capture of physically approached named citizens.
## This is not a generated portrait or pre-recorded animation.
const OUT := "res://artifacts/stage41_conversation_framing"

func _initialize() -> void:
	call_deferred("_verify")

func _fail(message: String) -> void:
	push_error("STAGE41 CONVERSATION RENDER FAIL: "+message)
	quit(1)

func _settle() -> void:
	for i in range(22):
		await process_frame
	await RenderingServer.frame_post_draw

func _shot(name: String) -> Image:
	await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	if image == null or image.is_empty() or \
			image.get_width() < 1100 or image.get_height() < 700:
		return null
	var buckets := {}
	for x in range(10):
		for y in range(8):
			var c: Color = image.get_pixel(
				int(float(x)*(image.get_width()-1)/9.0),
				int(float(y)*(image.get_height()-1)/7.0))
			buckets["%d-%d-%d" % [
				roundi(c.r*9.0),roundi(c.g*9.0),roundi(c.b*9.0)]] = true
	if buckets.size() < 7:
		return null
	var path: String = ProjectSettings.globalize_path(OUT+"/"+name+".png")
	if image.save_png(path) != OK:
		return null
	print("STAGE41 CONVERSATION FRAME "+name+" : "+str(buckets.size())+" color regions")
	return image

func _verify() -> void:
	root.size = Vector2i(1280,800)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	for hub in ["market","civic"]:
		var live := LifeState.new()
		live.new_game("Stage41 Physical Interaction","working")
		if hub != "market":
			live.travel(hub)
		var path := "res://godot/scenes/free_roam.tscn" if hub == "market" else \
			"res://godot/scenes/civic_roam.tscn"
		var scene: PackedScene = load(path)
		if scene == null:
			_fail("No actual 3D location for the citizen")
			return
		var world: Variant = scene.instantiate()
		root.add_child(world)
		if hub == "civic" and not world.enter_room("registry"):
			_fail("Actual Civic registry cannot be entered for the live clerk")
			return
		var real_actor: Dictionary = {}
		for actor in world.market_people.visible_contacts(world.current_space):
			if str(actor.get("kind","")) == "actor" and actor.get("node") is Node3D:
				real_actor = actor
				break
		if real_actor.is_empty():
			_fail("No real present-day citizen in "+hub)
			return
		var person: Node3D = real_actor["node"]
		world.explorer.position = person.position+Vector3(0.75,0.0,0.65)
		world._sync_camera()
		world._update_proximity()
		world._toggle_camera_mode()
		if world.camera.projection != Camera3D.PROJECTION_PERSPECTIVE:
			_fail("Perspective world missing; cannot compose a real dialogue")
			return
		var before_cash: int = int(world.life.s["stats"]["money"])
		var before_focus: int = int(world.life.s["focus"])
		var before_week: int = int(world.life.s["week"])
		await _settle()
		var plain: Image = await _shot(hub+"_person_before_conversation")
		if plain == null:
			_fail("The live "+hub+" world did not render")
			return
		world._open_actor_dialogue(real_actor)
		if not world.dialogue_framing_active or \
				not is_equal_approx(world.dialogue.anchor_left,0.52):
			_fail("The real person was not framed with right-side choices")
			return
		await _settle()
		var focused: Image = await _shot(hub+"_physical_person_conversation")
		if focused == null:
			_fail("The close-up "+hub+" scene did not render")
			return
		var scene_changed := 0
		for y in range(174,665,5):
			for x in range(22,560,5):
				var a: Color = plain.get_pixel(x,y)
				var b: Color = focused.get_pixel(x,y)
				if absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b) > 0.21:
					scene_changed += 1
		if scene_changed < 600:
			_fail("Only a panel changed: actual left-side people/scenery did not reframe "+str(scene_changed))
			return
		if int(world.life.s["stats"]["money"]) != before_cash or \
				int(world.life.s["focus"]) != before_focus or \
				int(world.life.s["week"]) != before_week:
			_fail("Viewing the person changed actual finances or time")
			return
		print("STAGE41 CONVERSATION PIXELS "+hub+": "+str(scene_changed)+" left-world samples")
		world._close_actor_dialogue()
		world.free()
		await _settle()
	print("STAGE41 CONVERSATION VISUAL PASS: actual Market/Civic people and four real 1280x800 frames.")
	quit(0)
