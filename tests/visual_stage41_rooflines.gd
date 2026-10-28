extends SceneTree
## Genuine software-Mesa architectural A/B render. Captures exactly the
## same 1280×800 camera position with the cosmetic mesh layer on/off.
## Never claims a screenshot is equivalent to commercial-art approval.
const OUT := "res://artifacts/stage41_rooflines"

func _initialize() -> void:
	call_deferred("_verify")

func _fail(why: String) -> void:
	push_error("STAGE41 ROOFLINE RENDER FAIL: "+why)
	quit(1)

func _settle() -> void:
	for frame in range(23):
		await process_frame
	await RenderingServer.frame_post_draw

func _capture(name: String) -> Image:
	await RenderingServer.frame_post_draw
	var pic: Image = root.get_texture().get_image()
	if pic == null or pic.is_empty() or \
			pic.get_width() < 1000 or pic.get_height() < 650:
		return null
	var colors := {}
	for x in range(12):
		for y in range(10):
			var px: Color = pic.get_pixel(
				int(float(x)*(pic.get_width()-1)/11.0),
				int(float(y)*(pic.get_height()-1)/9.0))
			colors["%d-%d-%d" % [
				roundi(px.r*12.0),roundi(px.g*12.0),
				roundi(px.b*12.0)]] = true
	if colors.size() < 8:
		return null
	if pic.save_png(ProjectSettings.globalize_path(OUT+"/"+name+".png")) != OK:
		return null
	print("STAGE41 ARCH FRAME "+name+": "+str(colors.size())+" RGB clusters")
	return pic

func _verify() -> void:
	root.size = Vector2i(1280,800)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	for district in ["harbor","press"]:
		var life := LifeState.new()
		life.new_game("Real architectural test","working")
		life.travel(district)
		var scene: PackedScene = load("res://godot/scenes/"+district+"_roam.tscn")
		if scene == null:
			_fail("Missing explorable "+district+" 3D scene.")
			return
		var world: Variant = scene.instantiate()
		root.add_child(world)
		if world.explorer == null or world.camera == null or \
				world.dressing == null or world.dressing.roofline == null:
			_fail("The actual source scene lacks its art-direction roofline.")
			return
		world.explorer.position = Vector3(-10.0,0.2,-10.0)
		world.camera.size = 23.0
		world._sync_camera()
		world._update_proximity()
		var snap: String = JSON.stringify(world.life.s)
		await _settle()
		var detailed: Image = await _capture(district+"_architectural_silhouette")
		if detailed == null:
			_fail("Could not render improved "+district+" roofline in real Mesa.")
			return
		# A/B is deterministic because we only hide the static decorative
		# layer. Travel, geometry collisions and NPC agency remain intact.
		world.dressing.roofline.visible = false
		await _settle()
		var plain: Image = await _capture(district+"_same_camera_original_roof")
		if plain == null:
			_fail("Cannot render matching original "+district+" view.")
			return
		var changed := 0
		for y in range(100,675,5):
			for x in range(60,1230,5):
				var a: Color = detailed.get_pixel(x,y)
				var b: Color = plain.get_pixel(x,y)
				if absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b) > 0.19:
					changed += 1
		if changed < 500 or JSON.stringify(world.life.s) != snap:
			_fail("Cosmetic art did not create 500 real roof pixels or changed money/time in "+district+": "+str(changed))
			return
		print("STAGE41 ARCH PIXEL PASS "+district+": "+str(changed)+" genuine A/B samples changed.")
		world.free()
		await _settle()
	print("STAGE41 ROOFLINE VISUAL PASS: real 1280x800 Harbor and Press roof silhouettes.")
	quit(0)
