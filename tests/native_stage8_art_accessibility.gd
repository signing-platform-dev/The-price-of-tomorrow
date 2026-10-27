extends SceneTree
## 3D Stage 8 Godot integration: original articulated character rigs,
## lower-cost graphics preset, accessible reduced motion, real-device
## instrumentation controls, saved options and unchanged lifetime economy.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(reason: String) -> void:
	push_error("STAGE8 FAIL: " + reason)
	quit(1)

func _verify() -> void:
	var seed := LifeState.new()
	seed.new_game("Art + Performance Test", "working")
	seed.travel("market")
	var scene: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if scene == null:
		_fail("Native free-roam scene unavailable.")
		return
	var world: Node3D = scene.instantiate()
	root.add_child(world)
	await process_frame
	var player: CharacterBody3D = world.get_node_or_null("Explorer")
	var rig: CharacterArt = player.get_node_or_null("ArtRig") if player != null else null
	if player == null or rig == null or not rig.rig_ready():
		_fail("Playable avatar is not a functional articulated original rig.")
		return
	if rig.parts < 27:
		_fail("Original character art lacks clothing, face, limbs or detail.")
		return
	var old_leg_rotation: float = rig.left_leg.rotation.x
	FigureMotion.animate(player,0.17,true,1.3)
	if absf(rig.left_leg.rotation.x-old_leg_rotation) < 0.14:
		_fail("Articulated walking does not swing real leg pivots.")
		return
	FigureMotion.animate(player,0.17,false)
	if absf(rig.left_leg.rotation.x) > 0.0001:
		_fail("Idle animation does not stop swinging legs.")
		return
	var npc_count := 0
	var tones: Dictionary = {}
	for npc in world.market_people.actors:
		var root_actor: Node3D = npc["node"]
		var resident: CharacterArt = root_actor.get_node_or_null("ArtRig")
		if resident == null or not resident.rig_ready():
			_fail("Canonical NPC did not receive a real articulated hierarchy.")
			return
		npc_count += 1
		tones[resident.coat.to_html()] = true
	if npc_count < 5 or tones.size() < 2:
		_fail("Cast has no coherent differentiated original character styling.")
		return
	# Visual QA: waypoint billboards must not obscure the model at speaking
	# distance, while remaining discoverable from a medium range.
	var marker_label: Label3D
	for item in world.waypoint_labels:
		var coords: Vector3 = item.get("position",Vector3.ZERO)
		if coords.distance_to(Vector3(0,0,-2)) < 0.2:
			marker_label = item["node"]
			break
	if marker_label == null:
		_fail("Market central waypoint lacks its associated world label.")
		return
	player.position = Vector3(0,0.2,-2.5)
	world.call("_update_proximity")
	if marker_label.visible:
		_fail("3D waypoint text still obscures a nearby playable character.")
		return
	player.position = Vector3(0,0.2,3.0)
	world.call("_update_proximity")
	if not marker_label.visible:
		_fail("Mid-distance spatial wayfinding text disappeared entirely.")
		return
	var money: int = int(world.life.s["stats"]["money"])
	var week: int = int(world.life.s["week"])
	var time: int = int(world.life.s["focus"])
	if world.graphics_profile != "Balanced":
		_fail("New player default quality is not balanced.")
		return
	world.call("_cycle_graphics_profile")
	if world.graphics_profile != "High" or not world.dressing.visible or 			not world.market_quality.visible or not (world.get_node("Sun") as DirectionalLight3D).shadow_enabled:
		_fail("High-quality profile does not enable authored art/shadows.")
		return
	world.call("_cycle_graphics_profile")
	if world.graphics_profile != "Low" or world.dressing.visible or 			world.market_quality.visible or (world.get_node("Sun") as DirectionalLight3D).shadow_enabled:
		_fail("Low-quality profile does not disable optional decoration/shadows.")
		return
	if world.get_node_or_null("Explorer") == null or world.hotspot_count() < 5:
		_fail("Low profile disabled collisions or gameplay interaction.")
		return
	world.call("_toggle_reduced_motion")
	if not world.reduced_motion:
		_fail("Reduced-motion accessibility control failed to enable.")
		return
	world.call("_toggle_device_capture")
	if not world.metrics.active:
		_fail("Explicit local FPS recording toggle cannot start.")
		return
	world.metrics.record_sample(58.0,0.011,218)
	world.metrics.record_sample(60.0,0.010,214)
	world.metrics.record_sample(44.0,0.017,242)
	world.metrics.record_sample(59.0,0.011,222)
	var before: Dictionary = world.metrics.summary()
	if int(before["sample_count"]) != 4 or 			absf(float(before["average_fps"])-55.25) > 0.01 or 			float(before["p10_fps"]) != 44.0:
		_fail("Device self-measurement statistics are incorrect.")
		return
	world.call("_toggle_device_capture")
	if world.metrics.active or not FileAccess.file_exists(DeviceMetrics.REPORT_FILE):
		_fail("Metrics did not stop or save a local report.")
		return
	var saved_metrics: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DeviceMetrics.REPORT_FILE))
	if saved_metrics.is_empty() or int(saved_metrics.get("sample_count",0)) < 4 or 			not world.metrics.is_report_valid(saved_metrics):
		_fail("Saved performance JSON was empty, corrupt or false.")
		return
	if money != int(world.life.s["stats"]["money"]) or 			week != int(world.life.s["week"]) or 			time != int(world.life.s["focus"]):
		_fail("Graphics/audio/metrics changed time, week or finances.")
		return
	var restored := LifeState.new()
	if str(restored.s.get("visual_preferences",{}).get("profile","")) != "Low" or 			not bool(restored.s["visual_preferences"].get("reduced_motion",false)):
		_fail("User's cross-hub accessibility and quality choices did not persist.")
		return
	world.free()
	var saved_scene: Node3D = scene.instantiate()
	root.add_child(saved_scene)
	await process_frame
	if saved_scene.graphics_profile != "Low" or not saved_scene.reduced_motion or 			saved_scene.market_quality.visible:
		_fail("Loading a 3D save did not restore low graphics and reduced motion.")
		return
	if not saved_scene.call("enter_room","cooperative"):
		_fail("Stage 8 character changes broke the real market doorway.")
		return
	saved_scene.free()
	var manifest_text := FileAccess.get_file_as_string("res://data/art_manifest.json")
	var record: Variant = JSON.parse_string(manifest_text)
	if not record is Dictionary or int(record.get("schema",0)) != 1 or 			not bool(record.get("no_final_art_claim",false)):
		_fail("Stage 8 art ownership/approval manifest missing or malformed.")
		return
	var assets: Array = record.get("runtime_assets",[])
	if assets.size() < 5:
		_fail("Art provenance ledger does not enumerate original character/art/audio systems.")
		return
	for entry in assets:
		if not ["code_generated_original","project_original_integration"].has(str(entry.get("kind",""))) or 				str(entry.get("rights_basis","")).length() < 10 or 				bool(entry.get("final_art_approved",true)):
			_fail("Prototype assets falsely claim final commercial artwork clearance.")
			return
		if not FileAccess.file_exists("res://" + str(entry.get("path",""))):
			_fail("Art manifest references a nonexistent source asset.")
			return
	print("3D Stage 8 PASS: articulated player + all NPCs, visible rig animation,")
	print("graphics presets, reduced-motion persistence, local FPS report and economy.")
	quit(0)
