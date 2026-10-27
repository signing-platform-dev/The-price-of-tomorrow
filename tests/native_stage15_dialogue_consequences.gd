extends SceneTree
## Stage 15: actually execute dialogues with distinct real NPCs in the native
## 3D world. Verify authenticated canonical history and meaningful deltas;
## rejected/duplicate actions must not manufacture extra relationships.
func _initialize() -> void:
	call_deferred("_check")

func _fail(reason: String) -> void:
	push_error("STAGE15 FAIL: "+reason)
	quit(1)

func _approach(world: Node3D, npc_id: String) -> bool:
	for actor in world.market_people.actors:
		if str(actor.get("npc_id","")) != npc_id:
			continue
		var character: Node3D = actor["node"]
		world.explorer.position = character.position+Vector3(0,0.07,0)
		world.call("_update_proximity")
		if str(world.closest.get("npc_id","")) != npc_id:
			return false
		world.call("_activate_closest")
		return world.dialogue.visible
	return false

func _check() -> void:
	var seed := LifeState.new()
	seed.new_game("Stage15 Conversation QA","working")
	seed.travel("market")
	var scene: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if scene == null:
		_fail("Missing actual Godot 3D market.")
		return
	var world: Node3D = scene.instantiate()
	root.add_child(world)
	for i in range(4):
		await physics_frame
	var core: NpcConversations = world.conversations
	if core == null or world.dialogue == null:
		_fail("NPC narrative system is absent from the real 3D scene.")
		return
	if int(core.diagnostics().get("authored_voices",0)) != 9:
		_fail("All nine independent fictional cast voices must have authored contexts.")
		return
	for person in world.life.world.get("cast",[]):
		var id: String = str(person.get("id",""))
		if not core.voices.has(id) or 				str(core.context(id).get("opening","")).length() < 30 or 				str(core.context(id).get("conflict","")).length() < 30:
			_fail("Cast member lacks a distinct authored opening and moral tension: "+id)
			return
	var nia: Dictionary = core.context("nia")
	var tarek: Dictionary = core.context("tarek")
	if str(nia["opening"]) == str(tarek["opening"]) or 			not str(nia["opening"]).contains("contract") or 			not str(tarek["opening"]).contains("payment"):
		_fail("Contractor and lender have indistinguishable voices.")
		return
	var original_cash: int = int(world.life.s["stats"]["money"])
	var original_focus: int = int(world.life.s["focus"])
	var original_network: int = int(world.life.s["stats"]["network"])
	if original_network >= 2:
		_fail("Working household should initially require access before favor requests.")
		return
	if not _approach(world,"nia"):
		_fail("Cannot approach actual contractor NPC in 3D market.")
		return
	var first_line: String = core.context("nia")["opening"]
	if world.dialogue_body.get_child_count() < 8:
		_fail("NPC conversation lacks initial authored context and choices.")
		return
	var preview: String = core.forecast("nia","request")
	if not preview.contains("Requires at least 2"):
		_fail("Player isn't warned about genuine request prerequisites.")
		return
	var before_reject := core.memory_before("nia")
	world.call("_choose_actor_action","request")
	if int(world.life.s["focus"]) != original_focus or 			int(world.life.s["stats"]["network"]) != original_network or 			int(core.diagnostics().get("saved_conversations",0)) != 0:
		_fail("Unavailable request incorrectly consumed time, changed network or created memory.")
		return
	if not str(world.conversation_feedback).contains("No conversation was committed"):
		_fail("Rejected conversation has no truthful UI feedback.")
		return
	var before_listen := core.memory_before("nia")
	world.call("_choose_actor_action","listen")
	var nia_entries: Array[Dictionary] = core.recent_for("nia")
	if nia_entries.size() != 1:
		_fail("A real conversation did not create exactly one bounded chronicle record.")
		return
	var real: Dictionary = nia_entries[0]
	if real.get("response","") != world.life.s["npcs"]["nia"]["memories"][0]["text"] or 			int(real.get("relationship_delta",999)) != int(world.life.s["relations"]["nia"])-int(before_listen["relationship"]) or 			int(real.get("focus_delta",0)) != -1:
		_fail("Recorded relationship/time are not the canonical outcome.")
		return
	if not str(world.conversation_feedback).contains("Nia Kebre"):
		_fail("World conversation panel did not show the actual character's result.")
		return
	var stable_relation: int = int(world.life.s["relations"]["nia"])
	var stable_focus: int = int(world.life.s["focus"])
	world.call("_choose_actor_action","listen")
	if int(world.life.s["relations"]["nia"]) != stable_relation or 			int(world.life.s["focus"]) != stable_focus or 			int(core.diagnostics().get("saved_conversations",0)) != 1:
		_fail("Repeating a weekly contact manufactured another social change.")
		return
	world.call("_close_actor_dialogue")
	if not _approach(world,"tarek"):
		_fail("Cannot approach the lender NPC in the actual market.")
		return
	var before_challenge: Dictionary = core.memory_before("tarek")
	world.call("_choose_actor_action","challenge")
	var lender: Array[Dictionary] = core.recent_for("tarek")
	if lender.size() != 1 or int(lender[0].get("focus_delta",0)) != -1 or 			int(lender[0].get("relationship_delta",0)) != -2:
		_fail("Unsupported confrontation must cost time and have its actual canonical consequence.")
		return
	if str(lender[0].get("response","")) != "The confrontation creates distance.":
		_fail("Source-of-truth confrontation outcome was overwritten by authored flavor.")
		return
	if int(world.life.s["stats"]["money"]) != original_cash:
		_fail("NPC dialogue invented money or a quest-like reward.")
		return
	if int(core.diagnostics()["saved_conversations"]) != 2 or 			not str(core.context("tarek")["last_exchange"]).contains("confrontation"):
		_fail("Two independent NPC memories were not preserved for later interactions.")
		return
	var persisted := LifeState.new()
	var another := NpcConversations.new(persisted)
	if int(another.diagnostics()["saved_conversations"]) != 2 or 			another.recent_for("nia").size() != 1 or another.recent_for("tarek").size() != 1:
		_fail("Actual conversations were lost across game save/load.")
		return
	world.call("_close_actor_dialogue")
	world.call("_advance_week")
	if int(world.life.s["week"]) != int(seed.s["week"])+1 or 			int(core.diagnostics()["saved_conversations"]) != 2:
		_fail("Advancing independent NPC society erased canonical relationship memories.")
		return
	world.free()
	print("STAGE15 PASS: 9 voices; authenticated 3D Nia/Tarek exchanges, actual")
	print("negative/variable relationship deltas, weekly refusal and saved chronicle.")
	quit(0)
