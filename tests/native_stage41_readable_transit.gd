extends SceneTree
## Stage41: real Godot 3D UI readability and transit affordance regression.
## Checks native controls and world-space label behavior, never claims that
## code-only checks certify visual quality or actual hardware accessibility.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(message: String) -> void:
	push_error("STAGE41 READABILITY FAIL: "+message)
	quit(1)

func _verify() -> void:
	for hub in ["harbor","press"]:
		var seed_state := LifeState.new()
		seed_state.new_game("Readable Harbor Life","working")
		seed_state.travel(hub)
		var packed: PackedScene = load("res://godot/scenes/"+hub+"_roam.tscn")
		if packed == null:
			_fail("Missing complete native scene for "+hub)
			return
		var world: Variant = packed.instantiate()
		root.add_child(world)
		if world.camera == null or world.explorer == null or \
				world.route_directory_panel == null or \
				world.route_directory_label == null:
			_fail("Real "+hub+" world lacks readable HUD and transit directory.")
			return
		var screen: Node = world.get_node_or_null(
			"FreeRoamHUD/Interface/LegibleStatusBackdrop")
		if screen == null or float(screen.offset_bottom) > 109.0:
			_fail("The huge old 123px world header was not compacted.")
			return
		var record: String = JSON.stringify(world.life.s)
		world.explorer.position = Vector3(0.0,0.2,-13.0)
		world._update_proximity()
		if world.route_directory_visible or world.route_directory_panel.visible or \
				JSON.stringify(world.life.s) != record:
			_fail("The directory appeared far from any transit marker or changed real state.")
			return
		world.explorer.position = Vector3(0.0,0.2,10.0)
		world._update_proximity()
		var data: Dictionary = world.stage41_readability_diagnostics()
		var words: String = str(data["route_directory_text"])
		if not world.route_directory_visible or not world.route_directory_panel.visible or \
				int(data["physical_routes"]) != 5 or \
				not words.contains("SHARED RIDES") or \
				not words.contains("Actual fare and time apply") or \
				not words.contains("Old Market") or \
				not words.contains("Independent Newsroom" if hub == "harbor" else "Harbor Works") or \
				JSON.stringify(world.life.s) != record:
			_fail("A physically approached stop had wrong destinations or minted a free ride.")
			return
		var visible_labels := 0
		for entry in world.waypoint_labels:
			var sign: Label3D = entry.get("node")
			if sign != null and sign.visible:
				visible_labels += 1
		if visible_labels != 1:
			_fail("Physical route names overlap again: "+str(visible_labels))
			return
		world.dialogue.visible = true
		world._update_proximity()
		if world.route_directory_panel.visible:
			_fail("Transit legend overlaps a serious active story or dialogue.")
			return
		world.dialogue.visible = false
		world._update_proximity()
		if not world.route_directory_panel.visible:
			_fail("Transit legend did not return after the modal closed.")
			return
		var visit: String = "union_archive" if hub == "harbor" else "newsroom"
		if not world.enter_room(visit):
			_fail("Stage41 UI change blocked the real physical room.")
			return
		world._update_proximity()
		if world.route_directory_panel.visible:
			_fail("An outdoor transit legend remained inside a building.")
			return
		world.free()
	print("STAGE41 READABILITY PASS: compact real HUD, no giant overlapping signs,")
	print("two actual districts, five real routes, physical-only legibility,")
	print("dialogue/indoor suppression, zero cash/time mutation from directions.")
	quit(0)
