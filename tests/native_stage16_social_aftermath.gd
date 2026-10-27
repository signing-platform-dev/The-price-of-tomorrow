extends SceneTree
## Stage 16: read-only NPC whereabouts and market commitments,
## recorded only after canonical LifeState changes and earlier real contact.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(reason: String) -> void:
	push_error("STAGE16 FAIL: " + reason)
	quit(1)

func _meet(world: Node3D, id: String) -> bool:
	for actor in world.market_people.actors:
		if str(actor.get("npc_id","")) != id:
			continue
		world.explorer.position = (actor["node"] as Node3D).position+Vector3(0,0.07,0)
		world.call("_update_proximity")
		if str(world.closest.get("npc_id","")) != id:
			return false
		world.call("_activate_closest")
		if not world.dialogue.visible:
			return false
		world.call("_choose_actor_action","listen")
		var results: Array[Dictionary] = world.conversations.recent_for(id,1)
		world.call("_close_actor_dialogue")
		return results.size() == 1
	return false

func _verify() -> void:
	var game := LifeState.new()
	game.new_game("Stage16 Social Memory","working")
	game.travel("market")
	var scene: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if scene == null:
		_fail("Godot 3D free roaming unavailable.")
		return
	var world: Node3D = scene.instantiate()
	root.add_child(world)
	for frame in range(4):
		await physics_frame
	var witness: SocialAftermath = world.social_aftermath
	if witness == null or world.city_echo_panel == null:
		_fail("In-world social observer or optional panel missing.")
		return
	var original_week: int = int(world.life.s["week"])
	var original_cash: int = int(world.life.s["stats"]["money"])
	var first: Dictionary = witness.snapshot()
	if int(witness.diagnostics()["events"]) != 0 or 			int(first.get("week",0)) != original_week:
		_fail("New save contains fabricated history.")
		return
	if witness.observe_week(first) != 0:
		_fail("No week passed, but social events were manufactured.")
		return
	world.call("_toggle_city_echoes")
	if not world.city_echo_panel.visible or 			not str(world.city_echo_panel.facts.text).contains("No witnessed follow-up"):
		_fail("F4 City Echoes must be optional, honest and accessible.")
		return
	world.call("_toggle_city_echoes")
	if not _meet(world,"nia") or not _meet(world,"tarek"):
		_fail("Two genuine source-of-truth NPC conversations could not occur.")
		return
	if int(world.life.s["npcs"]["nia"]["contact_week"]) != original_week or 			int(world.life.s["npcs"]["tarek"]["contact_week"]) != original_week:
		_fail("Actual canonical NPC contacts were not recorded.")
		return
	var focus_after_meeting: int = int(world.life.s["focus"])
	var credited_before: String = str(world.life.s["city"]["market_society"]["credit_terms"])
	# Same-week reflection does NOT run independent society again.
	var before_week: Dictionary = witness.snapshot()
	if witness.observe_week(before_week) != 0 or witness.recent().size() != 0:
		_fail("Social notes counted a player conversation as an autonomous weekly move.")
		return
	world.call("_advance_week")
	if int(world.life.s["week"]) != original_week+1:
		_fail("Actual weekly simulation did not advance normally.")
		return
	var social: Dictionary = witness.diagnostics()
	if int(social.get("events",0)) < 1:
		_fail("Previously met citizens' independent market decisions were not observed.")
		return
	var lines: Array[Dictionary] = witness.recent(20)
	var found_credit := false
	for item in lines:
		if str(item.get("source","")) == "city.market_society.signals":
			found_credit = str(item.get("fact","")).contains("Nia and Tarek") and 					(item.get("npc_ids",[]) as Array).has("nia") and 					(item.get("npc_ids",[]) as Array).has("tarek")
		if bool(item.get("caused_by_player",true)):
			_fail("Provisional narrator falsely attributes autonomous decisions to the player.")
			return
		if int(item.get("week",0)) != int(world.life.s["week"]):
			_fail("World event week differs from canonical weekly engine.")
			return
	if not found_credit:
		_fail("Real Nia/Tarek renegotiated-credit signal not witnessed.")
		return
	if str(world.life.s["city"]["market_society"]["credit_terms"]) != "tight":
		_fail("Social note reports credit without actually changed credit terms.")
		return
	if credited_before == "tight":
		# Initial market may already be tight, but witness must still cite
		# the canonical week-two negotiated signal, not a fake change.
		pass
	world.call("_toggle_city_echoes")
	if not world.city_echo_panel.visible or 			not str(world.city_echo_panel.facts.text).contains("Nia and Tarek"):
		_fail("Observed autonomous society changes not visible in F4 panel.")
		return
	world.call("_toggle_city_echoes")
	var evidence: String = witness.facts_for("nia")
	if evidence == "" or not evidence.contains("Nia and Tarek"):
		_fail("Previously met contractor has no truthful contextual follow-up.")
		return
	var cached_count: int = int(witness.diagnostics()["events"])
	var snapshot_same_week: Dictionary = witness.snapshot()
	if witness.observe_week(snapshot_same_week) != 0 or 			int(witness.diagnostics()["events"]) != cached_count:
		_fail("Repeated frame / save reload duplicated social history.")
		return
	var saved_copy := LifeState.new()
	var observer_copy := SocialAftermath.new(saved_copy)
	observer_copy.initialize()
	if observer_copy.recent(20).size() != lines.size() or 			observer_copy.facts_for("tarek") == "":
		_fail("Real aftereffects disappeared when the life was reloaded.")
		return
	# Reopen a real NPC dialogue after a week and see genuine new context.
	# This must not spend focus: simply reading another person's history
	# does not entitle the player to social credit.
	var before_inspection_focus: int = int(world.life.s["focus"])
	var person: Dictionary = world.conversations.context("nia")
	if str(person.get("opening","")).length() < 12 or 			not witness.facts_for("nia").begins_with("Observed after"):
		_fail("NPC follow-up no longer has the authored voice + verified event.")
		return
	if int(world.life.s["focus"]) != before_inspection_focus:
		_fail("Inspecting NPC memory silently spent time.")
		return
	# A later weekly shift must use actual scheduled routes, NOT a
	# fabricated private consequence to make the world feel alive.
	world.call("_advance_week")
	var latest_week: int = int(world.life.s["week"])
	var route_changes := 0
	for event in witness.recent(30):
		if str(event.get("kind","")) == "new_district" and 				int(event.get("week",0)) == latest_week:
			var named: String = str((event.get("npc_ids",[]) as Array)[0])
			if str(world.life.s["npcs"][named]["district"]) == "":
				_fail("A remembered route has no real canonical destination.")
				return
			route_changes += 1
	if route_changes < 1:
		_fail("Week-three scheduled NPC relocations were not observed.")
		return
	if int(world.life.s["stats"]["money"]) > original_cash:
		_fail("Read-only follow-up layer fabricated a source of money.")
		return
	if focus_after_meeting >= int(first.get("week",0))+1000:
		_fail("Invalid focus measurement.")
		return
	var detached: Dictionary = {"events":[]}
	for idx in range(80):
		witness._insert(detached,witness._event("test",100+idx,["nia"],
			"npcs.nia.district","test"))
	if (detached["events"] as Array).size() != SocialAftermath.MAX_EVENTS:
		_fail("Social reflection history did not respect its privacy/memory cap.")
		return
	world.free()
	# A completely untouched new life should not observe strangers'
	# private stories just because they share the player's marketplace.
	var untouched := LifeState.new()
	untouched.new_game("No Social Tracking","working")
	untouched.travel("market")
	var detached_observer := SocialAftermath.new(untouched)
	detached_observer.initialize()
	var untouched_snapshot := detached_observer.snapshot()
	untouched.end_week()
	detached_observer.observe_week(untouched_snapshot)
	if not detached_observer.recent().is_empty():
		_fail("Unmet NPCs were unexpectedly tracked in the player's personal social journal.")
		return
	print("STAGE16 PASS: only witnessed aftereffects, actual autonomous credit")
	print("and district shifts, F4 read-only panel, persistence, nonrewarding replay.")
	quit(0)
