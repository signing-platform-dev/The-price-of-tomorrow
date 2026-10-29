extends SceneTree
## Stage 42 — REAL Godot/Mesa framebuffer acceptance for live conversations.
## Captures the original Market vendor and Civic Registry clerk (not portraits)
## at desktop and compact viewports before/during/after an interaction.
## Executing this script requires an actual graphical renderer; source alone
## is not proof of screenshots or acceptable gameplay aesthetics.
const OUT := "res://artifacts/stage42_dialogue"
const SCREENS := [Vector2i(1280,800), Vector2i(900,620)]

func _initialize() -> void:
	call_deferred("_verify")

func _fail(reason: String) -> void:
	push_error("STAGE42 ACTUAL RENDER FAIL: "+reason)
	quit(1)

func _settle(frames: int = 20) -> void:
	for i in range(frames):
		await process_frame
	await RenderingServer.frame_post_draw

func _photo(name: String, expected_size: Vector2i) -> Image:
	await RenderingServer.frame_post_draw
	var frame: Image = root.get_texture().get_image()
	if frame == null or frame.is_empty() or frame.get_size() != expected_size:
		push_warning("Actual framebuffer mismatch for "+name+": requested "+str(expected_size)+
			" received "+str(frame.get_size() if frame != null else Vector2i.ZERO)+
			" window "+str(root.size)+" canvas base "+str(root.content_scale_size))
		return null
	var palette := {}
	for x in range(13):
		for y in range(9):
			var c: Color = frame.get_pixel(
				int(float(x)*(frame.get_width()-1)/12.0),
				int(float(y)*(frame.get_height()-1)/8.0))
			palette["%d,%d,%d" % [roundi(c.r*11),roundi(c.g*11),roundi(c.b*11)]] = true
	if palette.size() < 8:
		return null
	var png: String = ProjectSettings.globalize_path(OUT+"/"+name+".png")
	if frame.save_png(png) != OK:
		return null
	print("STAGE42 REAL PIXELS: "+png+" · colors "+str(palette.size()))
	return frame

func _changed_world_pixels(before: Image, during: Image, size: Vector2i) -> int:
	var count := 0
	# The pre/post viewpoint changes in the left-hand ACTUAL 3D scene,
	# independent from the UI panel on the right of a wide viewport.
	for y in range(165,mini(size.y-80,540),6):
		for x in range(28,mini(int(float(size.x)*0.5)-35,530),6):
			var a: Color = before.get_pixel(x,y)
			var b: Color = during.get_pixel(x,y)
			if absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b) > 0.23:
				count += 1
	return count

func _real_contact(world: Variant, hub: String) -> Dictionary:
	for candidate in world.market_people.visible_contacts(world.current_space):
		if hub == "market" and str(candidate.get("id","")) == "vendor":
			return candidate
		if hub == "civic" and str(candidate.get("id","")) == "petition_clerk":
			return candidate
	return {}

func _verify() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	for hub in ["market","civic"]:
		var state := LifeState.new()
		state.new_game("Stage42 Real Screen Evidence","working")
		state.travel(hub)
		var scene_path: String = "res://godot/scenes/free_roam.tscn" if hub == "market" else \
			"res://godot/scenes/civic_roam.tscn"
		var scene: PackedScene = load(scene_path)
		if scene == null:
			_fail("Missing genuinely traversable 3D "+hub+" scene")
			return
		var world: Variant = scene.instantiate()
		root.add_child(world)
		if hub == "civic" and not world.enter_room("registry"):
			_fail("Cannot enter actual Civic Registry room")
			return
		var contact: Dictionary = _real_contact(world,hub)
		if contact.is_empty() or not (contact.get("node") is Node3D):
			_fail("Cannot find the actual physically present "+hub+" worker")
			return
		var actor: Node3D = contact["node"]
		world.explorer.position = actor.position+Vector3(0.78,0,0.62)
		world._sync_camera()
		world._toggle_camera_mode()
		if world.camera.projection != Camera3D.PROJECTION_PERSPECTIVE:
			_fail("Stage41 genuine third-person 3D camera missing")
			return
		for size in SCREENS:
			# Both the top-level Window's displayed size and its canvas
			# content-scale basis must change under project stretch=canvas_items.
			# Merely assigning root.size left the old 1280x800 framebuffer
			# behind at a nominal 900x620, caught by genuine pixel QA.
			root.content_scale_size = size
			root.size = size
			DisplayServer.window_set_size(size)
			await _settle()
			world._apply_dialogue_layout()
			var saved: String = JSON.stringify(world.life.s)
			var tag: String = "%s_%dx%d" % [hub,size.x,size.y]
			var before: Image = await _photo(tag+"_before",size)
			if before == null:
				_fail("Real 3D "+tag+" before-frame missing/black/wrong size")
				return
			world._open_actor_dialogue(contact)
			await _settle()
			if not world.dialogue.visible or not world.dialogue_framing_active or \
					world.conversation_camera.subject != actor or \
					world.route_directory_panel.visible or \
					world.week_button.visible or world.settings_toggle.visible:
				_fail("Actual "+tag+" character view still has competing overlays")
				return
			var bounds: Rect2 = world.dialogue.get_global_rect()
			if bounds.position.x < 8.0 or bounds.end.x > size.x-8.0 or \
					bounds.position.y < 100.0 or bounds.end.y > size.y-8.0 or \
					bounds.size.x < 290.0 or bounds.size.y < 180.0:
				_fail("Actual "+tag+" dialogue escapes screen safe areas: "+str(bounds))
				return
			var projected: Vector2 = world.camera.unproject_position(
				actor.global_position+Vector3(0,1.0,0))
			if size.x >= 1180 and (projected.x < 12.0 or \
					projected.x > bounds.position.x-14.0 or \
					projected.y < 100.0 or projected.y > size.y-75.0):
				_fail("Real adult obstructed by wide-screen dialogue "+tag+
					" projected "+str(projected)+" panel "+str(bounds))
				return
			var during: Image = await _photo(tag+"_conversation",size)
			if during == null:
				_fail("Could not capture actual source-led "+tag+" conversation")
				return
			if size.x >= 1180:
				var changed: int = _changed_world_pixels(before,during,size)
				if changed < 220:
					_fail("Real "+tag+" 3D left-hand camera/view did not change pixels: "+str(changed))
					return
			if JSON.stringify(world.life.s) != saved:
				_fail("Photographing "+tag+" changed canonical money, focus, NPCs or time")
				return
			world._close_actor_dialogue()
			await _settle(8)
			if world.dialogue.visible or world.conversation_camera.active or \
					JSON.stringify(world.life.s) != saved:
				_fail("Actual "+tag+" screen/canonical life was not restored")
				return
			if await _photo(tag+"_after",size) == null:
				_fail("Closing "+tag+" did not produce a real game screenshot")
				return
		world.free()
		await _settle(5)
	print("STAGE42 REAL RENDER PASS: 12 actual 3D Market/Civic desktop/compact")
	print("screenshots, visible living workers and screen-safe choices; life")
	print("unchanged. Human/controller/accessibility/art review remains required.")
	quit(0)
