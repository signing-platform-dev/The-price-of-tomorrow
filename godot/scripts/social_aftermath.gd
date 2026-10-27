extends RefCounted
class_name SocialAftermath
## Stage 16: witnessed consequences between social encounters.
## A read-only observation layer. NEVER invents an NPC's motivation,
## draws a random outcome, alters relations, money, focus or route.
const MAX_EVENTS := 48

var life: LifeState
var character_names: Dictionary = {}

func _init(state: LifeState) -> void:
	life = state
	for person in life.world.get("cast",[]):
		character_names[str(person.get("id",""))] = str(person.get("name",""))

func _saved() -> Dictionary:
	var value: Variant = life.s.get("social_aftermath",{})
	return value if value is Dictionary else {}

func snapshot() -> Dictionary:
	var citizens := {}
	for id in life.s.get("npcs",{}).keys():
		var npc: Dictionary = life.s["npcs"][id]
		citizens[str(id)] = {
			"district":str(npc.get("district","")),
			"last_move":int(npc.get("last_move",0)),
			"last_contact":int(npc.get("contact_week",0)),
			"memory_count":(npc.get("memories",[]) as Array).size()}
	var city: Dictionary = life.s.get("city",{}).get("market_society",{})
	return {"week":int(life.s.get("week",0)),
		"citizens":citizens,
		"credit_terms":str(city.get("credit_terms","ordinary"))}

func initialize() -> void:
	var state := _saved()
	if not state.has("baseline"):
		life.s["social_aftermath"] = {"baseline":snapshot(),"events":[],
			"observed_week":int(life.s.get("week",0))}
		# Existing saves are compatible; no reconstructed or imagined past.
		life.save_game()
	elif int(state.get("observed_week",0)) < int(life.s.get("week",0)):
		# Existing previous-week snapshot was saved before a dashboard week.
		observe_week(state.get("baseline",{}))

func _met_before(id: String, previous: Dictionary) -> bool:
	var old_npc: Dictionary = previous.get("citizens",{}).get(id,{})
	var npc: Dictionary = life.s.get("npcs",{}).get(id,{})
	return int(old_npc.get("memory_count",0)) > 0 or 			(npc.get("memories",[]) as Array).size() > 0

func _event(kind: String, year_week: int, character_ids: Array,
		canonical_source: String, fact: String) -> Dictionary:
	var ids: Array[String] = []
	for candidate in character_ids:
		var id: String = str(candidate)
		if not ids.has(id):
			ids.append(id)
	ids.sort()
	return {"key":"%d:%s:%s" % [year_week,kind,"_".join(PackedStringArray(ids))],
		"week":year_week,"kind":kind,"npc_ids":ids,
		"source":canonical_source,"fact":fact,
		"caused_by_player":false}

func _insert(state: Dictionary, event: Dictionary) -> bool:
	var records: Array = state.get("events",[])
	for old in records:
		if str(old.get("key","")) == str(event.get("key","")):
			return false
	records.push_front(event)
	if records.size() > MAX_EVENTS:
		records.resize(MAX_EVENTS)
	state["events"] = records
	return true

func observe_week(previous: Dictionary) -> int:
	var old_week: int = int(previous.get("week",0))
	var week: int = int(life.s.get("week",0))
	if week <= old_week:
		return 0
	var state: Dictionary = _saved()
	if state.is_empty():
		initialize()
		state = _saved()
	var additions := 0
	for id in life.s.get("npcs",{}).keys():
		var name_id: String = str(id)
		if not _met_before(name_id,previous):
			continue
		var old: Dictionary = previous.get("citizens",{}).get(name_id,{})
		var now: Dictionary = life.s["npcs"][id]
		if old.is_empty():
			continue
		var past_place: String = str(old.get("district",""))
		var current_place: String = str(now.get("district",""))
		if past_place != current_place:
			var movement := _event("new_district",week,[name_id],
				"npcs.%s.district" % name_id,
				"%s is now in %s (previously %s). The route is independent of your conversation." %
				[character_names.get(name_id,name_id),current_place,past_place])
			if _insert(state,movement):
				additions += 1
		var last_move: int = int(now.get("last_move",0))
		if last_move > int(old.get("last_move",0)) and last_move == week:
			var action := _event("public_move",week,[name_id],
				"npcs.%s.last_move" % name_id,
				"%s made a recorded public move this week. Its precise motive is not established." %
				character_names.get(name_id,name_id))
			if _insert(state,action):
				additions += 1
	var society: Dictionary = life.s.get("city",{}).get("market_society",{})
	for report in society.get("signals",[]):
		if int(report.get("week",0)) != week:
			continue
		var note: String = str(report.get("text",""))
		var implicated := []
		# Match explicit canonical actor names in the generated signal.
		# Do not infer someone took part merely from their current district.
		for name_id in ["nia","tarek","mira","bako"]:
			var full: String = str(character_names.get(name_id,""))
			var first: String = full.split(" ")[0]
			if note.contains(first) and _met_before(name_id,previous):
				implicated.append(name_id)
		if implicated.is_empty():
			continue
		var event := _event("market_commitment",week,implicated,
			"city.market_society.signals",note)
		if _insert(state,event):
			additions += 1
	state["baseline"] = snapshot()
	state["observed_week"] = week
	life.s["social_aftermath"] = state
	life.save_game()
	return additions

func recent(count: int = 5) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for event in _saved().get("events",[]):
		out.append(event)
		if out.size() >= count:
			break
	return out

func for_person(id: String, count: int = 2) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for event in _saved().get("events",[]):
		if (event.get("npc_ids",[]) as Array).has(id):
			out.append(event)
			if out.size() >= count:
				break
	return out

func readable_lines(count: int = 4) -> String:
	var latest := recent(count)
	if latest.is_empty():
		return "No witnessed follow-up yet. Speak with people, then live through another week."
	var lines: Array[String] = []
	for event in latest:
		lines.append("W%d • %s" % [int(event.get("week",0)),str(event.get("fact",""))])
	return "\n\n".join(PackedStringArray(lines))

func facts_for(id: String) -> String:
	var events := for_person(id,1)
	if events.is_empty():
		return ""
	var event: Dictionary = events[0]
	return "Observed after a previous meeting (week %d): %s" % [
		int(event.get("week",0)),str(event.get("fact",""))]

func diagnostics() -> Dictionary:
	return {"observed_week":int(_saved().get("observed_week",0)),
		"events":(_saved().get("events",[]) as Array).size(),
		"cap":MAX_EVENTS,"canonical_sources_only":true,
		"updates_only_on_observed_state_change":true}
