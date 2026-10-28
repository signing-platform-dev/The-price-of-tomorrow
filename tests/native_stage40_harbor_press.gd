extends SceneTree
## Stage 40 tests real industry/media geometry and location-locked dialogs.
## Must execute on official Godot; not a screenshot or commercial art review.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(msg: String) -> void:
	push_error("STAGE40 INDUSTRY FAIL: "+msg)
	quit(1)

func _has(items: Array, id: String) -> bool:
	for item in items:
		if str(item.get("id","")) == id:
			return true
	return false

func _mock_world(state: LifeState, place: String, space: String,
		position: Vector3, kind: String) -> Variant:
	var instance: Variant = load("res://godot/scripts/free_roam.gd").new()
	instance.hub_id = place
	instance.life = state
	instance.current_space = space
	instance.explorer = CharacterBody3D.new()
	instance.add_child(instance.explorer)
	instance.explorer.position = position
	instance.hotspots.append({"kind":kind,"space":space,
		"position":position,"label":"Real physical records"})
	var dialog := PanelContainer.new()
	dialog.visible = false
	var rows := VBoxContainer.new()
	dialog.add_child(rows)
	instance.add_child(dialog)
	instance.dialogue = dialog
	instance.dialogue_body = rows
	return instance

func _verify() -> void:
	if not FileAccess.file_exists("res://godot/scenes/harbor_roam.tscn") or \
			not FileAccess.file_exists("res://godot/scenes/press_roam.tscn"):
		_fail("The two real 3D scene files are missing.")
		return
	for place in ["harbor","press"]:
		var kit := HarborPressKit.new()
		kit.hub_id = place
		kit.construct()
		var expect_room: String = "union_archive" if place == "harbor" else "newsroom"
		var second_room: String = "route_office" if place == "harbor" else "print_room"
		var expected_desk: String = "harbor_archive" if place == "harbor" else "press_desk"
		var physical_desk := false
		for entry in kit.entrances:
			if str(entry.get("kind","")) == expected_desk and \
					str(entry.get("space","")) == expect_room:
				physical_desk = true
		if kit.interiors.size() != 2 or not kit.has_room(expect_room) or \
				not kit.has_room(second_room) or not physical_desk or \
				kit.entrances.size() < 7:
			_fail("Actual "+place+" native collision geometry, two rooms or desk missing.")
			return
		kit.free()
	var harbor := LifeState.new()
	harbor.new_game("Harbor Verified","working")
	harbor.travel("harbor")
	harbor.s["player"]["age"] = 24
	harbor.s["week"] = 110
	harbor.s["story"]["outcome"] = "rapid_completion"
	var archive: Variant = _mock_world(
		harbor,"harbor","union_archive",Vector3(73.6,0,0),"harbor_archive")
	# A past public vote gives a real aftermath ONLY in this district.
	harbor.s["district"] = "harbor"
	if not _has(archive._available_world_stories(),"later_after_road") or \
			_has(archive._available_world_stories(),"later_after_pause"):
		_fail("The 3D harbor presented the wrong resolution's life history.")
		return
	var before: String = JSON.stringify(harbor.s)
	archive.explorer.position = Vector3(30,0,25)
	archive._open_harbor_archive()
	if archive.dialogue.visible or JSON.stringify(harbor.s) != before:
		_fail("The public archive can be reached remotely or reading modifies money/time.")
		return
	archive.explorer.position = Vector3(73.6,0,0)
	archive._open_harbor_archive()
	if not archive.dialogue.visible or \
			archive.dialogue_body.get_child_count() < 4 or \
			JSON.stringify(harbor.s) != before:
		_fail("The real harbor room did not show its canonical, read-only evidence.")
		return
	archive._close_actor_dialogue()
	if archive.dialogue.visible or JSON.stringify(harbor.s) != before:
		_fail("Closing harbor records charged money or left a hidden event.")
		return
	archive.free()
	var journalist := LifeState.new()
	journalist.new_game("Press Verified","trade")
	journalist.travel("press")
	journalist.s["player"]["age"] = 44
	journalist.s["week"] = 1300
	journalist.s["flags"]["cont_later_after_road_map"] = true
	var desk: Variant = _mock_world(
		journalist,"press","newsroom",Vector3(73.6,0,0),"press_desk")
	if not _has(desk._available_world_stories(),"later_three_archives"):
		_fail("The world-space independent press cannot encounter qualifying archival history.")
		return
	var cash: int = int(journalist.s["stats"]["money"])
	var focus: int = int(journalist.s["focus"])
	var seed: int = int(journalist.s["seed"])
	var old_story: String = JSON.stringify(journalist.s)
	desk.explorer.position = Vector3(15,0,14)
	desk._open_press_desk()
	if desk.dialogue.visible or JSON.stringify(journalist.s) != old_story:
		_fail("The in-room press desk activated from outside the newsroom.")
		return
	desk.explorer.position = Vector3(73.6,0,0)
	desk._open_press_desk()
	if not desk.dialogue.visible or desk.dialogue_body.get_child_count() < 8 or \
			JSON.stringify(journalist.s) != old_story:
		_fail("Read-only press ledger UI could not open without source mutation.")
		return
	desk.explorer.position = Vector3(15,0,14)
	desk._commit_press_work("source")
	if JSON.stringify(journalist.s) != old_story:
		_fail("A press action was charged from outside the physical newsroom.")
		return
	desk.explorer.position = Vector3(73.6,0,0)
	desk._commit_press_work("fictional_grant")
	if JSON.stringify(journalist.s) != old_story:
		_fail("Unknown press operation bypassed strict allowed-action list.")
		return
	desk._commit_press_work("source")
	if int(journalist.s["street"]["press"]["raw"]) != 1 or \
			int(journalist.s["stats"]["money"]) >= cash or \
			int(journalist.s["focus"]) != focus-1 or \
			int(journalist.s["seed"]) != seed:
		_fail("A real source lead did not consume true cash/time and remain unverified.")
		return
	var after_source: int = int(journalist.s["stats"]["money"])
	desk._commit_press_work("verify")
	if int(journalist.s["street"]["press"]["raw"]) != 0 or \
			int(journalist.s["street"]["press"]["verified"]) != 1 or \
			int(journalist.s["stats"]["money"]) >= after_source or \
			int(journalist.s["focus"]) != focus-2:
		_fail("Verification invented another lead or avoided original cash/time costs.")
		return
	desk._close_actor_dialogue()
	if desk.dialogue.visible or desk.press_dialogue_open or \
			str(journalist.s.get("active_event","")) != "":
		_fail("Closing the press office leaves a blocking active dialogue.")
		return
	var loaded := LifeState.new()
	if int(loaded.s["street"]["press"]["verified"]) != 1:
		_fail("The real press verification did not persist in the canonical save.")
		return
	desk.free()
	print("STAGE40 INDUSTRY PASS: native harbor/press rooms, authentic files,")
	print("correct outcome/age gating, inside-only press leads, actual cost,")
	print("unverified-vs-verified state and persistently saved editorial choices.")
	quit(0)
