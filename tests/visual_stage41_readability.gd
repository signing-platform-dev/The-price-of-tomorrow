extends SceneTree
## Real software-Mesa visual evidence of a less-crowded outdoor HUD and a
## physically gated route directory. This is source rendering, not human QA.
const OUT := "res://artifacts/stage41_readability"

func _initialize() -> void:
	call_deferred("_verify")

func _fail(message: String) -> void:
	push_error("STAGE41 VISUAL FAIL: "+message)
	quit(1)

func _settle() -> void:
	for i in range(24):
		await process_frame
	await RenderingServer.frame_post_draw

func _frame(id: String) -> Image:
	await RenderingServer.frame_post_draw
	var pixels: Image = root.get_texture().get_image()
	if pixels == null or pixels.is_empty() or \
			pixels.get_width() < 1000 or pixels.get_height() < 650:
		return null
	var buckets := {}
	for x in range(10):
		for y in range(8):
			var c: Color = pixels.get_pixel(
				int(float(x)*(pixels.get_width()-1)/9.0),
				int(float(y)*(pixels.get_height()-1)/7.0))
			buckets["%d,%d,%d" % [
				roundi(c.r*8.0),roundi(c.g*8.0),roundi(c.b*8.0)]] = true
	if buckets.size() < 5:
		return null
	if pixels.save_png(ProjectSettings.globalize_path(OUT+"/"+id+".png")) != OK:
		return null
	print("STAGE41 FRAME: "+id+" / "+str(buckets.size())+" real color regions")
	return pixels

func _verify() -> void:
	root.size = Vector2i(1280,800)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	for hub in ["harbor","press"]:
		var life := LifeState.new()
		life.new_game("Stage41 Real Screens","working")
		life.travel(hub)
		var prefab: PackedScene = load("res://godot/scenes/"+hub+"_roam.tscn")
		if prefab == null:
			_fail("No playable "+hub+" prefab.")
			return
		var world: Variant = prefab.instantiate()
		root.add_child(world)
		world.explorer.position = Vector3(0,0.2,10.0)
		world.camera.size = 21.0
		world._sync_camera()
		world._update_proximity()
		if not world.route_directory_panel.visible or \
				world.stage41_readability_diagnostics().get("physical_routes",0) != 5:
			_fail("Physical nearby route legend not visible at "+hub)
			return
		var before_save: String = JSON.stringify(world.life.s)
		await _settle()
		var visible: Image = await _frame(hub+"_legible_transit_hud")
		if visible == null:
			_fail("The actual "+hub+" legible route scene is blank.")
			return
		# Freeze _process/_physics_process during framebuffer A/B. Otherwise
		# the actual game restores this context-sensitive panel every 85ms,
		# producing two screenshots with the SAME visible UI and zero
		# changed pixels: a test-harness flaw, not a missing UI.
		world.set_process(false)
		world.set_physics_process(false)
		world.route_directory_panel.visible = false
		await _settle()
		var hidden: Image = await _frame(hub+"_identical_scene_without_route_overlay")
		if hidden == null:
			_fail("Cannot capture the identical underlying world.")
			return
		var changed := 0
		for y in range(182,409,3):
			for x in range(18,322,3):
				var a: Color = visible.get_pixel(x,y)
				var b: Color = hidden.get_pixel(x,y)
				if absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b) > 0.20:
					changed += 1
		if changed < 650 or JSON.stringify(world.life.s) != before_save:
			_fail("The legible overlay did not draw distinct actual pixels, or mutated the game's save: "+str(changed))
			return
		print("STAGE41 HUD PIXEL PASS "+hub+": "+str(changed)+" real route-panel pixels differ.")
		world.free()
		await _settle()
	print("STAGE41 VISUAL PASS: two actual 1280x800 districts with readable physical transit guidance.")
	quit(0)
