extends SceneTree
## Stage 2 engine acceptance: real in-world doors, walkable interiors,
## gameplay links and save restoration. All checks run in official Godot.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(reason: String) -> void:
	push_error("3D Stage 2 FAIL: " + reason)
	quit(1)

func _verify() -> void:
	var seed := LifeState.new()
	seed.new_game("Interior Test", "working")
	seed.travel("market")
	var starting_week: int = int(seed.s["week"])
	var starting_money: int = int(seed.s["stats"]["money"])
	var scene: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if scene == null:
		_fail("Cannot load free roam scene.")
		return
	var world: Node3D = scene.instantiate()
	root.add_child(world)
	await process_frame
	if int(world.call("interior_count")) != 3 or int(world.call("hotspot_count")) < 15:
		_fail("Expected 3 unique interiors and at least 15 reachable gameplay markers.")
		return
	var kit: MarketKit = world.get_node_or_null("MarketEnvironmentKit")
	var hero: CharacterBody3D = world.get_node_or_null("Explorer")
	if kit == null or hero == null:
		_fail("Missing physical neighborhood kit or CharacterBody3D.")
		return
	for name in ["cooperative", "council", "community"]:
		if not kit.has_room(name) or kit.room_spawn(name).x < 60.0:
			_fail("Missing physically separated playable room: " + name)
			return
	# Entry must be accessible through proximity + the actual E/A action code,
	# not a test-only fake teleport.
	var entry: Dictionary = {}
	for item in world.hotspots:
		if item.get("kind", "") == "enter" and item.get("destination", "") == "cooperative":
			entry = item
			break
	if entry.is_empty():
		_fail("Cooperative street entrance missing.")
		return
	hero.position = entry["position"] + Vector3(0,0.2,0)
	world.call("_update_proximity")
	if world.closest.get("kind", "") != "enter":
		_fail("Real entry trigger cannot be approached from the street.")
		return
	world.call("_activate_closest")
	await physics_frame
	if str(world.current_space) != "cooperative" or hero.position.x < 60.0:
		_fail("Proximity interaction did not place the player indoors.")
		return
	var before: Vector3 = hero.position
	Input.action_press("tpt_forward")
	for frame in range(24):
		await physics_frame
	Input.action_release("tpt_forward")
	if before.distance_to(hero.position) < 0.3:
		_fail("Character cannot walk within the actual furnished interior.")
		return
	if world.call("enter_room","council"):
		_fail("Player bypassed required room exit.")
		return
	# Door transition is saved without changing life, money, career or time.
	var check := LifeState.new()
	if check.s.get("exploration", {}).get("space", "") != "cooperative":
		_fail("Entering a room was not persisted in the existing game save.")
		return
	if int(check.s["week"]) != starting_week or int(check.s["stats"]["money"]) != starting_money:
		_fail("Physical doorway incorrectly charged simulation time or money.")
		return
	world.free()
	var restored: Node3D = scene.instantiate()
	root.add_child(restored)
	await process_frame
	if str(restored.current_space) != "cooperative":
		_fail("Re-opening the 3D scene did not restore the saved interior.")
		return
	if not restored.call("leave_room"):
		_fail("Indoor exit door failed.")
		return
	if str(restored.current_space) != "outdoor":
		_fail("Room exit did not return to street.")
		return
	var outside: CharacterBody3D = restored.get_node_or_null("Explorer")
	if outside == null or absf(outside.position.x - float(entry["position"].x)) > 0.3:
		_fail("Exit failed to return to the actual exterior entry point.")
		return
	if not restored.call("enter_room","council"):
		_fail("Council room cannot be entered after the cooperative.")
		return
	if not restored.call("leave_room"):
		_fail("Council room cannot be exited.")
		return
	if not restored.call("enter_room","community"):
		_fail("Community room cannot be entered.")
		return
	var scene_save := LifeState.new()
	if scene_save.s.get("exploration", {}).get("space", "") != "community":
		_fail("Second interior transfer not committed to save.")
		return
	restored.free()
	print("3D Stage 2 PASS: 3 furnished physical interiors, door activation, movement,")
	print("session restoration, exterior return, multiple rooms, life/economy integrity.")
	quit(0)
