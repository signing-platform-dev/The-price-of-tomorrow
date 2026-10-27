extends SceneTree
## Stage 21 native acceptance: hit a visibly rendered real character using
## projected on-screen body bounds, walk physically to them and interact
## ONLY with a separate proximity-gated E/A action. No auto trade or time.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(why: String) -> void:
	push_error("STAGE21 FAIL: " + why)
	quit(1)

func _actor(world: Node3D, id: String) -> Dictionary:
	for person in world.market_people.visible_contacts("outdoor"):
		if str(person.get("id","")) == id:
			return person
	return {}

func _verify() -> void:
	root.size = Vector2i(1280,800)
	var seed := LifeState.new()
	seed.new_game("Stage21 Citizen Proximity QA","working")
	seed.travel("market")
	var packed: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if packed == null:
		_fail("Real 3D free-roam market scene missing.")
		return
	var world: Node3D = packed.instantiate()
	root.add_child(world)
	for n in range(8):
		await physics_frame
	var service: CitizenApproach = world.citizen_approach
	var walker: PlayerWalkNavigator = world.player_walk
	if service == null or walker == null or \
			service.interest_marker == null or service.interest_marker.visible:
		_fail("Clickable visible actor service/marker unavailable or prematurely shown.")
		return
	var vendor: Dictionary = _actor(world,"vendor")
	if vendor.is_empty():
		_fail("Canonical market vendor missing on opening shift.")
		return
	# Test staging moves the avatar for the CAMERA PICK fixture ONLY; live
	# navigation never changes player.position and must use slide physics.
	world.explorer.position = Vector3(-5.10,0.20,-1.9)
	world.explorer.velocity = Vector3.ZERO
	world.call("_sync_camera")
	for n in range(4):
		await physics_frame
	var person_node: Node3D = vendor["node"]
	var target_screen: Vector2 = world.camera.unproject_position(
		person_node.global_position+Vector3(0,1.35,0))
	if not root.get_visible_rect().has_point(target_screen):
		_fail("Vendor not visible inside the actual game viewport.")
		return
	var space: PhysicsDirectSpaceState3D = world.get_world_3d().direct_space_state
	person_node.visible = false
	if not service.screen_pick(target_screen,space).is_empty():
		_fail("Click can pick a hidden, nonvisible NPC.")
		return
	person_node.visible = true
	var selected: Dictionary = service.screen_pick(target_screen,space)
	if str(selected.get("id","")) != "vendor":
		_fail("Physical screen projection couldn't hit the visible trader.")
		return
	# A true temporary collider between camera and character blocks picks;
	# projected proximity is not permission to click through architecture.
	var occluder := StaticBody3D.new()
	occluder.name = "Stage21OcclusionTestOnly"
	var cover := CollisionShape3D.new()
	var cover_shape := BoxShape3D.new()
	cover_shape.size = Vector3(2.0,2.0,2.0)
	cover.shape = cover_shape
	occluder.add_child(cover)
	var head: Vector3 = person_node.global_position+Vector3(0,1.94,0)
	occluder.position = world.camera.global_position.lerp(head,0.60)
	world.add_child(occluder)
	for n in range(3):
		await physics_frame
	if not service.screen_pick(target_screen,space).is_empty():
		_fail("Click-through-wall allowed when actual physical occluder blocks character.")
		return
	occluder.queue_free()
	for n in range(4):
		await physics_frame
	if str(service.screen_pick(target_screen,space).get("id","")) != "vendor":
		_fail("Removing physical occlusion failed to restore the real character target.")
		return
	var week_before: int = int(world.life.s["week"])
	var money_before: int = int(world.life.s["stats"]["money"])
	var focus_before: int = int(world.life.s["focus"])
	var stock_before: Dictionary = world.life.s["street"]["inventory"].duplicate(true)
	var pos_before: Vector3 = world.explorer.position
	if not world.call("_request_click_walking",target_screen):
		_fail("Actual mouse click didn't start approaching the visible vendor.")
		return
	if service.current_id != "vendor" or not service.interest_marker.visible or \
			world.dialogue.visible or not world.selected_actor.is_empty():
		_fail("NPC click did not focus target or unlawfully opened conversation.")
		return
	# The original CharacterBody3D must physically cross the market. A
	# plan awaiting the NavServer mesh is allowed; teleporting is not.
	for frame in range(280):
		await physics_frame
		if service.in_reach():
			break
	if not service.in_reach() or service.status != "within_reach":
		_fail("Real physical approach never entered the strict social radius: "+
			str(service.diagnostics())+" / walk "+str(walker.diagnostics()))
		return
	var after: Vector3 = world.explorer.position
	var distance_to_vendor: float = Vector2(after.x,after.z).distance_to(
		Vector2(person_node.position.x,person_node.position.z))
	if pos_before.distance_to(after) < 4.0 or distance_to_vendor > 2.26 or \
			walker.active or walker.pending:
		_fail("The player did not physically walk and stop near selected vendor.")
		return
	world.call("_update_proximity")
	if str(world.closest.get("id","")) != "vendor" or world.dialogue.visible:
		_fail("Arrival did not select this vendor specifically without auto-dialogue.")
		return
	if int(world.life.s["stats"]["money"]) != money_before or \
			int(world.life.s["focus"]) != focus_before or \
			int(world.life.s["week"]) != week_before or \
			world.life.s["street"]["inventory"] != stock_before:
		_fail("Merely approaching changed life economy, stock or time.")
		return
	world.call("_activate_closest")
	if not world.dialogue.visible or str(world.selected_actor.get("id","")) != "vendor":
		_fail("Explicit E/A proximity action did not open intended real vendor.")
		return
	if int(world.life.s["stats"]["money"]) != money_before or \
			int(world.life.s["focus"]) != focus_before:
		_fail("Opening conversation illegally spent resources.")
		return
	world.call("_close_actor_dialogue")
	# Manual movement must cancel an in-flight actor focus and route, while
	# ordinary floor clicking must retake control of the same planner.
	world.explorer.position = pos_before
	world.explorer.velocity = Vector3.ZERO
	world.call("_sync_camera")
	for n in range(3):
		await physics_frame
	vendor = _actor(world,"vendor")
	if not world.call("_request_actor_approach",vendor):
		_fail("Cannot reselect on-duty vendor after closing dialogue.")
		return
	Input.action_press("tpt_right")
	await physics_frame
	Input.action_release("tpt_right")
	if service.current_id != "" or service.interest_marker.visible or \
			walker.active or walker.pending:
		_fail("WASD override did not cancel 3D actor approach.")
		return
	if not world.call("_request_actor_approach",vendor):
		_fail("Cannot restart approach after manual override.")
		return
	world.call("_request_week_advance")
	if service.current_id != "" or walker.active or walker.pending or \
			not world.week_reckoning_panel.visible:
		_fail("Reviewing an irreversible week must cancel pending NPC approach.")
		return
	if world.call("_request_actor_approach",vendor):
		_fail("Modal week decision allowed background citizen click.")
		return
	world.week_reckoning_panel.dismiss()
	if not world.call("_request_actor_approach",vendor):
		_fail("Cannot select citizen after dismissing week review.")
		return
	world.market_people.set_shift(2)
	service.update_approach(0.1)
	if service.current_id != "" or service.interest_marker.visible:
		_fail("Off-duty NPC remained selectable after independent daypart change.")
		return
	if int(world.life.s["week"]) != week_before or \
			int(world.life.s["stats"]["money"]) != money_before:
		_fail("Citizen approach affected canonical finite-life clock or finances.")
		return
	world.free()
	print("STAGE21 PASS: projected visible citizen hit, physical wall occlusion,")
	print("real walk within speaking radius, E/A consent, shift/manual/modal cancel,")
	print("no autonomous trade or time changes.")
	quit(0)
