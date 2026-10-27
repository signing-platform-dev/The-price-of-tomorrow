extends SceneTree
## Stage 22 real Godot 4.7.2 acceptance: exterior facade/window lamps,
## three observable sun/ambient states, saved daypart across scene reload,
## Low/High budget behavior and immutable canonical economic life data.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(reason: String) -> void:
	push_error("STAGE22 FAIL: "+reason)
	quit(1)

func _verify() -> void:
	var game := LifeState.new()
	game.new_game("Stage22 Living District QA","working")
	game.travel("market")
	var packed: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if packed == null:
		_fail("Actual 3D Godot market scene unavailable.")
		return
	var world: Node3D = packed.instantiate()
	root.add_child(world)
	for frame in range(5):
		await physics_frame
	var light: DistrictDaypartLighting = world.daypart_lighting
	if light == null or light.world_env == null or light.sunlight == null:
		_fail("Physically rendered district lighting not installed in game world.")
		return
	var original: Dictionary = world.life.s.duplicate(true)
	var opening: Dictionary = world.stage22_diagnostics()
	if str(opening.get("daypart","")) != "Opening" or \
			int(opening.get("index",-1)) != 0 or \
			int(opening.get("outdoor_fixture_count",-1)) != 4 or \
			int(opening.get("facade_window_count",-1)) != 8 or \
			int(opening.get("interior_light_count",-1)) != 2:
		_fail("Source-authored opening light rig doesn't contain real fixtures and 8 windows: "+str(opening))
		return
	for position in DistrictDaypartLighting.POLE_POSITIONS:
		if world.market_navigation.is_walkable(position):
			_fail("A lighting pole entered walkable NavMesh without physical path replanning.")
			return
	var daylight_sun: float = float(opening["sun_energy"])
	world.call("_change_market_shift")
	var midday: Dictionary = world.stage22_diagnostics()
	if str(midday.get("daypart","")) != "Midday" or \
			not float(midday["sun_energy"]) > daylight_sun or \
			float(midday["total_outdoor_light_energy"]) != 0.0:
		_fail("Actual sunny midday failed to brighten the source scene or disable street lamps.")
		return
	var midday_background: Color = light.world_env.environment.background_color
	var midday_sun: Color = light.sunlight.light_color
	if light.window_surfaces[0].visible:
		_fail("Fake luminous windows obscure actual daytime plaster/old facades.")
		return
	world.call("_change_market_shift")
	var dusk: Dictionary = world.stage22_diagnostics()
	if str(dusk.get("daypart","")) != "Dusk" or \
			float(dusk["sun_energy"]) >= float(midday["sun_energy"]) or \
			float(dusk["total_outdoor_light_energy"]) < 4.0 or \
			not light.window_surfaces[0].visible or \
			light.world_env.environment.background_color == midday_background or \
			light.sunlight.light_color == midday_sun:
		_fail("Dusk didn't physically change real sun, outdoor lamps, luminous facades or sky: "+str(dusk))
		return
	# An on-screen color preset must not replace actual economic time, money
	# or independent NPC commitments. Only the original exploration shift is
	# allowed to persist; the week and the story never progress.
	for field in ["week","focus","stats","npcs","street","finance","pending","seed"]:
		if world.life.s.get(field) != original.get(field):
			_fail("Visual daypart changed canonical simulation field: "+field)
			return
	if not bool(world.life.is_alive()) or int(world.life.s["week"]) != 1:
		_fail("Daypart switch falsely advanced the one finite life.")
		return
	var restored := LifeState.new()
	var stored: Dictionary = restored.s.get("exploration_hubs",{}).get("market",{})
	if int(stored.get("shift",-1)) != 2:
		_fail("Dusk local daypart wasn't saved for return visits.")
		return
	world.call("_cycle_graphics_profile") # Balanced -> High
	var high: Dictionary = world.stage22_diagnostics()
	if str(high.get("graphics","")) != "High" or not light.sunlight.shadow_enabled or \
			float(high["total_outdoor_light_energy"]) < 4.0:
		_fail("High mode failed to retain real evening light and directional shadows.")
		return
	world.call("_cycle_graphics_profile") # High -> Low
	var low: Dictionary = world.stage22_diagnostics()
	if str(low.get("graphics","")) != "Low" or light.sunlight.shadow_enabled or \
			float(low["total_outdoor_light_energy"]) != 0.0 or \
			not light.window_surfaces[0].visible or \
			float(low["emissive_windows"]) <= 0.0:
		_fail("Low GPU mode should disable actual point lights while keeping legible evening illumination.")
		return
	world.call("_cycle_graphics_profile") # Low -> Balanced
	# Reduced motion must not introduce time-based flashing or transitions.
	world.call("_toggle_reduced_motion")
	if not world.reduced_motion:
		_fail("Stage 22 lighting is incompatible with the persisted reduced-motion preference.")
		return
	var dusk_color: Color = light.sunlight.light_color
	light.sync(2,world.graphics_profile)
	if dusk_color != light.sunlight.light_color or \
			str(world.stage22_diagnostics().get("daypart","")) != "Dusk":
		_fail("Idempotent daypart setting produced nondeterministic visual state.")
		return
	world.free()
	var reloaded_world: Node3D = packed.instantiate()
	root.add_child(reloaded_world)
	for frame in range(4):
		await physics_frame
	if reloaded_world.daypart_lighting == null or \
			str(reloaded_world.stage22_diagnostics().get("daypart","")) != "Dusk" or \
			str(reloaded_world.stage22_diagnostics().get("graphics","")) != "Balanced":
		_fail("Real district scene return didn't restore saved dusk and quality safely.")
		return
	reloaded_world.free()
	# The second and third 3D districts share the same API. Different
	# municipal/campus material palettes still have four outdoor light posts.
	for district in ["civic","campus"]:
		var canonical := LifeState.new()
		canonical.travel(district)
		var scene_path: String = "res://godot/scenes/civic_roam.tscn" if district == "civic" else \
			"res://godot/scenes/campus_roam.tscn"
		var other_scene: PackedScene = load(scene_path)
		if other_scene == null:
			_fail("Missing separately navigable 3D district: "+district)
			return
		var other: Node3D = other_scene.instantiate()
		root.add_child(other)
		for frame in range(4):
			await physics_frame
		if other.daypart_lighting == null or \
				int(other.stage22_diagnostics().get("facade_window_count",0)) != 8:
			_fail("Shared lighting pass missing in "+district)
			return
		other.call("_change_market_shift")
		other.call("_change_market_shift")
		if str(other.stage22_diagnostics().get("daypart","")) != "Dusk":
			_fail("City-specific district doesn't follow canonical opening/midday/dusk shifts.")
			return
		other.free()
	print("STAGE22 PASS: real daylight/dusk Godot sun, sky and lamps; 8 windows,")
	print("Low/High GPU profiles, three hubs, daypart save and finite-life integrity.")
	quit(0)
