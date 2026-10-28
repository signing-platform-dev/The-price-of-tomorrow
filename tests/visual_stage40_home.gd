extends SceneTree
## Actual software Mesa / Xvfb capture of native Home district pixels.
## Requires an OpenGL display; never pretends --headless is a screenshot.
const DEST := "res://artifacts/stage40_home"

func _initialize() -> void:
	call_deferred("_verify")

func _fail(why: String) -> void:
	push_error("STAGE40 HOME RENDER FAIL: "+why)
	quit(1)

func _settle() -> void:
	for i in range(24):
		await process_frame
	await RenderingServer.frame_post_draw

func _shot(tag: String) -> bool:
	await RenderingServer.frame_post_draw
	var pixels: Image = root.get_texture().get_image()
	if pixels == null or pixels.is_empty() or \
			pixels.get_width() < 960 or pixels.get_height() < 600:
		return false
	var colors := {}
	for x in range(10):
		for y in range(8):
			var sample := pixels.get_pixel(
				int(float(x)*float(pixels.get_width()-1)/9.0),
				int(float(y)*float(pixels.get_height()-1)/7.0))
			var bucket := "%d-%d-%d" % [
				roundi(sample.r*8.0),roundi(sample.g*8.0),roundi(sample.b*8.0)]
			colors[bucket] = true
	# Dark glass overlays intentionally hide colorful world scenery;
	# a home contract screenshot may show fewer color buckets than streets.
	var min_buckets: int = 2 if tag == "home_physical_housing_obligations" else 5
	if colors.size() < min_buckets:
		push_error("Stage40 screenshot %s had just %d distinct RGB buckets." % [
			tag,colors.size()])
		return false
	var target := ProjectSettings.globalize_path(DEST+"/"+tag+".png")
	if pixels.save_png(target) != OK:
		return false
	print("STAGE40 HOME RENDER CAPTURE: %s (%dx%d, %d color buckets)" % [
		tag,pixels.get_width(),pixels.get_height(),colors.size()])
	return true

func _verify() -> void:
	root.size = Vector2i(1280,800)
	var game := LifeState.new()
	game.new_game("Home Render Test","working")
	game.travel("home")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DEST))
	var scene: PackedScene = load("res://godot/scenes/home_roam.tscn")
	if scene == null:
		_fail("No real playable 3D home scene.")
		return
	var world: Variant = scene.instantiate()
	root.add_child(world)
	if not world.has_method("enter_room") or world.kit == null or \
			not world.kit.has_room("household"):
		_fail("Real 3D home facade and interior not ready.")
		return
	world.explorer.position = Vector3(0,0.2,3.0)
	world.camera.size = 25.0
	world._sync_camera()
	await _settle()
	if not await _shot("home_walkable_courtyard"):
		_fail("Exterior home neighborhood was blank or failed capture.")
		return
	if not world.enter_room("household"):
		_fail("The avatar could not enter the actual furnished household.")
		return
	world.camera.size = 14.0
	world._sync_camera()
	await _settle()
	if not await _shot("home_actual_family_interior"):
		_fail("Physical household interior did not render.")
		return
	var saved: String = JSON.stringify(world.life.s)
	world.explorer.position = Vector3(73.8,0.2,0.15)
	world._sync_camera()
	world._update_proximity()
	world._activate_closest()
	if not world.housing_dialogue_open or not world.dialogue.visible or \
			world.dialogue_body.get_child_count() < 8 or \
			JSON.stringify(world.life.s) != saved:
		_fail("Actual 3D in-household contract desk cannot be opened read-only.")
		return
	await _settle()
	if not await _shot("home_physical_housing_obligations"):
		_fail("Player-visible rent/care contract interface was not captured.")
		return
	# A dark glass modal has only two coarse palette regions in a
	# 10x8 sample. The real acceptance rule is actual changed pixels
	# from the same 3D room with genuine buttons and no state change.
	var room: Image = Image.load_from_file(ProjectSettings.globalize_path(
		DEST+"/home_actual_family_interior.png"))
	var contract: Image = Image.load_from_file(ProjectSettings.globalize_path(
		DEST+"/home_physical_housing_obligations.png"))
	if room == null or contract == null or room.is_empty() or contract.is_empty():
		_fail("Actual source screenshots could not be compared.")
		return
	var altered_pixels := 0
	for y in range(120,615,5):
		for x in range(300,980,5):
			var former: Color = room.get_pixel(x,y)
			var current: Color = contract.get_pixel(x,y)
			if absf(former.r-current.r)+absf(former.g-current.g)+absf(former.b-current.b) > 0.20:
				altered_pixels += 1
	if altered_pixels < 800:
		_fail("The opened physical housing contract did not change enough real rendered pixels: %d." % altered_pixels)
		return
	print("STAGE40 HOME PIXEL PASS: %d sampled central pixels truly changed by the housing interface." % altered_pixels)
	world._close_actor_dialogue()
	if world.dialogue.visible or JSON.stringify(world.life.s) != saved:
		_fail("A screenshot or merely closing the family records edited the lifetime save.")
		return
	print("STAGE40 HOME RENDER PASS: exterior, walkable household and real indoor contract UI.")
	quit(0)
