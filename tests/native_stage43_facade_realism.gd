extends SceneTree
## Stage43 genuine six-district facade acceptance, not a texture mock-up.
## Verifies nonblocking district-specific meshes in source world geometry.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(why: String) -> void:
	push_error("STAGE43 FACADE FAIL: "+why)
	quit(1)

func _verify() -> void:
	var signatures: Dictionary = {
		"market":"Market woven shade seam",
		"civic":"Civic pilaster",
		"campus":"Campus cross-ventilation blade",
		"home":"Residential shade louver",
		"harbor":"Harbor industrial lintel blade",
		"press":"Press notice frame"
	}
	for district in DistrictFacadeDetail.HUBS:
		var source := DistrictFacadeDetail.new()
		source.build(district)
		var stats: Dictionary = source.diagnostics()
		if stats["hub"] != district or int(stats["buildings"]) != 4 or \
				int(stats["decorative_meshes"]) < 85 or \
				int(stats["decorative_meshes"]) > 145 or \
				int(stats["district_specific_parts"]) < 8 or \
				int(stats["shared_box_shapes"]) > 32 or \
				int(stats["shared_materials"]) > 18 or \
				int(stats["physics_colliders"]) != 0 or \
				int(stats["interactables"]) != 0 or bool(stats["alters_life"]):
			_fail("Missing or overpriced physically blocking identity "+district+
				" "+str(stats))
			return
		var signature_seen := false
		for detail in source.get_children():
			if not detail is MeshInstance3D:
				_fail("Added collision, trigger, light or script-bearing object")
				return
			var mesh: MeshInstance3D = detail
			if mesh.name == signatures[district]:
				signature_seen = true
			if mesh.mesh == null or mesh.material_override == null or \
					mesh.position.y < 0.0 or mesh.position.y > 5.5 or \
					absf(mesh.position.x) > 20.0 or \
					absf(mesh.position.z) > 20.0:
				_fail("Bad building, floating detail or missing resource in "+district)
				return
		if not signature_seen:
			_fail(district+" has no actual appropriate visual signature")
			return
		# Non-source roundtrips retain same geometry count per hub.
		source.build(district)
		if source.diagnostics()["decorative_meshes"] != stats["decorative_meshes"]:
			_fail("Rebuilding introduced duplicated facade parts")
			return
		source.free()
	# Verify actual SceneDressing and source DistrictKit integration in real
	# world scenes; geometry may not hijack travel, routes, doors or LifeState.
	for district in DistrictFacadeDetail.HUBS:
		var life := LifeState.new()
		life.new_game("Stage43 Source Human Scale","working")
		life.travel(district)
		var scene_path: String = "res://godot/scenes/free_roam.tscn" \
				if district == "market" else "res://godot/scenes/"+district+"_roam.tscn"
		var scene: PackedScene = load(scene_path)
		if scene == null:
			_fail("Missing actual walkable "+district+" scene")
			return
		var world: Variant = scene.instantiate()
		root.add_child(world)
		var original: String = JSON.stringify(world.life.s)
		if world.dressing == null or world.dressing.facade_detail == null or \
				world.dressing.facade_detail.get_parent() != world.dressing or \
				world.dressing.facade_detail.diagnostics()["hub"] != district or \
				world.kit == null or world.explorer == null or world.camera == null:
			_fail("Stage43 cosmetic architecture missing from REAL "+district)
			return
		var real_buildings: int = world.dressing.facade_detail.get_child_count()
		if real_buildings < 85 or real_buildings > 145:
			_fail("Unexpected scene facade budget in "+district)
			return
		world.dressing.visible = false
		if world.dressing.facade_detail.is_visible_in_tree():
			_fail("Low graphics quality must hide optional facade")
			return
		world.dressing.visible = true
		if not world.dressing.facade_detail.is_visible_in_tree():
			_fail("Restoring quality group did not restore facade")
			return
		if JSON.stringify(world.life.s) != original:
			_fail("Architectural detail changed NPCs, finite life or inventory")
			return
		world.free()
	print("STAGE43 FACADE NATIVE PASS: six real physical hubs with different")
	print("human-scale weathering and facade signatures, bounded meshes, no")
	print("physical blockers, original save state and Low-quality group intact.")
	quit(0)
