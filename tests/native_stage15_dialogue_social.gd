extends SceneTree
## Stage 15: source-authored nine-person 3D dialogue, actual accepted
## introduction (no forced RNG), paid reciprocity and genuinely delayed
## no-repayment trust impact. Preserves canonical LifeState finances.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(message: String) -> void:
	push_error("STAGE15 FAIL: " + message)
	quit(1)

func _verify() -> void:
	var seed := LifeState.new()
	seed.new_game("NPC Accountability QA","working")
	seed.travel("market")
	# A real allowed introduction; high network controls probability via
	# the existing game, not through a test-only direct gift.
	seed.s["stats"]["network"] = 20
	seed.s["relations"]["nia"] = 8
	seed.s["seed"] = 1
	seed.save_game()
	var world_scene: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if world_scene == null:
		_fail("Real 3D scene missing.")
		return
	var world: Node3D = world_scene.instantiate()
	root.add_child(world)
	for i in range(5):
		await physics_frame
	if world.npc_dialogue == null or world.npc_dialogue.characters.size() != 9:
		_fail("Every original named character must have a distinct authored conversational voice.")
		return
	var lines: Dictionary = {}
	for id in ["ama","daniel","nia","samuel","mira","elias","bako","zara","tarek"]:
		if not world.npc_dialogue.characters.has(id):
			_fail("No authored speaker: " + id)
			return
		var intro: String = str(world.npc_dialogue.characters[id].get("opening",""))
		if intro.length() < 18 or lines.has(intro):
			_fail("Character voices are missing or mechanically duplicated.")
			return
		lines[intro] = true
	var nia_actor: Dictionary = {}
	for info in world.market_people.actors:
		if str(info.get("id","")) == "nia":
			nia_actor = info
			break
	if nia_actor.is_empty():
		_fail("Contractor Nia is not physically present in the real simulated market.")
		return
	world.explorer.position = (nia_actor["node"] as Node3D).position + Vector3(0,0.08,0)
	world.call("_update_proximity")
	if str(world.closest.get("id","")) != "nia":
		_fail("Can't approach the actual NPC and open natural interaction.")
		return
	world.call("_activate_closest")
	if world.dialogue == null or not world.dialogue.visible:
		_fail("Real conversation window did not open.")
		return
	if world.outcome_line != null and world.outcome_line.visible:
		_fail("The HUD feedback overlaps the open 3D conversation.")
		return
	var intro: String = world.npc_dialogue.character_line("nia")
	if not intro.contains("shipment"):
		_fail("The named contractor has no specific context-appropriate opening.")
		return
	var before_cash: int = int(world.life.s["stats"]["money"])
	var before_focus: int = int(world.life.s["focus"])
	var before_network: int = int(world.life.s["stats"]["network"])
	var before_relation: int = int(world.life.s["relations"]["nia"])
	world.call("_choose_actor_action","request")
	var offer: Dictionary = NPCReciprocity.pending(world.life.s,"nia")
	if offer.is_empty():
		_fail("Canonical real accepted introduction did not create a social expectation.")
		return
	if int(world.life.s["stats"]["network"]) != before_network+1 or 			int(world.life.s["focus"]) != before_focus-1 or 			int(offer.get("due_week",0)) != int(world.life.s["week"])+3:
		_fail("Existing introduction mechanics and the three-week limit no longer agree.")
		return
	if not world.last_actor_voice.contains("Nia Kebre") or 			not world.last_actor_voice.contains("I know someone"):
		_fail("Successful canonical favor did not display the real speaker's authored reaction.")
		return
	if NPCReciprocity.availability(world.life.s,"nia") != "":
		_fail("Player cannot reciprocate even while the real person is beside them.")
		return
	var offered_as_first_action := false
	for child in world.dialogue_body.get_children():
		if child is Button and str((child as Button).text).contains("Help with correspondence"):
			offered_as_first_action = true
			break
	if not offered_as_first_action:
		_fail("Affordable social follow-up is buried in the dialog instead of offered explicitly.")
		return
	var before_repay: int = int(world.life.s["focus"])
	var relation_after_request: int = int(world.life.s["relations"]["nia"])
	world.call("_choose_actor_action","reciprocate")
	if not NPCReciprocity.pending(world.life.s,"nia").is_empty():
		_fail("The player's paid return of help was not recorded.")
		return
	if int(world.life.s["stats"]["money"]) != before_cash-NPCReciprocity.COST_NC or 			int(world.life.s["focus"]) != before_repay-1 or 			int(world.life.s["relations"]["nia"]) != relation_after_request+2:
		_fail("Reciprocity must cost actual time/money and affect only authentic relationships.")
		return
	if NPCReciprocity.request_availability(world.life.s,"nia") == "":
		_fail("Repaid NPC can be repeatedly farmed for introductions without cooldown.")
		return
	var recent: Array = world.life.s["social_reciprocity"]["history"]
	if recent.is_empty() or str(recent[0].get("status","")) != "repaid":
		_fail("Reciprocated introduction was not saved in bounded social history.")
		return
	if str(world.life.s["npcs"]["nia"]["memories"][0].get("approach","")) != "reciprocate":
		_fail("Actual NPC personal memory did not record the return of help.")
		return
	world.call("_close_actor_dialogue")
	if world.outcome_line != null and not world.outcome_line.visible:
		_fail("The normal outcome HUD was not restored after conversation ended.")
		return
	# An independent second favor: allowed by the canonical RNG, but the
	# player keeps other obligations and does not buy the same social result.
	world.life.s["relations"]["tarek"] = 8
	world.life.s["seed"] = 1
	var before_second: int = int(world.life.s["focus"])
	var lender_result: String = world.life.talk_to_npc("tarek","request")
	if not lender_result.begins_with("A favor is granted"):
		_fail("Second real source RNG interaction unexpectedly refused a high-trust favor.")
		return
	if int(world.life.s["focus"]) != before_second-1:
		_fail("Second favor lacked existing canonical relationship time cost.")
		return
	if NPCReciprocity.pending(world.life.s,"tarek").is_empty():
		_fail("Second favor did not create a separately tracked individual obligation.")
		return
	var lender_trust: int = int(world.life.s["relations"]["tarek"])
	var start_week: int = int(world.life.s["week"])
	for n in range(3):
		var after_week: String = world.life.end_week()
		if not after_week.begins_with("Week "):
			_fail("Real household and independent NPC weekly economy didn't advance.")
			return
	if int(world.life.s["week"]) != start_week+3:
		_fail("The obligation did not wait exactly three original weeks.")
		return
	if not NPCReciprocity.pending(world.life.s,"tarek").is_empty() or 			int(world.life.s["relations"]["tarek"]) != lender_trust-1:
		_fail("Expired introduction did not result in one specific delayed trust consequence.")
		return
	if NPCReciprocity.request_availability(world.life.s,"tarek") == "":
		_fail("Expired NPC introduction allows immediate repeated network farming.")
		return
	var elapsed: int = 0
	for item in world.life.s["social_reciprocity"]["history"]:
		if str(item.get("npc_id","")) == "tarek" and str(item.get("status","")) == "elapsed":
			elapsed += 1
	if elapsed != 1:
		_fail("Unreturned social debt processed zero or multiple times.")
		return
	var before_repeat: int = int(world.life.s["relations"]["tarek"])
	var none: Array[String] = NPCReciprocity.advance(world.life.s)
	if not none.is_empty() or int(world.life.s["relations"]["tarek"]) != before_repeat:
		_fail("Delayed social consequence is not idempotent.")
		return
	var after_restart := LifeState.new()
	if int(after_restart.s["relations"]["tarek"]) != before_repeat or 			after_restart.s["social_reciprocity"]["history"].size() < 2 or 			not after_restart.s["social_reciprocity"]["open"].is_empty():
		_fail("Actual saved relationship debts and remembered NPC consequences did not persist.")
		return
	if world.stage15_diagnostics().get("authored_characters",0) != 9:
		_fail("Stage 15 visual diagnostic must use all nine authored voices.")
		return
	# No artificial moral, salary or social-reward counter was introduced.
	if world.life.s.has("morality") or world.life.s.has("quest_rewards"):
		_fail("Social commitment tracking must not install morality/payout farming.")
		return
	world.free()
	print("STAGE15 PASS: real named NPC 3D dialogue, accepted RNG favor, paid")
	print("cash/time reciprocity, three-week delayed trust and restart persistence.")
	quit(0)
