extends SceneTree
## Native headless acceptance for the first explorable 3D scene.
func _initialize() -> void:
	call_deferred("_verify")

func _verify() -> void:
	var life := LifeState.new()
	life.new_game("Free Roam Test", "working")
	life.travel("market")
	var packed: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if packed == null:
		push_error("The Stage 3D-1 scene is missing.")
		quit(1)
		return
	var world: Node3D = packed.instantiate()
	root.add_child(world)
	await process_frame
	var player: CharacterBody3D = world.get_node_or_null("Explorer")
	var camera: Camera3D = world.get_node_or_null("CameraRig/IsometricCamera")
	if player == null or camera == null or not camera.current or int(world.call("hotspot_count")) < 5:
		push_error("3D player, active camera or interactive locations missing.")
		quit(1)
		return
	if not InputMap.has_action("tpt_interact") or not InputMap.has_action("tpt_exit"):
		push_error("Gamepad/keyboard inputs not configured.")
		quit(1)
		return
	var before := player.position
	Input.action_press("tpt_forward")
	for frame in range(22):
		await physics_frame
	Input.action_release("tpt_forward")
	if player.position.distance_to(before) < 0.2:
		push_error("Physics-driven player did not move.")
		quit(1)
		return
	world.free()
	print("3D Stage 1 PASS: scene, character, camera, movement, controls, hotspots.")
	quit(0)
