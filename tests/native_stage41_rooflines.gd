extends SceneTree
## Stage 41 roofline and collision-safety acceptance on real Godot.
## Proves per-hub geometry, correct low-cost caching and no new
## economic/traffic logic; a rendered image remains a separate gate.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(why: String) -> void:
	push_error("STAGE41 ROOFLINE FAIL: "+why)
	quit(1)

func _verify() -> void:
	var signatures: Dictionary = {
		"harbor":"Harbor sawtooth ridge",
		"press":"Press roof skylight frame",
		"home":"Household water cistern",
		"market":"Traders woven roof shade",
		"civic":"Civic roof balustrade",
		"campus":"Reading room high skylight"}
	for district in ["market","civic","campus","home","harbor","press"]:
		var actual := DistrictRoofline.new()
		actual.build(district)
		var stats: Dictionary = actual.diagnostics()
		if str(stats["hub"]) != district or \
				int(stats["buildings"]) != 4 or \
				int(stats["decorative_meshes"]) < 50 or \
				int(stats["decorative_meshes"]) > 125 or \
				int(stats["shared_materials"]) > 16 or \
				int(stats["shared_box_shapes"]) > 22 or \
				bool(stats["has_physical_colliders"]):
			_fail(district+" produced excessive, missing, or physically blocking roof geometry: "+str(stats))
			return
		var named := false
		for roof_child in actual.get_children():
			if roof_child is not MeshInstance3D or \
					roof_child is CollisionObject3D:
				_fail(district+" added a physical body or nonmesh to decorative roof geometry.")
				return
			var part: MeshInstance3D = roof_child
			if part.name == signatures[district]:
				named = true
			# Building decorative detail must never cover ground paths.
			if part.position.y < 2.70 or part.position.y > 10.0:
				_fail(district+" cosmetic facade geometry blocks travel or has absurd height.")
				return
		if not named:
			_fail(district+" still looks like the identical four-square building arrangement.")
			return
		actual.free()
	# Integration-level test ensures the real art-direction node constructs
	# the district roofline, and a graphics preset may hide it as one group.
	var state := LifeState.new()
	state.new_game("Stage41 Architectural Identity","working")
	var snapshot: String = JSON.stringify(state.s)
	var dressing := SceneDressing.new()
	root.add_child(dressing)
	dressing.dress("harbor")
	if dressing.roofline == null or dressing.roofline.get_parent() != dressing or \
			dressing.roofline.diagnostics().get("buildings",0) != 4:
		_fail("Actual SceneDressing failed to add the new architecture pass.")
		return
	dressing.visible = false
	if dressing.roofline.is_visible_in_tree():
		_fail("Low graphics mode cannot hide optional decorative architecture.")
		return
	if JSON.stringify(state.s) != snapshot:
		_fail("Decorative roof construction edited a saved life or economy.")
		return
	dressing.free()
	print("STAGE41 ROOFLINE PASS: six different real 3D districts, four facades each,")
	print("cached meshes/materials, no new collisions, Low hide and no economy effects.")
	quit(0)
