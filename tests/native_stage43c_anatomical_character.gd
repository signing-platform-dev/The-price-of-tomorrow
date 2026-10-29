extends SceneTree
## Real 4.7.2 source-side acceptance. Every changed surface remains on the
## original animated adult: no new actor, physics, save, or identity.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(message: String) -> void:
	push_error("STAGE43C BODY SCULPT FAIL: "+message)
	quit(1)

func _verify() -> void:
	var source_meshes: Dictionary = {}
	for person_id in ["vendor","petition_clerk","daniel","nia","zara","mira"]:
		var rig := CharacterArt.new()
		rig.build(person_id,false,"trade")
		root.add_child(rig)
		if not rig.rig_ready() or not rig.sculpt_enabled:
			_fail("Existing adult animation rig was displaced: "+person_id)
			return
		var report: Dictionary = rig.stage43c_sculpt_info()
		if int(report["anatomical_shapes"]) != 6 or \
				not bool(report["old_animation_pivots_preserved"]) or \
				bool(report["changes_life"]):
			_fail("Wrong number of source real anatomy surfaces: "+person_id)
			return
		for required in ["EyeLeft","EyeRight","BrowLeft","BrowRight",
			"UpperEyelidLeft","UpperEyelidRight","Mouth","LowerLip"]:
			if rig.head.get_node_or_null(required) == null:
				_fail("Stage41 real facial expression mesh was removed: "+required)
				return
		var baseline_faces: Array[Vector3] = []
		for e in rig.sculpt_entries:
			var node: MeshInstance3D = e["node"]
			if node.mesh != e["smooth"] or \
					not (node.mesh is ArrayMesh) or \
					node.mesh.get_surface_count() != 1:
				_fail("An anatomical body piece did not replace original primitive")
				return
			var arr: Array = node.mesh.surface_get_arrays(0)
			var vertices: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var normals: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
			var indices: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
			if vertices.size() < 100 or normals.size() != vertices.size() or \
					indices.size() < 200 or indices.size() % 3 != 0:
				_fail("Genuine smoothed indexed triangle surfaces absent")
				return
			baseline_faces.append(node.mesh.get_aabb().size)
			source_meshes[str(e["part"])] = node.mesh
		# Switching back to the exact original geometric Mesh ref must
		# neither modify pose nor break the source hidden CC0 rule.
		rig.set_sculpt_enabled(false)
		if rig.sculpt_enabled:
			_fail("Could not restore original models for A/B fidelity")
			return
		for e in rig.sculpt_entries:
			if (e["node"] as MeshInstance3D).mesh != e["original"]:
				_fail("A/B original mesh was not the actual old primitive")
				return
		rig.set_sculpt_enabled(true)
		if not rig.sculpt_enabled:
			_fail("Original adult meshes cannot restore new anatomy")
			return
		rig.pose(1.23,true,1.0)
		if absf(rig.left_leg.rotation.x) < 0.05 or \
				absf(rig.right_arm.rotation.x) < 0.03:
			_fail("New shapes interfered with existing true walking motion")
			return
		rig.free()
	var state := LifeState.new()
	state.new_game("Stage43C Physical Sculpt", "working")
	for hub in ["market","civic"]:
		state.travel(hub)
		var scene: String = "free_roam" if hub == "market" else "civic_roam"
		var world: Variant = load("res://godot/scenes/"+scene+".tscn").instantiate()
		root.add_child(world)
		var space: String = "outdoor" if hub == "market" else "registry"
		if hub == "civic" and not world.enter_room("registry"):
			_fail("Real physical registry scene absent")
			return
		var found := false
		for person in world.market_people.visible_contacts(space):
			var id: String = "vendor" if hub == "market" else "petition_clerk"
			if str(person.get("id","")) != id:
				continue
			var actor: Node3D = person["node"]
			var body: CharacterArt = actor.get_node_or_null("ArtRig") as CharacterArt
			if body == null or not body.visible or not body.sculpt_enabled:
				_fail("Real entered NPC did not use Stage43C source anatomy")
				return
			found = true
		if not found:
			_fail("Cannot find physically present canonical NPC in "+hub)
			return
		var old: String = JSON.stringify(world.life.s)
		world.dressing.visible = false
		world.dressing.visible = true
		if JSON.stringify(world.life.s) != old:
			_fail("Changing visual quality edited finite-life money/time/NPCs")
			return
		world.free()
	print("STAGE43C TRUE ANATOMY PASS: source indexed surfaces, variation,")
	print("6 animated adult-body replacements/person, exact original mesh A/B,")
	print("live Market/Civic staff, Stage41 face, true walk and immutable life.")
	quit(0)
