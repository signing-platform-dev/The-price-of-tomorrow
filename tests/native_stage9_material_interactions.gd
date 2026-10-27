extends SceneTree
## Stage 9 native, reproducible QA: material provenance, economic world
## cues, building occlusion fade and multi-quality economy invariants.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(reason: String) -> void:
	push_error("STAGE9 FAIL: " + reason)
	quit(1)

func _verify() -> void:
	var seed := LifeState.new()
	seed.new_game("Stage9 Quality Regression","working")
	seed.travel("market")
	var scene: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if scene == null:
		_fail("No native Old Market world scene.")
		return
	var world: Node3D = scene.instantiate()
	root.add_child(world)
	for i in range(4):
		await physics_frame
	if world.market_surfaces == null or world.visibility_controller == null or 			world.market_bulletin == null:
		_fail("Missing market material, camera or civic-economic feedback subsystem.")
		return
	var panel: MarketSurfacePass = world.market_surfaces
	var data: Dictionary = world.call("stage9_diagnostics")
	var surfaces: Dictionary = data.get("materials",{})
	if int(surfaces.get("texture_count",0)) != 4 or 			int(surfaces.get("touched_surfaces",0)) < 14 or 			int(surfaces.get("shared_materials",0)) > int(surfaces.get("touched_surfaces",0)):
		_fail("Expected four original texture styles and reused textured building surfaces.")
		return
	var pixels: Array = surfaces.get("procedural_pixel_resolution",[])
	if pixels != [48,48]:
		_fail("Original procedural texture resolution was not recorded correctly.")
		return
	var plaster: ImageTexture = panel.texture_atlas.get("plaster")
	if plaster == null or plaster.get_width() != 48:
		_fail("No actual image-backed procedural plaster material.")
		return
	var image: Image = plaster.get_image()
	var a: Color = image.get_pixel(2,2)
	var b: Color = image.get_pixel(27,17)
	if absf(a.r-b.r) < 0.005:
		_fail("Building plaster is still a uniform solid-color dummy.")
		return
	if world.market_bulletin.last_week != int(world.life.s["week"]) or 			world.market_bulletin.last_credit != "ordinary":
		_fail("Physical bulletin is not connected to the real life save.")
		return
	var old_cash: int = int(world.life.s["stats"]["money"])
	var old_time: int = int(world.life.s["focus"])
	var before: int = int(world.life.s["week"])
	if old_time < 4:
		_fail("Test start should have enough time for real buy and sell.")
		return
	# Player reaches the physical market vendor; the existing conversation
	# executes an actual economic action with inventory/time/cash debit.
	var vendor: Dictionary = {}
	for actor in world.market_people.actors:
		if str(actor.get("id","")) == "vendor":
			vendor = actor
			break
	if vendor.is_empty():
		_fail("The market vendor was removed by the art stage.")
		return
	var hero: CharacterBody3D = world.get_node("Explorer")
	hero.position = (vendor["node"] as Node3D).position + Vector3(0,0.08,0)
	world.call("_update_proximity")
	if str(world.closest.get("id","")) != "vendor":
		_fail("True in-world vendor interaction no longer works.")
		return
	world.call("_activate_closest")
	world.call("_choose_actor_action","buy_basic")
	if int(world.life.s["street"]["inventory"]["basic"]) != 8 or 			int(world.life.s["stats"]["money"]) >= old_cash or 			int(world.life.s["focus"]) != old_time - 1:
		_fail("Buying via physical actor failed to debit money/time and credit inventory.")
		return
	world.call("_choose_actor_action","sell")
	if int(world.life.s["street"]["units_sold"]) <= 0 or 			world.market_bulletin.last_income != int(world.life.s["street"]["sales_income"]):
		_fail("The visible board did not update after actual sales in the street economy.")
		return
	world.call("_close_actor_dialogue")
	world.call("_advance_week")
	if int(world.life.s["week"]) != before+1 or 			world.market_bulletin.last_credit != "tight" or 			world.market_bulletin.last_week != before+1:
		_fail("Independent society changed, but in-world signage did not.")
		return
	# Model fidelity must be togglable without harming physics/game.
	var styled: MeshInstance3D
	for item in panel.touched:
		var mesh: MeshInstance3D = item["mesh"]
		if str(mesh.name).contains("_front"):
			styled = mesh
			break
	if styled == null:
		_fail("No façade received actual rough textured plaster.")
		return
	var original: Material
	for item in panel.touched:
		if item["mesh"] == styled:
			original = item["previous"]
			break
	world.call("_cycle_graphics_profile") # Balanced -> High
	if not (styled.material_override as StandardMaterial3D).albedo_texture:
		_fail("High quality switched off façade texture.")
		return
	world.call("_cycle_graphics_profile") # High -> Low
	if styled.material_override != original:
		_fail("Low quality did not restore lightweight original material.")
		return
	world.call("_cycle_graphics_profile") # Low -> Balanced
	if not (styled.material_override as StandardMaterial3D).albedo_texture:
		_fail("Returning to Balanced did not restore original textured façade.")
		return
	# Structural collision and selectable door functionality survive.
	if not world.call("enter_room","cooperative"):
		_fail("Entering a physical room broke after textured material changes.")
		return
	var kit: MarketKit = world.kit
	var wall_body: StaticBody3D
	for child in kit.get_children():
		if child is StaticBody3D and str(child.name).contains("_front Collider"):
			wall_body = child
			break
	if wall_body == null:
		_fail("Real architectural wall collider is missing.")
		return
	var fade_candidate: MeshInstance3D = world.visibility_controller._candidate_from_body(wall_body)
	if fade_candidate == null:
		_fail("Camera visibility cannot map a real wall collider to a rendered façade.")
		return
	world.visibility_controller.show_through(fade_candidate)
	if absf(fade_candidate.transparency - world.visibility_controller.FADE) > 0.001:
		_fail("A camera-obscuring wall did not become partially transparent.")
		return
	if wall_body.collision_layer == 0:
		_fail("Camera adjustment illegally removed the building wall collision.")
		return
	world.visibility_controller.clear()
	if absf(fade_candidate.transparency) > 0.001:
		_fail("Previously hidden wall never became opaque again.")
		return
	if not world.call("leave_room"):
		_fail("Player could not return outside after camera occlusion reset.")
		return
	var persisted := LifeState.new()
	if int(persisted.s["week"]) != before+1 or 			persisted.s["street"]["units_sold"] != world.life.s["street"]["units_sold"]:
		_fail("Actual economic transaction and weekly consequence did not survive restart.")
		return
	world.free()
	print("STAGE9 PASS: four procedurally original textured surfaces, shared materials,")
	print("actual trading/credit notice, collision-safe camera fade and graphics rollback.")
	quit(0)
