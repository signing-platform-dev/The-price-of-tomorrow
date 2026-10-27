extends SceneTree
## Stage 19 native acceptance: visible end-week decision, real cancel/confirm,
## read-only estimate, irrevocable actual weekly economy, saved factual receipt.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(why: String) -> void:
	push_error("STAGE19 FAIL: " + why)
	quit(1)

func _verify() -> void:
	var seed := LifeState.new()
	seed.new_game("Private Stage19 QA","working")
	seed.travel("market")
	var scene: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if scene == null:
		_fail("Canonical 3D market scene missing.")
		return
	var world: Node3D = scene.instantiate()
	root.add_child(world)
	for frame in range(4):
		await physics_frame
	if world.week_reckoning_panel == null or world.week_button == null:
		_fail("End-week choice isn't reachable from the actual 3D HUD.")
		return
	var panel: WeekReckoningPanel = world.week_reckoning_panel
	if panel.visible or panel.mode != "":
		_fail("Week overlay should be hidden when a player enters the world.")
		return
	var week: int = int(world.life.s["week"])
	var cash: int = int(world.life.s["stats"]["money"])
	var focus: int = int(world.life.s["focus"])
	var seed_before: int = int(world.life.s["seed"])
	var expected: Dictionary = WeekReckoning.preview(world.life)
	var repeated: Dictionary = WeekReckoning.preview(world.life)
	if expected != repeated or int(world.life.s["seed"]) != seed_before:
		_fail("Forecast must not consume RNG or mutate the game.")
		return
	if not bool(expected.get("allowed",false)) or \
			int(expected.get("week_after",0)) != week+1 or \
			bool(expected.get("forecast_is_guarantee",true)):
		_fail("Week estimate missing or incorrectly guaranteed.")
		return
	world.week_button.pressed.emit()
	if not panel.visible or panel.mode != "preview" or \
			panel.confirm_button.disabled or \
			panel.mouse_filter != Control.MOUSE_FILTER_STOP:
		_fail("Actual HUD button must open active modal click guard.")
		return
	panel.cancel_button.pressed.emit()
	if panel.visible or int(world.life.s["week"]) != week or \
			int(world.life.s["stats"]["money"]) != cash or \
			int(world.life.s["focus"]) != focus or int(world.life.s["seed"]) != seed_before:
		_fail("Cancel must leave week, resources and RNG completely untouched.")
		return
	# Active canonical events refuse a premature week transition.
	world.life.s["active_event"] = "unresolved_stage19_test"
	world.week_button.pressed.emit()
	if panel.visible or int(world.life.s["week"]) != week:
		_fail("Unresolved narrative event allowed an unsafe week decision.")
		return
	world.life.s["active_event"] = ""
	# Validate actual debt interest risk without granting/charging any test resources.
	world.life.s["stats"]["debt"] = 100
	var owed: Dictionary = WeekReckoning.preview(world.life)
	if int(owed["estimated_interest_added_to_debt"]) < 1:
		_fail("Real debt must be shown as a separate future liability.")
		return
	world.week_button.pressed.emit()
	if not panel.visible or panel.mode != "preview":
		_fail("After event resolution the player cannot enter the week gate.")
		return
	var before: Dictionary = panel.forecast_data.duplicate(true)
	var cash_at_commit: int = int(world.life.s["stats"]["money"])
	var debt_at_commit: int = int(world.life.s["stats"]["debt"])
	panel.confirm_button.pressed.emit()
	if int(world.life.s["week"]) != week+1 or \
			not panel.visible or panel.mode != "result" or \
			not panel.confirm_button.disabled and panel.confirm_button.visible:
		_fail("Confirm must commit precisely one real week and show an actual receipt.")
		return
	var receipt: Dictionary = WeekReckoning.receipt(before,world.life,world.outcome_line.text)
	if not bool(receipt.get("advanced",false)) or \
			int(receipt.get("actual_household_cost",0)) <= 0 or \
			int(receipt.get("cash_before",-1)) != cash_at_commit or \
			int(receipt.get("cash_after",-1)) != int(world.life.s["stats"]["money"]) or \
			int(receipt.get("debt_before",-1)) != debt_at_commit or \
			int(receipt.get("debt_after",-1)) != int(world.life.s["stats"]["debt"]) or \
			int(receipt.get("focus_after",-1)) != int(world.life.s["focus"]):
		_fail("Factual receipt disagrees with committed canonical state.")
		return
	var committed_week: int = int(world.life.s["week"])
	panel.confirm_button.pressed.emit()
	if int(world.life.s["week"]) != committed_week:
		_fail("Double-confirm silently advanced a second life week.")
		return
	var reopened := LifeState.new()
	if int(reopened.s["week"]) != committed_week or \
			int(reopened.s["stats"]["money"]) != int(world.life.s["stats"]["money"]):
		_fail("Real week and finances were not durably saved.")
		return
	panel.close_button.pressed.emit()
	if panel.visible or panel.mode != "":
		_fail("The actual settlement must be dismissible for normal 3D play.")
		return
	# Year-boundary display is advisory only; test it on a detached ephemeral
	# in-memory state without committing a fake future to the save.
	var age_seed := LifeState.new()
	age_seed.s["week"] = 52
	var age_estimate: Dictionary = WeekReckoning.preview(age_seed)
	if int(age_estimate.get("age_after",-1)) != 23:
		_fail("Week forecast must warn of the genuine 52-week aging boundary.")
		return
	world.free()
	print("STAGE19 PASS: physical HUD week gate, cancellation, RNG-safe household/debt")
	print("estimate, active-story block, one true weekly commit, factual receipt and save.")
	quit(0)
