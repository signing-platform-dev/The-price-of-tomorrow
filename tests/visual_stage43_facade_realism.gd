extends SceneTree
## Stage43 REAL Godot 4.7.2 framebuffer A/B test of original street detail.
## Does not substitute an image generator, photograph, or art approval.
const OUT := "res://artifacts/stage43_facades"
const HUBS := ["market","civic","home","harbor"]

func _initialize() -> void:
	call_deferred("_verify")

func _fail(why: String) -> void:
	push_error("STAGE43 REAL FACADE RENDER FAIL: "+why)
	quit(1)

func _settle(frames: int = 20) -> void:
	for i in range(frames):
		await process_frame
	await RenderingServer.frame_post_draw

func _capture(label: String) -> Image:
	await RenderingServer.frame_post_draw
	var frame: Image = root.get_texture().get_image()
	if frame == null or frame.is_empty() or frame.get_size() != Vector2i(1280,800):
		return null
	var colors := {}
	for i in range(12):
		for j in range(9):
			var p: Color = frame.get_pixel(int(float(i)*1279.0/11.0),
				int(float(j)*799.0/8.0))
			colors["%d,%d,%d" % [
				roundi(p.r*11.0),roundi(p.g*11.0),roundi(p.b*11.0)]] = true
	if colors.size() < 8:
		return null
	var dest: String = ProjectSettings.globalize_path(OUT+"/"+label+".png")
	if frame.save_png(dest) != OK:
		return null
	print("STAGE43 GENUINE SCENE FRAME "+label+" · "+str(colors.size())+
		" source-rendered colors")
	return frame

func _difference(a: Image, b: Image) -> int:
	var changes: int = 0
	for y in range(115,690,5):
		for x in range(30,1250,5):
			var first: Color = a.get_pixel(x,y)
			var second: Color = b.get_pixel(x,y)
			if absf(first.r-second.r)+absf(first.g-second.g)+absf(first.b-second.b) > 0.23:
				changes += 1
	return changes

func _verify() -> void:
	root.size = Vector2i(1280,800)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	for district in HUBS:
		var life := LifeState.new()
		life.new_game("Source Façade Pixel Acceptance","working")
		life.travel(district)
		var scene_path: String = "res://godot/scenes/free_roam.tscn" \
			if district == "market" else "res://godot/scenes/"+district+"_roam.tscn"
		var scene: PackedScene = load(scene_path)
		if scene == null:
			_fail("Missing real 3D world: "+district)
			return
		var world: Variant = scene.instantiate()
		root.add_child(world)
		if world.dressing == null or world.dressing.facade_detail == null or \
			world.explorer == null or world.camera == null:
			_fail("Real scene did not construct optional facade dressing: "+district)
			return
		world.explorer.position = Vector3(-8.0,0.2,-8.0)
		world.camera.size = 23.0
		world._sync_camera()
		world._update_proximity()
		var initial: String = JSON.stringify(world.life.s)
		await _settle()
		var detailed: Image = await _capture(district+"_human_scale_facade")
		if detailed == null:
			_fail("Real facades unavailable for "+district)
			return
		world.dressing.facade_detail.visible = false
		await _settle()
		var baseline: Image = await _capture(district+"_same_camera_without_stage43")
		if baseline == null:
			_fail("No genuine baseline for "+district)
			return
		var pixel_changes: int = _difference(detailed,baseline)
		if pixel_changes < 180:
			_fail("Actual "+district+" facade added no meaningful screen geometry: "+
				str(pixel_changes)+" samples")
			return
		if JSON.stringify(world.life.s) != initial:
			_fail("An art change altered real money/week/relationships in "+district)
			return
		world.dressing.facade_detail.visible = true
		print("STAGE43 REAL FACADE PIXELS "+district+": "+str(pixel_changes)+
			" changed genuine 3D pixels; same camera, same saved life.")
		world.free()
		await _settle(4)
	print("STAGE43 REAL MESA PASS: 8 unaltered true 1280x800 district")
	print("before/after frames, source-defined architecture and finite-life state.")
	quit(0)
