extends SceneTree
## Stage 26: real 3D stall layout, finite time, conserved sale demand and save migration.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(why: String) -> void:
	push_error("STAGE26 FAIL: " + why)
	quit(1)

func _desk(world: Node3D) -> void:
	world.explorer.position = Vector3(-6.30,0.20,-7.25)
	world.explorer.velocity = Vector3.ZERO
	world.call("_sync_camera")
	world.call("_update_proximity")

func _verify() -> void:
	var seed := LifeState.new()
	seed.new_game("Stage26 Merchandising Test","working")
	seed.travel("market")
	var scene: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if scene == null:
		_fail("The playable 3D Old Market scene is missing.")
		return
	var world: Node3D = scene.instantiate()
	root.add_child(world)
	for i in range(8):
		await physics_frame
	if world.stall_sign == null or world.stall_panel == null:
		_fail("The physical permit sign and player kiosk were not instantiated.")
		return
	_desk(world)
	world.call("_open_stall_desk")
	var panel: StallLedgerPanel = world.stall_panel
	if panel.mode != "dashboard" or bool(StallEconomy.quote(world.life,"display_quality")["allowed"]):
		_fail("Unleased citizens can arrange a stall or cannot open the real kiosk.")
		return
	panel.call("_choose","lease")
	panel.confirm_button.pressed.emit()
	if panel.mode != "receipt" or not bool(StallEconomy.record(world.life)["active"]):
		_fail("Canonical rent payment was not recorded before merchandising.")
		return
	panel.close_button.pressed.emit()
	world.call("_open_stall_desk")
	var before: String = JSON.stringify(world.life.s)
	panel.call("_choose","display_quality")
	if panel.mode != "preview" or before != JSON.stringify(world.life.s):
		_fail("The read-only layout preview changed money, time, stock or RNG.")
		return
	panel.back_button.pressed.emit()
	if before != JSON.stringify(world.life.s):
		_fail("Cancelling a layout decision was not free.")
		return
	panel.call("_choose","display_quality")
	world.explorer.position = Vector3(0,0.2,4)
	panel.confirm_button.pressed.emit()
	if panel.visible or before != JSON.stringify(world.life.s):
		_fail("A distant player committed a stale physical layout quote.")
		return
	_desk(world)
	world.call("_open_stall_desk")
	panel.call("_choose","display_quality")
	var cash: int = int(world.life.s["stats"]["money"])
	var focus: int = int(world.life.s["focus"])
	var rng: int = int(world.life.s["seed"])
	var stock_before: Dictionary = world.life.s["street"]["inventory"].duplicate(true)
	panel.confirm_button.pressed.emit()
	var record: Dictionary = StallEconomy.record(world.life)
	if panel.mode != "receipt" or str(record["display_priority"]) != "quality" or int(record["last_display_week"]) != 1 or int(record["display_changes"]) != 1 or int(world.life.s["focus"]) != focus-1 or int(world.life.s["stats"]["money"]) != cash or int(world.life.s["seed"]) != rng or stock_before != world.life.s["street"]["inventory"] or not world.stall_sign.details.text.contains("QUALITY FIRST"):
		_fail("A genuine layout change failed to consume exactly one time, preserve resources, or change the 3D sign.")
		return
	var committed: String = JSON.stringify(world.life.s)
	panel.confirm_button.pressed.emit()
	world.call("_confirm_stall_action")
	if committed != JSON.stringify(world.life.s):
		_fail("Repeated confirmation changed the canonical save.")
		return
	if bool(world.life.stall_quote("display_basic")["allowed"]) or bool(world.life.stall_quote("display_quality")["allowed"]):
		_fail("A second same-week display change or no-op was allowed.")
		return
	panel.close_button.pressed.emit()
	var loaded := LifeState.new()
	if str(StallEconomy.record(loaded)["display_priority"]) != "quality" or int(StallEconomy.record(loaded)["display_changes"]) != 1:
		_fail("The player's actual display choice was not durable in the finite-life save.")
		return
	# The fixture owns both categories. It does not award money, time or stock
	# through a game action; it isolates allocation under identical RNG seeds.
	world.life.s["street"]["inventory"]["basic"] = 12
	world.life.s["street"]["inventory"]["quality"] = 12
	var comparison := LifeState.new()
	comparison.s = world.life.s.duplicate(true)
	comparison.s["street"]["market_stall"]["display_priority"] = "basic"
	var seed_before: int = int(world.life.s["seed"])
	var units_before: int = int(world.life.s["street"]["units_sold"])
	var basic_first_result: String = comparison.street_action("sell")
	var actual_result: String = world.life.stall_action("sell_stall")
	if not basic_first_result.contains("Sold") or not actual_result.contains("Sold"):
		_fail("The real market sale did not execute.")
		return
	var actual_sold: int = int(world.life.s["street"]["units_sold"])-units_before
	var reference_sold: int = int(comparison.s["street"]["units_sold"])-units_before
	if actual_sold < 1 or actual_sold != reference_sold or int(world.life.s["seed"]) != int(comparison.s["seed"]) or int(world.life.s["seed"]) == seed_before:
		_fail("Display selection altered stochastic demand or re-rolled customers.")
		return
	if int(world.life.s["street"]["inventory"]["basic"]) != 12 or int(comparison.s["street"]["inventory"]["quality"]) != 12 or int(world.life.s["street"]["inventory"]["quality"]) >= 12 or int(comparison.s["street"]["inventory"]["basic"]) >= 12:
		_fail("Quality-first and everyday-first did not allocate real purchased stock differently.")
		return
	if int(world.life.s["stats"]["money"]) <= cash or int(world.life.s["focus"]) != focus-2:
		_fail("The paid sale did not use original receipts and one additional time unit.")
		return
	world.life.end_week()
	world.stall_sign.sync_state(world.life)
	if int(world.life.s["week"]) != 2 or not bool(world.life.stall_quote("display_basic")["allowed"]):
		_fail("Next week cannot reconsider an active lease after household and rent settlement.")
		return
	_desk(world)
	world.call("_open_stall_desk")
	panel.call("_choose","display_basic")
	panel.confirm_button.pressed.emit()
	record = StallEconomy.record(world.life)
	if str(record["display_priority"]) != "basic" or int(record["last_display_week"]) != 2 or int(record["display_changes"]) != 2 or not world.stall_sign.details.text.contains("EVERYDAY FIRST"):
		_fail("A paid next-week display decision did not persist on the physical notice.")
		return
	panel.close_button.pressed.emit()
	var legacy := LifeState.new()
	var saved_cash: int = int(legacy.s["stats"]["money"])
	var saved_arrears: int = int(legacy.s["street"]["market_stall"]["arrears"])
	legacy.s["street"]["market_stall"].erase("display_priority")
	legacy.s["street"]["market_stall"].erase("last_display_week")
	legacy.s["street"]["market_stall"].erase("display_changes")
	legacy._migrate_street()
	if str(StallEconomy.record(legacy)["display_priority"]) != "basic" or int(legacy.s["stats"]["money"]) != saved_cash or int(StallEconomy.record(legacy)["arrears"]) != saved_arrears:
		_fail("Older saved lives lost cash, debt or a safe display default.")
		return
	world.free()
	print("STAGE26 PASS: physical 3D sign and consent, cancellation and distance gate,")
	print("one time per change, saved weekly lock, equal stochastic customer demand,")
	print("real owned stock allocation, next-week decision and legacy migration.")
	quit(0)
