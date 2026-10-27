extends SceneTree
## Stage 23: real Godot MarketKit and LifeState economic action acceptance.
## Physical goods MUST mirror canonical inventory, not synthesize stock.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(message: String) -> void:
	push_error("STAGE23 FAIL: "+message)
	quit(1)

func _near_person(world: Node3D, actor_id: String, space: String) -> bool:
	for person in world.market_people.visible_contacts(space):
		if str(person.get("id","")) == actor_id:
			var point: Vector3 = (person["node"] as Node3D).position
			world.explorer.position = Vector3(point.x,0.21,point.z)
			world.explorer.velocity = Vector3.ZERO
			world.call("_sync_camera")
			world.call("_update_proximity")
			world.call("_activate_closest")
			return world.dialogue.visible and str(world.selected_actor.get("id","")) == actor_id
	return false

func _verify() -> void:
	var life := LifeState.new()
	life.new_game("Stage23 Physical Market QA","working")
	life.travel("market")
	var packed: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if packed == null:
		_fail("3D market scene missing.")
		return
	var world: Node3D = packed.instantiate()
	root.add_child(world)
	for n in range(7):
		await physics_frame
	var exhibit: MarketStockDisplay = world.market_stock_display
	if exhibit == null or exhibit.bay_items.size() != 2 or \
			int(world.stage23_diagnostics().get("owned_basic",-1)) != 0 or \
			int(world.stage23_diagnostics().get("visible_quality",-1)) != 0:
		_fail("Source-of-truth 3D merchant stock must start at zero, with two bays.")
		return
	for kind in ["basic","quality"]:
		var goods: MultiMeshInstance3D = exhibit.bay_items[kind]
		var straps: MultiMeshInstance3D = exhibit.bay_straps[kind]
		if goods.multimesh.visible_instance_count != 0 or \
				straps.multimesh.visible_instance_count != 0 or \
				goods.multimesh.instance_count != MarketStockDisplay.MAX_VISIBLE:
			_fail("Nonexistent stock got visible parcels or exceeded bounded GPU budget.")
			return
	# Buying at an actual physical vendor uses the preexisting canonical
	# purchase with real 1-time + NC payment; the display reflects the result.
	if not _near_person(world,"vendor","outdoor"):
		_fail("Cannot physically meet the vendor in 3D opening shift.")
		return
	var cash_before: int = int(world.life.s["stats"]["money"])
	var time_before: int = int(world.life.s["focus"])
	world.call("_choose_actor_action","buy_basic")
	if int(world.life.s["street"]["inventory"]["basic"]) != 8 or \
			int(world.stage23_diagnostics().get("visible_basic",-1)) != 8 or \
			exhibit.bay_items["basic"].multimesh.visible_instance_count != 8 or \
			int(world.life.s["stats"]["money"]) >= cash_before or \
			int(world.life.s["focus"]) != time_before-1:
		_fail("Visible goods did not follow paid and time-consuming real basic purchase.")
		return
	world.call("_close_actor_dialogue")
	# Indoor cooperative goods also remain connected to the outdoor owned
	# stock display. The actual purchase is made inside a physical room.
	if not world.call("enter_room","cooperative"):
		_fail("Source-of-truth indoor cooperative unavailable.")
		return
	if not _near_person(world,"cooperative_clerk","cooperative"):
		_fail("Cannot physically speak to stock supplier inside cooperative.")
		return
	var cash_before_quality: int = int(world.life.s["stats"]["money"])
	world.call("_choose_actor_action","buy_quality")
	if int(world.life.s["street"]["inventory"]["quality"]) != 8 or \
			int(world.stage23_diagnostics().get("visible_quality",-1)) != 8 or \
			exhibit.bay_items["quality"].multimesh.visible_instance_count != 8 or \
			int(world.life.s["stats"]["money"]) >= cash_before_quality:
		_fail("Quality goods did not reflect actual paid indoor transaction.")
		return
	world.call("_close_actor_dialogue")
	if not world.call("leave_room"):
		_fail("Cannot safely leave original cooperative room.")
		return
	if not _near_person(world,"vendor","outdoor"):
		_fail("Cannot return to market seller for actual sales.")
		return
	var sold_before: int = int(world.life.s["street"]["units_sold"])
	var basic_before: int = int(world.life.s["street"]["inventory"]["basic"])
	world.call("_choose_actor_action","sell")
	var basic_after: int = int(world.life.s["street"]["inventory"]["basic"])
	var sold_after: int = int(world.life.s["street"]["units_sold"])
	if basic_after >= basic_before or sold_after <= sold_before or \
			int(world.stage23_diagnostics().get("visible_basic",-1)) != basic_after or \
			int(world.stage23_diagnostics().get("units_sold",-1)) != sold_after or \
			int(world.stage23_diagnostics().get("receipts",-1)) != int(world.life.s["street"]["sales_income"]):
		_fail("Actual stochastic sale did not remove owned 3D parcels and update receipt.")
		return
	world.call("_close_actor_dialogue")
	# Inspections are explicitly free and local: a player must physically
	# stand at the counter rather than inspect their stock from another hub.
	world.explorer.position = Vector3(-5.85,0.21,-6.35)
	world.explorer.velocity = Vector3.ZERO
	world.call("_sync_camera")
	world.call("_update_proximity")
	if str(world.closest.get("kind","")) != "stock_inspect":
		_fail("Physical stock audit location does not offer contextual E/A.")
		return
	var before_audit: String = JSON.stringify(world.life.s)
	world.call("_activate_closest")
	if world.outcome_line == null or not world.outcome_line.text.contains("PHYSICAL STOCK AUDIT") or \
			not world.outcome_line.text.contains("%d basic" % basic_after) or \
			world.outcome_line.text.contains("0 quality"):
		_fail("Free physical trader stock audit was missing or inaccurate.")
		return
	if before_audit != JSON.stringify(world.life.s):
		_fail("A read-only stock audit falsely created money or changed the one finite life.")
		return
	# Capped draw count must not hide the TOTAL owned number; no economy
	# mutation occurs as a side effect of the view refresh itself.
	world.life.s["street"]["inventory"]["quality"] = 37
	world.life.s["street"]["inventory"]["basic"] = 16
	world.life.s["week"] = 3
	var before_sync: String = JSON.stringify(world.life.s)
	exhibit.sync_state(world.life)
	var status: Dictionary = exhibit.diagnostics()
	if int(status["owned_quality"]) != 37 or \
			int(status["visible_quality"]) != 24 or \
			int(status["owned_basic"]) != 16 or \
			int(status["next_week_basic_risk"]) != 1 or \
			not exhibit.bay_labels["quality"].text.contains("first 24 shown"):
		_fail("Source-of-truth large inventory or contingent four-week waste exposure misrepresented.")
		return
	if JSON.stringify(world.life.s) != before_sync:
		_fail("3D inventory renderer changed simulation in stock sync.")
		return
	# Finish a real week. Only canonical LifeState is permitted to spoil
	# this stock: 16 basic -> 15 basic at the next 4th-week check.
	world.call("_advance_week")
	for n in range(2):
		await physics_frame
	if int(world.life.s["week"]) != 4 or \
			int(world.life.s["street"]["inventory"]["basic"]) != 15 or \
			int(world.stage23_diagnostics().get("owned_basic",-1)) != 15 or \
			int(world.stage23_diagnostics().get("next_week_basic_risk",-1)) != 0:
		_fail("Actual end-of-week spoilage wasn't faithfully represented by owned physical stock.")
		return
	var restored := LifeState.new()
	if int(restored.s["street"]["inventory"]["basic"]) != 15:
		_fail("Owned stock or spoilage was not truly saved to disk.")
		return
	world.free()
	var return_world: Node3D = packed.instantiate()
	root.add_child(return_world)
	for n in range(5):
		await physics_frame
	if int(return_world.stage23_diagnostics().get("owned_quality",-1)) != 37 or \
			int(return_world.stage23_diagnostics().get("owned_basic",-1)) != 15:
		_fail("Returning to market did not reconstruct the 3D cargo from saved inventory.")
		return
	return_world.free()
	var traveler := LifeState.new()
	traveler.travel("civic")
	var civic: PackedScene = load("res://godot/scenes/civic_roam.tscn")
	var other: Node3D = civic.instantiate()
	root.add_child(other)
	for n in range(3):
		await physics_frame
	if other.market_stock_display != null or not other.stage23_diagnostics().is_empty():
		_fail("A fake trader inventory overlay leaked into the Civic Square.")
		return
	other.free()
	print("STAGE23 PASS: actual paid stock acquisition, indoor quality supply,")
	print("real stochastic market sales, physical audit, capped renderer,")
	print("4th-week spoilage, saved-game return, no fake economic effects.")
	quit(0)
