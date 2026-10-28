extends SceneTree
## Stage 41: verifies real Godot perspective/orthographic projection,
## opted-in saved per district and stable physical world/player economy.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(reason: String) -> void:
	push_error("STAGE41 CAMERA FAIL: "+reason)
	quit(1)

func _verify() -> void:
	var initial := LifeState.new()
	initial.new_game("Stage41 real camera choice","working")
	initial.travel("harbor")
	var world: Variant = load("res://godot/scenes/harbor_roam.tscn").instantiate()
	root.add_child(world)
	if world.camera == null or world.explorer == null or \
			world.camera_mode_button == null or \
			world.camera.projection != Camera3D.PROJECTION_ORTHOGONAL or \
			world.camera_mode != WorldCameraModes.ORTHOGRAPHIC:
		_fail("Existing saved lives must default to genuine familiar orthographic camera.")
		return
	var before: Dictionary = world.life.s.duplicate(true)
	var seed: int = int(world.life.s["seed"])
	var money: int = int(world.life.s["stats"]["money"])
	var week: int = int(world.life.s["week"])
	var focus: int = int(world.life.s["focus"])
	var avatar: Vector3 = world.explorer.position
	var iso_zoom: float = world.camera.size
	var yaw: float = world.camera_pivot.rotation.y
	world._toggle_camera_mode()
	if world.camera_mode != WorldCameraModes.PERSPECTIVE or \
			world.camera.projection != Camera3D.PROJECTION_PERSPECTIVE or \
			not is_equal_approx(world.camera.fov,54.0) or \
			world.camera.position.z >= 20.0 or \
			not world.camera_mode_button.text.contains("Perspective") or \
			world.stage41_camera_diagnostics().get("saved_mode","") != "perspective":
		_fail("F8/built-in option failed to produce true native perspective or persist it.")
		return
	if world.life.s["stats"] != before["stats"] or \
			int(world.life.s["week"]) != week or \
			int(world.life.s["focus"]) != focus or \
			int(world.life.s["seed"]) != seed or \
			world.explorer.position.distance_to(avatar) > 0.01 or \
			not is_equal_approx(world.camera_pivot.rotation.y,yaw):
		_fail("Optional camera generated a false cost, change of life or teleport.")
		return
	var original_distance: float = world.camera_perspective_distance
	world._adjust_camera_zoom(-1.0)
	if not world.camera_perspective_distance < original_distance or \
			not is_equal_approx(world.camera.position.z,world.camera_perspective_distance):
		_fail("The mouse wheel never changes real perspective camera distance.")
		return
	var previous_distance: float = world.camera_perspective_distance
	world.enter_room("union_archive")
	if world.current_space != "union_archive" or \
			world.camera.projection != Camera3D.PROJECTION_PERSPECTIVE or \
			world.camera.position.z > 11.01:
		_fail("Real native perspective did not enter a genuine indoor room.")
		return
	world._toggle_camera_mode()
	if world.camera.projection != Camera3D.PROJECTION_ORTHOGONAL or \
			not is_equal_approx(world.camera.size,13.5):
		_fail("The indoor mode cannot restore legible native orthographic room framing.")
		return
	world._toggle_camera_mode()
	world.leave_room()
	if world.camera.projection != Camera3D.PROJECTION_PERSPECTIVE or \
			not is_equal_approx(world.camera_perspective_distance,previous_distance) or \
			world.current_space != "outdoor":
		_fail("Leaving a physical room lost the player's perspective or separate zoom.")
		return
	world._toggle_camera_mode()
	if world.camera.projection != Camera3D.PROJECTION_ORTHOGONAL or \
			not is_equal_approx(world.camera.size,iso_zoom):
		_fail("The familiar independent isometric zoom did not survive mode switching.")
		return
	world._toggle_camera_mode()
	world._save_exploration()
	var reloaded := LifeState.new()
	var memory: Dictionary = reloaded.s.get("exploration_hubs",{}).get("harbor",{})
	if str(memory.get("camera_mode","")) != "perspective" or \
			absf(float(memory.get("perspective_distance",0.0))-previous_distance) > 0.01 or \
			absf(float(memory.get("zoom",0.0))-iso_zoom) > 0.01 or \
			int(reloaded.s["stats"]["money"]) != money or \
			int(reloaded.s["week"]) != week or \
			int(reloaded.s["focus"]) != focus:
		_fail("The camera preference did not survive real canonical reload without buying time.")
		return
	world.free()
	var again: Variant = load("res://godot/scenes/harbor_roam.tscn").instantiate()
	root.add_child(again)
	if again.camera.projection != Camera3D.PROJECTION_PERSPECTIVE or \
			not is_equal_approx(again.camera_perspective_distance,previous_distance):
		_fail("A real scene reload ignored this neighborhood's recorded camera choice.")
		return
	again.free()
	print("STAGE41 CAMERA PASS: true opt-in native perspective, old isometric view,")
	print("interior and outdoor framing, independent zoom, saved per-hub preference,")
	print("same avatar, seed, actual cash and opportunity costs.")
	quit(0)
