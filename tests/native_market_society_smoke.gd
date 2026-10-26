extends SceneTree
## Stage 4: navmesh-aware movement, daypart work and autonomous economic
## negotiations. Run with the official Godot engine in CI, not mock geometry.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(message: String) -> void:
	push_error("3D Stage 4 FAIL: " + message)
	quit(1)

func _get_actor(world: Node3D, actor_id: String) -> Dictionary:
	for actor in world.market_people.actors:
		if str(actor.get("id","")) == actor_id:
			return actor
	return {}

func _verify() -> void:
	var life := LifeState.new()
	life.new_game("Navigation Test","working")
	life.travel("market")
	var scene: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if scene == null:
		_fail("Market source scene unavailable.")
		return
	var world: Node3D = scene.instantiate()
	root.add_child(world)
	for frame in range(16):
		await physics_frame
	var nav: MarketNavigation = world.get_node_or_null("MarketNavigation")
	if nav == null or not nav.nav_ready() or nav.traversable_cells < 400 or nav.excluded_cells < 75:
		_fail("Engine NavigationRegion3D did not construct and synchronize real walkable polygons.")
		return
	for blocked in [Vector3(-14,0,-14), Vector3(14,0,14),
			Vector3(-8.2,0,-8.3), Vector3(3.9,0,-7.0)]:
		if nav.is_walkable(blocked):
			_fail("Navigable street incorrectly includes a solid building, stall or shelter.")
			return
	var route: PackedVector3Array = nav.route(Vector3(-5.25,0.15,-14),
			Vector3(-5.15,0.15,-5.0))
	if not nav.valid_path(route):
		_fail("Godot NavigationServer3D did not find a walkable street route.")
		return
	if route[0].distance_to(Vector3(-5.25,0.12,-14)) > 2.0:
		_fail("Navigation path was not anchored near start.")
		return
	if not world.market_people.npc_visible("nia"):
		_fail("Canonical Nia is missing at the Old Market on week one.")
		return
	var trader: Dictionary = _get_actor(world,"nia")
	var starting_position: Vector3 = (trader["node"] as Node3D).position
	world.call("_change_market_shift")
	if world.market_people.shift_name() != "Midday":
		_fail("Daypart did not switch into midday.")
		return
	for frame in range(115):
		await physics_frame
	var after: Vector3 = (trader["node"] as Node3D).position
	if after.distance_to(starting_position) < 0.65:
		_fail("Named NPC did not actually move along a navigation route.")
		return
	if not nav.is_walkable(after):
		_fail("Named NPC traversed through a solid market obstruction.")
		return
	if str(trader["route_status"]) != "walking" and str(trader["route_status"]) != "arrived":
		_fail("No active or completed path recorded for named NPC.")
		return
	# Staff are assigned to market hours; after dusk their services disappear.
	world.call("_change_market_shift")
	if world.market_people.shift_name() != "Dusk":
		_fail("Daypart did not switch into dusk.")
		return
	for contact in world.market_people.visible_contacts("outdoor"):
		if str(contact.get("id","")) in ["vendor","supervisor"]:
			_fail("Market staff remain available after their simulated shift closes.")
			return
	var old_week: int = int(world.life.s["week"])
	var old_cash: int = int(world.life.s["stats"]["money"])
	world.call("_change_market_shift")
	if world.market_people.shift_name() != "Opening" or 			int(world.life.s["week"]) != old_week or 			int(world.life.s["stats"]["money"]) != old_cash:
		_fail("Changing a daypart must not mint money or advance simulated weeks.")
		return
	var inspection := LifeState.new()
	if int(inspection.s["exploration"]["shift"]) != 0:
		_fail("Save did not persist the selected daypart.")
		return
	# Autonomous NPC interaction: neither named person needs player input.
	world.call("_advance_week")
	if int(world.life.s["week"]) != 2:
		_fail("LifeState weekly transition did not advance.")
		return
	var state: Dictionary = world.life.s["city"].get("market_society", {})
	var signals: Array = state.get("signals",[])
	if str(state.get("credit_terms","")) != "tight" or signals.is_empty() or 			not str(signals[0]["text"]).contains("Nia and Tarek"):
		_fail("Contractor–lender NPC negotiation did not change local credit conditions.")
		return
	var old_signals: int = signals.size()
	world.life._process_market_society()
	if world.life.s["city"]["market_society"]["signals"].size() != old_signals:
		_fail("One autonomous event was rewarded twice in the same week.")
		return
	var regular := LifeState.new()
	regular.new_game("Controlled regular sale","working")
	regular.travel("market")
	regular.s["street"]["inventory"]["basic"] = 8
	regular.s["seed"] = 239012
	var tight := LifeState.new()
	tight.s = regular.s.duplicate(true)
	tight.s["city"]["market_society"]["credit_terms"] = "tight"
	regular.s["city"]["market_society"]["credit_terms"] = "ordinary"
	regular.street_action("sell")
	tight.street_action("sell")
	if int(tight.s["street"]["sales_income"]) >= int(regular.s["street"]["sales_income"]):
		_fail("NPC credit conditions did not affect the actual sale price.")
		return
	# Rejoin original life; separate controlled sale tests must not write to
	# the running 3D world's save without explicit restoration.
	world.life.save_game()
	world.call("_advance_week")
	var after_three: Dictionary = world.life.s["city"]["market_society"]
	if int(world.life.s["week"]) != 3 or str(after_three.get("credit_terms","")) != "ordinary" or 			not str(after_three["signals"][0]["text"]).contains("Mira and Bako"):
		_fail("Resident–driver NPC coalition failed to change social and credit conditions.")
		return
	var saved_signals: int = after_three["signals"].size()
	var persisted := LifeState.new()
	if int(persisted.s["week"]) != 3 or 			persisted.s["city"]["market_society"]["signals"].size() != saved_signals or 			str(persisted.s["city"]["market_society"]["credit_terms"]) != "ordinary":
		_fail("Autonomous city record was lost across save/load.")
		return
	world.free()
	print("3D Stage 4 PASS: real Godot navmesh paths, obstruction exclusion, moving NPC,")
	print("market opening/dusk rosters, consequences, duplicate guards and persistence.")
	quit(0)
