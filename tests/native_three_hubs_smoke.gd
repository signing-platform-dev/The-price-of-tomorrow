extends SceneTree
## Stage 5 native end-to-end: two additional 3D districts, physical doors,
## legal civic filing, tuition, municipal/accounting work and bus travel costs.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(reason: String) -> void:
	push_error("3D Stage 5 FAIL: " + reason)
	quit(1)

func _walk_to_actor(world: Node3D, target: String) -> bool:
	var hero: CharacterBody3D = world.get_node_or_null("Explorer")
	if hero == null:
		return false
	for item in world.market_people.actors:
		if str(item.get("id","")) != target or str(item.get("space","")) != str(world.current_space):
			continue
		var npc: Node3D = item["node"]
		hero.position = npc.position + Vector3(0,0.04,0)
		world.call("_update_proximity")
		if str(world.closest.get("id","")) != target:
			return false
		world.call("_activate_closest")
		return world.dialogue.visible and str(world.selected_actor.get("id","")) == target
	return false

func _enter_real_door(world: Node3D, room: String) -> bool:
	var hero: CharacterBody3D = world.get_node("Explorer")
	for point in world.hotspots:
		if str(point.get("kind","")) != "enter" or str(point.get("destination","")) != room:
			continue
		hero.position = point["position"] + Vector3(0,0.2,0)
		world.call("_update_proximity")
		if str(world.closest.get("kind","")) != "enter":
			return false
		world.call("_activate_closest")
		return str(world.current_space) == room
	return false

func _verify() -> void:
	var seed := LifeState.new()
	seed.new_game("Three Districts","working")
	seed.travel("civic")
	var civic_scene: PackedScene = load("res://godot/scenes/civic_roam.tscn")
	var campus_scene: PackedScene = load("res://godot/scenes/campus_roam.tscn")
	if civic_scene == null or campus_scene == null:
		_fail("The two new Godot hub scenes do not load.")
		return
	var civic: Node3D = civic_scene.instantiate()
	root.add_child(civic)
	for n in range(10):
		await physics_frame
	if str(civic.hub_id) != "civic" or int(civic.call("interior_count")) != 2:
		_fail("Civic Square is not a real 3D neighborhood with two interiors.")
		return
	if not civic.market_people.npc_visible("daniel") or not civic.market_people.npc_visible("elias"):
		_fail("Canonical civic NPC schedules are not represented in Civic Square.")
		return
	if not _enter_real_door(civic,"registry"):
		_fail("The registry front door cannot be approached and entered.")
		return
	if not _walk_to_actor(civic,"petition_clerk"):
		_fail("Petition clerk is not physically approachable inside the registry.")
		return
	var money_before: int = int(civic.life.s["stats"]["money"])
	var focus_before: int = int(civic.life.s["focus"])
	var canvass: String = str(civic.call("perform_world_action","canvass"))
	if not canvass.contains("support") or 			int(civic.life.s["street"]["civic"]["supporters"]) < 2 or 			int(civic.life.s["stats"]["money"]) >= money_before or 			int(civic.life.s["focus"]) != focus_before-1:
		_fail("In-world canvassing did not debit real cash/time and gain supporters.")
		return
	var unauth_cash: int = int(civic.life.s["stats"]["money"])
	civic.call("perform_world_action","learn")
	if int(civic.life.s["stats"]["money"]) != unauth_cash:
		_fail("A petition clerk illegally allowed campus tuition.")
		return
	civic.life.s["street"]["civic"]["supporters"] = 12
	var filing: String = str(civic.call("perform_world_action","petition"))
	if not filing.contains("twelve signatures") or 			int(civic.life.s["street"]["civic"]["petitions"]) != 1 or 			int(civic.life.s["focus"]) != focus_before - 3:
		_fail("Official filing did not create the canonical time-priced council petition.")
		return
	civic.call("_close_actor_dialogue")
	if not civic.call("leave_room"):
		_fail("Civic exterior transition failed.")
		return
	# Insufficient weekly time cannot be bypassed by scene switches.
	civic.life.s["focus"] = 0
	civic.life.save_game()
	var transit_point: Dictionary = {}
	for item in civic.hotspots:
		if str(item.get("kind","")) == "district_travel" and str(item.get("destination","")) == "campus":
			transit_point = item
			break
	if transit_point.is_empty():
		_fail("Civic Square lacks a real interdistrict bus marker.")
		return
	civic.explorer.position = transit_point["position"] + Vector3(0,0.2,0)
	if str(civic.call("travel_to_3d_district","campus")) != "Not enough time to make this journey." or 			str(civic.life.s["district"]) != "civic":
		_fail("Transport bypassed existing real time/resource rules.")
		return
	civic.life.s["focus"] = 4
	civic.life.save_game()
	var fare_before: int = int(civic.life.s["stats"]["money"])
	var bus: String = str(civic.call("travel_to_3d_district","campus"))
	if not bus.begins_with("Journey completed"):
		_fail("Civic → campus bus connection failed: "+bus)
		return
	for n in range(4):
		await process_frame
	var campus: Node3D = current_scene
	if campus == null or str(campus.hub_id) != "campus" or int(campus.call("interior_count")) != 2:
		_fail("Paid transport did not enter an actual Learning Centre 3D scene.")
		return
	if int(campus.life.s["stats"]["money"]) >= fare_before or int(campus.life.s["focus"]) != 3:
		_fail("Actual bus transport did not debit fare and focus.")
		return
	if not campus.market_people.npc_visible("samuel"):
		_fail("The teacher Samuel should appear at the Learning Centre in week one.")
		return
	if not campus.life.s.get("exploration_hubs",{}).has("civic"):
		_fail("Original civic position was not preserved for later visits.")
		return
	if not _enter_real_door(campus,"classroom") or not _walk_to_actor(campus,"registrar"):
		_fail("Learning Centre classroom or registrar is not physically interactable.")
		return
	var edu_before: int = int(campus.life.s["stats"]["education"])
	var school_cash: int = int(campus.life.s["stats"]["money"])
	var school_focus: int = int(campus.life.s["focus"])
	var learned: String = str(campus.call("perform_world_action","learn"))
	if not learned.contains("Attend evening classes") or 			int(campus.life.s["stats"]["education"]) != edu_before+1 or 			int(campus.life.s["stats"]["money"]) != school_cash-100 or 			int(campus.life.s["focus"]) != school_focus-2:
		_fail("Classroom tuition did not spend real time/cash or produce learning.")
		return
	campus.call("_close_actor_dialogue")
	if not campus.call("leave_room") or not _enter_real_door(campus,"accounts"):
		_fail("Campus accounts building is not a separately walkable room.")
		return
	if not _walk_to_actor(campus,"accounts_supervisor"):
		_fail("Accounts supervisor cannot be approached in the office.")
		return
	# Controlled qualifications and a known favorable random stream test
	# the real existing job engine, not an invented payday endpoint.
	campus.life.s["stats"]["education"] = 3
	campus.life.s["stats"]["career_experience"] = 5
	campus.life.s["stats"]["network"] = 8
	campus.life.s["seed"] = 1
	var result: String = str(campus.call("perform_world_action","apply_accounts_job"))
	if not result.contains("Hired") or str(campus.life.s["finance"]["job_id"]) != "accounts_clerk":
		_fail("Qualified character could not apply through the actual native job system: "+result)
		return
	campus.call("_advance_week")
	# Advancing week closes the dialogue, resets five weekly focus units
	# and charges household costs through the canonical simulation.
	if int(campus.life.s["focus"]) != 5:
		_fail("Learning Centre is not connected to the real weekly life simulation.")
		return
	if not _walk_to_actor(campus,"accounts_supervisor"):
		_fail("Accounts staff should be available next morning.")
		return
	var pay_before: int = int(campus.life.s["stats"]["money"])
	var wage: String = str(campus.call("perform_world_action","take_accounts_shift"))
	if not wage.contains("Earned NC") or int(campus.life.s["stats"]["money"]) <= pay_before:
		_fail("Accounts shift did not pay wages using the real economy.")
		return
	var loaded := LifeState.new()
	if loaded.s.get("exploration_hubs",{}).size() < 1 or 			str(loaded.s["finance"]["job_id"]) != "accounts_clerk" or 			int(loaded.s["street"]["civic"]["petitions"]) != 1 or 			int(loaded.s["stats"]["education"]) != 3:
		_fail("City travel, petitions, jobs or education failed save/load.")
		return
	campus.free()
	civic.free()
	print("3D Stage 5 PASS: three explorable hubs, physical entrances,")
	print("licensed native life rules for bus fares, petitions, education and wages.")
	quit(0)
