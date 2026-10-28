extends SceneTree
## Software-Mesa 3D capture of the SAME in-game walking avatar and city,
## first in the native wide perspective, then in character-close F9 focus.
const OUT := "res://artifacts/stage41_follow"

func _initialize() -> void:
	call_deferred("_verify")

func _fail(message: String) -> void:
	push_error("STAGE41 FOLLOW RENDER FAIL: "+message)
	quit(1)

func _settle() -> void:
	for i in range(22):
		await process_frame
	await RenderingServer.frame_post_draw

func _shot(label: String) -> Image:
	await RenderingServer.frame_post_draw
	var pixels: Image = root.get_texture().get_image()
	if pixels == null or pixels.is_empty() or pixels.get_width() < 1000 or \
			pixels.get_height() < 650:
		return null
	var colors := {}
	for x in range(10):
		for y in range(8):
			var color: Color = pixels.get_pixel(
				int(float(x)*(pixels.get_width()-1)/9.0),
				int(float(y)*(pixels.get_height()-1)/7.0))
			colors["%d-%d-%d" % [
				roundi(color.r*12),roundi(color.g*12),roundi(color.b*12)]] = true
	if colors.size() < 7:
		return null
	if pixels.save_png(ProjectSettings.globalize_path(OUT+"/"+label+".png")) != OK:
		return null
	print("STAGE41 FOLLOW FRAME: "+label+" / "+str(colors.size())+" real color groups")
	return pixels

func _verify() -> void:
	root.size = Vector2i(1280,800)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	for hub in ["harbor","home"]:
		var state := LifeState.new()
		state.new_game("Stage41 Close Frame","working")
		state.travel(hub)
		var packed: PackedScene = load("res://godot/scenes/"+hub+"_roam.tscn")
		if packed == null:
			_fail("No actual native 3D "+hub+" scene")
			return
		var world: Variant = packed.instantiate()
		root.add_child(world)
		world.explorer.position = Vector3(0,0.2,4.7)
		world._sync_camera()
		world._update_proximity()
		world._toggle_camera_mode()
		if world.camera.projection != Camera3D.PROJECTION_PERSPECTIVE or \
				world.close_follow_enabled:
			_fail("The true wide perspective camera is missing")
			return
		var baseline: String = JSON.stringify(world.life.s["stats"])
		var focus: int = int(world.life.s["focus"])
		var avatar: Vector3 = world.explorer.position
		await _settle()
		var before: Image = await _shot(hub+"_native_wide_perspective")
		if before == null:
			_fail("Wide-perspective rendered source missing")
			return
		world._toggle_close_follow()
		if not world.close_follow_enabled or not is_equal_approx(world.camera.fov,61.0):
			_fail("F9 failed to create the real close camera")
			return
		await _settle()
		var after: Image = await _shot(hub+"_native_character_close")
		if after == null:
			_fail("Character-close real 3D framebuffer unavailable")
			return
		var different := 0
		for y in range(170,664,5):
			for x in range(315,972,5):
				var a: Color = before.get_pixel(x,y)
				var b: Color = after.get_pixel(x,y)
				if absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b) > 0.25:
					different += 1
		var horizontal_motion: float = Vector2(
			avatar.x,avatar.z).distance_to(Vector2(
				world.explorer.position.x,world.explorer.position.z))
		if different < 2400 or baseline != JSON.stringify(world.life.s["stats"]) or \
				int(world.life.s["focus"]) != focus or horizontal_motion > 0.03:
			_fail("No meaningful real closer scene or illegal life mutation: %d changed pixels, %.4f drift" % [
				different,horizontal_motion])
			return
		print("STAGE41 FOLLOW PIXELS "+hub+": "+str(different)+" real world samples")
		world.free()
		await _settle()
	print("STAGE41 FOLLOW VISUAL PASS: four real 1280x800 native wide/close 3D images.")
	quit(0)
