extends SceneTree
## Stage 6 native acceptance: generated PCM audio, sound opt-in,
## distinct 3D architectural dressing, active geometric limb animation,
## and preservation of weekly economic time/finances.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(reason: String) -> void:
	push_error("3D Stage 6 FAIL: " + reason)
	quit(1)

func _verify() -> void:
	var life := LifeState.new()
	life.new_game("Art and Sound Test","working")
	life.travel("market")
	var scene: PackedScene = load("res://godot/scenes/free_roam.tscn")
	var civic_scene: PackedScene = load("res://godot/scenes/civic_roam.tscn")
	var campus_scene: PackedScene = load("res://godot/scenes/campus_roam.tscn")
	if scene == null or civic_scene == null or campus_scene == null:
		_fail("Missing one or more native 3D scene resources.")
		return
	var world: Node3D = scene.instantiate()
	root.add_child(world)
	await process_frame
	var dressing: SceneDressing = world.get_node_or_null("OriginalSceneDressing")
	var audio: WorldAudio = world.get_node_or_null("OriginalSoundscape")
	var hero: CharacterBody3D = world.get_node_or_null("Explorer")
	if dressing == null or audio == null or hero == null:
		_fail("New visual/audio systems or existing controller missing.")
		return
	if dressing.details < 115 or dressing.material_cache.size() < 3:
		_fail("Distinct layered environment dressing was not constructed.")
		return
	if not FigureMotion.has_movable_parts(hero):
		_fail("Existing hero lacks distinct manipulable limb meshes.")
		return
	var leg: MeshInstance3D
	for child in hero.get_children():
		if child is MeshInstance3D and str(child.name).begins_with("Leg"):
			leg = child
			break
	if leg == null:
		_fail("Walking pose cannot find avatar legs.")
		return
	FigureMotion.animate(hero,0.13,true)
	if absf(leg.rotation.x) < 0.13:
		_fail("Moving actor did not receive actual geometric limb animation.")
		return
	FigureMotion.animate(hero,0.13,false)
	if absf(leg.rotation.x) > 0.0001:
		_fail("Idle pose failed to reset a stationary character's stride.")
		return
	# Regression: Stage 3 service dialogs must really populate visible
	# typed-safe option buttons, not silently log a runtime Array error.
	var trader: Dictionary = {}
	for actor in world.market_people.actors:
		if str(actor.get("id","")) == "vendor":
			trader = actor
			break
	if trader.is_empty():
		_fail("Stage 3 market vendor is not present for conversation QA.")
		return
	hero.position = (trader["node"] as Node3D).position + Vector3(0,0.04,0)
	world.call("_update_proximity")
	if str(world.closest.get("id","")) != "vendor":
		_fail("Real trader cannot be approached for dialogue QA.")
		return
	world.call("_activate_closest")
	if world.dialogue == null or not world.dialogue.visible or 			world.dialogue_body.get_child_count() < 5:
		_fail("Physical trader opened without functional visible options.")
		return
	world.call("_close_actor_dialogue")
	if audio.enabled or audio.ambience == null or audio.effects == null:
		_fail("Audio must default off and provide separate ambient/effects streams.")
		return
	for kind in ["market","civic","campus","footstep","confirm","decline"]:
		if audio.clip_samples(kind) < 1800:
			_fail("Original PCM sample missing or empty: " + kind)
			return
	var market_pcm: AudioStreamWAV = audio.sounds["market"]
	var click_pcm: AudioStreamWAV = audio.sounds["confirm"]
	if market_pcm.loop_mode != AudioStreamWAV.LOOP_FORWARD or 			click_pcm.loop_mode != AudioStreamWAV.LOOP_DISABLED:
		_fail("Sound loops and one-shot cues have incorrect playback configuration.")
		return
	var money_before: int = int(world.life.s["stats"]["money"])
	var time_before: int = int(world.life.s["focus"])
	var week_before: int = int(world.life.s["week"])
	world.call("_toggle_original_sound")
	if not audio.enabled or int(world.life.s.get("audio_preferences",{}).get("enabled",false)) != 1:
		_fail("User opt-in did not enable audio or write the preference.")
		return
	if audio.played_effects < 1:
		_fail("Opt-in did not produce the original confirm cue.")
		return
	audio.cue("footstep")
	if audio.played_effects < 2:
		_fail("Audible movement has no original footstep feedback.")
		return
	world.call("_toggle_original_sound")
	if audio.enabled:
		_fail("Audio opt-out did not mute streams.")
		return
	if int(world.life.s["stats"]["money"]) != money_before or 			int(world.life.s["focus"]) != time_before or 			int(world.life.s["week"]) != week_before:
		_fail("Cosmetic audio toggles modified core money/time/life.")
		return
	var preference := LifeState.new()
	if bool(preference.s.get("audio_preferences",{}).get("enabled",true)):
		_fail("Opt-out preference was not preserved on disk.")
		return
	world.free()
	for item in [{"id":"civic","scene":civic_scene},{"id":"campus","scene":campus_scene}]:
		preference.s["district"] = item["id"]
		preference.save_game()
		var another: Node3D = (item["scene"] as PackedScene).instantiate()
		root.add_child(another)
		await process_frame
		var decor: SceneDressing = another.get_node_or_null("OriginalSceneDressing")
		var sound: WorldAudio = another.get_node_or_null("OriginalSoundscape")
		if decor == null or sound == null or decor.hub != item["id"] or 				decor.details < 85 or sound.hub != item["id"]:
			_fail("District-specific authored visual/audio palette missing: " + str(item["id"]))
			return
		if sound.ambience.stream != sound.sounds[item["id"]]:
			_fail("Ambience is not matched to the entered hub.")
			return
		another.free()
	print("3D Stage 6 PASS: original per-hub decor, generated PCM ambient/effect")
	print("samples, opt-in mute/save, avatar limb animation, economic invariants.")
	quit(0)
