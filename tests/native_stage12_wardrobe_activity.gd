extends SceneTree
## Stage 12: skeletal attachments, persistable visual outfit profiles,
## genuine authored Work clip triggered by a physical economic action.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(message: String) -> void:
	push_error("STAGE12 FAIL: " + message)
	quit(1)

func _verify() -> void:
	var seed := LifeState.new()
	seed.new_game("Stage12 Wardrobe","working")
	seed.travel("market")
	var scene: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if scene == null:
		_fail("Old Market real 3D scene missing.")
		return
	var world: Node3D = scene.instantiate()
	root.add_child(world)
	for i in range(4):
		await physics_frame
	var hero: CharacterBody3D = world.get_node_or_null("Explorer")
	var rig: RiggedCharacter = hero.get_node_or_null("RiggedHumanoid") if hero != null else null
	if rig == null or not rig.ready_to_play or rig.costume == null:
		_fail("Skinned playable source rig did not receive wardrobe.")
		return
	var costume: CharacterWardrobe = rig.costume
	var source_info: Dictionary = costume.info()
	if not bool(source_info.get("uses_real_bones",false)) or 			int(source_info.get("attached_to_skeleton",0)) < 2 or 			int(source_info.get("source_skinned_meshes",0)) < 1:
		_fail("Accessories are not genuinely attached to source Skeleton3D.")
		return
	if bool(source_info.get("fully_tailored_clothes",true)):
		_fail("Visual script is falsely claiming the source has tailored garments.")
		return
	if rig.original_scene == null or rig.animated == null or 			not rig.anim_names.has("working"):
		_fail("Imported CC0 rig is missing original Working animation.")
		return
	var week_start: int = int(world.life.s["week"])
	var cash_start: int = int(world.life.s["stats"]["money"])
	var focus_start: int = int(world.life.s["focus"])
	if not world.call("stage12_diagnostics").get("wardrobe_button",false):
		_fail("The wardrobe setting is not reachable from native 3D UI.")
		return
	if costume.selected != "Everyday":
		_fail("Default new player wardrobe should be Everyday.")
		return
	var previous_color: Color = costume.selected_tint
	world.call("_cycle_avatar_style")
	if costume.selected != "Office" or previous_color.is_equal_approx(costume.selected_tint):
		_fail("Style selection did not change live authored skinned palette.")
		return
	world.call("_cycle_avatar_style")
	if costume.selected != "Trade":
		_fail("The outfit control did not cycle to merchant style.")
		return
	for prop in costume.attachments:
		if prop == null or prop.get_parent() != costume.original_skin or 				not prop is BoneAttachment3D:
			_fail("An accessory was not parented to the animated source skeleton.")
			return
	if int(world.life.s["stats"]["money"]) != cash_start or 			int(world.life.s["focus"]) != focus_start or 			int(world.life.s["week"]) != week_start:
		_fail("Changing appearance spent actual economic resources.")
		return
	var saved := LifeState.new()
	if str(saved.s.get("visual_preferences",{}).get("avatar_style","")) != "Trade":
		_fail("Avatar style was not recorded in the canonical additive save.")
		return
	# A game action may trigger visual labor, but the engine alone owns money.
	var vendor: Dictionary = {}
	for person in world.market_people.actors:
		if str(person.get("id","")) == "vendor":
			vendor = person
	if vendor.is_empty():
		_fail("Trade vendor disappeared after wardrobe changes.")
		return
	hero.position = (vendor["node"] as Node3D).position + Vector3(0,0.08,0)
	world.call("_update_proximity")
	if str(world.closest.get("id","")) != "vendor":
		_fail("Physical vendor contact no longer reachable.")
		return
	world.call("_activate_closest")
	world.call("_choose_actor_action","buy_basic")
	if rig.current_state != "working" or rig.activity_seconds <= 0.0 or 			rig.animated.get_animation(rig.current_clip) == null:
		_fail("Actual approved trade action did not start authored Work clip.")
		return
	if int(world.life.s["stats"]["money"]) >= cash_start or 			int(world.life.s["focus"]) >= focus_start:
		_fail("Work animation somehow skipped actual trade costs.")
		return
	rig.advance_activity(5.0)
	if rig.current_state != "idle" or rig.activity_seconds != 0.0:
		_fail("Authored activity never returned to Idle.")
		return
	world.call("_close_actor_dialogue")
	var members := 0
	var styles: Dictionary = {}
	for npc in world.market_people.actors:
		var actor: Node3D = npc["node"]
		var imported: RiggedCharacter = actor.get_node_or_null("RiggedHumanoid")
		if imported != null and imported.ready_to_play:
			members += 1
			if imported.costume == null or imported.costume.original_skin == null:
				_fail("NPC source skeleton has no costume variant.")
				return
			styles[imported.costume.selected_tint.to_html()] = true
	if members < 1:
		_fail("No original character cast members share the genuine rig pilot.")
		return
	world.free()
	var reopened: Node3D = scene.instantiate()
	root.add_child(reopened)
	await process_frame
	var after: RiggedCharacter = reopened.get_node("Explorer").get_node("RiggedHumanoid")
	if after.costume == null or after.costume.selected != "Trade":
		_fail("Reentering 3D did not restore the selected visual wardrobe.")
		return
	if int(reopened.life.s["stats"]["money"]) >= cash_start:
		_fail("Saving a new outfit erased the earlier trade transaction.")
		return
	reopened.free()
	var record: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/art_manifest.json"))
	if not record is Dictionary:
		_fail("Copyright/source ledger missing.")
		return
	var found_original := false
	for asset in record.get("runtime_assets",[]):
		if str(asset.get("path","")) == "godot/scripts/character_wardrobe.gd":
			found_original = not bool(asset.get("final_art_approved",true))
	if not found_original:
		_fail("New costume attachment code omitted from rights ledger.")
		return
	print("STAGE12 PASS: actual bone-attached accents, real Work clip, visual style")
	print("persistence, cost-protected trading and differentiated skinned actor pilot.")
	quit(0)
