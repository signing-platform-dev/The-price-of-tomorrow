extends SceneTree
## Source-backed Stage40 family-home 3D acceptance. This is a test,
## not a replacement for rendering or human navigation QA.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(reason: String) -> void:
	push_error("STAGE40 HOME FAIL: "+reason)
	quit(1)

func _make_home(state: LifeState) -> Variant:
	var world: Variant = load("res://godot/scripts/free_roam.gd").new()
	world.hub_id = "home"
	world.life = state
	world.current_space = "household"
	world.explorer = CharacterBody3D.new()
	world.add_child(world.explorer)
	world.explorer.position = Vector3(73.8,0.0,0.15)
	world.hotspots.append({"kind":"housing_desk","space":"household",
		"label":"Real household obligations","position":Vector3(73.8,0.0,0.15)})
	var dialog := PanelContainer.new()
	dialog.visible = false
	var rows := VBoxContainer.new()
	dialog.add_child(rows)
	world.add_child(dialog)
	world.dialogue = dialog
	world.dialogue_body = rows
	return world

func _verify() -> void:
	if not FileAccess.file_exists("res://godot/scenes/home_roam.tscn"):
		_fail("The actual walkable 3D Home district scene was not created.")
		return
	var kit := HomeKit.new()
	kit.construct()
	var has_household := kit.has_room("household")
	var records := kit.has_room("rental_office")
	var desk := false
	for portal in kit.entrances:
		if str(portal.get("kind","")) == "housing_desk" and \
				str(portal.get("space","")) == "household":
			desk = true
	if not has_household or not records or not desk or \
			kit.interiors.size() != 2 or kit.entrances.size() < 7:
		_fail("Native 3D home kit is missing real collision-built rooms, doors and the ledger desk.")
		kit.free()
		return
	kit.free()
	var human := LifeState.new()
	human.new_game("Stage40 Household","working")
	human.travel("home")
	var world: Variant = _make_home(human)
	if not world._at_housing_desk():
		_fail("Actual avatar cannot physically reach the household book.")
		return
	var snapshot: String = JSON.stringify(human.s)
	world.explorer.position = Vector3(90,0.2,90)
	world._open_housing_desk()
	if world.housing_dialogue_open or world.dialogue.visible or \
			JSON.stringify(human.s) != snapshot:
		_fail("A remote home desk became available or changed the player's save.")
		return
	world.explorer.position = Vector3(73.8,0,0.15)
	world._open_housing_desk()
	if not world.housing_dialogue_open or not world.dialogue.visible:
		_fail("A physically visited ledger could not be opened.")
		return
	world.explorer.position = Vector3(90,0,90)
	world._commit_housing_decision("share_family")
	if JSON.stringify(human.s) != snapshot:
		_fail("Remote family decision bypassed the physical home desk.")
		return
	world.explorer.position = Vector3(73.8,0,0.15)
	var old_focus: int = int(human.s["focus"])
	var old_cash: int = int(human.s["stats"]["money"])
	var old_seed: int = int(human.s["seed"])
	var previous_mira: int = human.s["npcs"]["mira"]["memories"].size()
	world._commit_housing_decision("share_family")
	if str(HouseholdHousing.record(human).get("mode","")) != "family" or \
			int(human.s["focus"]) != old_focus-1 or \
			int(human.s["stats"]["money"]) != old_cash or \
			int(human.s["seed"]) != old_seed or \
			human.s["npcs"]["mira"]["memories"].size() != previous_mira+1:
		_fail("On-site family decision was not a saved, cash-neutral real-time choice.")
		return
	var old_count: int = human.s["npcs"]["mira"]["memories"].size()
	world._commit_housing_decision("share_family")
	if human.s["npcs"]["mira"]["memories"].size() != old_count or \
			int(human.s["focus"]) != old_focus-1:
		_fail("Repeated pressing of an unavailable family choice paid twice.")
		return
	world._commit_housing_decision("provide_care")
	if int(human.s["focus"]) != old_focus-2 or \
			int(HouseholdHousing.record(human).get("family_attention_weeks",0)) != 1:
		_fail("Actual household care did not use a separate voluntary finite time.")
		return
	world._close_actor_dialogue()
	if world.dialogue.visible or world.housing_dialogue_open or \
			str(human.s.get("active_event","")) != "":
		_fail("Closing the real indoor dialogue left a hidden transaction.")
		return
	# Going to another city/space must not present a free housing desk.
	world.current_space = "outdoor"
	world._open_housing_desk()
	if world.dialogue.visible:
		_fail("An indoor contract can be signed from the street.")
		return
	var labels: Array = []
	for point in world.hotspots:
		labels.append(str(point.get("kind","")))
	if not labels.has("housing_desk"):
		_fail("The interactable home location does not persist in the world.")
		return
	world.free()
	print("STAGE40 HOME PASS: native 3D two-interior residence, real proximity,")
	print("saved family commitments, money/time, double-submit safety and indoor-only housing.")
	quit(0)
