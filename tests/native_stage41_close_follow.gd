extends SceneTree
## Real Godot 4.7.2 Stage41 close-follow / physical collision acceptance.
func _initialize() -> void:
	call_deferred("_check")

func _fail(why: String) -> void:
	push_error("STAGE41 FOLLOW FAIL: "+why)
	quit(1)

func _check() -> void:
	var start := LifeState.new()
	start.new_game("Camera Clearance Tester","working")
	start.travel("harbor")
	var world: Variant = load("res://godot/scenes/harbor_roam.tscn").instantiate()
	root.add_child(world)
	if world.camera_mode != WorldCameraModes.ORTHOGRAPHIC or \
			world.close_follow_enabled or not world.close_follow_button.disabled:
		_fail("Existing saves must retain old isometric mode and close camera OFF")
		return
	var seed: int = int(world.life.s["seed"])
	var cash: int = int(world.life.s["stats"]["money"])
	var focus: int = int(world.life.s["focus"])
	var week: int = int(world.life.s["week"])
	world._toggle_close_follow()
	if world.close_follow_enabled:
		_fail("F9 must not enable close focus in original orthographic camera")
		return
	world._toggle_camera_mode()
	world._toggle_close_follow()
	if world.camera.projection != Camera3D.PROJECTION_PERSPECTIVE or \
			not world.close_follow_enabled or \
			world.camera.position.z >= 9.0 or \
			not world.close_follow_button.text.contains("ON") or \
			not bool(world.stage41_follow_diagnostics()["saved_close_follow"]):
		_fail("F9 did not create actual close 3D camera and save it")
		return
	var original_eye: Vector3 = WorldCameraModes.follow_offset(
		world.camera_perspective_distance,false)
	var target_fov: float = world.camera.fov
	if not is_equal_approx(target_fov,61.0) or \
			not is_equal_approx(world.camera.position.z,original_eye.z):
		_fail("Close camera did not apply real 61-degree perspective eye")
		return
	world.explorer.position = Vector3(0.0,0.2,2.1)
	world._sync_camera()
	# A physical body is inserted into the camera ray, exactly as a real
	# building could obstruct a close-follow camera during navigation.
	var wall := StaticBody3D.new()
	wall.name = "TestCameraWall"
	var solid := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.4,1.8,1.4)
	solid.shape = box
	wall.add_child(solid)
	var from: Vector3 = world.explorer.global_position+Vector3(0,1.43,0)
	var to: Vector3 = world.camera_pivot.to_global(original_eye)
	wall.global_position = from.lerp(to,0.52)
	root.add_child(wall)
	await physics_frame
	var geometry: Dictionary = CameraClearance.solve(
		world.camera_pivot,world.explorer,original_eye)
	if not bool(geometry["blocked"]) or \
			float(geometry["length"]) >= from.distance_to(to)-0.32:
		_fail("Ray failed to block eye before real solid building obstruction: "+str(geometry))
		return
	world._refresh_camera_clearance()
	if world.camera.position.distance_to(original_eye) < 0.3 or \
			world.camera_clearance.hits < 1 or \
			world.camera_clearance.last_surface == "":
		_fail("Camera did not physically shorten before the real collider")
		return
	wall.queue_free()
	await physics_frame
	await physics_frame
	world._refresh_camera_clearance()
	if world.camera.position.distance_to(original_eye) > 0.05:
		_fail("After real occluder vanished the unobstructed eye did not restore")
		return
	var previous_focus: int = int(world.life.s["focus"])
	var previous_money: int = int(world.life.s["stats"]["money"])
	world.enter_room("union_archive")
	if world.current_space != "union_archive" or \
			world.camera.position.z > 5.5 or \
			not world.close_follow_enabled:
		_fail("Close focus cannot enter an actual interior without clipping")
		return
	world.leave_room()
	world._toggle_close_follow()
	if world.close_follow_enabled or world.camera.position.z < 10.0:
		_fail("F9 cannot restore the existing wide true perspective")
		return
	world._toggle_close_follow()
	world._save_exploration()
	var loaded := LifeState.new()
	var saved: Dictionary = loaded.s.get("exploration_hubs",{}).get("harbor",{})
	if not bool(saved.get("close_follow",false)) or \
			int(loaded.s["seed"]) != seed or \
			int(loaded.s["stats"]["money"]) != cash or \
			int(loaded.s["focus"]) != focus or \
			int(loaded.s["week"]) != week or \
			int(world.life.s["stats"]["money"]) != previous_money or \
			int(world.life.s["focus"]) != previous_focus:
		_fail("Camera entered a false transaction or forgot close-follow setting")
		return
	world.free()
	var restored: Variant = load("res://godot/scenes/harbor_roam.tscn").instantiate()
	root.add_child(restored)
	if not restored.close_follow_enabled or \
			restored.camera.projection != Camera3D.PROJECTION_PERSPECTIVE or \
			restored.camera.position.z > 8.1:
		_fail("A real game scene reload did not restore close-follow preference")
		return
	restored.free()
	print("STAGE41 FOLLOW PASS: genuine character-close perspective, real collider")
	print("eye obstruction and clear recovery, indoor framing, F8/F9 compatibility,")
	print("persistent saved viewpoint, original money, focus, week and seed.")
	quit(0)
