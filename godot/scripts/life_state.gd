extends RefCounted
class_name LifeState

# Native Godot Stage 5D city journeys and encounters, social obligations and street labor, finite-life and society simulation. Shared JSON rules with browser.
# Exact random streams differ where the interfaces trigger different actions;
# seed persistence, economy, careers and story consequences are implemented in both.
const SAVE_PATH := "user://life_foundation.json"
var world: Dictionary = {}
var events: Dictionary = {}
var actions: Dictionary = {}
var config: Dictionary = {}
var harbor: Dictionary = {}
var lifetime: Dictionary = {}
var character_arcs: Dictionary = {}
var power_rules: Dictionary = {}
var city_rules: Dictionary = {}
var s: Dictionary = {}

func _init() -> void:
	world = _read("res://data/world.json")
	events = _read("res://data/events.json")
	# Authored lifetime continuation is separate from the original 81 events.
	# One canonical event list preserves normal open/leave/choice/save behavior.
	var continuation: Dictionary = _read("res://data/lifetime_continuation.json")
	for story in continuation.get("events",[]):
		events["events"].append(story)
	actions = _read("res://data/actions.json")
	config = _read("res://data/simulation.json")
	harbor = _read("res://data/harbor.json")
	lifetime = _read("res://data/lifetime.json")
	character_arcs = _read("res://data/character_arcs.json")
	power_rules = _read("res://data/power.json")
	city_rules = _read("res://data/city.json")
	if not load_game():
		new_game("Amani", "working")

func _read(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Could not open data file: " + path)
		return {}
	var result: Variant = JSON.parse_string(file.get_as_text())
	if typeof(result) != TYPE_DICTIONARY:
		push_error("Expected dictionary in: " + path)
		return {}
	return result

func _agendas() -> Dictionary:
	return config.get("npc_agendas", {})

func new_game(player_name: String, background_id: String) -> void:
	var origin: Dictionary = world.get("backgrounds", [{}])[0]
	for item in world.get("backgrounds", []):
		if item.get("id", "") == background_id:
			origin = item
			break
	var relations: Dictionary = {}
	var npcs: Dictionary = {}
	for character in world.get("cast", []):
		var id: String = str(character.get("id", ""))
		var agenda: Dictionary = _agendas().get(id, {})
		relations[id] = character.get("starting_relationship", 0)
		npcs[id] = {"district": agenda.get("home", "home"), "last_move": 0, "contact_week": 0,
			"memories": [], "ambition": agenda.get("ambition", 50), "caution": agenda.get("caution", 50), "public_role":character.get("role","Resident")}
	s = {
		"schema_version": 8, "seed": 239012,
		"player": {"name": player_name.strip_edges().substr(0, 32), "background_id": origin.get("id", "working"), "age": 22},
		"week": 1, "district": "home", "focus": 5, "max_focus": 5,
		"stats": {"money": origin.get("money", 750), "education": origin.get("education", 0),
			"network": origin.get("network", 1), "trust": origin.get("trust", 1),
			"family": origin.get("family", 2), "influence": 0, "energy": 8, "health": 85, "stress": 8,
			"debt": 0, "career_experience": 0, "enterprise_experience": 0, "press_experience": 0, "civic_experience": 0},
		"flags": {}, "relations": relations, "npcs": npcs,
		"economy": {"price_index": 1.0, "annual_inflation": 0.10, "phase": "steady", "corridor_integrity": 50,
			"public_confidence": 50, "civic_pressure": 35, "press_freedom": 65, "weekly_household_cost": 125},
		"finance": {"job_id": "", "businesses": [], "weekly_business_managed": [], "job_applications": {}, "ledger": [], "defaults":0, "last_default_week":0},
		"pending": [], "resolved_consequences": [], "seen_events": [], "active_event": "", "recent": [],
		"story": {"outcome":"", "choices":[], "chapter_announcements":[], "last_resolution":{}},
		"power": _initial_power(),
		"city": {"journeys": [], "conversations": [], "seen": [], "pending": [], "replies": [],
			"market_society":{"last_week":0,"credit_terms":"ordinary","signals":[]}},
		"street": {"inventory":{"basic":0,"quality":0},"units_sold":0,"sales_income":0,"orders":0,"cooperative_until":0,
			"press":{"raw":0,"verified":0,"publications":0,"corrections_due":0,"corrections":0},
			"civic":{"supporters":0,"petitions":0,"responses":[],"pending":[]},"stories":[],"history":[],"market_stall":StallEconomy.initial(),
			"supplier_commitment":MarketSupplierCommitment.initial(),
			"stock_cost_basis":MarketStockCost.initial(),
			"stall_workforce":StallWorkforce.initial(),
			"customer_receipts":MarketCustomerReceipts.initial()},
		"household_housing":HouseholdHousing.initial(),
		"life": {"alive": true, "bonds": {"partner":"", "dependents":0, "care_weeks":0, "education_weeks":0}, "milestones":[], "death":{}, "legacy":{}, "story_choices":[], "npc_epochs":[]},
		"log": [], "news": [], "life_phase": "Becoming",
		"counters": {"weeks_worked": 0, "weeks_learned": 0, "weeks_with_family": 0, "high_debt_weeks": 0}
	}
	save_game()

func save_game() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(s, "  "))

func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var value: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if typeof(value) != TYPE_DICTIONARY or not value.has("player") or not value.has("stats"):
		return false
	if [4, 5, 6, 7, 8].has(int(value.get("schema_version", -1))) and value.has("life") and value.has("finance") and value.has("story"):
		s = value
		_migrate_chronicle()
		_migrate_street()
		_migrate_power()
		_migrate_city()
		save_game()
		return true
	if int(value.get("schema_version", -1)) == 3 and value.has("finance") and value.has("npcs") and value.has("story"):
		s = value
		_migrate_lifetime()
		_migrate_chronicle()
		_migrate_street()
		_migrate_power()
		_migrate_city()
		save_game()
		return true
	if int(value.get("schema_version", -1)) == 2 and value.has("finance") and value.has("npcs"):
		s = value
		s["schema_version"] = 5
		_migrate_lifetime()
		_migrate_chronicle()
		s["story"] = {"outcome":"", "choices":[], "chapter_announcements":[], "last_resolution":{}}
		_migrate_street()
		_migrate_power()
		_migrate_city()
		save_game()
		return true
	if int(value.get("schema_version", -1)) != 1:
		return false
	# Migrate Stage-1 saves; preserve decisions, flags, relationships and time.
	var original: Dictionary = value
	new_game(str(original["player"].get("name", "Amani")), str(original["player"].get("background_id", "working")))
	for key in ["player", "week", "district", "focus", "max_focus", "flags", "relations", "seen_events", "active_event", "recent", "log", "counters"]:
		if original.has(key):
			s[key] = original[key]
	for key in original.get("stats", {}):
		if s["stats"].has(key):
			s["stats"][key] = original["stats"][key]
	s["player"]["age"] = 22 + int((int(s["week"]) - 1) / 52)
	s["life_phase"] = _life_phase(int(s["player"]["age"]))
	s["economy"]["price_index"] = pow(1.1, float(int(s["week"]) - 1) / 52.0)
	_queue_consequences()
	_migrate_chronicle()
	_migrate_street()
	_migrate_power()
	_migrate_city()
	_remember("Your previous life was migrated into the living-society simulation.", "system")
	save_game()
	return true

func _migrate_lifetime() -> void:
	s["schema_version"] = 5
	s["life"] = {"alive": true, "bonds": {"partner":"", "dependents":0, "care_weeks":0, "education_weeks":0}, "milestones":[], "death":{}, "legacy":{}}

func _migrate_chronicle() -> void:
	s["schema_version"] = 5
	if not s.has("life"):
		_migrate_lifetime()
	var record: Dictionary = s["life"]
	if not record.has("story_choices"):
		record["story_choices"] = []
	if not record.has("npc_epochs"):
		record["npc_epochs"] = []
	for character in world.get("cast", []):
		var id: String = character.get("id", "")
		if not s["relations"].has(id):
			s["relations"][id] = character.get("starting_relationship",0)
		if not s["npcs"].has(id):
			s["npcs"][id] = {"district": _agendas().get(id,{}).get("home","home"),"last_move":0,"contact_week":0,"memories":[],"ambition":50,"caution":50,"public_role":character.get("role","")}
		elif not s["npcs"][id].has("public_role"):
			s["npcs"][id]["public_role"] = character.get("role","")
	_process_character_arcs(false)

func _migrate_street() -> void:
	# Keep every prior financial transaction, story choice and completed-life state.
	if not s.has("street"):
		s["street"] = {"inventory":{"basic":0,"quality":0},"units_sold":0,"sales_income":0,"orders":0,"cooperative_until":0,
			"press":{"raw":0,"verified":0,"publications":0,"corrections_due":0,"corrections":0},
			"civic":{"supporters":0,"petitions":0,"responses":[],"pending":[]},"stories":[],"history":[],"market_stall":StallEconomy.initial(),
			"supplier_commitment":MarketSupplierCommitment.initial()}
	StallEconomy.migrate(s["street"])
	MarketSupplierCommitment.migrate(s["street"])
	MarketStockCost.migrate(s["street"])
	StallWorkforce.migrate(s["street"])
	MarketCustomerReceipts.migrate(s["street"])
	HouseholdHousing.migrate(s)
	s["schema_version"] = 6

func forward_order_quote(operation: String) -> Dictionary:
	return MarketSupplierCommitment.quote(self,operation)

func forward_order_action(operation: String) -> String:
	return MarketSupplierCommitment.execute(self,operation)

func workforce_quote(operation: String) -> Dictionary:
	return StallWorkforce.quote(self,operation)

func workforce_action(operation: String) -> String:
	return StallWorkforce.execute(self,operation)

func stall_quote(operation: String) -> Dictionary:
	return StallEconomy.quote(self,operation)

func stall_action(operation: String) -> String:
	return StallEconomy.execute(self,operation)

func housing_quote(operation: String) -> Dictionary:
	return HouseholdHousing.quote(self,operation)

func housing_action(operation: String) -> String:
	return HouseholdHousing.execute(self,operation)

func _initial_power() -> Dictionary:
	var links: Dictionary = {}
	for edge in power_rules.get("links", []):
		var pair: Array = [str(edge.get("a", "")), str(edge.get("b", ""))]
		pair.sort()
		links[":".join(pair)] = edge.get("strength", 0)
	return {"obligations":[], "contacts":{}, "links":links, "turns":[], "records":[], "stories":[]}

func _migrate_power() -> void:
	if not s.has("power"):
		s["power"] = _initial_power()
	var network: Dictionary = s["power"]
	var defaults: Dictionary = _initial_power()
	for key in defaults:
		if not network.has(key):
			network[key] = defaults[key]
	s["schema_version"] = 7

func _power_person(id: String) -> Dictionary:
	for person in power_rules.get("people", []):
		if str(person.get("id", "")) == id:
			return person
	return {}

func _power_due(id: String) -> Dictionary:
	for obligation in s["power"]["obligations"]:
		if obligation.get("npc", "") == id and obligation.get("status", "") == "open":
			return obligation
	return {}

func _power_link(a: String, b: String, change: int) -> void:
	var pair: Array = [a,b]
	pair.sort()
	var key: String = ":".join(pair)
	var links: Dictionary = s["power"]["links"]
	links[key] = clampi(int(links.get(key, 0)) + change, -10, 10)

func _power_record(id: String, action: String, description: String) -> void:
	s["power"]["records"].push_front({"week":s["week"],"age":s["player"]["age"],"npc":id,"op":action,"text":description})
	if s["power"]["records"].size() > 90:
		s["power"]["records"].resize(90)
	if s["npcs"].has(id):
		s["npcs"][id]["memories"].push_front({"week":s["week"],"approach":action,"text":description})
	_remember(description,"relationship")

func power_availability(id: String, action: String) -> String:
	var person: Dictionary = _power_person(id)
	if person.is_empty():return "Unknown person."
	if not is_alive():return "This life has ended."
	if str(s.get("active_event", "")) != "":return "Resolve the open story first."
	if str(s["npcs"].get(id, {}).get("district", "")) != str(s["district"]):return "Find this person in their current district."
	if int(s["focus"]) < (2 if action == "fulfill" else 1):return "Not enough time this week."
	if not ["listen","pledge","fulfill","renegotiate","ask","settle","withdraw","question"].has(action):return "Unknown proposal."
	var obligation: Dictionary = _power_due(id)
	var contacts: Dictionary = s["power"]["contacts"]
	if ["listen","pledge","ask"].has(action):
		var key: String = action + ":" + id
		var cool: int = 8 if action == "listen" else (24 if action == "pledge" else 26)
		if contacts.has(key) and int(contacts[key]) > int(s["week"]) - cool:return "They need time before another conversation."
	if action == "pledge" and not obligation.is_empty():return "Resolve the current undertaking."
	if ["fulfill","renegotiate","settle","withdraw"].has(action) and obligation.is_empty():return "No outstanding undertaking."
	if ["fulfill","renegotiate"].has(action) and obligation.get("kind","") != "pledge":return "A favor requires a different repayment."
	if action == "settle" and obligation.get("kind","") != "favor":return "This is not a reciprocal favor."
	if action == "renegotiate" and int(obligation.get("revisions",0)) >= 1:return "Already extended once."
	if ["fulfill","settle"].has(action) and int(s["stats"]["money"]) < int(obligation.get("amount",0)):return "Insufficient cash to settle."
	if action == "ask":
		if not obligation.is_empty():return "Resolve your earlier undertaking first."
		if int(s["stats"]["network"]) < 2 or int(s["relations"].get(id,0)) < 2:return "Requires network 2 and relationship 2."
	if action == "question" and int(s["street"]["press"]["verified"]) < 1 and not bool(s["flags"].get("street_verified",false)) and not bool(s["flags"].get("backed_audit",false)):
		return "Checked evidence is required."
	return ""

func power_action(id: String, action: String) -> String:
	var reason: String = power_availability(id, action)
	if reason != "":return reason
	var person: Dictionary = _power_person(id)
	var obligation: Dictionary = _power_due(id)
	var cost: int = 2 if action == "fulfill" else 1
	s["focus"] = int(s["focus"]) - cost
	var message: String = ""
	var contacts: Dictionary = s["power"]["contacts"]
	var relation: int = int(s["relations"].get(id,0))
	match action:
		"listen":
			contacts["listen:" + id] = s["week"]
			s["relations"][id] = clampi(relation+1,-20,20)
			message = "You hear their stated position. Private motives remain uncertain."
		"pledge":
			var amount := roundi(float(person.get("pledge",100)) * float(s["economy"]["price_index"]))
			s["power"]["obligations"].append({"id":"p"+str(s["power"]["obligations"].size()+1),"npc":id,"kind":"pledge","made":s["week"],"due":int(s["week"])+8,"amount":amount,"status":"open","revisions":0})
			contacts["pledge:"+id] = s["week"]
			s["flags"]["power_pledged_"+id] = true
			s["relations"][id] = clampi(relation+2,-20,20)
			message = "You promise NC %d within eight weeks. Approval arrives sooner than the bill." % amount
		"fulfill":
			var amount: int = int(obligation["amount"])
			s["stats"]["money"] = int(s["stats"]["money"]) - amount
			obligation["status"] = "kept"
			obligation["closed"] = s["week"]
			s["relations"][id] = clampi(relation+3,-20,20)
			s["flags"]["power_fulfilled_"+id] = true
			_effects({"trust":1})
			_ledger("Promise paid",-amount)
			message = "You keep the promise, spending NC %d and scarce time. No success is guaranteed." % amount
		"renegotiate":
			obligation["due"] = int(obligation["due"]) + 6
			obligation["revisions"] = 1
			s["relations"][id] = clampi(relation-1,-20,20)
			message = "They agree to six additional weeks, and trust your timetable less."
		"ask":
			contacts["ask:"+id] = s["week"]
			var probability: float = clampf(float(person.get("reliability",.6))+.025*relation-.015*float(person.get("risk",4))-(.1 if s["economy"]["phase"]=="tight" else 0.0),.08,.83)
			if _roll() < probability:
				var amount := roundi((float(person.get("pledge",100))*.48+25.0)*float(s["economy"]["price_index"]))
				s["power"]["obligations"].append({"id":"f"+str(s["power"]["obligations"].size()+1),"npc":id,"kind":"favor","made":s["week"],"due":int(s["week"])+10,"amount":amount,"status":"open","revisions":0})
				_effects(person.get("benefit",{}))
				s["flags"]["power_favor_"+id] = true
				message = "An introduction is offered in exchange for a contribution and time within ten weeks."
			else:
				s["relations"][id] = clampi(relation-1,-20,20)
				message = "They decline the favor. Their own needs came first."
		"settle":
			var amount: int = int(obligation["amount"])
			s["stats"]["money"] = int(s["stats"]["money"]) - amount
			obligation["status"] = "settled"
			obligation["closed"] = s["week"]
			s["relations"][id] = clampi(relation+2,-20,20)
			s["flags"]["power_settled_"+id] = true
			_ledger("Favor repaid",-amount)
			message = "You repay the favor with NC %d. The introduction may yield nothing." % amount
		"withdraw":
			obligation["status"] = "withdrawn"
			obligation["closed"] = s["week"]
			s["relations"][id] = clampi(relation-2,-20,20)
			message = "You withdraw. They can make other plans; the disappointment remains."
		"question":
			_effects({"civic_experience":1,"stress":1})
			_world_effect({"civic_pressure":1})
			s["relations"][id] = clampi(relation-2,-20,20)
			s["flags"]["power_questioned_"+id] = true
			message = "Your checked question enters the public record. No court has ruled."
	if ["pledge","fulfill","ask","withdraw","question"].has(action):
		for edge in power_rules.get("links", []):
			if str(edge["a"]) != id and str(edge["b"]) != id:continue
			var other: String = str(edge["b"]) if str(edge["a"]) == id else str(edge["a"])
			if int(edge.get("strength",0)) <= -2 and ["pledge","fulfill"].has(action):
				s["relations"][other] = clampi(int(s["relations"].get(other,0))-1,-20,20)
			if int(edge.get("strength",0)) >= 4 and action == "question":
				s["relations"][other] = clampi(int(s["relations"].get(other,0))-1,-20,20)
	_power_record(id,action,message)
	save_game()
	return message

func _process_power() -> void:
	for obligation in s["power"]["obligations"]:
		if str(obligation.get("status", "")) != "open" or int(s["week"]) <= int(obligation["due"]):continue
		obligation["status"] = "broken"
		obligation["closed"] = s["week"]
		var id: String = str(obligation.get("npc", ""))
		s["relations"][id] = clampi(int(s["relations"].get(id,0))-3,-20,20)
		s["flags"]["power_breach_any"] = true
		_effects({"trust":-1})
		_power_record(id,"missed","An undertaking expired. Other people must revise their plans.")
	for turn in power_rules.get("independent_turns", []):
		if int(s["week"]) < int(turn["week"]) or s["power"]["turns"].has(turn["id"]):continue
		s["power"]["turns"].append(turn["id"])
		_power_link(str(turn["a"]),str(turn["b"]),int(turn["delta"]))
		_world_effect(turn.get("world_effects",{}))
		_remember(str(turn["text"]),"news")

func is_alive() -> bool:
	return bool(s.get("life", {}).get("alive", true))


func _migrate_city() -> void:
	s["schema_version"] = 8
	if not s.has("city"):
		s["city"] = {"journeys": [], "conversations": [], "seen": [], "pending": [], "replies": []}
	for key in ["journeys", "conversations", "seen", "pending", "replies"]:
		if not s["city"].has(key):
			s["city"][key] = []
	if not s["city"].has("market_society"):
		s["city"]["market_society"] = {"last_week":0,"credit_terms":"ordinary","signals":[]}

func _route_legs(origin: String, destination: String) -> int:
	if origin == destination:
		return 0
	var visited: Dictionary = {}
	visited[origin] = true
	var queue: Array = [{"location":origin,"distance":0}]
	while not queue.is_empty():
		var node: Dictionary = queue.pop_front()
		for pair in city_rules.get("connections", []):
			var nxt: String = ""
			if str(pair[0]) == str(node["location"]):
				nxt = str(pair[1])
			elif str(pair[1]) == str(node["location"]):
				nxt = str(pair[0])
			if nxt == "" or visited.has(nxt):
				continue
			if nxt == destination:
				return int(node["distance"]) + 1
			visited[nxt] = true
			queue.append({"location":nxt,"distance":int(node["distance"]) + 1})
	return -1

func travel_with_cost(destination: String, by_transport: bool = false) -> String:
	if not is_alive():
		return "This life has ended."
	if str(s.get("active_event", "")) != "":
		return "Finish your conversation before leaving."
	var found := false
	for entry in world.get("districts", []):
		if str(entry.get("id", "")) == destination:
			found = true
	if not found:
		return "Unknown district."
	var from: String = str(s["district"])
	var legs: int = _route_legs(from, destination)
	if legs < 0:
		return "No available route."
	if legs == 0:
		return "Already here."
	var units: int = 1 if by_transport else legs
	var fare: int = roundi(float(18 + 28 * legs) * float(s["economy"]["price_index"])) if by_transport else 0
	if int(s["focus"]) < units:
		return "Not enough time to make this journey."
	if not by_transport and int(s["stats"]["energy"]) < legs:
		return "You are too exhausted to walk that far."
	if int(s["stats"]["money"]) < fare:
		return "You cannot afford the transport fare."
	s["district"] = destination
	s["focus"] -= units
	if not by_transport:
		s["stats"]["energy"] -= legs
	else:
		s["stats"]["money"] -= fare
		_ledger("Shared transport to " + destination, -fare)
	s["city"]["journeys"].push_front({"week":s["week"],"from":from,"to":destination,"mode":"ride" if by_transport else "walk","money":fare,"time":units})
	_remember("You travelled from " + from + " to " + destination + ". One choice of time and transport is no longer available.", "travel")
	save_game()
	return "Journey completed: " + str(units) + " time, NC " + str(fare) + " fare."

func city_encounter() -> Dictionary:
	if not is_alive() or str(s.get("active_event", "")) != "":
		return {}
	for candidate in city_rules.get("encounters", []):
		if str(candidate.get("district", "")) == str(s["district"]) and not s["city"]["seen"].has(candidate["id"]):
			return candidate
	return {}

func city_choice(encounter_id: String, choice_id: String) -> String:
	var encounter: Dictionary = city_encounter()
	if encounter.is_empty() or str(encounter["id"]) != encounter_id:
		return "Conversation unavailable."
	for choice in encounter.get("choices", []):
		if str(choice["id"]) != choice_id:
			continue
		if int(s["focus"]) < 1 or not can_afford(choice.get("requirements", {})):
			return "Insufficient time or resources for this response."
		s["focus"] -= 1
		_effects(choice.get("effects", {}))
		for person_id in choice.get("relations", {}):
			if s["relations"].has(person_id):
				s["relations"][person_id] = clampi(int(s["relations"][person_id]) + int(choice["relations"][person_id]), -20, 20)
		s["city"]["seen"].append(encounter_id)
		s["city"]["conversations"].push_front({"id":encounter_id,"choice":choice_id,"week":s["week"],"response":choice["label"]})
		s["city"]["pending"].append({"id":encounter_id,"week":int(s["week"]) + int(choice["delay"]),"text":choice["aftermath"]})
		_remember("At '" + str(encounter["title"]) + "' you chose: " + str(choice["label"]), "story")
		save_game()
		return str(choice["hint"])
	return "Unknown response."

func _resolve_city() -> void:
	var upcoming: Array = []
	for item in s["city"]["pending"]:
		if int(item["week"]) <= int(s["week"]):
			s["city"]["replies"].push_front({"week":s["week"],"id":item["id"],"text":item["text"]})
			_remember(str(item["text"]), "consequence")
		else:
			upcoming.append(item)
	s["city"]["pending"] = upcoming

func location() -> Dictionary:
	for district in world.get("districts", []):
		if district["id"] == s.get("district", "home"):
			return district
	return {}

func travel(district_id: String) -> void:
	if not is_alive():
		return
	for district in world.get("districts", []):
		if district["id"] == district_id:
			s["district"] = district_id
			save_game()
			return

func available_actions() -> Array:
	if not is_alive():
		return []
	var found: Array = []
	for action in actions.get("actions", []):
		if action.get("place", "") == s.get("district", "home"):
			found.append(action)
	return found

func available_events() -> Array:
	if not is_alive():
		return []
	var found: Array = []
	for evt in events.get("events", []):
		if evt.get("location", "") != s.get("district", ""):
			continue
		if int(s["week"]) < int(evt.get("min_week", 0)) or int(s["week"]) > int(evt.get("max_week", 99999)):
			continue
		if int(s["player"]["age"]) < int(evt.get("age_min",0)) or int(s["player"]["age"]) > int(evt.get("age_max",120)):
			continue
		if s["seen_events"].has(evt.get("id", "")):
			continue
		# No branch is preselected as a career. These restrictions apply
		# only to the family history or real harbor decision that was made.
		var backgrounds: Array = evt.get("backgrounds",[])
		if not backgrounds.is_empty() and not backgrounds.has(str(s["player"].get("background_id",""))):
			continue
		var harbor_outcomes: Array = evt.get("harbor_outcomes",[])
		if not harbor_outcomes.is_empty() and not harbor_outcomes.has(str(s["story"].get("outcome",""))):
			continue
		if evt.get("arc", "") == "harbor" and str(s["story"].get("outcome", "")) != "" and int(evt.get("chapter", 0)) != 5:
			continue
		var eligible := true
		for condition in evt.get("when", {}):
			if s["flags"].get(condition, null) != evt["when"][condition]:
				eligible = false
		for condition in evt.get("unless", {}):
			if s["flags"].get(condition, null) == evt["unless"][condition]:
				eligible = false
		if evt.has("when_any"):
			var has_flag := false
			for flag in evt["when_any"]:
				if bool(s["flags"].get(flag, false)):
					has_flag = true
			if not has_flag:
				eligible = false
		for item in evt.get("requires_seen", []):
			if not s["seen_events"].has(item):
				eligible = false
		for item in evt.get("excludes_seen", []):
			if s["seen_events"].has(item):
				eligible = false
		if eligible:
			found.append(evt)
	return found

func can_afford(requirements: Dictionary) -> bool:
	for key in requirements:
		if float(s["stats"].get(key, 0)) < float(requirements[key]):
			return false
	return true

func _effects(effect: Dictionary) -> void:
	for key in effect:
		var value: Variant = effect[key]
		if key == "flags":
			for flag in value:
				s["flags"][flag] = value[flag]
		elif key == "relationships":
			for person in value:
				s["relations"][person] = clampi(int(s["relations"].get(person, 0)) + int(value[person]), -20, 20)
		elif s["stats"].has(key):
			s["stats"][key] = int(s["stats"].get(key, 0)) + int(value)
	for item in [{"key":"energy","lo":0,"hi":10}, {"key":"family","lo":-10,"hi":20},
		{"key":"trust","lo":-10,"hi":20}, {"key":"influence","lo":0,"hi":25},
		{"key":"network","lo":0,"hi":25}, {"key":"health","lo":0,"hi":100},
		{"key":"stress","lo":0,"hi":100}]:
		var k: String = item["key"]
		s["stats"][k] = clampi(int(s["stats"][k]), int(item["lo"]), int(item["hi"]))
	if int(s["stats"]["money"]) < 0:
		var shortfall := -int(s["stats"]["money"])
		s["stats"]["debt"] += shortfall
		s["stats"]["money"] = 0
		_remember("A NC %d shortfall became debt." % shortfall, "finance")

func _world_effect(effect: Dictionary) -> void:
	for key in effect:
		if s["economy"].has(key):
			s["economy"][key] = clampi(int(s["economy"][key]) + int(effect[key]), 0, 100)

func _remember(message: String, kind: String = "ordinary") -> void:
	s["log"].push_front({"week":s["week"], "age":s["player"]["age"], "text":message, "kind":kind})
	if s["log"].size() > 350:
		s["log"].resize(350)
	if kind == "news":
		s["news"].push_front({"week":s["week"], "text":message})
		if s["news"].size() > 30:
			s["news"].resize(30)

func _ledger(description: String, amount: int) -> void:
	s["finance"]["ledger"].push_front({"week":s["week"], "text":description, "amount":amount})
	if s["finance"]["ledger"].size() > 80:
		s["finance"]["ledger"].resize(80)

func _roll() -> float:
	var x: int = int(s["seed"]) & 0xffffffff
	x = (x ^ ((x << 13) & 0xffffffff)) & 0xffffffff
	x = (x ^ (x >> 17)) & 0xffffffff
	x = (x ^ ((x << 5) & 0xffffffff)) & 0xffffffff
	s["seed"] = x
	return float(x) / 4294967296.0

func take_action(action_id: String) -> String:
	if s.get("active_event", "") != "":
		return "Resolve the current conversation first."
	for action in available_actions():
		if action["id"] != action_id:
			continue
		if int(s["focus"]) < int(action["cost"]):
			return "Not enough time this week."
		if int(s["stats"]["energy"]) <= 0 and action_id != "rest":
			return "You are exhausted."
		if not can_afford(action.get("requirements", {})):
			return "You do not meet the requirements."
		s["focus"] -= int(action["cost"])
		_effects(action.get("effects", {}))
		var result: String = "You chose: " + str(action["label"]) + "."
		if action.has("random"):
			var rolls: Dictionary = action["random"]
			var success: bool = _roll() < float(rolls["win_chance"])
			_effects(rolls["on_win"] if success else rolls["on_lose"])
			result += " The stock sold well." if success else " The venture struggled."
		if action_id == "family":
			s["counters"]["weeks_with_family"] += 1
		elif action_id == "learn":
			s["counters"]["weeks_learned"] += 1
		elif action_id == "work":
			s["counters"]["weeks_worked"] += 1
		_remember(result, "decision")
		save_game()
		return result
	return "That action is not available here."

func open_event(event_id: String) -> bool:
	if s.get("active_event", "") != "":
		return false
	for evt in available_events():
		if evt["id"] == event_id:
			s["active_event"] = event_id
			save_game()
			return true
	return false

func leave_event() -> void:
	s["active_event"] = ""
	save_game()

func active_event() -> Dictionary:
	for evt in events.get("events", []):
		if evt["id"] == s.get("active_event", ""):
			return evt
	return {}

func _queue_consequences() -> void:
	for consequence in config.get("delayed_consequences", []):
		if not s["flags"].get(consequence.get("flag", ""), false):
			continue
		if s["resolved_consequences"].has(consequence["id"]):
			continue
		var already_queued := false
		for item in s["pending"]:
			if item["id"] == consequence["id"]:
				already_queued = true
		if not already_queued:
			s["pending"].append({"id":consequence["id"], "due":int(s["week"]) + int(consequence["after"])})

func event_choice(choice_id: String) -> String:
	var evt := active_event()
	if evt.is_empty():
		return "There is no open story."
	for choice in evt.get("choices", []):
		if choice["id"] != choice_id:
			continue
		if not can_afford(choice.get("requirements", {})):
			return "You do not meet the requirements."
		var cost := int(choice.get("cost", 0))
		if int(s["focus"]) < cost:
			return "This decision needs more free time this week."
		s["focus"] -= cost
		_effects(choice.get("effects", {}))
		_world_effect(choice.get("world_effects", {}))
		for person in choice.get("npc_reactions", {}):
			var response: int = int(choice["npc_reactions"][person])
			s["relations"][person] = clampi(int(s["relations"].get(person, 0)) + response, -20, 20)
			if s["npcs"].has(person):
				s["npcs"][person]["memories"].push_front({"week":s["week"], "approach":"harbor_story", "text":"Your choice changed how this person regards you."})
		s["seen_events"].append(evt["id"])
		if evt.get("arc", "") == "harbor":
			s["story"]["choices"].append({"event":evt["id"], "choice":choice["id"], "week":s["week"], "chapter":evt.get("chapter", 0), "title":evt["title"], "action":choice["text"]})
		if evt.get("arc", "") == "power":
			s["power"]["stories"].append({"event":evt["id"],"choice":choice["id"],"week":s["week"],"title":evt["title"],"action":choice["text"]})
			for impact in choice.get("link_effects", []):
				_power_link(str(impact["a"]), str(impact["b"]), int(impact["delta"]))
		if evt.get("arc", "") == "street":
			s["street"]["stories"].append({"event":evt["id"],"choice":choice["id"],"week":s["week"],"title":evt["title"],"action":choice["text"]})
		if evt.get("arc", "") == "life":
			s["life"]["story_choices"].append({"event":evt["id"], "choice":choice["id"], "week":s["week"],"age":s["player"]["age"],"thread":evt.get("thread",""),"act":evt.get("act",""),"title":evt["title"],"action":choice["text"]})
		s["active_event"] = ""
		_queue_consequences()
		_remember(str(evt["title"]) + ": " + str(choice["text"]) + " " + str(choice["followup"]), "story")
		save_game()
		return choice["followup"]
	return "The choice is unavailable."

func _can_act(cost: int) -> bool:
	return is_alive() and s.get("active_event", "") == "" and int(s["focus"]) >= cost

func _life_phase(age: int) -> String:
	if age < 30:
		return "Becoming"
	if age < 45:
		return "Building"
	if age < 62:
		return "Consequences"
	return "Reckoning"

func job_options() -> Array:
	return config.get("jobs", [])

func business_options() -> Array:
	return config.get("businesses", [])

func _find_option(options: Array, target_id: String) -> Dictionary:
	for item in options:
		if item["id"] == target_id:
			return item
	return {}

func apply_job(id: String) -> String:
	var job := _find_option(job_options(), id)
	if job.is_empty() or not _can_act(1) or not can_afford(job.get("requirements", {})):
		return "Application unavailable. Check qualifications, time and active conversations."
	if s["finance"].get("job_id", "") == id:
		return "You already hold this position."
	if int(s["finance"]["job_applications"].get(id, 0)) > int(s["week"]):
		return "You must wait before applying again."
	s["focus"] -= 1
	s["finance"]["job_applications"][id] = int(s["week"]) + 4
	var excess := 0
	for skill in job.get("requirements", {}):
		excess += maxi(0, int(s["stats"].get(skill, 0)) - int(job["requirements"][skill]))
	var chance: float = clampf(0.55 + 0.04 * excess + 0.015 * int(s["stats"]["network"]) - (0.18 if s["economy"]["phase"] == "tight" else 0.0), 0.18, 0.92)
	if _roll() >= chance:
		_remember("Your application for " + str(job["name"]) + " was declined.", "career")
		save_game()
		return "Application declined. You lost time, not your freedom to apply elsewhere."
	s["finance"]["job_id"] = id
	_remember("You were hired as " + str(job["name"]) + ".", "career")
	save_game()
	return "Hired as " + str(job["name"]) + ". Work shifts to earn wages."

func work_shift() -> String:
	var job := _find_option(job_options(), str(s["finance"].get("job_id", "")))
	if job.is_empty():
		return "Apply for a job first."
	if s["district"] != job["place"]:
		return "Go to the job's district to work."
	if not _can_act(int(job["time"])) or int(s["stats"]["energy"]) < int(job["energy"]):
		return "Not enough time or energy."
	s["focus"] -= int(job["time"])
	var wage := roundi(float(job["wage"]) * pow(float(s["economy"]["price_index"]), 0.35))
	var wage_effect: Dictionary = {"money": wage, "energy": -int(job["energy"]), "stress":2}
	wage_effect[str(job["skill"])] = 1
	_effects(wage_effect)
	_ledger(str(job["name"]) + " wages", wage)
	if int(s["finance"].get("defaults", 0)) > 0 and int(s["stats"]["debt"]) > 0:
		var garnished: int = mini(int(s["stats"]["money"]),mini(int(s["stats"]["debt"]),ceili(float(wage)*0.15)))
		s["stats"]["money"] -= garnished
		s["stats"]["debt"] -= garnished
		_ledger("Post-default wage garnishment", -garnished)
	s["counters"]["weeks_worked"] += 1
	_remember("A work shift paid NC %d. Time was consumed." % wage, "career")
	save_game()
	return "Shift completed. Earned NC %d." % wage

func resign_job() -> String:
	if str(s["finance"].get("job_id", "")) == "":
		return "You do not hold a salaried position."
	if s.get("active_event", "") != "":
		return "Resolve the story first."
	s["finance"]["job_id"] = ""
	_remember("You resigned. The wages will not continue without you.", "career")
	save_game()
	return "You resigned."

func start_business(id: String) -> String:
	var business := _find_option(business_options(), id)
	if business.is_empty() or s["finance"]["businesses"].has(id):
		return "This business is unavailable."
	if s["district"] != business["place"] or not _can_act(2):
		return "Visit the business location and reserve two time units."
	var requirements: Dictionary = business.get("requirements", {}).duplicate()
	requirements["money"] = business["startup"]
	if not can_afford(requirements):
		return "Insufficient savings or experience."
	s["focus"] -= 2
	_effects({"money": -int(business["startup"]), "stress":3, "enterprise_experience":1})
	s["finance"]["businesses"].append(id)
	_ledger(str(business["name"]) + " startup", -int(business["startup"]))
	_remember("You opened " + str(business["name"]) + ". Running costs will recur.", "finance")
	save_game()
	return "Enterprise opened. It will face weekly operating costs."

func manage_business(id: String) -> String:
	if not s["finance"]["businesses"].has(id) or s["finance"]["weekly_business_managed"].has(id):
		return "Cannot manage this business again this week."
	if not _can_act(1) or int(s["stats"]["energy"]) < 1:
		return "No time or energy available."
	s["focus"] -= 1
	_effects({"energy":-1,"stress":1,"enterprise_experience":1})
	s["finance"]["weekly_business_managed"].append(id)
	_remember("You devoted time to business operations.", "finance")
	save_game()
	return "Business managed for this week."

func close_business(id: String) -> String:
	var business := _find_option(business_options(), id)
	if business.is_empty() or not s["finance"]["businesses"].has(id) or not _can_act(1):
		return "Closing the business is unavailable."
	s["focus"] -= 1
	var recovered := roundi(float(business["startup"]) * (0.25 + 0.25 * _roll()))
	_effects({"money": recovered})
	s["finance"]["businesses"].erase(id)
	s["finance"]["weekly_business_managed"].erase(id)
	_ledger(str(business["name"]) + " liquidation", recovered)
	_remember("Business closed. Recovered NC %d of the capital." % recovered, "finance")
	save_game()
	return "Business closed; received NC %d." % recovered

func credit_limit() -> int:
	if int(s["finance"].get("defaults", 0)) > 0 and int(s["week"]) - int(s["finance"].get("last_default_week", 0)) < 260:
		return 0
	var st: Dictionary = s["stats"]
	return maxi(0, 750 + 90 * int(st["education"]) + 80 * int(st["career_experience"]) + 50 * int(st["network"]) - int(st["debt"]))

func borrow(amount: int) -> String:
	if amount <= 0 or amount > credit_limit() or not _can_act(1):
		return "Loan refused; your credit limit or available time is insufficient."
	s["focus"] -= 1
	s["stats"]["money"] += amount
	s["stats"]["debt"] += amount
	_ledger("New loan", amount)
	_remember("Borrowed NC %d. The repayment obligation remains." % amount, "finance")
	save_game()
	return "Received loan of NC %d." % amount

func repay(amount: int) -> String:
	if amount <= 0 or not _can_act(1) or int(s["stats"]["money"]) < amount or int(s["stats"]["debt"]) < amount:
		return "Cannot make that repayment."
	s["focus"] -= 1
	s["stats"]["money"] -= amount
	s["stats"]["debt"] -= amount
	_ledger("Debt repayment", -amount)
	_remember("Repaid NC %d of outstanding debt." % amount, "finance")
	save_game()
	return "Repaid NC %d." % amount

func talk_to_npc(id: String, approach: String) -> String:
	if not s["npcs"].has(id):
		return "Unknown contact."
	var npc: Dictionary = s["npcs"][id]
	if npc["district"] != s["district"] or npc["contact_week"] == s["week"] or not _can_act(1):
		return "The person is not available to speak right now."
	if not ["listen", "request", "challenge"].has(approach):
		return "Unknown approach."
	if approach == "request" and int(s["stats"]["network"]) < 2:
		return "You do not yet have the contacts to ask this favor."
	s["focus"] -= 1
	npc["contact_week"] = s["week"]
	var response := ""
	if approach == "listen":
		var receptive := _roll() < clampf(0.55 + float(s["relations"].get(id, 0)) / 45.0, 0.2, 0.8)
		s["relations"][id] = clampi(int(s["relations"].get(id, 0)) + (1 if receptive else 0), -20, 20)
		_effects({"stress":-1})
		response = "They share part of what troubles them." if receptive else "They remain guarded."
	elif approach == "request":
		var willing := _roll() < clampf(0.27 + 0.035 * float(s["relations"].get(id, 0)) + 0.015 * float(s["stats"]["network"]), 0.05, 0.75)
		if willing:
			_effects({"network":1})
		response = "A favor is granted, and a debt of gratitude remains." if willing else "They refuse to provide an introduction."
		s["relations"][id] = clampi(int(s["relations"].get(id, 0)) - 1, -20, 20)
	else:
		var documented: bool = bool(s["flags"].get("verified_first", false)) or bool(s["flags"].get("backed_audit", false))
		var persuasive := documented and _roll() < 0.6
		s["relations"][id] = clampi(int(s["relations"].get(id, 0)) + (1 if persuasive else -2), -20, 20)
		if persuasive:
			_world_effect({"corridor_integrity":1})
		response = "Your evidence gives them pause." if persuasive else "The confrontation creates distance."
	npc["memories"].push_front({"week":s["week"], "approach":approach, "text":response})
	if npc["memories"].size() > 12:
		npc["memories"].resize(12)
	_remember(id + ": " + response, "relationship")
	save_game()
	return response

func _process_consequences() -> void:
	var outstanding: Array = []
	for p in s["pending"]:
		if int(p["due"]) > int(s["week"]):
			outstanding.append(p)
			continue
		for consequence in config.get("delayed_consequences", []):
			if consequence["id"] == p["id"]:
				_effects(consequence.get("effects", {}))
				_world_effect(consequence.get("world_effects", {}))
				_remember(str(consequence["text"]), "consequence")
				s["resolved_consequences"].append(consequence["id"])
	s["pending"] = outstanding

func _process_npcs() -> void:
	for id in s["npcs"]:
		var npc: Dictionary = s["npcs"][id]
		var agenda: Dictionary = _agendas().get(id, {})
		if agenda.is_empty():
			continue
		var route: Array = agenda.get("route", [agenda.get("home", "home")])
		npc["district"] = route[int((int(s["week"]) - 1) / 2) % route.size()]
		if int(s["week"]) % 4 != 0:
			continue
		var moves: Array = []
		for move in agenda.get("moves", []):
			if move.has("when_flag") and not bool(s["flags"].get(move["when_flag"], false)):
				continue
			if move.has("unless_flag") and bool(s["flags"].get(move["unless_flag"], false)):
				continue
			moves.append(move)
		if moves.is_empty():
			continue
		var selected: Dictionary = moves[mini(int(_roll() * moves.size()), moves.size() - 1)]
		npc["last_move"] = s["week"]
		_world_effect(selected.get("world_effects", {}))
		_remember(selected["text"], "news")

func _process_market_society() -> void:
	# Stage 4: bounded, deterministic NPC-to-NPC commitments, independent
	# of the player's presence. Works for existing v1–8 saves; no schema bump.
	# Do not alter existing pseudo-random stream or grant the player free money.
	if not s.has("city"):
		return
	var society: Dictionary = s["city"].get("market_society", {})
	if society.is_empty():
		society = {"last_week":0,"credit_terms":"ordinary","signals":[]}
	if int(society.get("last_week",0)) >= int(s["week"]):
		return
	society["last_week"] = int(s["week"])
	if not society.has("signals"):
		society["signals"] = []
	var npcs: Dictionary = s.get("npcs", {})
	var contractor_here: bool = str(npcs.get("nia", {}).get("district","")) == "market"
	var lender_here: bool = str(npcs.get("tarek", {}).get("district","")) == "market"
	var organizer_here: bool = str(npcs.get("bako", {}).get("district","")) == "market"
	var neighbor_here: bool = str(npcs.get("mira", {}).get("district","")) == "market"
	var summary := ""
	if contractor_here and lender_here:
		# Local lending conditions tighten even if the player never meets them.
		society["credit_terms"] = "tight"
		_world_effect({"public_confidence":-1})
		summary = "Nia and Tarek renegotiated credit: smaller market traders face tighter terms."
	elif organizer_here and neighbor_here:
		# Independent safety negotiation changes the civic environment and
		# restores normal local trade, but does not guarantee anyone justice.
		society["credit_terms"] = "ordinary"
		_world_effect({"civic_pressure":1})
		summary = "Mira and Bako assembled residents and drivers to press for a safer route."
	if summary != "":
		society["signals"].push_front({"week":int(s["week"]),"text":summary,
			"credit_terms":society["credit_terms"]})
		if society["signals"].size() > 20:
			society["signals"].resize(20)
		_remember(summary, "market")
	s["city"]["market_society"] = society

func _process_character_arcs(announce: bool = true) -> void:
	if not s.has("life"):
		return
	for beat in character_arcs.get("beats", []):
		if int(s["player"]["age"]) < int(beat["at_age"]) or s["life"]["npc_epochs"].has(beat["id"]):
			continue
		s["life"]["npc_epochs"].append(beat["id"])
		if not s["npcs"].has(beat["npc"]):
			continue
		s["npcs"][beat["npc"]]["public_role"] = beat["role"]
		if announce and int(s["player"]["age"]) == int(beat["at_age"]) and (int(s["week"])-1)%52 == 0:
			var public_text: String = str(beat["public_text"])
			var alternate: Dictionary = beat.get("alternate",{})
			if not alternate.is_empty() and bool(s["flags"].get(alternate.get("when_flag",""),false)):
				public_text = str(alternate["text"])
			_remember(public_text,"news")

func _business_week() -> void:
	for id in s["finance"]["businesses"]:
		var b := _find_option(business_options(), str(id))
		if b.is_empty():
			continue
		var managed: bool = s["finance"]["weekly_business_managed"].has(id)
		var climate: float = 0.8 if s["economy"]["phase"] == "tight" else (1.12 if s["economy"]["phase"] == "expanding" else 1.0)
		var demand: float = (0.64 + _roll() * 0.75) * climate
		var gross := roundi(float(b["weekly_revenue"]) * demand * (1.0 if managed else 0.54))
		var cost := roundi(float(b["weekly_cost"]) * float(s["economy"]["price_index"]))
		var net := gross - cost
		_effects({"money":net})
		_ledger(str(b["name"]) + " operating result", net)
		_remember("%s: NC %d income, NC %d expenses; net NC %d." % [b["name"], gross, cost, net], "finance")
	s["finance"]["weekly_business_managed"] = []

func current_harbor_chapter() -> Dictionary:
	for chapter in harbor.get("chapters", []):
		if int(s["week"]) >= int(chapter["start_week"]) and int(s["week"]) <= int(chapter["end_week"]):
			return chapter
	return {}

func harbor_documents() -> Array:
	var available: Array = []
	for doc in harbor.get("documents", []):
		if int(s["week"]) < int(doc["unlock_week"]):
			continue
		if doc.has("when_any"):
			var qualified := false
			for key in doc["when_any"]:
				if bool(s["flags"].get(key, false)):
					qualified = true
			if not qualified:
				continue
		available.append(doc)
	return available

func _process_harbor() -> void:
	var current := current_harbor_chapter()
	if not current.is_empty() and not s["story"]["chapter_announcements"].has(current["id"]):
		s["story"]["chapter_announcements"].append(current["id"])
		_remember("The harbor crisis enters a new stage: " + str(current["title"]), "news")
	if str(s["story"].get("outcome", "")) != "" or int(s["week"]) < int(harbor.get("resolution_week", 77)):
		return
	var flags: Dictionary = s["flags"]
	var economy: Dictionary = s["economy"]
	var audit: int = (2 if int(economy["corridor_integrity"]) >= 59 else 0) + (2 if flags.get("harbor_final_coalition", false) else 0) + (2 if flags.get("harbor_hearing_oversight", false) else 0) + (2 if flags.get("harbor_narrowed_powers", false) else 0) + (1 if flags.get("harbor_final_systems_story", false) else 0)
	var suspend: int = (2 if int(economy["civic_pressure"]) >= 58 else 0) + (1 if int(economy["public_confidence"]) <= 45 else 0) + (2 if flags.get("harbor_hearing_suspend", false) else 0) + (2 if flags.get("harbor_backed_critics", false) else 0) + (1 if flags.get("harbor_early_resignation_call", false) else 0)
	var accelerate: int = (2 if int(economy["public_confidence"]) >= 56 else 0) + (2 if flags.get("harbor_hearing_finish", false) else 0) + (2 if flags.get("harbor_backed_government", false) else 0) + (1 if flags.get("harbor_supported_bill", false) else 0)
	var outcome := "fractured_compromise"
	if audit >= 4 and audit > suspend and audit > accelerate:
		outcome = "audited_continuation"
	elif suspend >= 4 and suspend > accelerate:
		outcome = "suspension"
	elif accelerate >= 3 and accelerate >= suspend:
		outcome = "rapid_completion"
	var result: Dictionary = harbor.get("outcomes", {}).get(outcome, {})
	if result.is_empty():
		return
	s["story"]["outcome"] = outcome
	s["flags"]["harbor_resolved"] = true
	s["story"]["last_resolution"] = {"week":s["week"], "title":result["title"], "news":result["news"], "aftermath":result["aftermath"]}
	_world_effect(result.get("world_effects", {}))
	_effects(result.get("effects", {}))
	_remember(str(result["title"]) + ". " + str(result["news"]), "news")
	_remember(str(result["aftermath"]), "consequence")


# Stage 5B native career actions. A bounded subset of the browser's street-level practices.
func street_availability(op: String) -> String:
	var place := "market" if ["buy_basic","buy_quality","sell","join_coop"].has(op) else ("press" if ["source","verify","publish_verified","publish_early","correct"].has(op) else ("civic" if ["canvass","petition"].has(op) else ""))
	if place == "": return "Unknown practice."
	if not is_alive(): return "The lifetime has ended."
	if str(s.get("active_event","")) != "": return "Finish the open story first."
	if str(s["district"]) != place: return "Travel to " + place + " first."
	var cost := 2 if ["join_coop","petition"].has(op) else 1
	if int(s["focus"]) < cost: return "Insufficient time this week."
	var base_fee := 180 if op == "buy_basic" else (270 if op == "buy_quality" else (95 if op == "join_coop" else (20 if op == "source" else (65 if op == "verify" else (45 if op == "correct" else (40 if op == "canvass" else (100 if op == "petition" else 0)))))))
	var fee := roundi(float(base_fee) * float(s["economy"]["price_index"]))
	if ["buy_basic","buy_quality"].has(op) and int(s["week"]) <= int(s["street"]["cooperative_until"]):
		fee = roundi(float(fee) * 0.88)
	if int(s["stats"]["money"]) < fee: return "Not enough cash to cover NC %d." % fee
	var t: Dictionary = s["street"]
	if op == "sell" and int(t["inventory"]["basic"]) + int(t["inventory"]["quality"]) < 1: return "Buy stock before selling."
	if op == "join_coop" and int(s["week"]) <= int(t["cooperative_until"]): return "Your cooperative arrangement is active."
	if op == "source" and int(t["press"]["raw"]) + int(t["press"]["verified"]) >= 5: return "Verify or publish the leads already collected."
	if op == "verify" and int(t["press"]["raw"]) < 1: return "Collect an unverified lead first."
	if op == "publish_verified" and int(t["press"]["verified"]) < 1: return "Verify a lead first."
	if op == "publish_early" and int(t["press"]["raw"]) < 1: return "Collect a lead first."
	if op == "correct" and int(t["press"]["corrections_due"]) < 1: return "No correction is owed."
	if op == "petition" and int(t["civic"]["supporters"]) < 12: return "Gather twelve supporting signatures first."
	if op == "petition" and s["street"]["civic"]["pending"].size() >= 2: return "Two petitions are already pending."
	return ""

func _street_record(op: String, message: String) -> void:
	s["street"]["history"].push_front({"week":s["week"],"age":s["player"]["age"],"op":op,"text":message})
	if s["street"]["history"].size() > 110: s["street"]["history"].resize(110)
	_remember(message,"news" if ["publish_verified","publish_early","petition"].has(op) else "career")

func street_action(op: String) -> String:
	var blocked := street_availability(op)
	if blocked != "": return blocked
	var prices := {"buy_basic":180,"buy_quality":270,"join_coop":95,"source":20,"verify":65,"correct":45,"canvass":40,"petition":100}
	var base_fee: int = int(prices.get(op,0))
	var fee := roundi(float(base_fee)*float(s["economy"]["price_index"]))
	if ["buy_basic","buy_quality"].has(op) and int(s["week"]) <= int(s["street"]["cooperative_until"]): fee = roundi(float(fee)*0.88)
	s["focus"] -= 2 if ["join_coop","petition"].has(op) else 1
	s["stats"]["money"] -= fee
	if fee > 0: _ledger("Street: " + op,-fee)
	var t: Dictionary=s["street"]
	var message := ""
	if op == "buy_basic" or op == "buy_quality":
		var quality := "basic" if op == "buy_basic" else "quality"
		MarketStockCost.prepare(self)
		t["inventory"][quality] += 8
		MarketStockCost.add_batch(self,quality,8,fee,op)
		t["orders"] += 1
		s["stats"]["enterprise_experience"] += 1
		s["flags"]["street_stocked"] = true
		message = "Eight goods bundles bought; their eventual demand is uncertain."
	elif op == "sell":
		var climate := 0.79 if s["economy"]["phase"] == "tight" else (1.16 if s["economy"]["phase"] == "expanding" else 1.0)
		# A licensed stall can increase interested customers by at most one;
		# rent remains a weekly liability and real demand stays stochastic.
		var formal_stall: bool = bool(StallEconomy.record(self).get("active",false))
		# The SAME customer-demand RNG draw is retained. A posted value
		# price can attract at most one extra interested buyer, whereas a
		# premium price can deter two. Never sell more than actual owned stock.
		var pricing_shift: int = StallEconomy.demand_shift(self) if formal_stall else 0
		# A real paid assistant on COUNTER duty can bring more interested
		# customers, but the SAME source RNG draw decides actual demand.
		# Rest, wage arrears, safety refusal or no lease means NO bonus.
		var assistant_bonus: int = StallWorkforce.customer_service_bonus(self)
		var demand := clampi(int(floor((3.0+_roll()*4.0)*climate))+
			(1 if formal_stall else 0)+pricing_shift+assistant_bonus,1,7)
		# Stage 26: a leased stall may put purchased quality stock first.
		# Only the allocation of the SAME stochastic customer demand changes;
		# no extra customers, bonus price, RNG reroll or phantom stock.
		var quality_first: bool = formal_stall and str(StallEconomy.record(self).get("display_priority","basic")) == "quality"
		var regular: int = 0
		var quality_count: int = 0
		if quality_first:
			quality_count = mini(demand,int(t["inventory"]["quality"]))
			regular = mini(demand-quality_count,int(t["inventory"]["basic"]))
		else:
			regular = mini(demand,int(t["inventory"]["basic"]))
			quality_count = mini(demand-regular,int(t["inventory"]["quality"]))
		MarketStockCost.prepare(self)
		StallWorkforce.note_actual_counter_sale(self,regular+quality_count)
		t["inventory"]["basic"] -= regular
		t["inventory"]["quality"] -= quality_count
		# Scarcer contractor-linked credit depresses customer turnover locally.
		# This deliberately modest modifier only affects actual sold bundles.
		var credit: String = str(s["city"].get("market_society",{}).get("credit_terms","ordinary"))
		var customer_factor := 0.93 if credit == "tight" else 1.0
		# Pricing changes per-unit receipts, not RNG probability or invented
		# stock. Standard pricing remains bit-for-bit identical to Stage 26.
		var pricing_factor: float = StallEconomy.price_factor(self) if formal_stall else 1.0
		var receipt_roll: float = _roll()
		var receipts := roundi(float(regular*38+quality_count*59)*float(s["economy"]["price_index"])*(0.84+receipt_roll*0.24)*customer_factor*pricing_factor)
		t["units_sold"] += regular+quality_count
		t["sales_income"] += receipts
		_effects({"money":receipts,"energy":-1,"stress":1,"enterprise_experience":1})
		_ledger("Stall receipts",receipts)
		MarketStockCost.consume(self,regular,quality_count,"sale",receipts)
		# Every documented customer ticket derives from this ACTUAL sale.
		# Reuse its second RNG receipt roll; never mint revenue or new stock.
		MarketCustomerReceipts.record_actual_sale(self,regular,quality_count,receipts,receipt_roll)
		message = "Sold %d goods bundles for NC %d under %s prices. %d everyday + %d quality bundles sold; unsold stock remains at risk." % [
			regular+quality_count,receipts,StallEconomy.pricing_mode(self).to_upper(),regular,quality_count]
	elif op == "join_coop":
		t["cooperative_until"] = int(s["week"])+12
		s["flags"]["street_cooperative"] = true
		_effects({"network":1,"enterprise_experience":1})
		message = "You joined a buying circle; members now expect solidarity as well as savings."
	elif op == "source":
		t["press"]["raw"] += 1
		s["flags"]["street_collected"] = true
		_effects({"press_experience":1})
		message = "You gathered one account. It remains unverified."
	elif op == "verify":
		t["press"]["raw"] -= 1
		t["press"]["verified"] += 1
		s["flags"]["street_verified"] = true
		_effects({"press_experience":1})
		message = "You checked testimony against another source and a public record."
	elif op == "publish_verified":
		t["press"]["verified"] -= 1
		t["press"]["publications"] += 1
		s["flags"]["street_report_issued"] = true
		_effects({"press_experience":1,"network":1,"stress":1})
		_world_effect({"civic_pressure":2,"press_freedom":1})
		message = "The verified report enters the public record. No court has ruled on wrongdoing."
	elif op == "publish_early":
		t["press"]["raw"] -= 1
		t["press"]["publications"] += 1
		_effects({"press_experience":1,"stress":3})
		if _roll() < 0.45:
			_effects({"money":75})
			_ledger("Publication fee",75)
			_world_effect({"civic_pressure":3})
			message = "The unverified claim was later supported; its publicity still exposed a family."
		else:
			t["press"]["corrections_due"] += 1
			s["flags"]["street_published_error"] = true
			_effects({"trust":-2})
			_world_effect({"public_confidence":-2,"press_freedom":-1})
			message = "A published allegation was inaccurate; an innocent contractor lost work."
	elif op == "correct":
		t["press"]["corrections_due"] -= 1
		t["press"]["corrections"] += 1
		s["flags"]["street_corrected"] = true
		_effects({"trust":1,"press_experience":1})
		message = "A correction is published, although the harm cannot be fully undone."
	elif op == "canvass":
		var gained := 2+int(floor(_roll()*5.0))+int(maxi(0,int(s["stats"]["network"]))/6)
		t["civic"]["supporters"] += gained
		s["flags"]["street_canvassed"] = true
		_effects({"civic_experience":1,"energy":-1,"stress":1})
		message = "%d residents support your petition; others do not agree." % gained
	elif op == "petition":
		t["civic"]["supporters"] -= 12
		t["civic"]["petitions"] += 1
		t["civic"]["pending"].append({"id":t["civic"]["petitions"],"due":int(s["week"])+8,"backing":12+int(s["stats"]["civic_experience"])})
		s["flags"]["street_petition_filed"] = true
		_effects({"civic_experience":1,"stress":2})
		message = "You filed twelve signatures for a hearing. No reply is assured."
	_street_record(op,message)
	save_game()
	return message

func _process_street() -> void:
	var t: Dictionary = s["street"]
	if int(s["week"])%4 == 0 and int(t["inventory"]["basic"]) > 0:
		# A genuinely paid, non-exhausted assistant on STOCKCARE duty
		# reduces the original 12% physical spoilage rate; this is never
		# passive income, extra stock, or a second RNG draw.
		var care_factor: float = StallWorkforce.spoilage_multiplier(self)
		var lost := int(floor(float(t["inventory"]["basic"])*0.12*care_factor))
		if lost > 0:
			MarketStockCost.prepare(self)
		t["inventory"]["basic"] -= lost
		if lost > 0:
			MarketStockCost.consume(self,lost,0,"waste")
		if lost > 0: _street_record("waste","%d everyday bundles deteriorated without sale." % lost)
	var waiting: Array = []
	for item in t["civic"]["pending"]:
		if int(item["due"]) > int(s["week"]):
			waiting.append(item)
			continue
		var chance := clampf(0.22+float(item["backing"])*0.012+float(s["economy"]["corridor_integrity"])*0.003,0.12,0.72)
		var granted := _roll() < chance
		t["civic"]["responses"].push_front({"id":item["id"],"week":s["week"],"granted":granted})
		if granted:
			_world_effect({"corridor_integrity":2,"civic_pressure":1})
			s["flags"]["street_petition_heard"] = true
			_street_record("petition_response","Council grants a hearing, but not necessarily a different route.")
		else:
			_world_effect({"civic_pressure":2})
			s["flags"]["street_petition_refused"] = true
			_street_record("petition_response","Council declines the petition. Residents disagree about continuing the campaign.")
	t["civic"]["pending"] = waiting


func end_week() -> String:
	if not is_alive():
		return "This life has ended."
	if s.get("active_event", "") != "":
		return "Resolve the current conversation first."
	s["week"] += 1
	s["player"]["age"] = 22 + int((int(s["week"]) - 1) / 52)
	s["life_phase"] = _life_phase(int(s["player"]["age"]))
	s["focus"] = s["max_focus"]
	var economic_config: Dictionary = config.get("economy", {})
	if int(s["week"]) % int(economic_config.get("economic_cycle_weeks", 13)) == 0:
		var r: float = _roll()
		s["economy"]["phase"] = "tight" if r < 0.24 else ("expanding" if r > 0.76 else "steady")
		s["economy"]["annual_inflation"] = clampf(float(s["economy"]["annual_inflation"]) + (0.025 if r < 0.24 else (-0.012 if r > 0.76 else 0.003)), 0.035, 0.24)
		_remember("The economic outlook shifts. Businesses and household prices will respond.", "news")
	s["economy"]["price_index"] *= pow(1.0 + float(s["economy"]["annual_inflation"]), 1.0 / 52.0)
	var expenses := roundi((float(economic_config.get("living_cost", 125)) + float(lifetime.get("dependent_cost",18)) * float(s["life"]["bonds"]["dependents"])) * float(s["economy"]["price_index"]))
	expenses = HouseholdHousing.household_cost(self,expenses)
	s["economy"]["weekly_household_cost"] = expenses
	_effects({"money":-expenses,"energy":3,"stress":-1})
	_ledger("Household expenses", -expenses)
	if int(s["stats"]["debt"]) > 0:
		var interest := maxi(1, ceili(float(s["stats"]["debt"]) * float(economic_config.get("debt_weekly_interest", 0.011))))
		s["stats"]["debt"] += interest
		_ledger("Interest charged", -interest)
		if int(s["stats"]["debt"]) > 18000 and int(s["stats"]["money"]) < 100:
			var outstanding: int = int(s["stats"]["debt"])
			s["stats"]["debt"] = 4000
			s["finance"]["defaults"] = int(s["finance"].get("defaults", 0)) + 1
			s["finance"]["last_default_week"] = s["week"]
			_effects({"stress":7,"trust":-2,"network":-1})
			_remember("Insolvency restructured NC %d in obligations. Credit and wages remain restricted." % outstanding, "finance")
	_business_week()
	# Housing costs are assessed after ordinary household costs and earnings,
	# but BEFORE optional market stall rent, worker wages and supplier stock.
	HouseholdHousing.charge_week(self)
	# Physical stall occupancy bills even outside Old Market and preserves
	# arrears/eviction in the canonical finite-life save.
	StallEconomy.charge_week(self)
	# A contracted worker has real payroll after the household and
	# stall-rent priorities; supplier payment comes LAST, never before
	# wages owed to a person. Unpaid payroll remains a genuine liability.
	StallWorkforce.charge_week(self)
	# Forward contracts settle once, AFTER household, rent and payroll:
	# never create paid inventory from an unaffordable remaining balance.
	MarketSupplierCommitment.settle_week(self)
	# Slow customer complaints become actual delayed relationship effects.
	# Closing or losing the stall does not erase a buyer\'s documented claim.
	MarketCustomerReceipts.advance_week(self)
	_process_consequences()
	_process_npcs()
	_process_market_society()
	_process_character_arcs()
	_process_harbor()
	_process_street()
	_process_power()
	_resolve_city()
	if int(s["week"]) % 4 == 0:
		if int(s["counters"]["weeks_with_family"]) == 0:
			_effects({"family":-1})
		s["counters"]["weeks_with_family"] = 0
	if int(s["week"]) > 3 and _roll() < 0.105:
		var possibilities: Array = [
			{"text":"Unexpected import costs arrive.","fx":{"money":-75}},
			{"text":"A neighbor recommends you for a paid assignment.","fx":{"money":145}},
			{"text":"An old acquaintance introduces you to someone useful.","fx":{"network":1}},
			{"text":"A relative needs emergency help.","fx":{"money":-95,"family":1}}
		]
		var surprise: Dictionary = possibilities[mini(int(_roll() * possibilities.size()), possibilities.size() - 1)]
		_effects(surprise["fx"])
		_remember(surprise["text"], "chance")
	if s["flags"].get("invested_stock", false) and not s["flags"].get("stock_resolved", false) and int(s["week"]) >= 17:
		var favorable := _roll() < 0.57
		_effects({"money":780 if favorable else 160})
		s["flags"]["stock_resolved"] = true
		_remember("The delayed investment paid off." if favorable else "Your investment lost value.", "finance")
	if s["flags"].get("contract_applied", false) and not s["flags"].get("contract_resolved", false) and int(s["week"]) >= 9:
		var awarded := _roll() < (0.65 if s["flags"].get("paid_fee", false) else 0.37)
		if awarded:
			_effects({"money":580,"network":1})
		s["flags"]["contract_resolved"] = true
		_remember("Your corridor contract was awarded." if awarded else "Your contract application was declined.", "story")
	if int(s["stats"]["stress"]) >= 70 and int(s["week"]) % 8 == 0:
		_effects({"health":-1})
	if int(s["player"]["age"]) > 45 and int(s["week"]) % 52 == 0:
		_effects({"health":-1})
	if int(s["stats"]["debt"]) >= 1000:
		s["counters"]["high_debt_weeks"] += 1
	_remember("Week %d begins. Household expenses: NC %d." % [s["week"], expenses], "finance")
	_process_lifetime()
	save_game()
	return "Week %d begins. Household expenses: NC %d." % [s["week"], expenses]

# Week-by-week life system. Not an actuarial model; probabilities are game-balancing values.
func _process_lifetime() -> void:
	var age: int = int(s["player"]["age"])
	if int(s["week"]) > 1 and (int(s["week"]) - 1) % 52 == 0 and lifetime.get("reflective_ages", []).has(age):
		if not s["life"]["milestones"].has(age):
			s["life"]["milestones"].append(age)
			_remember("Years have passed. Opportunities not pursued may never return.", "milestone")
	var base_risk := 0.000003 if age < 45 else (0.000012 if age < 60 else (0.00009 if age < 70 else (0.0006 if age < 80 else (0.0022 if age < 90 else (0.009 if age < 100 else 0.028)))))
	var health_factor := 1.0 + float(100 - clampi(int(s["stats"]["health"]), 0, 100)) / 90.0
	var stress_factor := 1.0 + float(clampi(int(s["stats"]["stress"]), 0, 100)) / 175.0
	var roll := _roll()
	if int(s["stats"]["health"]) <= 0:
		_complete_life("a severe health crisis")
	elif age >= int(lifetime.get("max_age", 110)):
		_complete_life("advanced age")
	elif roll < minf(0.85, base_risk * health_factor * stress_factor):
		_complete_life("an unexpected event" if age < 65 else ("a sudden illness" if age < 82 else "the final years of an ordinary life"))

func _complete_life(cause: String) -> void:
	if not is_alive():
		return
	s["life"]["alive"] = false
	s["life"]["death"] = {"week":s["week"], "age":s["player"]["age"], "cause":cause}
	s["active_event"] = ""
	_remember("Your life ended. Others will remember different things about it.", "death")
	var bond: Dictionary = s["life"]["bonds"]
	var voices: Array = []
	if str(bond["partner"]) != "":
		voices.append({"speaker":"Someone who shared your home", "text":"The years of closeness and distance left an imperfect recollection."})
	else:
		voices.append({"speaker":"A family recollection", "text":"Those closest to you remember a different person from the one public records describe."})
	if int(bond["dependents"]) > 0:
		voices.append({"speaker":"A younger generation", "text":"You assumed responsibility for another future. You did not control it."})
	if str(s["story"].get("outcome", "")) != "":
		voices.append({"speaker":"The city archive", "text":"The harbor became part of national history. Accounts of its consequences differ."})
	if not s["finance"]["businesses"].is_empty():
		voices.append({"speaker":"A business register", "text":"The business you left behind still has workers, customers, and creditors."})
	if not s["street"]["history"].is_empty():
		voices.append({"speaker":"The Old Market register", "text":"Your market sales, reporting and petitions remain in the public and private record. Not everyone agrees on their value."})
	if not s["power"]["records"].is_empty():
		voices.append({"speaker":"A register of promises", "text":"Promises were kept, broken or withdrawn. The record cannot explain every private cost."})
	# An unfinished cooperative purchase is a genuine saved estate record,
	# not silently delivered goods or a phantom cash payment. A fully prepaid
	# order awaiting delivery is not mislabeled as an unpaid creditor claim.
	# The simulation ends with this life; no invented heirs receive goods.
	var supplier_record: Dictionary = MarketSupplierCommitment.record(self)
	var supplier_pending: Dictionary = supplier_record.get("pending",{})
	var disputed_supplier: Dictionary = supplier_record.get("quarantined_pending",{}).duplicate(true)
	var supplier_claim: Dictionary = {}
	if not disputed_supplier.is_empty():
		voices.append({"speaker":"The cooperative accounts archive",
			"text":"An older supplier record contains unreadable contract terms. Its original disputed entry remains preserved without a guessed debt, paid receipt or delivered goods."})
	if not supplier_pending.is_empty():
		supplier_claim = {"order_id":int(supplier_pending.get("id",0)),
			"goods":str(supplier_pending.get("quality","")),
			"units":int(supplier_pending.get("units",0)),
			"outstanding_balance":int(supplier_pending.get("balance",0)),
			"deposit_paid":int(supplier_pending.get("deposit",0)),
			"balance_prepaid":int(supplier_pending.get("prepaid_balance",0)),
			"due_week":int(supplier_pending.get("due_week",0)),
			"not_settled":true}
		var supplier_voice: String = ""
		if int(supplier_claim["outstanding_balance"]) > 0:
			supplier_voice = "An unfinished stock order still has NC %d outstanding. A deposit was paid; goods were never delivered. The game does not assume who bears that debt." % int(supplier_claim["outstanding_balance"])
		else:
			supplier_voice = "An order was fully paid before delivery, but the bundles had not arrived when this life ended. Its claim to goods remains unresolved; no transfer or refund is invented."
		voices.append({"speaker":"The cooperative accounts register",
			"text":supplier_voice})
	# Workers are people and creditors, not disposable game resources.
	# Leave their unresolved wage claims attached to this finite life
	# without charging a fictional estate, erasing a contract or paying
	# an imaginary heir.
	var former_worker: Dictionary = StallWorkforce.snapshot(self)
	var wage_claim: Dictionary = {}
	if bool(former_worker.get("active",false)) or int(former_worker.get("arrears",0)) > 0:
		wage_claim = {"worker_id":str(former_worker.get("id","")),
			"worker_name":str(former_worker.get("name","")),
			"employed_at_death":bool(former_worker.get("active",false)),
			"wages_unpaid":int(former_worker.get("arrears",0)),
			"week":int(s["week"]),"unsettled":true}
		var worker_voice: String = "A stall worker remembers their hours and the ending of a contract. No heir or employer can rewrite their work."
		if int(wage_claim["wages_unpaid"]) > 0:
			worker_voice = "NC %d in promised wages remained unpaid. The worker is not a line item that vanishes with the shopkeeper's death." % int(wage_claim["wages_unpaid"])
		voices.append({"speaker":"The market assistant's account","text":worker_voice})
	var customer_case: Dictionary = MarketCustomerReceipts.snapshot(self).get("oldest_unresolved",{})
	if not customer_case.is_empty():
		voices.append({"speaker":"An Old Market buyer","text":
			"A sale was paid for, then a question about one parcel remained unanswered. The market records a concern, not a judicial finding of fault."})
	# These recollections exist only if the protagonist actually pursued
	# a later personal thread. A missed chapter produces no fake witness.
	var seen_later: Array = s.get("seen_events",[])
	if seen_later.has("later_worker_hours"):
		voices.append({"speaker":"A family wage-book reader",
			"text":"An old shift register survived. It still does not agree with every account of who sustained the household."})
	if seen_later.has("later_trader_claim"):
		voices.append({"speaker":"A market buyer who kept a receipt",
			"text":"The warehouse claim outlived its first traders. People remember the boxes differently from the official invoices."})
	if seen_later.has("later_civil_witness"):
		voices.append({"speaker":"A clerk's private archive",
			"text":"Three versions of the council minute survive. The people who signed them did not all have equal power to refuse."})
	if seen_later.has("later_three_archives"):
		voices.append({"speaker":"An independent newspaper archivist",
			"text":"The published record retained competing dates and witnesses. It was never proof that one life had been right."})
	var legacy_flags: Dictionary = s.get("flags",{})
	if bool(legacy_flags.get("cont_later_final_letter_account",false)):
		voices.append({"speaker":"A younger family member",
			"text":"They left a letter describing a choice they could not completely defend. We argued about it after reading."})
	elif bool(legacy_flags.get("cont_later_final_letter_release",false)):
		voices.append({"speaker":"The people who inherited the box",
			"text":"They gave us the documents and did not decide what we would keep. We disagreed."})
	elif bool(legacy_flags.get("cont_later_final_letter_private",false)):
		voices.append({"speaker":"A closed family archive",
			"text":"The papers were not explained. Silence left decisions to those who remained."})
	voices.append({"speaker":"The record closes", "text":"There is no universal score for the worth of a human life."})
	s["life"]["legacy"] = {"name":s["player"]["name"], "age":s["player"]["age"], "week":s["week"], "cause":cause, "voices":voices,
		"net_cash":int(s["stats"]["money"])-int(s["stats"]["debt"]), "dependents":bond["dependents"],
		"outstanding_supplier_claim":supplier_claim,
		"disputed_supplier_record":disputed_supplier,
		"outstanding_worker_wages":wage_claim,
		"unresolved_customer_question":customer_case.duplicate(true)}

func family_choice(kind: String) -> String:
	if not is_alive() or str(s["district"]) != "home":
		return "You must be alive and at home to make this decision."
	var bonds: Dictionary = s["life"]["bonds"]
	var cost := 220 if kind == "guardian" else (145 if kind == "school" else 45)
	var time := 2 if kind == "guardian" else 1
	if not _can_act(time) or int(s["stats"]["money"]) < cost:
		return "You do not have enough money or time."
	if kind == "guardian" and (int(s["player"]["age"]) < 25 or int(bonds["dependents"]) >= 3):
		return "Guardianship is not available in these circumstances."
	if kind == "school" and int(bonds["dependents"]) == 0:
		return "No dependent needs schooling."
	if kind == "care" and int(bonds["dependents"]) == 0 and str(bonds["partner"]) == "":
		return "There is nobody in your care."
	if not ["guardian", "school", "care"].has(kind):
		return "Unknown family choice."
	s["focus"] -= time
	_effects({"money":-cost, "energy":-1})
	_ledger("Family: " + kind, -cost)
	if kind == "guardian":
		bonds["dependents"] += 1
		_effects({"family":2,"stress":4})
		_remember("You accepted responsibility for a younger relative.", "relationship")
	elif kind == "school":
		bonds["education_weeks"] += 1
		_effects({"family":1})
		_remember("You invested in another person's education.", "relationship")
	else:
		bonds["care_weeks"] += 1
		_effects({"family":2,"stress":-3})
		_remember("You made room for family at the cost of other opportunities.", "relationship")
	save_game()
	return "Your choice is part of this household's history."

func commit_partner(id: String) -> String:
	if not is_alive() or not lifetime.get("partnerable_ids", []).has(id):
		return "That commitment is unavailable."
	if int(s["player"]["age"]) < 23 or str(s["life"]["bonds"]["partner"]) != "" or int(s["relations"].get(id,0)) < 4 or not _can_act(2):
		return "More trust, maturity, or free time is required."
	if not s["npcs"].has(id) or s["npcs"][id]["district"] != s["district"]:
		return "Visit the person first."
	s["focus"] -= 2
	s["life"]["bonds"]["partner"] = id
	_effects({"stress":-3,"family":2})
	_remember("A partnership began. The obligations are shared, as are the years.", "relationship")
	save_game()
	return "The partnership began."

func end_partnership() -> String:
	var id: String = str(s.get("life", {}).get("bonds", {}).get("partner", ""))
	if id == "" or not _can_act(1):
		return "That choice is unavailable."
	s["focus"] -= 1
	s["life"]["bonds"]["partner"] = ""
	s["relations"][id] = clampi(int(s["relations"].get(id,0))-5,-20,20)
	_effects({"stress":9,"family":-3})
	_remember("Your partnership ended. The shared history remains.", "relationship")
	save_game()
	return "The partnership ended."

func advance_weeks(weeks: int, work_routine: bool) -> String:
	if not is_alive() or s.get("active_event", "") != "" or weeks < 1 or weeks > 52:
		return "Cannot advance at this time."
	var count := 0
	for i in range(weeks):
		if work_routine and str(s["finance"].get("job_id", "")) != "":
			var job := _find_option(job_options(), str(s["finance"]["job_id"]))
			if not job.is_empty() and str(s["district"]) == str(job["place"]) and _can_act(int(job["time"])) and int(s["stats"]["energy"]) >= int(job["energy"]):
				work_shift()
		end_week()
		count += 1
		if not is_alive() or not available_events().is_empty() or s["life"]["milestones"].has(int(s["player"]["age"])) and (int(s["week"])-1) % 52 == 0:
			break
	save_game()
	return "%d weeks passed. Some choices may no longer be available." % count
