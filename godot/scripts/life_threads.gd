extends RefCounted
class_name LifeThreads
## Stage 14: a voluntary, finite-life playable path through existing
## economic, civic and relationship actions. Never awards money, time,
## moral points or manufactured story endings. Save is additive and can
## be ignored entirely; LifeState remains the single source of truth.
const TRACKS := {
	"livelihood":"Livelihood: buying, selling, surviving the next bill",
	"civic":"Civic work: a petition and its uncertain answer",
	"neighbors":"People: trust, limited time and other people's lives"
}
const MAX_LOG := 12

var life: LifeState

func _init(game: LifeState) -> void:
	life = game

func active() -> Dictionary:
	var current: Variant = life.s.get("life_thread",{})
	return current if current is Dictionary else {}

func _snapshot() -> Dictionary:
	var state: Dictionary = life.s
	var street: Dictionary = state.get("street",{})
	var civic: Dictionary = street.get("civic",{})
	return {"week":int(state.get("week",1)),
		"cash":int(state.get("stats",{}).get("money",0)),
		"time":int(state.get("focus",0)),
		"orders":int(street.get("orders",0)),
		"units_sold":int(street.get("units_sold",0)),
		"supporters":int(civic.get("supporters",0)),
		"petitions":int(civic.get("petitions",0)),
		"responses":(civic.get("responses",[]) as Array).size(),
		"credit_terms":str(state.get("city",{}).get("market_society",{}).get("credit_terms","ordinary"))}

func select_track(key: String) -> bool:
	if not TRACKS.has(key) or not life.is_alive():
		return false
	var snapshot := _snapshot()
	var progress := {
		"track":key,"title":TRACKS[key],"begin":snapshot,
		"stage":0,"completed":false,"met_people":[],"petition_id":0,
		"entries":[],"started_week":snapshot["week"],
		"last_cost":"No commitment recorded yet."
	}
	life.s["life_thread"] = progress
	_note(progress,"Week %d: You chose what to pay attention to. No rewards were created." % int(snapshot["week"]))
	life.save_game()
	return true

func clear_track() -> void:
	if life.s.has("life_thread"):
		life.s.erase("life_thread")
		life.save_game()

func _note(progress: Dictionary, description: String) -> void:
	var log: Array = progress.get("entries",[])
	log.push_front(description)
	if log.size() > MAX_LOG:
		log.resize(MAX_LOG)
	progress["entries"] = log

func _step(progress: Dictionary, next_stage: int, message: String) -> void:
	if int(progress["stage"]) >= next_stage:
		return
	progress["stage"] = next_stage
	_note(progress,message)
	if next_stage >= 3:
		progress["completed"] = true
		_note(progress,"Path completed. Life carries on; this grants no cash, time or moral score.")

func _advance() -> void:
	var p := active()
	if p.is_empty() or bool(p.get("completed",false)):
		return
	var snap := _snapshot()
	var base: Dictionary = p["begin"]
	var step: int = int(p["stage"])
	var path: String = str(p["track"])
	if path == "livelihood":
		if step == 0 and int(snap["orders"]) > int(base["orders"]):
			_step(p,1,"You invested in stock. Time and savings were spent before demand was known.")
		elif step == 1 and int(snap["units_sold"]) > int(base["units_sold"]):
			_step(p,2,"Actual customers bought goods. Receipts and profit are not the same thing.")
		elif step == 2 and int(snap["week"]) > int(base["week"]):
			_step(p,3,"Another week brought household costs and shifting trade conditions.")
	elif path == "civic":
		if step == 0 and int(snap["supporters"]) > int(base["supporters"]):
			_step(p,1,"People signed. Convincing neighbors takes time, not moral certainty.")
		elif step == 1 and int(snap["petitions"]) > int(base["petitions"]):
			p["petition_id"] = int(snap["petitions"])
			_step(p,2,"Petition #%d entered a real eight-week administrative queue. No favorable answer is promised." % int(p["petition_id"]))
		elif step == 2:
			var history: Array = life.s.get("street",{}).get("civic",{}).get("responses",[])
			for verdict in history:
				if int(verdict.get("id",-1)) == int(p.get("petition_id",0)) and 						int(p.get("petition_id",0)) > int(base["petitions"]):
					_step(p,3,"The council %s hearing for petition #%d. Your costs cannot be recovered." %
						["granted a" if bool(verdict.get("granted",false)) else "declined a",
						int(p["petition_id"])])
					break
	elif path == "neighbors":
		var contacts: Array = p.get("met_people",[])
		if step == 0 and contacts.size() >= 1:
			_step(p,1,"A first conversation cost part of your week. The response was not guaranteed.")
		elif step == 1 and contacts.size() >= 2:
			_step(p,2,"Two different residents have heard you. Neither is bound to support you.")
		elif step == 2 and int(snap["week"]) > int(base["week"]):
			_step(p,3,"A new week has passed. Residents still follow their own schedules.")
	life.s["life_thread"] = p

func action_result(action: String, npc_id: String, before: Dictionary, response: String) -> void:
	var p := active()
	if p.is_empty() or not life.is_alive():
		return
	var now := _snapshot()
	var change_cash: int = int(now["cash"])-int(before.get("cash",now["cash"]))
	var change_time: int = int(now["time"])-int(before.get("time",now["time"]))
	var recognized := change_time < 0 or change_cash != 0 or 			int(now["orders"]) != int(before.get("orders",now["orders"])) or 			int(now["petitions"]) != int(before.get("petitions",now["petitions"]))
	if not recognized:
		return
	var display: String = action.replace("_"," ")
	p["last_cost"] = "%s: NC %+d, time %+d" % [display,change_cash,change_time]
	_note(p,"W%d • %s • NC %+d • time %+d • %s" % [
		int(now["week"]),display,change_cash,change_time,response.substr(0,88)])
	if str(p["track"]) == "neighbors" and ["listen","request","challenge"].has(action):
		var met: Array = p.get("met_people",[])
		if npc_id != "" and not met.has(npc_id):
			met.append(npc_id)
			p["met_people"] = met
	life.s["life_thread"] = p
	_advance()
	life.save_game()

func week_result(before: Dictionary, response: String) -> void:
	var p := active()
	if p.is_empty():
		return
	var now := _snapshot()
	if int(now["week"]) <= int(before.get("week",now["week"])):
		return
	_note(p,"W%d • %s • NC %+d • trade credit: %s" % [
		int(now["week"]),response,
		int(now["cash"])-int(before.get("cash",now["cash"])),str(now["credit_terms"])])
	p["last_cost"] = "Week advanced: NC %+d including household expenses and other changes." % (
		int(now["cash"])-int(before.get("cash",now["cash"])))
	life.s["life_thread"] = p
	_advance()
	life.save_game()

func refresh() -> void:
	var current := active()
	if current.is_empty():
		return
	var prior: int = int(current.get("stage",0))
	_advance()
	if int(active().get("stage",0)) != prior:
		life.save_game()

func _location_hint(district: String) -> String:
	return "Here in %s." % district if str(life.s.get("district","")) == district else 		"Travel to %s (real travel fare/time applies)." % district.capitalize()

func guidance() -> Dictionary:
	var p := active()
	if p.is_empty():
		return {"title":"Choose a life thread","body":
			"Pick one optional path: trade, civic action or relationships.\n" +
			"Actions, costs and consequences use the existing game. You can switch or ignore this."}
	var step: int = int(p["stage"])
	var track: String = str(p["track"])
	var title := str(p["title"])
	var body := ""
	if bool(p.get("completed",false)):
		body = "Three lived milestones observed. There is no quest reward or moral score.\n" + 			"Switch tracks to explore a different opportunity cost."
	elif track == "livelihood":
		if step == 0:
			body = "1/3 Buy eight basic or quality goods from a real market trader.\n" + 				_location_hint("market") + " Cash and time are spent before demand is known."
		elif step == 1:
			body = "2/3 Return to the vendor/cooperative and try selling stock.\n" + 				_location_hint("market") + " Receipts depend on real demand and credit conditions."
		else:
			body = "3/3 Advance a week. Compare sales to actual household costs.\n" + 				"Unsold goods may deteriorate. NPCs negotiate credit without your permission."
	elif track == "civic":
		if step == 0:
			body = "1/3 Visit Civic Square, convince some residents to support a petition.\n" + 				_location_hint("civic")
		elif step == 1:
			body = "2/3 Collect 12 total signatures, then file a petition (NC 100 and 2 time).\n" + 				_location_hint("civic") + " Your effort can be refused."
		else:
			body = "3/3 Watch the actual administration process your petition (up to 8 weeks).\n" + 				"The council may decline it. Household bills continue during the wait."
	else:
		if step == 0:
			body = "1/3 Speak with one present person. Listening, requesting and challenging differ.\n" + 				"Approach a named resident; their location and time availability matter."
		elif step == 1:
			body = "2/3 Meet a different resident. A conversation usually costs one time.\n" + 				"Not every person is in the same district or available every week."
		else:
			body = "3/3 Let a week pass. People act independently and relationships endure.\n" + 				"You cannot speak to everyone indefinitely in the same week."
	var notes: Array = p.get("entries",[])
	var latest: String = str(notes[0]) if not notes.is_empty() else ""
	return {"title":title,"body":body,
		"stage":step,"completed":bool(p.get("completed",false)),
		"last_cost":str(p.get("last_cost","")),
		"latest":latest,"started_week":int(p.get("started_week",1)),
		"entries":notes.duplicate(true)}
