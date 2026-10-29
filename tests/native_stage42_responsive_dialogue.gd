extends SceneTree
## Stage42: actual 3D Market conversation and canonical LifeState preserved
## across wide, intermediate, narrow and reduced-height viewport layouts.
## Calls the same live production layout routine with explicit viewport sizes;
## no screenshot or physical GPU/hardware success is inferred by this test.

func _initialize() -> void:
	call_deferred("_verify")

func _fail(message: String) -> void:
	push_error("STAGE42 RESPONSIVE DIALOGUE FAIL: "+message)
	quit(1)

func _equal(a: float,b: float) -> bool:
	return is_equal_approx(a,b)

func _verify() -> void:
	var start := LifeState.new()
	start.new_game("Stage 42 Narrow Screen","working")
	start.travel("market")
	var scene: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if scene == null:
		_fail("Real native market scene absent")
		return
	var world: Variant = scene.instantiate()
	root.add_child(world)
	var vendor: Dictionary = {}
	for candidate in world.market_people.visible_contacts("outdoor"):
		if str(candidate.get("id","")) == "vendor":
			vendor = candidate
			break
	if vendor.is_empty() or not (vendor.get("node") is Node3D):
		_fail("Must frame a genuinely present vendor, not a portrait")
		return
	var person: Node3D = vendor["node"]
	world.explorer.position = person.position + Vector3(0.75,0.0,0.65)
	world._sync_camera()
	world._toggle_camera_mode()
	var before: String = JSON.stringify(world.life.s)
	world._open_actor_dialogue(vendor)
	if not world.dialogue_framing_active or not world.conversation_camera.active:
		_fail("Camera did not focus a real person")
		return
	world._layout_dialogue_for_viewport(Vector2(1280,800))
	if not _equal(world.dialogue.anchor_left,0.52) or \
			not _equal(world.dialogue.anchor_right,0.98) or \
			not _equal(world.dialogue.anchor_top,0.15):
		_fail("Existing true wide 3D character-and-dialogue composition changed")
		return
	world._layout_dialogue_for_viewport(Vector2(1060,760))
	if not _equal(world.dialogue.anchor_left,0.46) or \
			not _equal(world.dialogue.anchor_right,0.98) or \
			not _equal(world.dialogue.anchor_bottom,0.91):
		_fail("Intermediate desktop must retain actors beside a readable panel")
		return
	for sample in [Vector2(940,630),Vector2(800,520)]:
		world._layout_dialogue_for_viewport(sample)
		if not _equal(world.dialogue.anchor_left,0.06) or \
				not _equal(world.dialogue.anchor_right,0.94) or \
				not _equal(world.dialogue.anchor_top,0.0) or \
				not _equal(world.dialogue.anchor_bottom,1.0) or \
				world.dialogue.offset_top < 104.0 or \
				world.dialogue.offset_bottom > -19.0 or \
				world.dialogue_body.custom_minimum_size.x > 0.01:
			_fail("Narrow viewport clipped legal/economic choices or covered status")
			return
	if not world.conversation_camera.active or \
			world.conversation_camera.subject != person or \
			JSON.stringify(world.life.s) != before:
		_fail("Resizing UI changed NPC identity or canonical money/time/life")
		return
	# Simulated screens are test-only. The live frame must revert to the
	# real viewport when requested, without changing an actual choice.
	world._apply_dialogue_layout()
	if not _equal(world.dialogue.anchor_left,0.52):
		_fail("Real configured 1280x800 viewport not restored")
		return
	world._close_actor_dialogue()
	if world.dialogue_framing_active or not _equal(world.dialogue.anchor_left,0.22) or \
			not _equal(world.dialogue.anchor_right,0.78) or \
			world.dialogue_body.custom_minimum_size.x < 469.0:
		_fail("Original wide non-actor story layout not restored after exit")
		return
	# All source-backed non-actor modals use the SAME responsive layout;
	# a generic archive/newsroom must not require a fabricated actor.
	world.dialogue.visible = true
	world._layout_dialogue_for_viewport(Vector2(820,600))
	if world.dialogue_framing_active or \
			not _equal(world.dialogue.anchor_left,0.06) or \
			world.dialogue_body.custom_minimum_size.x != 0.0:
		_fail("Narrow narrative/archive panel failed without an NPC")
		return
	world._close_actor_dialogue()
	if not _equal(world.dialogue.anchor_left,0.22) or \
			JSON.stringify(world.life.s) != before:
		_fail("Narrow story panel did not restore old layout and finite life")
		return
	world.free()
	print("STAGE42 RESPONSIVE DIALOGUE PASS: real 3D nearby person, 1280/1060/")
	print("940/800/820 viewport-width paths, source actions intact, restoration,")
	print("no invented NPC, travel, resource, seed, week or narrative mutations.")
	quit(0)
