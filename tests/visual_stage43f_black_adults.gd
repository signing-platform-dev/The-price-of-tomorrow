extends SceneTree
## Stage43F: actual photo-textured BLACK adult in two live Godot districts.
## The critical replacement visibility test compares NEW vs EMPTY, not
## just NEW vs OLD: a disappearing original cannot produce a false PASS.
const OUT := "res://artifacts/stage43f_black_adult_proof"
const CASES := [
	{"hub":"market","scene":"free_roam","space":"outdoor","actor":"vendor",
	 "asset":"market_vendor_black_adult"},
	{"hub":"civic","scene":"civic_roam","space":"registry","actor":"petition_clerk",
	 "asset":"civic_clerk_black_adult"}
]

func _initialize() -> void:
	call_deferred("_verify")

func _fail(why: String) -> void:
	push_error("STAGE43F BLACK HUMAN REAL SCREEN FAIL: "+why)
	quit(1)

func _settle(frames: int = 20) -> void:
	for i in range(frames):
		await process_frame
	await RenderingServer.frame_post_draw

func _image(filename: String = "") -> Image:
	await RenderingServer.frame_post_draw
	var im: Image = root.get_texture().get_image()
	if im == null or im.is_empty() or im.get_size() != Vector2i(1280,800):
		return null
	if not filename.is_empty():
		if im.save_png(ProjectSettings.globalize_path(OUT+"/"+filename+".png")) != OK:
			return null
	return im

func _changed(a: Image,b: Image) -> int:
	# A conservative visible left-half of the actual dialogue framing.
	# Excludes stationary right-side conversation controls.
	var count := 0
	for y in range(105,710,3):
		for x in range(30,720,3):
			var p: Color = a.get_pixel(x,y)
			var q: Color = b.get_pixel(x,y)
			if (absf(p.r-q.r)+absf(p.g-q.g)+absf(p.b-q.b)) > 0.20:
				count += 1
	return count

func _scan(node: Node,stats: Dictionary) -> void:
	if node is MeshInstance3D:
		var surface: MeshInstance3D = node
		if surface.mesh != null:
			stats["meshes"] += 1
			for i in range(8):
				var p: Vector3 = surface.global_transform*surface.get_aabb().get_endpoint(i)
				stats["low"] = minf(stats["low"],p.y)
				stats["high"] = maxf(stats["high"],p.y)
			for i in range(surface.mesh.get_surface_count()):
				var material: Material = surface.get_surface_override_material(i)
				if material == null:
					material = surface.mesh.surface_get_material(i)
				if material is BaseMaterial3D and (material as BaseMaterial3D).albedo_texture != null:
					stats["textured"] += 1
	if node is Skeleton3D:
		stats["skeletons"] += 1
		stats["bones"] = maxi(stats["bones"],(node as Skeleton3D).get_bone_count())
	if node is AnimationPlayer:
		var player: AnimationPlayer = node
		for entry in player.get_animation_list():
			stats["clips"].append(entry)
	for child in node.get_children():
		_scan(child,stats)

func _play_source_idle(node: Node) -> bool:
	if node is AnimationPlayer:
		var player: AnimationPlayer = node
		# Real generator exports a STANDING "Idle" plus "Crouch idle" and
		# "Sit idle (chair)". Substring-matching used to pick Crouch first,
		# causing crouched adults in the original real Godot QA screenshots.
		# An exact clip name (including Godot's optional -loop suffix) is
		# essential before judging adult stature/pose quality.
		for clip in player.get_animation_list():
			var label: String = str(clip).to_lower()
			if ["idle","idle-loop"].has(label):
				player.play(clip)
				print("STAGE43F confirmed STANDING original clip: "+str(clip))
				return true
	for clip in player.get_animation_list():
			var label: String = str(clip).to_lower()
			if label.ends_with("/idle") or label.ends_with("|idle"):
				player.play(clip)
				print("STAGE43F confirmed STANDING imported clip: "+str(clip))
				return true
	for child in node.get_children():
		if _play_source_idle(child):
			return true
	return false


func _stats(root_node: Node3D) -> Dictionary:
	var data: Dictionary = {"meshes":0,"low":INF,"high":-INF,
		"textured":0,"skeletons":0,"bones":0,"clips":[]}
	_scan(root_node,data)
	return data

func _verify() -> void:
	root.size = Vector2i(1280,800)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	for item in CASES:
		var hub: String = str(item["hub"])
		var life := LifeState.new()
		life.new_game("Black adult physical asset evaluation","working")
		life.travel(hub)
		var scene: PackedScene = load("res://godot/scenes/"+str(item["scene"])+".tscn")
		if scene == null:
			_fail("Missing real playable "+hub+" district")
			return
		var world: Variant = scene.instantiate()
		root.add_child(world)
		if str(item["space"]) != "outdoor" and not world.enter_room(str(item["space"])):
			_fail("Could not physically enter real civic workplace")
			return
		var contact: Dictionary = {}
		for candidate in world.market_people.visible_contacts(world.current_space):
			if str(candidate.get("id","")) == str(item["actor"]):
				contact = candidate
				break
		if contact.is_empty():
			_fail("Game's existing source person absent: "+str(item["actor"]))
			return
		var person: Node3D = contact["node"]
		var old: CharacterArt = person.get_node_or_null("ArtRig") as CharacterArt
		if old == null or not old.visible:
			_fail("Old source character unavailable for honest comparison")
			return
		world.explorer.position = person.position+Vector3(0.79,0.0,0.64)
		world._sync_camera()
		world._toggle_camera_mode()
		var life_snapshot: String = JSON.stringify(world.life.s)
		world._open_actor_dialogue(contact)
		if not world.dialogue_framing_active or world.conversation_camera.subject != person:
			_fail("Actual interaction could not focus canonical source adult")
			return
		await _settle()
		var original: Image = await _image(hub+"_current_game_black_adult_baseline")
		if original == null:
			_fail("Unable to render old actual actor for honest A/B")
			return
		# The deliberately EMPTY frame is the important negative control.
		old.visible = false
		await _settle(4)
		var empty: Image = await _image()
		var asset_path: String = "res://godot/assets/african_adults_stage43f/"+str(item["asset"])+".glb"
		var resource: Resource = load(asset_path)
		if not (resource is PackedScene):
			_fail("Authentic generator rig missing from imported Godot project "+asset_path)
			return
		var candidate: Node3D = (resource as PackedScene).instantiate() as Node3D
		if candidate == null:
			_fail("GLB did not import as an animated 3D character")
			return
		candidate.name = "Stage43F_ProofOnly_BlackAdult"
		person.add_child(candidate)
		var data: Dictionary = _stats(candidate)
		var height: float = float(data["high"])-float(data["low"])
		if height <= 0.01 or int(data["bones"]) < 25 or \
				int(data["textured"]) < 2 or (data["clips"] as Array).size() < 2:
			_fail("Not a genuinely textured/animated human "+str(data))
			return
		if height < 1.3 or height > 2.3:
			var factor: float = 1.71/height
			if factor < 0.05 or factor > 100.0:
				_fail("Bad imported adult scale "+str(data))
				return
			candidate.scale = Vector3.ONE*factor
			await _settle(3)
			data = _stats(candidate)
			height = float(data["high"])-float(data["low"])
		if height < 1.40 or height > 2.15:
			_fail("Adult remains wrong stature "+str(data))
			return
		candidate.global_position.y += person.global_position.y-float(data["low"])
		if not _play_source_idle(candidate):
			_fail("Real exported source Idle clip missing despite generated animation library")
			return
		await _settle()
		var with_human: Image = await _image(hub+"_actual_black_adult_in_playable_scene")
		if with_human == null:
			_fail("No actual source black adult render "+hub)
			return
		var visible_model: int = _changed(with_human,empty)
		var changed_from_old: int = _changed(with_human,original)
		if visible_model < 380:
			_fail("A REAL HUMAN MUST BE VISIBLE vs EMPTY in "+hub+
				"; received "+str(visible_model)+" samples. A disappearing old actor is never accepted.")
			return
		if changed_from_old < 380:
			_fail("Source model visually indistinguishable from legacy character "+hub)
			return
		if JSON.stringify(world.life.s) != life_snapshot:
			_fail("Cosmetic pilot changed citizen agency, calendar, money or life")
			return
		print("STAGE43F SOURCE BLACK ADULT "+hub+": in-world visible-vs-empty "+
			str(visible_model)+" vs-legacy "+str(changed_from_old)+
			" bone "+str(data["bones"])+" textured "+str(data["textured"])+
			" clips "+str((data["clips"] as Array).size()))
		world.free()
		await _settle(3)
	print("STAGE43F REAL GODOT PROOF: two Black source-skinned,")
	print("photo-textured, independently authored adults VISIBLE IN REAL")
	print("Market and Registry, separate empty negative controls, original")
	print("life and NPC identities unchanged. Manual art review still required.")
	quit(0)
