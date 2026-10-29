extends SceneTree
## Stage43F first ACCEPTABLE actual Black adults in the original game's
## two pre-existing source actors, not a preview duplicate or fake person.
const CASES := [
	{"hub":"market","scene":"free_roam","space":"outdoor","id":"supervisor"},
	{"hub":"civic","scene":"civic_roam","space":"assembly","id":"municipal_supervisor"}
]

func _initialize() -> void:
	call_deferred("_verify")

func _fail(why: String) -> void:
	push_error("STAGE43F LIVE BLACK WORKERS FAIL: "+why)
	quit(1)

func _verify() -> void:
	for item in CASES:
		var hub: String = str(item["hub"])
		var state := LifeState.new()
		state.new_game("Stage43F source truth and varied Black citizens","working")
		state.travel(hub)
		var scene: PackedScene = load("res://godot/scenes/"+str(item["scene"])+".tscn")
		if scene == null:
			_fail("Real walkable district missing "+hub)
			return
		var world: Variant = scene.instantiate()
		root.add_child(world)
		var space: String = str(item["space"])
		if space != "outdoor" and not world.enter_room(space):
			_fail("Civic worker unreachable in existing public space")
			return
		var before: String = JSON.stringify(world.life.s)
		var original_population: int = world.market_people.actors.size()
		var person: Dictionary = {}
		for actor in world.market_people.visible_contacts(space):
			if str(actor.get("id","")) == str(item["id"]):
				person = actor
				break
		if person.is_empty():
			_fail("Canonical citizen was replaced or retired "+str(item["id"]))
			return
		var center: Node3D = person["node"]
		var source: SourceBlackAdultRig = center.get_node_or_null("BlackAdultRig") as SourceBlackAdultRig
		var original: CharacterArt = center.get_node_or_null("ArtRig") as CharacterArt
		if source == null or original == null or original.visible or \
				not source.ready_to_play or not source.visible:
			_fail("New real Black adult model not active; old source fallback still showing "+hub)
			return
		var report: Dictionary = source.diagnostics()
		if report["id"] != str(item["id"]) or \
				int(report["bone_count"]) < 60 or \
				int(report["source_original_texture_surfaces"]) < 2 or \
				float(report["height_m"]) < 1.40 or \
				float(report["height_m"]) > 2.15 or \
				not bool(report["grounded_at_original_anchor"]) or \
				not bool(report["rotation_corrected_for_godot"]) or \
				bool(report["new_citizen"]) or bool(report["new_collision"]):
			_fail("Invalid human proportions or character integrity "+str(report))
			return
		if source.model == null or source.animation == null:
			_fail("Missing true source GLB and AnimationPlayer")
			return
		if center.get_node_or_null("CitizenNameplate") == null:
			_fail("Original near-person nameplate was removed")
			return
		source.locomotion(true)
		if source.active_clip != source.walk_clip or not source.animation.is_playing():
			_fail("Source human cannot WALK on real original NPC route")
			return
		source.locomotion(true,true)
		if source.active_clip != source.run_clip:
			_fail("Real source human cannot RUN")
			return
		source.locomotion(false)
		if source.active_clip != source.idle_clip:
			_fail("True human does not stand naturally without movement")
			return
		if world.market_people.actors.size() != original_population:
			_fail("Added or removed autonomous citizens instead of changing graphics")
			return
		if JSON.stringify(world.life.s) != before:
			_fail("Black adult visual upgrade mutated wages, time, debt or citizen decisions")
			return
		print("STAGE43F REAL BLACK STAFF "+hub+": "+str(report))
		world.free()
	print("STAGE43F NATIVE PASS: source-skinned, animated and textured Black")
	print("Market + Civic adults; real people/no duplicates, preserve finite life,")
	print("actual actor positions/paths, nameplates and original fallback.")
	quit(0)
