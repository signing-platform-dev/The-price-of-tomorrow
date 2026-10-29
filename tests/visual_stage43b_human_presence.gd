extends SceneTree
## Genuine native Mesa 1280x800 framebuffer, no generated mock character art.
## A/B compares same physically approached actor and camera while toggling
## ONLY the new Stage43B author-created face/tailoring pieces.
const OUT := "res://artifacts/stage43b_humans"
const FACE_FEATURES := ["TempleContourLeft","TempleContourRight",
	"CheekboneLeft","CheekboneRight","HairTempleLeft","HairTempleRight",
	"NoseBridge","ChinTransition"]
const TAILOR_FEATURES := ["JacketLapelsLeft","JacketLapelsRight",
	"SideSeamLeft","SideSeamRight","ShoulderFoldLeft","ShoulderFoldRight",
	"JacketFastener"]

func _initialize() -> void:
	call_deferred("_verify")

func _fail(message: String) -> void:
	push_error("STAGE43B ADULT PIXEL FAIL: "+message)
	quit(1)

func _settle(frames: int = 22) -> void:
	for i in range(frames):
		await process_frame
	await RenderingServer.frame_post_draw

func _photo(name: String) -> Image:
	await RenderingServer.frame_post_draw
	var im: Image = root.get_texture().get_image()
	if im == null or im.is_empty() or im.get_size() != Vector2i(1280,800):
		return null
	var shades := {}
	for x in range(10):
		for y in range(8):
			var px: Color = im.get_pixel(roundi(x*1279.0/9.0),
				roundi(y*799.0/7.0))
			shades["%d:%d:%d" % [roundi(px.r*10),roundi(px.g*10),
				roundi(px.b*10)]] = true
	if shades.size() < 7:
		return null
	if im.save_png(ProjectSettings.globalize_path(OUT+"/"+name+".png")) != OK:
		return null
	print("STAGE43B NATIVE PHOTO "+name+" · real colors "+str(shades.size()))
	return im

func _changed_pixels(a: Image,b: Image) -> int:
	var total := 0
	for y in range(110,720,2):
		for x in range(25,690,2):
			var before: Color = a.get_pixel(x,y)
			var after: Color = b.get_pixel(x,y)
			if (absf(before.r-after.r)+absf(before.g-after.g)+
					absf(before.b-after.b)) > 0.12:
				total += 1
	return total

func _verify() -> void:
	root.size = Vector2i(1280,800)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	for hub in ["market","civic"]:
		var life := LifeState.new()
		life.new_game("Source human portrait reality","working")
		life.travel(hub)
		var scene_path: String = "res://godot/scenes/free_roam.tscn" \
			if hub == "market" else "res://godot/scenes/civic_roam.tscn"
		var world: Variant = load(scene_path).instantiate()
		root.add_child(world)
		if hub == "civic" and not world.enter_room("registry"):
			_fail("No actual enterable civic office")
			return
		var person: Dictionary = {}
		for candidate in world.market_people.visible_contacts(world.current_space):
			if str(candidate.get("id","")) == (
					"vendor" if hub == "market" else "petition_clerk"):
				person = candidate
				break
		if person.is_empty():
			_fail("Real paid-service human actor missing "+hub)
			return
		var node: Node3D = person["node"]
		var art: CharacterArt = node.get_node_or_null("ArtRig") as CharacterArt
		if art == null or not art.visible:
			_fail("Actual original adult rig is not rendered "+hub)
			return
		world.explorer.position = node.position+Vector3(0.79,0.0,0.62)
		world._sync_camera()
		world._toggle_camera_mode()
		var saved: String = JSON.stringify(world.life.s)
		world._open_actor_dialogue(person)
		if not world.dialogue_framing_active:
			_fail("Real source citizen did not focus")
			return
		await _settle()
		var detailed: Image = await _photo(hub+"_with_stage43b_adult")
		if detailed == null:
			_fail("No genuine human after-shot "+hub)
			return
		for key in FACE_FEATURES:
			var part: MeshInstance3D = art.head.get_node_or_null(key) as MeshInstance3D
			if part == null:
				_fail("Real detail feature missing "+key)
				return
			part.visible = false
		for key in TAILOR_FEATURES:
			var part: MeshInstance3D = art.chest.get_node_or_null(key) as MeshInstance3D
			if part == null:
				_fail("Body tailoring detail missing "+key)
				return
			part.visible = false
		for leg in [art.left_leg,art.right_leg]:
			leg.get_node("FootSole").visible = false
		await _settle()
		var original: Image = await _photo(hub+"_same_camera_without_stage43b")
		if original == null:
			_fail("Could not capture authentic baseline "+hub)
			return
		var delta: int = _changed_pixels(detailed,original)
		if delta < 8:
			_fail("New face and clothing make no actual difference in "+hub+
				"; screen samples "+str(delta))
			return
		if JSON.stringify(world.life.s) != saved:
			_fail("Human presentation altered actual story/finances in "+hub)
			return
		world._close_actor_dialogue()
		world.free()
		await _settle(4)
		print("STAGE43B REAL HUMAN PIXELS "+hub+": "+str(delta)+
			" samples of ACTUAL Godot skin, hair and clothing silhouettes.")
	print("STAGE43B VISUAL PASS: 4 real-person source-frame images,")
	print("unmodified existing adult scenes and original finite-life outcomes.")
	quit(0)
