extends RefCounted
class_name NPCReciprocity
## A favor genuinely granted by LifeState creates a *bounded* relationship
## expectation. No moral score, spawned items, duplicated wages or hidden
## quest payments. Non-3D dashboard and 3D share one canonical saved state.

const COST_NC := 45
const COST_FOCUS := 1
const DUE_WEEKS := 3
const MAX_HISTORY := 24
const INTRODUCTION_COOLDOWN_WEEKS := 8

static func ensure(state: Dictionary) -> void:
	if not state.has("social_reciprocity") or 			not (state["social_reciprocity"] is Dictionary):
		state["social_reciprocity"] = {"open":{}, "history":[]}
	var ledger: Dictionary = state["social_reciprocity"]
	if not ledger.has("open") or not (ledger["open"] is Dictionary):
		ledger["open"] = {}
	if not ledger.has("history") or not (ledger["history"] is Array):
		ledger["history"] = []

static func pending(state: Dictionary, id: String) -> Dictionary:
	ensure(state)
	var record: Dictionary = state["social_reciprocity"]["open"].get(id,{})
	return record.duplicate(true)

static func request_availability(state: Dictionary, id: String) -> String:
	ensure(state)
	if state["social_reciprocity"]["open"].has(id):
		return "An earlier introduction remains unsettled."
	for item in state["social_reciprocity"]["history"]:
		if str(item.get("npc_id","")) == id and 				int(state.get("week",0))-int(item.get("week",-100)) < INTRODUCTION_COOLDOWN_WEEKS:
			return "This contact cannot arrange another introduction so soon."
	return ""

static func offer(state: Dictionary, id: String) -> bool:
	ensure(state)
	if not state.get("npcs",{}).has(id) or 			state["social_reciprocity"]["open"].has(id):
		return false
	var week: int = int(state.get("week",1))
	state["social_reciprocity"]["open"][id] = {
		"npc_id":id,"given_week":week,"due_week":week+DUE_WEEKS,
		"cost_nc":COST_NC,"cost_focus":COST_FOCUS,
		"status":"outstanding"
	}
	return true

static func availability(state: Dictionary, id: String) -> String:
	ensure(state)
	if not state.get("life",{}).get("alive",true):
		return "This life has ended."
	if not state.get("social_reciprocity",{}).get("open",{}).has(id):
		return "There is no outstanding introduction to reciprocate."
	if str(state.get("active_event","")) != "":
		return "Finish your current story conversation first."
	if not state.get("npcs",{}).has(id):
		return "This contact no longer exists."
	if str(state["npcs"][id].get("district","")) != str(state.get("district","")):
		return "This person is in another district."
	if int(state.get("focus",0)) < COST_FOCUS:
		return "Not enough time this week."
	if int(state.get("stats",{}).get("money",0)) < COST_NC:
		return "Not enough cash to cover NC %d." % COST_NC
	return ""

static func _history(ledger: Dictionary, entry: Dictionary) -> void:
	var entries: Array = ledger["history"]
	entries.push_front(entry)
	if entries.size() > MAX_HISTORY:
		entries.resize(MAX_HISTORY)

static func repay(state: Dictionary, id: String) -> String:
	var blocked := availability(state,id)
	if blocked != "":
		return blocked
	var ledger: Dictionary = state["social_reciprocity"]
	var promise: Dictionary = ledger["open"][id]
	state["focus"] = int(state["focus"])-COST_FOCUS
	state["stats"]["money"] = int(state["stats"]["money"])-COST_NC
	var before_trust: int = int(state["relations"].get(id,0))
	state["relations"][id] = clampi(before_trust+2,-20,20)
	ledger["open"].erase(id)
	_history(ledger,{"npc_id":id,"status":"repaid",
		"week":int(state["week"]),"given_week":int(promise["given_week"]),
		"cash_delta":-COST_NC,"focus_delta":-COST_FOCUS,
		"relation_delta":int(state["relations"][id])-before_trust})
	return "You set aside NC %d and one time unit to help with the introduction you received. Their trust grows, but your other obligations remain." % COST_NC

static func advance(state: Dictionary) -> Array[String]:
	ensure(state)
	var ledger: Dictionary = state["social_reciprocity"]
	var week: int = int(state.get("week",1))
	var results: Array[String] = []
	for key in ledger["open"].keys().duplicate():
		var id: String = str(key)
		var promise: Dictionary = ledger["open"][id]
		if week < int(promise.get("due_week",week+1)):
			continue
		var before: int = int(state.get("relations",{}).get(id,0))
		state["relations"][id] = clampi(before-1,-20,20)
		_history(ledger,{"npc_id":id,"status":"elapsed",
			"week":week,"given_week":int(promise.get("given_week",0)),
			"cash_delta":0,"focus_delta":0,
			"relation_delta":int(state["relations"][id])-before})
		ledger["open"].erase(id)
		results.append("%s's introduction was not reciprocated before the promised interval ended. They adjust their expectations." % id.capitalize())
	return results
