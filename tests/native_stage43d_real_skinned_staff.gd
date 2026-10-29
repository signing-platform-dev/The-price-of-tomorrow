extends SceneTree
## Stage43D: integration test on real resident Market, Civic and Campus scenes.
## These are pre-existing workers, not characters invented by the graphics pass.
const SCENES := [
	{"district":"market","scene":"free_roam","space":"outdoor","id":"supervisor"},
	{"district":"market","scene":"free_roam","space":"cooperative","id":"cooperative_clerk"},
	{"district":"civic","scene":"civic_roam","space":"assembly","id":"municipal_supervisor"},
	{"district":"campus","scene":"campus_roam","space":"classroom","id":"registrar"},
	{"district":"campus","scene":"campus_roam","space":"accounts","id":"accounts_supervisor"}
]

func _initialize() -> void:
	call_deferred("_verify")

func _fail(why: String) -> void:
	push_error("STAGE43D REAL SKINNED STAFF FAIL: "+why)
	quit(1)

func _verify() -> void:
	var seen: Dictionary = {}
	for entry in SCENES:
		var district: String = str(entry["district"])
		var space: String = str(entry["space"])
		var actor_id: String = str(entry["id"])
		var state := LifeState.new()
		state.new_game("Real skinned workers: "+district,"working")
		state.travel(district)
		var scene: PackedScene = load("res://godot/scenes/"+str(entry["scene"])+".tscn")
		if scene == null:
			_fail("Missing genuine world "+district)
			return
		var world: Variant = scene.instantiate()
		root.add_child(world)
		if space != "outdoor" and not world.enter_room(space):
			_fail("Could not physically enter original "+space)
			return
		var original_life: String = JSON.stringify(world.life.s)
		var expected: Dictionary = {}
		for actor in world.market_people.visible_contacts(space):
			if str(actor.get("id","")) == actor_id:
				expected = actor
				break
		if expected.is_empty():
			_fail("Existing autonomous named worker missing from "+space+": "+actor_id)
			return
		var person: Node3D = expected["node"]
		var licensed: RiggedCharacter = person.get_node_or_null("RiggedHumanoid") as RiggedCharacter
		var original: CharacterArt = person.get_node_or_null("ArtRig") as CharacterArt
		if licensed == null or not licensed.ready_to_play or \
				licensed.original_scene == null or not licensed.visible or \
				original == null or original.visible:
			_fail("No imported visual or procedural fallback not hidden "+actor_id)
			return
		var diag: Dictionary = licensed.animation_info()
		var outfit: Dictionary = diag["outfit"]
		var layers: Dictionary = outfit.get("separate_weighted_clothing",{})
		if str(diag["license"]) != "CC0-1.0" or \
				int(diag["skeleton_bones"]) < 35 or \
				int(diag["mesh_nodes"]) < 1 or \
				str(diag["current"]) != "idle" or \
				not bool(diag["identity_only_stature"]) or \
				float(diag["visual_height"]) < 1.64 or \
				float(diag["visual_height"]) > 1.76 or \
				int(layers.get("genuinely_skinned_layers",0)) < 2:
			_fail("Source animation/real skeleton or fitted cloth absent "+actor_id+
				": "+str(diag))
			return
		var jacket: MeshInstance3D = licensed.costume.true_garments.garments.get(
			"UpperGarment") as MeshInstance3D
		var trouser: MeshInstance3D = licensed.costume.true_garments.garments.get(
			"LowerGarment") as MeshInstance3D
		if jacket == null or trouser == null or \
				not (jacket.material_override is ShaderMaterial) or \
				not (trouser.material_override is ShaderMaterial) or \
				float((jacket.material_override as ShaderMaterial).get_shader_parameter(
					"fabric_grain")) < 0.02 or \
				float((trouser.material_override as ShaderMaterial).get_shader_parameter(
					"fabric_grain")) < 0.015:
			_fail("Genuine animated worker lost matte real-source garment shader")
			return
		if licensed.original_scene.get_node_or_null("QuaterniusSkinnedSource") != null:
			_fail("Duplicated a source actor model inside another source model")
			return
		licensed.locomotion(true,false)
		if licensed.current_state != "walk" or not licensed.animated.is_playing():
			_fail("Actual moving worker cannot play real imported Walk "+actor_id)
			return
		licensed.locomotion(true,true)
		if licensed.current_state != "run":
			_fail("Skinned worker cannot run original imported Run "+actor_id)
			return
		licensed.locomotion(false,false)
		if licensed.current_state != "idle":
			_fail("Actual worker does not return to source Idle "+actor_id)
			return
		if person.get_node_or_null("CitizenNameplate") == null:
			_fail("Original near-person navigation names missing "+actor_id)
			return
		if JSON.stringify(world.life.s) != original_life:
			_fail("Skinned actor changed debt, money, agency or current week "+actor_id)
			return
		seen[actor_id] = true
		world.free()
	if seen.size() != 5:
		_fail("Not all five canonical staff remain genuine source 3D contacts")
		return
	# The original two source-skinned citizens were not decommissioned.
	if not MarketActors.RIGGED_SOURCE_PILOT.has("nia") or \
			not MarketActors.RIGGED_SOURCE_PILOT.has("tarek"):
		_fail("Original Stage11 pilot's true actor identities lost")
		return
	print("STAGE43D NATIVE PASS: five additional real, existing Market, Civic")
	print("and Campus staff use the installed CC0 GLB with true Skeleton3D,")
	print("original Walk/Run/Idle, independent source-weighted jacket/trouser,")
	print("small ID-only stature, source nameplates and immutable game life.")
	quit(0)
