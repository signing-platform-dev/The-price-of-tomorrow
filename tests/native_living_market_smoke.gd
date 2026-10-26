extends SceneTree
## Real native Godot integration gate: physical proximity -> UI dialogue ->
## canonical LifeState finance/relationships -> persistent save -> NPC route.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(reason: String) -> void:
	push_error("3D Stage 3 FAIL: " + reason)
	quit(1)

func _go_to_actor(world: Node3D, id: String) -> bool:
	var player: CharacterBody3D = world.get_node_or_null("Explorer")
	for actor in world.market_people.actors:
		if str(actor.get("id","")) != id:
			continue
		if str(actor.get("space","outdoor")) != str(world.current_space):
			continue
		var node: Node3D = actor["node"]
		player.position = node.position + Vector3(0,0.04,0)
		world.call("_update_proximity")
		if str(world.closest.get("id","")) != id:
			return false
		world.call("_activate_closest")
		return world.dialogue.visible and str(world.selected_actor.get("id","")) == id
	return false

func _verify() -> void:
	var life := LifeState.new()
	life.new_game("Market Playtest", "working")
	life.travel("market")
	var scene: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if scene == null:
		_fail("3D scene not found.")
		return
	var world: Node3D = scene.instantiate()
	root.add_child(world)
	await process_frame
	if int(world.call("interior_count")) != 3 or int(world.call("actor_count")) < 5:
		_fail("Missing shop interiors or canonical/staff NPCs.")
		return
	if not world.market_people.npc_visible("nia") or not world.market_people.npc_visible("tarek"):
		_fail("Week-one market NPCs do not match canonical LifeState itinerary.")
		return
	if not _go_to_actor(world,"vendor"):
		_fail("Physical stall trader dialogue failed to open.")
		return
	var original_cash: int = int(world.life.s["stats"]["money"])
	var original_time: int = int(world.life.s["focus"])
	if not str(world.call("perform_world_action","buy_basic")).contains("Eight goods bundles"):
		_fail("Stock purchase did not use real street engine.")
		return
	if int(world.life.s["street"]["inventory"]["basic"]) != 8 or 			int(world.life.s["stats"]["money"]) >= original_cash or 			int(world.life.s["focus"]) != original_time - 1:
		_fail("Purchase failed to debit real time and money, or credit real inventory.")
		return
	var before_invalid: int = int(world.life.s["stats"]["money"])
	world.call("perform_world_action","take_market_shift")
	if int(world.life.s["stats"]["money"]) != before_invalid:
		_fail("Vendor was able to pay wages without real employment.")
		return
	if not str(world.call("perform_world_action","sell")).contains("Sold"):
		_fail("Selling stock did not use actual demand and revenue.")
		return
	if int(world.life.s["street"]["units_sold"]) < 1 or 			int(world.life.s["street"]["inventory"]["basic"]) >= 8:
		_fail("Sold stock did not move through real economy.")
		return
	world.call("_close_actor_dialogue")
	if not _go_to_actor(world,"nia"):
		_fail("Canonical Nia character cannot be physically approached.")
		return
	var social_time: int = int(world.life.s["focus"])
	var response: String = str(world.call("perform_world_action","listen"))
	if not (response.contains("share") or response.contains("guarded")) or 			int(world.life.s["focus"]) != social_time - 1:
		_fail("Conversation did not spend time or return a real narrative response.")
		return
	var memories: int = world.life.s["npcs"]["nia"]["memories"].size()
	world.call("perform_world_action","listen")
	if int(world.life.s["focus"]) != social_time - 1 or 			world.life.s["npcs"]["nia"]["memories"].size() != memories:
		_fail("A unique weekly conversation paid out twice.")
		return
	world.call("_close_actor_dialogue")
	if not _go_to_actor(world,"supervisor"):
		_fail("Work supervisor is not physically interactive.")
		return
	var application: String = str(world.call("perform_world_action","apply_market_job"))
	if not (application.contains("Hired") or application.contains("declined")):
		_fail("Application did not return canonical job outcome.")
		return
	if int(world.life.s["focus"]) != 1:
		_fail("Applying for work did not spend real available time.")
		return
	var job_held := str(world.life.s["finance"]["job_id"]) == "market_assistant"
	if not job_held:
		_fail("Deterministic fixture expected a successful fourth-roll application.")
		return
	var cash_before_week: int = int(world.life.s["stats"]["money"])
	world.call("_advance_week")
	if int(world.life.s["week"]) != 2 or int(world.life.s["focus"]) != 5:
		_fail("Advancing time did not call the living society week engine.")
		return
	if int(world.life.s["stats"]["money"]) >= cash_before_week:
		_fail("Household living costs were skipped when time advanced.")
		return
	if not _go_to_actor(world,"supervisor"):
		_fail("Supervisor did not return for a new working week.")
		return
	var cash_before_shift: int = int(world.life.s["stats"]["money"])
	if not str(world.call("perform_world_action","take_market_shift")).contains("Earned NC"):
		_fail("Actual paid shift was unavailable despite employment.")
		return
	if int(world.life.s["stats"]["money"]) <= cash_before_shift or 			int(world.life.s["focus"]) != 3:
		_fail("Work shift did not record actual salary and time cost.")
		return
	world.call("_close_actor_dialogue")
	world.call("_advance_week")
	if int(world.life.s["week"]) != 3 or world.market_people.npc_visible("nia") or 			not world.market_people.npc_visible("mira"):
		_fail("NPCs did not follow changing canonical week-three district routes.")
		return
	var saved_cash: int = int(world.life.s["stats"]["money"])
	var saved_units: int = int(world.life.s["street"]["units_sold"])
	world.free()
	var resume := LifeState.new()
	if int(resume.s["week"]) != 3 or int(resume.s["stats"]["money"]) != saved_cash or 			int(resume.s["street"]["units_sold"]) != saved_units or 			str(resume.s["finance"]["job_id"]) != "market_assistant" or 			resume.s["npcs"]["nia"]["memories"].size() != 1:
		_fail("Restart lost wages, stock sales, NPC memories or employment.")
		return
	print("3D Stage 3 PASS: proximity trade, inventory, demand, wages, weekly NPC schedules")
	print("and conversations with actual economic and social persistence.")
	quit(0)
