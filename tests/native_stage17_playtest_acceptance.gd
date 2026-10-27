extends SceneTree
## Stage 17: opt-in local cross-scene PC playtest diagnostics and privacy.
## No fabricated human evaluation or real-GPU benchmark is claimed.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(message: String) -> void:
	push_error("STAGE17 FAIL: "+message)
	quit(1)

func _verify() -> void:
	var prior := LifeState.new()
	prior.new_game("PRIVATE_TESTER_DO_NOT_LOG_17","working")
	prior.travel("market")
	if FileAccess.file_exists(PlaytestSession.OPEN_FILE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PlaytestSession.OPEN_FILE))
	if FileAccess.file_exists(PlaytestSession.REPORT_FILE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PlaytestSession.REPORT_FILE))
	var scene: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if scene == null:
		_fail("Native 3D world not loadable.")
		return
	var world: Node3D = scene.instantiate()
	root.add_child(world)
	for x in range(4):
		await physics_frame
	if world.playtest == null or world.playtest.active or world.playtest_button == null:
		_fail("Local opt-in F7 recorder should be visible but disabled by default.")
		return
	var cash: int = int(world.life.s["stats"]["money"])
	var focus: int = int(world.life.s["focus"])
	var week: int = int(world.life.s["week"])
	world.call("_toggle_playtest_recording")
	if not world.playtest.active or not FileAccess.file_exists(PlaytestSession.OPEN_FILE):
		_fail("Explicit F7 opt-in failed to start local recording.")
		return
	for fps in [55.0,40.0,65.0,50.0,60.0]:
		world.playtest.tick(1.0,fps)
	var p: Dictionary = world.playtest.report()
	if int(p.get("fps_sample_count",0)) != 5 or 			float(p.get("fps_p10",0)) != 40.0 or 			float(p.get("fps_median",0)) != 55.0:
		_fail("FPS sample quantiles not derived from real input measurements.")
		return
	if int(world.life.s["stats"]["money"]) != cash or 			int(world.life.s["focus"]) != focus:
		_fail("Starting/stopping performance recording changed real money/time.")
		return
	var vendor: Dictionary
	for actor in world.market_people.actors:
		if str(actor.get("id","")) == "vendor":
			vendor = actor
			break
	if vendor.is_empty():
		_fail("Market vendor missing from integrated economic test.")
		return
	world.explorer.position = (vendor["node"] as Node3D).position+Vector3(0,0.07,0)
	world.call("_update_proximity")
	world.call("_activate_closest")
	world.call("_choose_actor_action","buy_basic")
	if int(world.playtest.actions.get("market",0)) != 1 or 			int(world.life.s["stats"]["money"]) >= cash:
		_fail("Only a real purchased market transaction should count.")
		return
	world.call("_choose_actor_action","sell")
	if int(world.playtest.actions.get("market",0)) != 2 or 			int(world.life.s["street"]["units_sold"]) <= 0:
		_fail("Actual sale must count once and reflect canonical inventory.")
		return
	world.call("_close_actor_dialogue")
	world.call("_advance_week")
	if world.playtest.week_changes != 1 or int(world.life.s["week"]) != week+1:
		_fail("Local diagnostics must reflect exactly one actual advanced week.")
		return
	world.playtest._save_open()
	var after_costs: int = int(world.life.s["stats"]["money"])
	world.free()
	var restored: Node3D = scene.instantiate()
	root.add_child(restored)
	await process_frame
	if restored.playtest == null or not restored.playtest.active or 			restored.playtest.week_changes != 1 or 			int(restored.playtest.actions.get("market",0)) != 2:
		_fail("Opted-in session was not resumed across scene navigation.")
		return
	if int(restored.life.s["stats"]["money"]) != after_costs:
		_fail("Reloading playtest diagnostics modified the saved economy.")
		return
	restored.call("_toggle_playtest_recording")
	if restored.playtest.active or FileAccess.file_exists(PlaytestSession.OPEN_FILE) or 			not FileAccess.file_exists(PlaytestSession.REPORT_FILE):
		_fail("F7 did not stop and produce local-only saved QA report.")
		return
	var raw: String = FileAccess.get_file_as_string(PlaytestSession.REPORT_FILE)
	var report: Variant = JSON.parse_string(raw)
	if not report is Dictionary:
		_fail("Saved diagnostics JSON is invalid.")
		return
	if raw.contains("PRIVATE_TESTER") or raw.contains("Kebre") or 			raw.contains("dialogue") or raw.contains("player_name") or 			raw.contains("money") or raw.contains("latitude"):
		_fail("Private player narrative, identity or precise data leaked to report.")
		return
	if int(report.get("weeks_advanced",0)) != 1 or 			int(report.get("action_counts",{}).get("market",0)) != 2 or 			int(report.get("fps_sample_count",0)) < 5:
		_fail("Opt-in report lacks validated observed actions and FPS.")
		return
	if bool(report.get("has_human_engagement_review",true)):
		_fail("Synthetic CI instrumentation must not claim actual human satisfaction.")
		return
	var saved_state := LifeState.new()
	if int(saved_state.s["stats"]["money"]) != after_costs:
		_fail("Diagnostics altered financial persistence.")
		return
	restored.free()
	print("STAGE17 PASS: local voluntary QA sample, actual market cash/time, real")
	print("week, opt-out save, cross-scene restore, no personal data or false QA claim.")
	quit(0)
