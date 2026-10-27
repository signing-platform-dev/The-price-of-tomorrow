extends RefCounted
class_name NpcConversations
## Stage 15: polyphonic, authored *presentation* of the actual source-of-truth
## NPC economy and social history. No outcome/reputation rolls in this class.
const SOURCE := "res://data/npc_dialogue.json"
const MAX_LEDGER := 60
var game: LifeState
var voices: Dictionary = {}
var editorial_status := ""

func _init(state: LifeState) -> void:
	game = state
	if not FileAccess.file_exists(SOURCE):
		return
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(SOURCE))
	if not data is Dictionary or int(data.get("schema",0)) != 1:
		return
	voices = data.get("voices",{})
	editorial_status = str(data.get("status",""))

func _person(id: String) -> Dictionary:
	return game.s.get("npcs",{}).get(id,{})

func name_for(id: String) -> String:
	for person in game.world.get("cast",[]):
		if str(person.get("id","")) == id:
			return str(person.get("name",""))
	return id

func memory_before(id: String) -> Dictionary:
	var npc: Dictionary = _person(id)
	return {"week":int(game.s.get("week",0)),
		"focus":int(game.s.get("focus",0)),
		"relationship":int(game.s.get("relations",{}).get(id,0)),
		"network":int(game.s.get("stats",{}).get("network",0)),
		"corridor_integrity":int(game.s.get("world_state",{}).get("corridor_integrity",0)),
		"memory_count":(npc.get("memories",[]) as Array).size(),
		"contact_week":int(npc.get("contact_week",0)),
		"district":str(npc.get("district",""))}

func _voice(id: String, key: String) -> String:
	return str(voices.get(id,{}).get(key,""))

func context(id: String) -> Dictionary:
	var npc: Dictionary = _person(id)
	if npc.is_empty() or not voices.has(id):
		return {"available":false,"opening":"There is no reliable account of this person."}
	var week: int = int(game.s.get("week",0))
	var relation: int = int(game.s.get("relations",{}).get(id,0))
	var mood := "cautious"
	if relation >= 5:
		mood = "familiar, though not obliged"
	elif relation <= -3:
		mood = "strained"
	var signals: Array = game.s.get("city",{}).get("market_society",{}).get("signals",[])
	var society: Dictionary = game.s.get("city",{}).get("market_society",{})
	var place: String = str(npc.get("district",""))
	var public_context: String = "Their work goes on, whether or not you visit."
	if ["nia","tarek"].has(id) and str(society.get("credit_terms","ordinary")) == "tight":
		public_context = "Local credit terms are tight. Small traders feel the difference."
	elif id == "bako" and not signals.is_empty() and str(signals[0].get("text","")).contains("route"):
		public_context = "Residents and drivers have been pressing for a safer road."
	elif id in ["daniel","elias","ama"]:
		var documented: bool = bool(game.s.get("flags",{}).get("verified_first",false)) or bool(game.s.get("flags",{}).get("backed_audit",false))
		public_context = "You possess evidence relevant to this dispute." if documented else "Claims about the corridor still lack documented support."
	var history: Array = npc.get("memories",[])
	var past := "No personal exchange has been recorded yet."
	if not history.is_empty():
		var last: Dictionary = history[0]
		past = "Last met W%d: %s" % [int(last.get("week",0)),str(last.get("text",""))]
	var available: bool = place == str(game.s.get("district","")) and 			int(npc.get("contact_week",0)) != week and int(game.s.get("focus",0)) >= 1
	return {"available":available,
		"name":name_for(id),"opening":_voice(id,"opening"),
		"conflict":_voice(id,"policy"),"context":public_context,
		"relationship":relation,"relationship_word":mood,
		"last_exchange":past,"district":place,
		"quote_listen":_voice(id,"listen"),
		"quote_request":_voice(id,"request"),
		"quote_challenge":_voice(id,"challenge"),
		"requires_network_for_favor":int(game.s.get("stats",{}).get("network",0)) < 2,
		"already_spoken":int(npc.get("contact_week",0)) == week}

func forecast(id: String, approach: String) -> String:
	var data: Dictionary = context(id)
	if not bool(data.get("available",false)):
		if bool(data.get("already_spoken",false)):
			return "You have already spoken this week."
		return "Unavailable in this place or out of time."
	if approach == "request" and bool(data.get("requires_network_for_favor",false)):
		return "Requires at least 2 network contacts."
	var hint := ""
	match approach:
		"listen":
			hint = "Costs 1 time; may improve trust, but the person can remain guarded."
		"request":
			hint = "Costs 1 time; may gain an introduction, always strains the relation."
		"challenge":
			hint = "Costs 1 time; persuasive only with documented evidence; relationship at risk."
		_:
			return "Not a valid conversation choice."
	return hint

func _journal() -> Array:
	var record: Variant = game.s.get("dialogue_ledger",[])
	return record if record is Array else []

func recent_for(id: String, count: int = 2) -> Array[Dictionary]:
	var output: Array[Dictionary] = []
	for entry in _journal():
		if str(entry.get("npc_id","")) == id:
			output.append(entry)
			if output.size() >= count:
				break
	return output

func record_result(id: String, approach: String, before: Dictionary,
		source_response: String) -> Dictionary:
	if not ["listen","request","challenge"].has(approach) or not game.s.get("npcs",{}).has(id):
		return {}
	var after: Dictionary = memory_before(id)
	var history: Array = game.s["npcs"][id].get("memories",[])
	var actual_commit: bool = int(after["week"]) == int(before.get("week",-1)) and 			int(after["contact_week"]) == int(after["week"]) and 			(int(after["focus"]) < int(before.get("focus",0))) and 			not history.is_empty() and 			int(history[0].get("week",-1)) == int(after["week"]) and 			str(history[0].get("approach","")) == approach and 			str(history[0].get("text","")) == source_response
	if not actual_commit:
		return {}
	var delta_relation: int = int(after["relationship"])-int(before.get("relationship",0))
	var delta_network: int = int(after["network"])-int(before.get("network",0))
	var delta_time: int = int(after["focus"])-int(before.get("focus",0))
	var verdict := "The conversation changed no recorded relationship score."
	if delta_relation > 0:
		verdict = "The relationship grew by %d." % delta_relation
	elif delta_relation < 0:
		verdict = "The relationship deteriorated by %d." % absi(delta_relation)
	if delta_network > 0:
		verdict += " Your network increased by %d." % delta_network
	elif delta_network < 0:
		verdict += " Your network decreased by %d." % absi(delta_network)
	# Never attribute a world effect we have not read directly in LifeState.
	var result: Dictionary = {"week":int(after["week"]),"npc_id":id,
		"name":name_for(id),"approach":approach,"response":source_response,
		"relationship_before":int(before.get("relationship",0)),
		"relationship_after":int(after["relationship"]),
		"relationship_delta":delta_relation,"network_delta":delta_network,
		"focus_delta":delta_time,"world_verdict":verdict}
	var entries: Array = _journal()
	entries.push_front(result)
	if entries.size() > MAX_LEDGER:
		entries.resize(MAX_LEDGER)
	game.s["dialogue_ledger"] = entries
	game.save_game()
	return result

func formatted_result(entry: Dictionary) -> String:
	if entry.is_empty():
		return "No conversation was committed. Your time and relationship are unchanged."
	return "%s: %s\nTime %+d | Relationship %+d | Contacts %+d\n%s" % [
		str(entry.get("name","Person")),str(entry.get("response","")),
		int(entry.get("focus_delta",0)),int(entry.get("relationship_delta",0)),
		int(entry.get("network_delta",0)),str(entry.get("world_verdict",""))]

func diagnostics() -> Dictionary:
	return {"authored_voices":voices.size(),
		"saved_conversations":_journal().size(),
		"journal_cap":MAX_LEDGER,
		"depends_on_canonical_npc_memories":true,
		"edit_status":editorial_status}
