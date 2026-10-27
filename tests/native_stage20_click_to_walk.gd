extends SceneTree
## Stage 20: actual navigation mesh + CharacterBody3D player, never a teleport.
## Uses true rendered-screen click selection via real floor collision, then
## advances physics frames until arrival. No scripted life money/time gains.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(why: String) -> void:
	push_error("STAGE20 FAIL: " + why)
	quit(1)

func _verify() -> void:
	root.size = Vector2i(1280,800)
	var original := LifeState.new()
	original.new_game("PRIVATE STAGE20 WALK QA","working")
	original.travel("market")
	var packed: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if packed == null:
		_fail("Real native market scene absent.")
		return
	var world: Node3D = packed.instantiate()
	root.add_child(world)
	for i in range(6):
		await physics_frame
	var walking: PlayerWalkNavigator = world.player_walk
	if walking == null or not walking.nav.nav_ready() or \
			walking.marker == null or walking.marker.visible:
		_fail("Physics navigation/target feedback must exist, initially idle.")
		return
	var old_week: int = int(world.life.s["week"])
	var old_cash: int = int(world.life.s["stats"]["money"])
	var old_focus: int = int(world.life.s["focus"])
	var old_inventory: Dictionary = world.life.s["street"]["inventory"].duplicate(true)
	var start: Vector3 = world.explorer.position
	if world.call("_request_world_walk",Vector3(14,0.1,14)) or \
			walking.active or walking.marker.visible:
		_fail("Player can navigate to blocked private building footprint.")
		return
	if world.call("_request_world_walk",Vector3(35,0.1,0)) or walking.active:
		_fail("Navigation escaped the actual playable neighborhood.")
		return
	world.call("_sync_camera")
	await physics_frame
	# The actual user interface selects a world point from a screen pixel,
	# and the physics ray must hit the ground (never an invisible plane).
	var target := Vector3(0.0,0.0,-1.75)
	var screen: Vector2 = world.camera.unproject_position(target)
	if screen.x < 0.0 or screen.y < 0.0 or \
			screen.x > root.size.x or screen.y > root.size.y:
		_fail("Real outdoor floor test location is not on screen: %s in %s" % [str(screen),str(root.size)])
		return
	if not world.call("_request_click_walking",screen):
		var direction: Vector3 = world.camera.project_ray_normal(screen)
		var origin: Vector3 = world.camera.project_ray_origin(screen)
		var ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(origin,origin+direction*150.0)
		var found: Dictionary = world.get_world_3d().direct_space_state.intersect_ray(ray)
		var route: PackedVector3Array = walking.nav.route(world.explorer.position,found.get("position",Vector3.ZERO))
		_fail("Screen-space ground ray rejected: screen=%s origin=%s direction=%s collider=%s normal=%s point=%s player=%s, rawpath=%s, nav=%s" % [
			str(screen),str(origin),str(direction),
			str(found.get("collider",null)),str(found.get("normal",null)),
			str(found.get("position",null)),str(world.explorer.position),
			str(route),str(walking.diagnostics())])
		return
	# The navigation server may need a few more physics ticks to publish
	# newly created region polygons even after the map iteration becomes >0.
	for readiness_frame in range(40):
		if walking.active or not walking.pending:
			break
		await physics_frame
	if not walking.active or not walking.marker.visible or \
			walking.path.size() < 2:
		_fail("Click didn't eventually create obstruction-aware NavMesh route: " + str(walking.diagnostics()))
		return
	# Explicit live preview does not advance life time or grant money.
	if int(world.life.s["week"]) != old_week or \
			int(world.life.s["focus"]) != old_focus or \
			int(world.life.s["stats"]["money"]) != old_cash:
		_fail("Click-to-walk illegally changed game economy or finite clock.")
		return
	# An actual keyboard input takes precedence over any automated route.
	Input.action_press("tpt_left")
	await physics_frame
	Input.action_release("tpt_left")
	if walking.active or walking.status != "manual_override" or walking.marker.visible:
		_fail("Manual movement did not cancel automated walking and target.")
		return
	# Plan a new outdoor walk, play real physics and verify actual location.
	world.explorer.position = start
	world.explorer.velocity = Vector3.ZERO
	world.call("_sync_camera")
	await physics_frame
	if not world.call("_request_world_walk",Vector3(0.0,0.1,-2.6)):
		_fail("Valid accessible road does not produce a route.")
		return
	for frame in range(235):
		await physics_frame
		if not walking.active and not walking.pending:
			break
	if walking.status != "arrived" or walking.active or walking.marker.visible:
		_fail("Real physical player did not finish navigation safely: " + walking.status)
		return
	var final_point: Vector3 = world.explorer.position
	if Vector2(final_point.x,final_point.z).distance_to(Vector2(0.0,-2.6)) > 0.7 or \
			start.distance_to(final_point) < 4.0:
		_fail("Player did not physically traverse the route to the requested point.")
		return
	if int(world.life.s["week"]) != old_week or \
			int(world.life.s["focus"]) != old_focus or \
			int(world.life.s["stats"]["money"]) != old_cash or \
			world.life.s["street"]["inventory"] != old_inventory:
		_fail("Walking unexpectedly altered stock, week, focus or cash.")
		return
	# An offered interaction, business transaction or travel is never
	# auto-triggered merely because the player reached a visual marker.
	if world.selected_actor.size() != 0 or world.dialogue.visible:
		_fail("Nav route auto-opened a character or completed an action.")
		return
	if not world.call("_request_world_walk",Vector3(0.0,0.1,3.0)):
		_fail("Cannot navigate away after physical arrival.")
		return
	world.call("_request_week_advance")
	if walking.active or walking.marker.visible or \
			world.week_reckoning_panel == null or \
			not world.week_reckoning_panel.visible:
		_fail("Finite-week confirmation must cancel active navigation.")
		return
	if world.call("_request_world_walk",Vector3(0.0,0.1,6.0)):
		_fail("Player may not silently walk behind a modal life decision.")
		return
	world.week_reckoning_panel.dismiss()
	if not world.call("_request_world_walk",Vector3(0.0,0.1,4.0)):
		_fail("Cannot restart after closing modal.")
		return
	if not world.call("enter_room","cooperative") or \
			walking.active or walking.marker.visible:
		_fail("Entering physical interiors must cancel outdoor NavMesh routes.")
		return
	if world.call("_request_world_walk",Vector3(0.0,0.1,2.0)):
		_fail("Outdoor map was incorrectly reused to navigate room interiors.")
		return
	if not world.call("leave_room") or walking.active:
		_fail("Leaving a room broke previous normal WASD/physics state.")
		return
	# A new hub has a distinct navigation map with the same safe contract.
	world.free()
	var civic := LifeState.new()
	civic.travel("civic")
	var civic_scene: PackedScene = load("res://godot/scenes/civic_roam.tscn")
	if civic_scene == null:
		_fail("Second outdoor hub missing for universal input contract.")
		return
	var other: Node3D = civic_scene.instantiate()
	root.add_child(other)
	for i in range(5):
		await physics_frame
	if other.player_walk == null or not other.player_walk.nav.nav_ready() or \
			not other.call("_request_world_walk",Vector3(0.0,0.1,-2.0)):
		_fail("Click-to-walk cannot reuse real navigation in civic hub.")
		return
	other.free()
	print("STAGE20 PASS: physics-ray floor click, actual NavMesh path, walking")
	print("arrival, manual override, non-teleport integrity, modal/room stop, second hub.")
	quit(0)
