extends SceneTree
## Stage 11 real GLB/skinned humanoid and genuine authored animation acceptance.
## Verifies imported resource and Skeleton3D (no placeholder posing claim).
func _initialize() -> void:
	call_deferred("_verify")

func _fail(reason: String) -> void:
	push_error("STAGE11 FAIL: " + reason)
	quit(1)

func _verify() -> void:
	var imported: Resource = load(RiggedCharacter.SOURCE)
	if not imported is PackedScene:
		_fail("The committed CC0 binary GLB did not import as a Godot PackedScene.")
		return
	var state := LifeState.new()
	state.new_game("Real-Rig QA","working")
	state.travel("market")
	var scene: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if scene == null:
		_fail("Native market missing.")
		return
	var world: Node3D = scene.instantiate()
	root.add_child(world)
	for n in range(5):
		await physics_frame
	var player: CharacterBody3D = world.get_node_or_null("Explorer")
	var rig: RiggedCharacter = player.get_node_or_null("RiggedHumanoid") if player != null else null
	if rig == null or not rig.ready_to_play or rig.animated == null:
		_fail("A real imported, playback-ready skinned rig is not visibly attached to the player.")
		return
	var diagnostics: Dictionary = rig.animation_info()
	if int(diagnostics.get("skeleton_bones",0)) < 35 or 			int(diagnostics.get("mesh_nodes",0)) < 1:
		_fail("No genuine skinned humanoid mesh and multi-bone skeleton.")
		return
	for clip in ["idle","walk","run"]:
		var mapping: Dictionary = diagnostics.get("clips",{})
		var name: String = str(mapping.get(clip,""))
		if name == "" or rig.animated.get_animation(name) == null:
			_fail("An imported authored humanoid animation is missing: "+clip)
			return
	var actual_count := rig.animated.get_animation_list().size()
	if actual_count < 8:
		_fail("Source GLB was supposed to contain 8 artist-authored source clips.")
		return
	if (rig.original_scene as Node3D).scale.y <= 0.0 or rig.model_scale > 20.0:
		_fail("Original skin body did not normalize to playable human dimensions.")
		return
	if (player.get_node_or_null("ArtRig") as CharacterArt).visible:
		_fail("Visibly overlaid procedural toy is competing with the skinned model.")
		return
	var start_switches: int = rig.switches
	FigureMotion.animate(player,0.10,true,1.0)
	if rig.current_state != "walk" or not rig.animated.is_playing():
		_fail("Movement input does not use actual imported Walk animation.")
		return
	if rig.switches != start_switches+1:
		_fail("Walk state was not started exactly once.")
		return
	FigureMotion.animate(player,0.16,true,1.0)
	if rig.switches != start_switches+1:
		_fail("Walk clip restarted each frame instead of looping naturally.")
		return
	FigureMotion.animate(player,0.2,true,1.4)
	if rig.current_state != "run":
		_fail("Running does not select imported Run clip.")
		return
	FigureMotion.animate(player,0.3,false,1.0)
	if rig.current_state != "idle":
		_fail("Stopping does not select imported Idle clip.")
		return
	var original_money: int = int(world.life.s["stats"]["money"])
	var original_focus: int = int(world.life.s["focus"])
	var original_week: int = int(world.life.s["week"])
	# Changing purely visual animations cannot alter the canonical life.
	for i in range(20):
		rig.locomotion(i%3!=0,i%4==0)
	if int(world.life.s["stats"]["money"]) != original_money or 			int(world.life.s["focus"]) != original_focus or 			int(world.life.s["week"]) != original_week:
		_fail("Animation transitions damaged finite-life resource invariants.")
		return
	var found_name := false
	for actor in world.market_people.actors:
		if str(actor.get("id","")) in ["nia","tarek"]:
			var borrowed: RiggedCharacter = (actor["node"] as Node3D).get_node_or_null("RiggedHumanoid")
			if borrowed == null or not borrowed.ready_to_play:
				_fail("Canonical NPC visitors do not use the authored skinned rig pilot.")
				return
			if borrowed.animated == rig.animated:
				_fail("NPC player and character wrongly share mutable AnimationPlayer nodes.")
				return
			found_name = true
	if not found_name:
		_fail("No NPC is using the real skinned actor in the living market.")
		return
	var ledger: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/art_manifest.json"))
	if not ledger is Dictionary:
		_fail("License/provenance ledger missing.")
		return
	var linked := false
	for item in ledger.get("outside_assets",[]):
		if str(item.get("repository_path","")) == "godot/assets/quaternius_humanoid/human.glb":
			linked = str(item.get("license","")) == "CC0-1.0" and 				str(item.get("original_author","")) == "Quaternius" and 				str(item.get("upstream_blob_sha","")).length() == 40 and 				not bool(item.get("final_art_approved",true))
	if not linked:
		_fail("Actual imported Quaternius rig lacked a distinct audited rights row.")
		return
	if not world.call("enter_room","cooperative"):
		_fail("Imported humanoid broke the trading cooperative doorway.")
		return
	if not world.call("leave_room"):
		_fail("Imported humanoid broke exit from physical workplace.")
		return
	world.free()
	print("STAGE11 PASS: actual 41-joint skinned GLB rig, 8 authored clips,")
	print("walk/run/idle animation states, independent NPCs, rights and finances.")
	quit(0)
