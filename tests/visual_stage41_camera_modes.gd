extends SceneTree
## Native Godot software-Mesa 1280x800 visual evidence of actual game
## cameras. No artificial perspective transformation or generated imagery.
const FOLDER := "res://artifacts/stage41_camera"

func _initialize() -> void:
	call_deferred("_verify")

func _fail(reason: String) -> void:
	push_error("STAGE41 CAMERA VISUAL FAIL: "+reason)
	quit(1)

func _settle() -> void:
	for frame in range(23):
		await process_frame
	await RenderingServer.frame_post_draw

func _frame(label: String) -> Image:
	await RenderingServer.frame_post_draw
	var pic: Image = root.get_texture().get_image()
	if pic == null or pic.is_empty() or \
			pic.get_width() < 1000 or pic.get_height() < 650:
		return null
	var bucket := {}
	for x in range(10):
		for y in range(8):
			var pixel: Color = pic.get_pixel(
				int(float(x)*(pic.get_width()-1)/9.0),
				int(float(y)*(pic.get_height()-1)/7.0))
			bucket["%d:%d:%d" % [
				roundi(pixel.r*12.0),roundi(pixel.g*12.0),
				roundi(pixel.b*12.0)]] = true
	if bucket.size() < 8:
		return null
	var output: String = ProjectSettings.globalize_path(FOLDER+"/"+label+".png")
	if pic.save_png(output) != OK:
		return null
	print("STAGE41 CAMERA FRAME "+label+" / "+str(bucket.size())+" color groups")
	return pic

func _verify() -> void:
	root.size = Vector2i(1280,800)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(FOLDER))
	for district in ["harbor","press"]:
		var owner := LifeState.new()
		owner.new_game("Camera Proof","working")
		owner.travel(district)
		var scene: PackedScene = load("res://godot/scenes/"+district+"_roam.tscn")
		if scene == null:
			_fail("No real native "+district+" scene")
			return
		var world: Variant = scene.instantiate()
		root.add_child(world)
		world.explorer.position = Vector3(0,0.2,4.7)
		world._sync_camera()
		world._update_proximity()
		if world.camera.projection != Camera3D.PROJECTION_ORTHOGONAL:
			_fail("Old isometric view was removed")
			return
		var original_cash: int = int(world.life.s["stats"]["money"])
		var original_time: int = int(world.life.s["focus"])
		var original_seed: int = int(world.life.s["seed"])
		var original_position: Vector3 = world.explorer.position
		await _settle()
		var old: Image = await _frame(district+"_genuine_orthographic")
		if old == null:
			_fail("Godot cannot render legacy 3D city")
			return
		world._toggle_camera_mode()
		if world.camera.projection != Camera3D.PROJECTION_PERSPECTIVE:
			_fail("Real perspective projection not activated by gameplay control")
			return
		await _settle()
		var newer: Image = await _frame(district+"_true_perspective")
		if newer == null:
			_fail("Godot cannot render true perspective 3D city")
			return
		var change_count := 0
		# Only the scene pixels count; exclude top status, controls and
		# bottom narrative panel so fake HUD changes cannot pass.
		for y in range(175,665,5):
			for x in range(335,970,5):
				var a: Color = old.get_pixel(x,y)
				var b: Color = newer.get_pixel(x,y)
				if absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b) > 0.24:
					change_count += 1
		if change_count < 2800:
			_fail("Perspective failed to change actual world pixels, only UI: "+str(change_count))
			return
		# During 3D framebuffer capture the actual CharacterBody3D settles
		# onto the collision floor under gravity. Its Y movement is not a
		# camera-driven teleport. Only X/Z displacement is a valid test.
		var horizontal_motion: float = Vector2(
			world.explorer.position.x,world.explorer.position.z).distance_to(
			Vector2(original_position.x,original_position.z))
		if original_cash != int(world.life.s["stats"]["money"]) or \
				original_time != int(world.life.s["focus"]) or \
				original_seed != int(world.life.s["seed"]) or \
				horizontal_motion > 0.015:
			_fail("Camera caused invalid state or horizontal movement. Cash %d->%d, time %d->%d, seed %d->%d, XZ drift %.4f" % [
				original_cash,int(world.life.s["stats"]["money"]),
				original_time,int(world.life.s["focus"]),
				original_seed,int(world.life.s["seed"]),horizontal_motion])
			return
		print("STAGE41 CAMERA PIXELS "+district+": "+str(change_count)+" real street pixels changed")
		world.free()
		await _settle()
	print("STAGE41 CAMERA VISUAL PASS: two native cities and four authentic 3D rendered projections.")
	quit(0)
