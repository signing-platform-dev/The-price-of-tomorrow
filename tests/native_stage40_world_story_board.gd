extends SceneTree
## Stage 40 native acceptance: the 3D world offers only location- and
## history-appropriate stories, with a REAL proximity gate and canonical
## one-way financial/time costs. No camera screenshot is claimed here.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(reason: String) -> void:
	push_error("STAGE40 FAIL: " + reason)
	quit(1)

func _find(items: Array, id: String) -> bool:
	for item in items:
		if str(item.get("id","")) == id:
			return true
	return false

func _make_board(state: LifeState, hub: String) -> Variant:
	var script: Script = load("res://godot/scripts/free_roam.gd")
	var world: Variant = script.new()
	world.hub_id = hub
	world.life = state
	world.current_space = "outdoor"
	world.explorer = CharacterBody3D.new()
	world.add_child(world.explorer)
	world.explorer.position = Vector3(-3.3,0.0,6.5)
	world.hotspots.append({
		"kind":"story_board","space":"outdoor",
		"label":"Physical testimony","position":Vector3(-3.3,0.0,6.5)})
	var frame := PanelContainer.new()
	frame.visible = false
	var list := VBoxContainer.new()
	frame.add_child(list)
	world.add_child(frame)
	world.dialogue = frame
	world.dialogue_body = list
	return world

func _verify() -> void:
	var trade := LifeState.new()
	trade.new_game("Stage40 Street Witness","trade")
	trade.s["player"]["age"] = 24
	trade.s["week"] = 105
	trade.s["district"] = "market"
	var world: Variant = _make_board(trade,"market")
	var origin_snapshot: String = JSON.stringify(trade.s)
	if not world._at_world_story_board() or \
			not _find(world._available_world_stories(),"later_trader_crate") or \
			_find(world._available_world_stories(),"later_civil_page") or \
			JSON.stringify(trade.s) != origin_snapshot:
		_fail("The actual 3D market board exposed unrelated backgrounds or edited a life merely by inspection.")
		return
	world.explorer.position = Vector3(30.0,0.0,30.0)
	world._open_world_story_board()
	if world.dialogue.visible or trade.s["active_event"] != "" or \
			world._at_world_story_board():
		_fail("Opening a story board from across the city bypassed real physical proximity.")
		return
	world.explorer.position = Vector3(-3.3,0.0,6.5)
	world._open_world_story_board()
	if not world.dialogue.visible or not world.story_board_open:
		_fail("A physically reached noticeboard did not open its actual dialogue.")
		return
	world._select_world_story("later_civil_page")
	if world.story_event_id != "" or trade.s["active_event"] != "":
		_fail("The physical board opened a council history belonging to another household.")
		return
	world._select_world_story("later_trader_crate")
	if world.story_event_id != "later_trader_crate" or trade.s["active_event"] != "later_trader_crate":
		_fail("A real eligible story could not be opened at its physical location.")
		return
	var before_cash: int = int(trade.s["stats"]["money"])
	var before_time: int = int(trade.s["focus"])
	var before_seed: int = int(trade.s["seed"])
	world.explorer.position = Vector3(30.0,0.0,30.0)
	world._commit_world_story("later_trader_crate","accept")
	if trade.s["active_event"] != "later_trader_crate" or \
			int(trade.s["focus"]) != before_time or \
			trade.s["seen_events"].has("later_trader_crate"):
		_fail("Dialogue choices can be committed from a different physical place.")
		return
	world.explorer.position = Vector3(-3.3,0.0,6.5)
	world._commit_world_story("later_trader_crate","not_real")
	if trade.s["active_event"] != "later_trader_crate" or \
			trade.s["seen_events"].has("later_trader_crate"):
		_fail("The 3D board accepted a nonexistent story choice.")
		return
	world._commit_world_story("later_trader_crate","accept")
	if trade.s["active_event"] != "" or world.story_event_id != "" or \
			not trade.s["seen_events"].has("later_trader_crate") or \
			not bool(trade.s["flags"].get("cont_later_trader_crate_accept",false)) or \
			int(trade.s["stats"]["money"]) != before_cash or \
			int(trade.s["focus"]) != before_time-1 or \
			int(trade.s["seed"]) != before_seed:
		_fail("A committed 3D witness choice bypassed the actual saved cash, time or story record.")
		return
	world._close_actor_dialogue()
	if trade.s["active_event"] != "" or world.dialogue.visible or world.story_board_open:
		_fail("Closing the physical board left a blocking hidden conversation.")
		return
	world._open_world_story_board()
	world._select_world_story("later_trader_crate")
	if world.story_event_id != "" or trade.s["active_event"] != "":
		_fail("A permanently committed scene replayed for free.")
		return
	world._close_actor_dialogue()
	# Exiting a story before choosing should carry no choice flag or time
	# charge. Re-entering is still subject to age, place and live eligibility.
	var civic := LifeState.new()
	civic.new_game("Stage40 Public Clerk","civil")
	civic.s["player"]["age"] = 24
	civic.s["week"] = 105
	civic.s["district"] = "civic"
	var chamber: Variant = _make_board(civic,"civic")
	if not _find(chamber._available_world_stories(),"later_civil_page") or \
			_find(chamber._available_world_stories(),"later_trader_crate"):
		_fail("Civic board offered private trader testimony instead of real local public records.")
		return
	chamber._open_world_story_board()
	chamber._select_world_story("later_civil_page")
	var civic_focus: int = int(civic.s["focus"])
	chamber._close_actor_dialogue()
	if civic.s["active_event"] != "" or civic.s["seen_events"].has("later_civil_page") or \
			int(civic.s["focus"]) != civic_focus or not chamber._at_world_story_board():
		_fail("Leaving an unresolved civic story secretly spent time or marked it completed.")
		return
	world.free()
	chamber.free()
	print("STAGE40 PASS: physical board proximity, actual district/age/origin stories,")
	print("canonical committed cash/time, no replay, no teleport and safe unresolved exit.")
	quit(0)
