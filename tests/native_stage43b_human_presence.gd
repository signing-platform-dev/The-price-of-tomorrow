extends SceneTree
## Stage43B real NPC, source-native adult face/tailoring, and legible local
## world labels. No new citizens or extra opportunities are fabricated.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(reason: String) -> void:
	push_error("STAGE43B REAL HUMAN PRESENCE FAIL: "+reason)
	quit(1)

func _find_actor(world: Variant, id: String, space: String) -> Dictionary:
	for c in world.market_people.visible_contacts(space):
		if str(c.get("id","")) == id:
			return c
	return {}

func _verify() -> void:
	var state := LifeState.new()
	state.new_game("True Human Street Presentation","working")
	state.travel("market")
	for district in ["market","civic"]:
		if district == "civic":
			state.travel("civic")
		var scene_name: String = "free_roam" if district == "market" else "civic_roam"
		var packed: PackedScene = load("res://godot/scenes/"+scene_name+".tscn")
		if packed == null:
			_fail("Missing real scene "+district)
			return
		var world: Variant = packed.instantiate()
		root.add_child(world)
		var space: String = "outdoor" if district == "market" else "registry"
		if district == "civic" and not world.enter_room("registry"):
			_fail("Real registry no longer enterable")
			return
		var id: String = "vendor" if district == "market" else "petition_clerk"
		var contact: Dictionary = _find_actor(world,id,space)
		if contact.is_empty() or not (contact.get("node") is Node3D):
			_fail("Real economically available citizen missing "+id)
			return
		var person: Node3D = contact["node"]
		var art: CharacterArt = person.get_node_or_null("ArtRig") as CharacterArt
		if art == null or not art.visible or not art.rig_ready():
			_fail("Existing adult's real animated hierarchy missing "+id)
			return
		var details: Dictionary = art.stage43_human_detail_diagnostics()
		if int(details["facial_details"]) != 8 or \
				int(details["tailored_details"]) != 9 or \
				not bool(details["real_existing_head"]) or \
				bool(details["professional_scan"]):
			_fail("New adult detail changed old rig or invented photorealistic art")
			return
		for feature in ["Face","EyeLeft","EyeRight","BrowLeft","BrowRight",
			"UpperEyelidLeft","UpperEyelidRight","LowerLip","Mouth",
			"NoseBridge","ChinTransition","TempleContourLeft",
			"TempleContourRight","CheekboneLeft","CheekboneRight"]:
			if art.head.get_node_or_null(feature) == null:
				_fail("Live head loses facial expression node: "+feature)
				return
		for garment in ["JacketLapelsLeft","JacketLapelsRight",
			"JacketFastener","ShoulderFoldLeft","ShoulderFoldRight"]:
			if art.chest.get_node_or_null(garment) == null:
				_fail("Animated torso lost authored real clothing: "+garment)
				return
		var nameplate: Label3D = person.get_node_or_null("CitizenNameplate") as Label3D
		if nameplate == null or nameplate.no_depth_test or \
				nameplate.font_size > 34 or nameplate.pixel_size > 0.005:
			_fail("Citizen's label still ghosting through walls / over-scale")
			return
		world.explorer.position = person.position + Vector3(0.7,0.0,0.6)
		world._sync_camera()
		world._update_proximity()
		if not nameplate.visible or nameplate.modulate.a < 0.92:
			_fail("Near physical citizen is no longer discoverable: "+id)
			return
		world.market_people.update_nameplates(person.global_position+
			Vector3(0,0,20),space)
		if nameplate.visible:
			_fail("Distant floating nameplate still cluttering "+district)
			return
		world._update_proximity()
		if not nameplate.visible:
			_fail("Approach nameplate did not restore to real citizen")
			return
		world._toggle_camera_mode()
		# Switching projection deliberately saves user camera preference.
		# Snapshot AFTER that allowed UI change, before the cosmetic dialog.
		var before: String = JSON.stringify(world.life.s)
		world._open_actor_dialogue(contact)
		if not world.dialogue.visible or nameplate.visible:
			_fail("Character close-up still obstructed by hover text")
			return
		world._close_actor_dialogue()
		if world.dialogue.visible or not nameplate.visible:
			_fail("Ending conversation did not restore local human wayfinding")
			return
		if JSON.stringify(world.life.s) != before:
			_fail("Visual human-detail pass changed the saved finite life "+district)
			return
		world.free()
	print("STAGE43B REAL HUMAN PRESENCE PASS: Market vendor and Civic clerk")
	print("existing animated eye/brow/lip nodes preserved, 8 subtle facial and")
	print("9 cloth/sole details, depth-respecting near-only names, same-frame")
	print("close-up cleanup, original interaction and no economic mutations.")
	quit(0)
