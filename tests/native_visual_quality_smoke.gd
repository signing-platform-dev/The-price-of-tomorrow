extends SceneTree
## Stage 7 native quality engineering: original batched geometry, zoom
## readability, persisted per-hub camera and unaltered canonical life.
func _initialize() -> void:
	call_deferred("_check")

func _fail(message: String) -> void:
	push_error("STAGE7 FAIL: " + message)
	quit(1)

func _check() -> void:
	var seed := LifeState.new()
	seed.new_game("Stage7 Visual QA","working")
	seed.travel("market")
	var scene: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if scene == null:
		_fail("Native market scene missing.")
		return
	var world: Node3D = scene.instantiate()
	root.add_child(world)
	for n in range(4):
		await physics_frame
	var quality: MarketQuality = world.get_node_or_null("BatchedMarketQuality")
	if quality == null:
		_fail("Old Market benchmark art kit was not instantiated.")
		return
	var data: Dictionary = world.call("stage7_metrics")
	if int(data["quality"].get("batch_nodes",0)) != 4 or 			int(data["quality"].get("batched_instances",0)) < 500 or 			int(data["quality"].get("standalone_decor_meshes",999)) > 65:
		_fail("Paving/traffic/roofing are not efficiently batched.")
		return
	var prev: int = 0
	for batch in quality.batches:
		if batch.multimesh == null or batch.multimesh.instance_count <= 0:
			_fail("Geometry batch created an empty or missing MultiMesh.")
			return
		prev += batch.multimesh.instance_count
	if prev != int(data["quality"]["batched_instances"]):
		_fail("Decorative instance count mismatches actual Godot MultiMesh.")
		return
	var hero: CharacterBody3D = world.get_node_or_null("Explorer")
	if hero == null:
		_fail("Visual upgrades broke the controllable main character.")
		return
	# The more readable isometric interior has a closer camera, without
	# permanently discarding the player's selected outdoor zoom level.
	world.camera.size = 26.0
	var old_week: int = int(world.life.s["week"])
	var old_cash: int = int(world.life.s["stats"]["money"])
	var old_focus: int = int(world.life.s["focus"])
	if not world.call("enter_room","cooperative"):
		_fail("Market cooperative physical entrance regressed.")
		return
	if absf(world.camera.size - 13.5) > 0.02:
		_fail("Indoor zoom does not favor readable interiors.")
		return
	world.call("_save_exploration")
	var restored_state := LifeState.new()
	if absf(float(restored_state.s["exploration_hubs"]["market"]["exterior_zoom"]) - 26.0) > 0.02:
		_fail("Exterior camera angle/zoom is not saved across interior visits.")
		return
	if not world.call("leave_room") or absf(world.camera.size - 26.0) > 0.02:
		_fail("Exiting a room did not restore user's chosen outside framing.")
		return
	if int(world.life.s["stats"]["money"]) != old_cash or 			int(world.life.s["focus"]) != old_focus or 			int(world.life.s["week"]) != old_week:
		_fail("Cosmetic work interfered with the finite-life economic clock.")
		return
	world.call("_save_exploration")
	world.free()
	var reopened: Node3D = scene.instantiate()
	root.add_child(reopened)
	await process_frame
	if absf(reopened.camera.size - 26.0) > 0.02 or 			reopened.current_space != "outdoor" or 			not reopened.stage7_metrics()["quality"].has("batched_instances"):
		_fail("Reload lost outdoor camera preferences or benchmark geometry.")
		return
	reopened.free()
	# Only one hub gets the expensive art benchmark; other districts keep
	# their original paths and life simulation without duplicate dressing.
	restored_state.s["district"] = "civic"
	restored_state.save_game()
	var civic: PackedScene = load("res://godot/scenes/civic_roam.tscn")
	var district: Node3D = civic.instantiate()
	root.add_child(district)
	await process_frame
	if district.get_node_or_null("BatchedMarketQuality") != null or 			str(district.hub_id) != "civic":
		_fail("Market prototype geometry spilled into unrelated district.")
		return
	district.free()
	print("3D Stage 7 PASS: 4 instanced batches, >500 decorations, optimized scene")
	print("readable enter/exit camera, saved world state, financial invariants.")
	quit(0)
