extends RefCounted
class_name LifeState

# The 3D Godot shell reads the same canonical JSON as the standalone browser lab.
# Godot implementation intentionally covers the Stage-1 core, not all browser economics yet.
const SAVE_PATH := "user://life_foundation.json"
var world: Dictionary = {}
var events: Dictionary = {}
var actions: Dictionary = {}
var s: Dictionary = {}

func _init() -> void:
	world = _read("res://data/world.json")
	events = _read("res://data/events.json")
	actions = _read("res://data/actions.json")
	if not load_game():
		new_game("Amani", "working")

func _read(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("Cannot load game data: " + path)
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Invalid JSON: " + path)
		return {}
	return parsed

func new_game(player_name: String, background_id: String) -> void:
	var origin: Dictionary = world.get("backgrounds", [{}])[0]
	for option in world.get("backgrounds", []):
		if option.get("id", "") == background_id:
			origin = option
			break
	var rel: Dictionary = {}
	for npc in world.get("cast", []):
		rel[npc["id"]] = npc.get("starting_relationship", 0)
	s = {
		"schema_version": 1,
		"seed": 239012,
		"player": {"name":player_name.strip_edges().substr(0, 32),"background_id":origin.get("id","working"),"age":22},
		"week": 1, "district":"home", "focus":5, "max_focus":5,
		"stats": {"money":origin.get("money",750),"education":origin.get("education",0),"network":origin.get("network",1),
			"trust":origin.get("trust",1),"family":origin.get("family",2),"influence":0,"energy":8,"debt":0,
			"career_experience":0,"enterprise_experience":0,"press_experience":0,"civic_experience":0},
		"flags":{},"relations":rel,"seen_events":[],"active_event":"","log":[],
	}
	save_game()

func save_game() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(s, "  "))

func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var value: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if typeof(value) != TYPE_DICTIONARY:
		return false
	if value.get("schema_version", -1) != 1 or not value.has("player") or not value.has("stats"):
		return false
	s = value
	return true

func location() -> Dictionary:
	for d in world.get("districts", []):
		if d["id"] == s.get("district", "home"):
			return d
	return {}

func travel(district_id: String) -> void:
	for d in world.get("districts", []):
		if d["id"] == district_id:
			s["district"] = district_id
			save_game()
			return

func available_actions() -> Array:
	var found: Array = []
	for action in actions.get("actions", []):
		if action.get("place", "") == s.get("district", "home"):
			found.append(action)
	return found

func available_events() -> Array:
	var found: Array = []
	for evt in events.get("events", []):
		if evt.get("location", "") != s.get("district", ""):
			continue
		if s["week"] < evt.get("min_week", 0) or s["week"] > evt.get("max_week", 99999):
			continue
		if s["seen_events"].has(evt.get("id", "")):
			continue
		found.append(evt)
	return found

func can_afford(requirements: Dictionary) -> bool:
	for key in requirements:
		if int(s["stats"].get(key, 0)) < int(requirements[key]):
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
				s["relations"][person] = int(s["relations"].get(person, 0)) + int(value[person])
		else:
			s["stats"][key] = int(s["stats"].get(key, 0)) + int(value)
	s["stats"]["energy"] = clampi(int(s["stats"]["energy"]), 0, 10)
	if int(s["stats"]["money"]) < 0:
		s["stats"]["debt"] -= int(s["stats"]["money"])
		s["stats"]["money"] = 0

func _remember(message: String) -> void:
	s["log"].push_front({"week":s["week"],"age":s["player"]["age"],"text":message})
	if s["log"].size() > 240:
		s["log"].resize(240)

func take_action(action_id: String) -> String:
	for action in available_actions():
		if action["id"] != action_id:
			continue
		if s["focus"] < action["cost"]:
			return "Not enough time this week."
		if s["stats"]["energy"] <= 0 and action_id != "rest":
			return "You need to rest."
		if not can_afford(action.get("requirements", {})):
			return "You do not currently meet the requirements."
		s["focus"] -= action["cost"]
		_effects(action.get("effects", {}))
		var outcome := "You chose: " + action["label"] + "."
		if action.has("random"):
			var rolls: Dictionary = action["random"]
			var won := _roll() < float(rolls["win_chance"])
			_effects(rolls["on_win"] if won else rolls["on_lose"])
			outcome += " The venture sold through." if won else " The stock sold poorly."
		_remember(outcome)
		save_game()
		return outcome
	return "That action is not available here."

func open_event(event_id: String) -> bool:
	for evt in available_events():
		if evt["id"] == event_id:
			s["active_event"] = event_id
			save_game()
			return true
	return false

func active_event() -> Dictionary:
	for evt in events.get("events", []):
		if evt["id"] == s.get("active_event", ""):
			return evt
	return {}

func event_choice(choice_id: String) -> String:
	var evt := active_event()
	for choice in evt.get("choices", []):
		if choice["id"] != choice_id:
			continue
		if not can_afford(choice.get("requirements", {})):
			return "You do not currently meet the requirements."
		_effects(choice.get("effects", {}))
		s["seen_events"].append(evt["id"])
		s["active_event"] = ""
		_remember(evt["title"] + ": " + choice["text"] + " " + choice["followup"])
		save_game()
		return choice["followup"]
	return "This choice is unavailable."

func _roll() -> float:
	# Deterministic, platform-independent linear congruential generator.
	s["seed"] = (int(s["seed"]) * 48271) % 2147483647
	return float(s["seed"]) / 2147483647.0

func end_week() -> String:
	if s.get("active_event", "") != "":
		return "Resolve your conversation first."
	s["week"] += 1
	s["player"]["age"] = 22 + floori(float(s["week"]-1)/52.0)
	s["focus"] = 5
	var expenses := 125 + floori(float(s["week"]-1)/7.0)*9
	_effects({"money": -expenses, "energy":3})
	if s["stats"]["debt"] > 0:
		var interest := maxi(1, ceili(float(s["stats"]["debt"])*0.014))
		s["stats"]["debt"] += interest
	if s["week"] > 3 and _roll() < 0.105:
		if _roll() < 0.5:
			_effects({"money":145})
			_remember("An unexpected paid assignment appears.")
		else:
			_effects({"money":-75})
			_remember("Unanticipated living costs arrive.")
	if s["flags"].get("invested_stock", false) and not s["flags"].get("stock_resolved", false) and s["week"] >= 17:
		var profit := _roll() < 0.57
		_effects({"money":780 if profit else 160})
		s["flags"]["stock_resolved"] = true
		_remember("The investment paid off." if profit else "The stock cleared below cost.")
	if s["flags"].get("contract_applied", false) and not s["flags"].get("contract_resolved", false) and s["week"] >= 9:
		var odds := 0.65 if s["flags"].get("paid_fee", false) else 0.37
		var awarded := _roll() < odds
		if awarded:
			_effects({"money":580,"network":1})
		s["flags"]["contract_resolved"] = true
		_remember("Your small corridor contract was awarded." if awarded else "Your application was declined.")
	_remember("Week %d begins. Household costs: NC %d." % [s["week"], expenses])
	save_game()
	return "Week %d begins. Household costs: NC %d." % [s["week"], expenses]