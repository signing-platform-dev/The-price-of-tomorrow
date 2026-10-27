extends SceneTree
## Stage 14 acceptance: player may choose a genuinely playable, nonrewarding
## life path; progression follows real cash/time/inventory/council/social data.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(reason: String) -> void:
	push_error("STAGE14 FAIL: " + reason)
	quit(1)

func _verify() -> void:
	var seed := LifeState.new()
	seed.new_game("Life Threads QA","working")
	seed.travel("market")
	var scene: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if scene == null:
		_fail("No actual 3D market game.")
		return
	var world: Node3D = scene.instantiate()
	root.add_child(world)
	for n in range(4):
		await physics_frame
	var manager: LifeThreads = world.life_threads
	var panel: LifeThreadsPanel = world.thread_panel
	if manager == null or panel == null:
		_fail("Life thread tracker is not reachable in the actual playable scene.")
		return
	var cash: int = int(world.life.s["stats"]["money"])
	var week: int = int(world.life.s["week"])
	var focus: int = int(world.life.s["focus"])
	if not manager.select_track("livelihood"):
		_fail("No optional economic thread can be selected.")
		return
	world.call("_update_life_thread_hud")
	if int(world.life.s["stats"]["money"]) != cash or 			int(world.life.s["focus"]) != focus or int(world.life.s["week"]) != week:
		_fail("Selecting a path incorrectly paid or charged the player.")
		return
	if manager.guidance().get("body","").find("Buy eight") < 0:
		_fail("Guidance is not linked to actual trade activity.")
		return
	var real_vendor: Dictionary = {}
	for person in world.market_people.actors:
		if str(person.get("id","")) == "vendor":
			real_vendor = person
			break
	if real_vendor.is_empty():
		_fail("Actual street-trade NPC is unavailable.")
		return
	world.explorer.position = (real_vendor["node"] as Node3D).position+Vector3(0,0.08,0)
	world.call("_update_proximity")
	if str(world.closest.get("id","")) != "vendor":
		_fail("Real trade action cannot be reached through 3D actor proximity.")
		return
	world.call("_activate_closest")
	world.call("_choose_actor_action","buy_basic")
	var path: Dictionary = manager.active()
	if int(path.get("stage",-1)) != 1:
		_fail("Buying stock did not progress the economic path.")
		return
	if int(world.life.s["street"]["inventory"]["basic"]) != 8 or 			int(world.life.s["focus"]) != focus-1 or 			int(world.life.s["stats"]["money"]) >= cash:
		_fail("Trade milestone did not consume real money/time and grant actual inventory.")
		return
	var after_buy_cash: int = int(world.life.s["stats"]["money"])
	world.call("_choose_actor_action","sell")
	path = manager.active()
	if int(path.get("stage",-1)) != 2 or 			int(world.life.s["street"]["units_sold"]) < 1:
		_fail("Real market sale was not reflected in the life thread.")
		return
	if not str(path.get("last_cost","")).contains("sell"):
		_fail("Choice journal doesn't show the last real sale.")
		return
	world.call("_close_actor_dialogue")
	world.call("_advance_week")
	path = manager.active()
	if int(path.get("stage",-1)) != 3 or not bool(path.get("completed",false)):
		_fail("Weekly household/credit reckoning didn't resolve the trade thread.")
		return
	if int(world.life.s["week"]) != week+1:
		_fail("Life thread fabricated a second week or skipped the economic clock.")
		return
	if str(manager.guidance().get("body","")).find("moral") < 0:
		_fail("Completing a thread falsely implies a moral/payout reward.")
		return
	if not str(path.get("last_cost","")).contains("Week advanced"):
		_fail("Real household consequence not recorded.")
		return
	var reload := LifeState.new()
	var after_restart := LifeThreads.new(reload)
	if int(after_restart.active().get("stage",-1)) != 3 or 			int(reload.s["week"]) != week+1:
		_fail("Optional thread didn't survive actual saved-life reopening.")
		return
	# Other paths start with fresh baselines; switching tracks must not
	# rewind or duplicate earned receipts, debt or passage of time.
	var before_switch := manager._snapshot()
	if not manager.select_track("civic"):
		_fail("Cannot voluntarily switch to a civic life thread.")
		return
	var after_switch := manager._snapshot()
	if before_switch != after_switch or int(manager.active().get("stage",-1)) != 0:
		_fail("Switching paths altered true world resources or reused old milestones.")
		return
	world.free()
	# Test pure civic path against real petitions and independently delayed
	# replies; civic support may fluctuate with economy but uses real state.
	reload.travel("civic")
	var civic := LifeThreads.new(reload)
	civic.select_track("civic")
	var canvasses := 0
	while int(reload.s["street"]["civic"]["supporters"]) < 12 and canvasses < 10:
		if int(reload.s["focus"]) < 1:
			var weekly_before := civic._snapshot()
			var text_response: String = reload.end_week()
			civic.week_result(weekly_before,text_response)
		var baseline := civic._snapshot()
		var response: String = reload.street_action("canvass")
		civic.action_result("canvass","",baseline,response)
		canvasses += 1
	if int(civic.active().get("stage",-1)) != 1 or 			int(reload.s["street"]["civic"]["supporters"]) < 12:
		_fail("Real petition supporters were not gathered through actual civic effort.")
		return
	if int(reload.s["focus"]) < 2:
		var advance_base := civic._snapshot()
		var advance_response: String = reload.end_week()
		civic.week_result(advance_base,advance_response)
	var civic_before := civic._snapshot()
	var filing: String = reload.street_action("petition")
	civic.action_result("petition","",civic_before,filing)
	if int(civic.active().get("stage",-1)) != 2 or 			(reload.s["street"]["civic"]["pending"] as Array).is_empty():
		_fail("The civic life thread bypassed the actual eight-week petition queue.")
		return
	var pending_answer := false
	for i in range(9):
		var before_week := civic._snapshot()
		var after_week := reload.end_week()
		civic.week_result(before_week,after_week)
		if int(civic.active().get("stage",-1)) == 3:
			pending_answer = true
			break
	if not pending_answer or not bool(civic.active().get("completed",false)):
		_fail("Actual approval OR rejection did not complete the delayed civic path.")
		return
	var new_cash: int = int(reload.s["stats"]["money"])
	var new_time: int = int(reload.s["focus"])
	if not civic.select_track("neighbors"):
		_fail("A relationship thread cannot be started.")
		return
	if int(reload.s["stats"]["money"]) != new_cash or 			int(reload.s["focus"]) != new_time:
		_fail("New track selection generated money/time rewards.")
		return
	# Actual canonical NPC meetings; duplicate meetings within a week
	# cannot consume time and cannot count as a second relationship.
	var district_group := ""
	var potential: Array[String] = []
	for id in reload.s["npcs"].keys():
		var place: String = str(reload.s["npcs"][id].get("district",""))
		var peers: Array[String] = []
		for another in reload.s["npcs"].keys():
			if str(reload.s["npcs"][another].get("district","")) == place and 					int(reload.s["npcs"][another].get("contact_week",0)) != int(reload.s["week"]):
				peers.append(str(another))
		if peers.size() >= 2:
			district_group = place
			potential = peers
			break
	if district_group == "":
		_fail("No district has two available autonomous NPCs for real dialogue.")
		return
	reload.travel(district_group)
	var npc_before := civic._snapshot()
	var first_reply: String = reload.talk_to_npc(potential[0],"listen")
	civic.action_result("listen",potential[0],npc_before,first_reply)
	if int(civic.active()["stage"]) != 1:
		_fail("First real costly NPC conversation did not advance the social path.")
		return
	npc_before = civic._snapshot()
	var repeated_reply: String = reload.talk_to_npc(potential[0],"listen")
	civic.action_result("listen",potential[0],npc_before,repeated_reply)
	if int(civic.active()["stage"]) != 1:
		_fail("Speaking to the same person twice falsely counted as two contacts.")
		return
	npc_before = civic._snapshot()
	var second_reply: String = reload.talk_to_npc(potential[1],"listen")
	civic.action_result("listen",potential[1],npc_before,second_reply)
	if int(civic.active()["stage"]) != 2:
		_fail("Two genuinely different canonical NPC meetings were not counted.")
		return
	npc_before = civic._snapshot()
	var final_week: String = reload.end_week()
	civic.week_result(npc_before,final_week)
	if int(civic.active()["stage"]) != 3:
		_fail("Social thread did not reflect a lived passage of another week.")
		return
	civic.clear_track()
	if reload.s.has("life_thread"):
		_fail("Optional guide can't be dismissed without changing canonical history.")
		return
	print("STAGE14 PASS: real 3D trading and weekly bills, delayed civic petition")
	print("reply, bounded relationship memories, optional voluntary tracker and saved choices.")
	quit(0)
