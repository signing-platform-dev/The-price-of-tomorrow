extends SceneTree
## True rendered 3D pixel QA for two NEW native districts. Must execute
## under Xvfb/software Mesa, never --headless. No generated concept art.
const OUTPUT := "res://artifacts/stage40_industry"

func _initialize() -> void:
	call_deferred("_review")

func _fail(why: String) -> void:
	push_error("STAGE40 INDUSTRY RENDER FAIL: "+why)
	quit(1)

func _settle() -> void:
	for i in range(24):
		await process_frame
	await RenderingServer.frame_post_draw

func _shot(id: String, modal: bool = false) -> Image:
	await RenderingServer.frame_post_draw
	var pixels: Image = root.get_texture().get_image()
	if pixels == null or pixels.is_empty() or \
			pixels.get_width() < 960 or pixels.get_height() < 600:
		return null
	var palette := {}
	for x in range(10):
		for y in range(8):
			var sample: Color = pixels.get_pixel(
				int(float(x)*(pixels.get_width()-1)/9.0),
				int(float(y)*(pixels.get_height()-1)/7.0))
			palette["%d-%d-%d" % [
				roundi(sample.r*8.0),roundi(sample.g*8.0),
				roundi(sample.b*8.0)]] = true
	if palette.size() < (2 if modal else 5):
		return null
	var path: String = ProjectSettings.globalize_path(OUTPUT+"/"+id+".png")
	if pixels.save_png(path) != OK:
		return null
	print("STAGE40 INDUSTRY FRAME: "+id+" "+str(palette.size())+" real buckets")
	return pixels

func _new_world(place: String) -> Variant:
	var life := LifeState.new()
	life.new_game("District Visual Evidence","working")
	life.travel(place)
	var scene: PackedScene = load("res://godot/scenes/"+place+"_roam.tscn")
	if scene == null:
		return null
	var world: Variant = scene.instantiate()
	root.add_child(world)
	return world

func _review() -> void:
	root.size = Vector2i(1280,800)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT))
	for place in ["harbor","press"]:
		var world: Variant = _new_world(place)
		if world == null or world.kit == null or \
				world.kit.interiors.size() != 2:
			_fail("The real "+place+" 3D scene failed to load.")
			return
		world.explorer.position = Vector3(0,0.2,2.8)
		world.camera.size = 25.0
		world._sync_camera()
		await _settle()
		if await _shot(place+"_exterior") == null:
			_fail("Actual "+place+" exterior frame unavailable.")
			return
		var room_id: String = "union_archive" if place == "harbor" else "newsroom"
		if not world.enter_room(room_id):
			_fail("Player cannot physically enter "+place+" records room.")
			return
		world.camera.size = 14.0
		world._sync_camera()
		await _settle()
		var before: Image = await _shot(place+"_actual_interior")
		if before == null:
			_fail("The "+place+" furnished 3D interior did not render.")
			return
		var original_life: String = JSON.stringify(world.life.s)
		world.explorer.position = Vector3(73.6,0.2,0)
		world._sync_camera()
		world._update_proximity()
		world._activate_closest()
		var opened: bool = world.archive_dialogue_open if place == "harbor" else world.press_dialogue_open
		if not opened or not world.dialogue.visible or \
				world.dialogue_body.get_child_count() < 4 or \
				JSON.stringify(world.life.s) != original_life:
			_fail("A read-only, inside-room "+place+" dialog did not open.")
			return
		await _settle()
		var modal: Image = await _shot(place+"_physical_records",true)
		if modal == null:
			_fail(place+" dark in-world records UI could not be rendered.")
			return
		var changed := 0
		for y in range(120,620,5):
			for x in range(300,980,5):
				var a: Color = before.get_pixel(x,y)
				var b: Color = modal.get_pixel(x,y)
				if absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b) > 0.20:
					changed += 1
		if changed < 700:
			_fail("The actual "+place+" UI barely changed true 3D pixels: "+str(changed))
			return
		print("STAGE40 INDUSTRY PIXEL PASS "+place+": "+str(changed)+" samples changed.")
		world._close_actor_dialogue()
		if JSON.stringify(world.life.s) != original_life:
			_fail("Opening or closing "+place+" records silently changed life data.")
			return
		world.free()
		await _settle()
	print("STAGE40 INDUSTRY RENDER PASS: 2 outdoor, 2 interiors, 2 actual records UIs.")
	quit(0)
