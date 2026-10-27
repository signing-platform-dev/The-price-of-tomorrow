extends SceneTree
## Stage 13: real secondary *skinned* clothing surfaces, not simple
## skeleton-hung boxes; original GLB weights and source skeleton must match.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(reason: String) -> void:
	push_error("STAGE13 FAIL: " + reason)
	quit(1)

func _verify() -> void:
	print("STAGE13 TRACE 01 start")
	var seed := LifeState.new()
	seed.new_game("True-clothes QA","working")
	seed.travel("market")
	var stage: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if stage == null:
		_fail("Old Market source scene not found.")
		return
	print("STAGE13 TRACE 02 instantiated")
	var world: Node3D = stage.instantiate()
	root.add_child(world)
	for n in range(4):
		await physics_frame
	var hero: CharacterBody3D = world.get_node_or_null("Explorer")
	var rig: RiggedCharacter = hero.get_node_or_null("RiggedHumanoid") if hero != null else null
	if rig == null or not rig.garments_ready_to_play or rig.costume == null:
		_fail("Skinned stage 11 protagonist or costume source not available.")
		return
	print("STAGE13 TRACE 03 world built")
	var apparel: SkinnedOutfitLayers = rig.costume.true_garments
	if apparel == null or not apparel.garments_ready:
		_fail("Real source-weighted garment shell extraction failed.")
		return
	var report: Dictionary = apparel.diagnostics()
	if int(report["layer_count"]) < 2 or int(report["genuinely_skinned_layers"]) < 2:
		_fail("Expected both a separate weighted jacket and weighted trousers.")
		return
	var counts: Dictionary = report["source_triangles_reused"]
	if int(counts.get("UpperGarment",0)) < 50 or 			int(counts.get("LowerGarment",0)) < 50:
		_fail("Garments contain too few true fitted source polygon faces.")
		return
	for garment in apparel.garments.values():
		var skinned: MeshInstance3D = garment
		if skinned.mesh != rig.costume.source_skin_meshes[0].mesh:
			_fail("Garments should share source CC0 skin topology, not generate expensive copies.")
			return
		if not (skinned.material_override is ShaderMaterial):
			_fail("Separate body region has no original anatomy-masking garment shader.")
			return
		if skinned.skin == null:
			_fail("Wardrobe mesh has no actual skin resource.")
			return
		if skinned.skeleton.is_empty():
			_fail("Wardrobe mesh is not bound to an animated Skeleton3D path.")
			return
		var resolved: Node = skinned.get_node_or_null(skinned.skeleton)
		if not (resolved is Skeleton3D):
			_fail("Wardrobe mesh lost its real source skeleton path.")
			return
		if skinned.get_parent() != rig.costume.source_skin_meshes[0].get_parent():
			_fail("A fitted surface is not aligned to the underlying skinned body.")
			return
		var arrays: Array = skinned.mesh.surface_get_arrays(0)
		var pverts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var joints: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
		if pverts.size() < 150 or joints.size() != weights.size() or 				joints.size() < pverts.size()*4:
			_fail("Garment material is just a rigid shell with no vertex-weight stream.")
			return
	print("STAGE13 TRACE 04 skinned layers valid")
	var old_jacket_color: Color = apparel.color_for("UpperGarment")
	var start_cash: int = int(world.life.s["stats"]["money"])
	var start_focus: int = int(world.life.s["focus"])
	var start_week: int = int(world.life.s["week"])
	world.call("_cycle_avatar_style")
	var office_tint: Color = apparel.color_for("UpperGarment")
	if office_tint.is_equal_approx(old_jacket_color):
		_fail("Changing appearance does not recolor the actual skinned jacket.")
		return
	var trouser_tint: Color = apparel.color_for("LowerGarment")
	if office_tint.is_equal_approx(trouser_tint):
		_fail("The generated jacket and trousers are only one shared tint.")
		return
	rig.locomotion(true,false)
	if rig.current_state != "walk":
		_fail("Existing imported Walk clip was lost with the new garments.")
		return
	rig.locomotion(true,true)
	if rig.current_state != "run":
		_fail("Existing imported Run clip was lost with the new garments.")
		return
	if not rig.play_activity("working",1.2) or rig.current_state != "working":
		_fail("Real imported Working clip became unavailable with skinned clothes.")
		return
	rig.advance_activity(2.0)
	if rig.current_state != "idle":
		_fail("Work activity cannot return to Idle in new garment setup.")
		return
	if int(world.life.s["stats"]["money"]) != start_cash or 			int(world.life.s["focus"]) != start_focus or 			int(world.life.s["week"]) != start_week:
		_fail("Pure avatar rendering changed game money/time/life.")
		return
	print("STAGE13 TRACE 05 animation and economy")
	var saved := LifeState.new()
	if str(saved.s.get("visual_preferences",{}).get("avatar_style","")) != "Office":
		_fail("Visual style did not persist with save and other player settings.")
		return
	# NPCs with separate animated instances keep their own genuine
	# geometry/skeleton bindings, not a single mutable clothing singleton.
	var fitted_npcs := 0
	for person in world.market_people.actors:
		var node: Node3D = person["node"]
		var other: RiggedCharacter = node.get_node_or_null("RiggedHumanoid")
		if other == null or not other.garments_ready_to_play:
			continue
		if other.costume == null or other.costume.true_garments == null or 				not other.costume.true_garments.garments_ready:
			_fail("Autonomous named NPC did not receive independent skinned clothing.")
			return
		if other.costume.true_garments == apparel:
			_fail("Player and NPC illegally share the same mutable garment geometry.")
			return
		fitted_npcs += 1
	if fitted_npcs < 1:
		_fail("No real 3D NPC actor receives the new clothing system.")
		return
	if not world.call("enter_room","cooperative") or not world.call("leave_room"):
		_fail("Outfit upgrade broke walkable workplaces and their exits.")
		return
	print("STAGE13 TRACE 06 NPC and entry checks")
	world.free()
	var reload_scene: Node3D = stage.instantiate()
	root.add_child(reload_scene)
	await process_frame
	var restored: RiggedCharacter = reload_scene.get_node("Explorer").get_node("RiggedHumanoid")
	if restored.costume.selected != "Office" or not restored.costume.true_garments.garments_ready:
		_fail("A game reload lost the player's separate fitted-clothing state.")
		return
	reload_scene.free()
	print("STAGE13 TRACE 07 world reloaded")
	var ledger: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/art_manifest.json"))
	if not ledger is Dictionary:
		_fail("Third-party/procedural-art provenance ledger unreadable.")
		return
	var found := false
	for asset in ledger.get("runtime_assets",[]):
		if str(asset.get("path","")) == "godot/scripts/skinned_outfit_layers.gd":
			found = str(asset.get("kind","")) == "code_generated_original" and 					not bool(asset.get("final_art_approved",true))
	if not found:
		_fail("First fitted clothing meshes lacked truthful art-license ledger.")
		return
	print("STAGE13 PASS: separately weighted jacket and trousers on actual")
	print("animated skeletons, distinct materials, economic/save integrity.")
	quit(0)
