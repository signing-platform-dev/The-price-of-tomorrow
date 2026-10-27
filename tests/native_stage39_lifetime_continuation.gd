extends SceneTree
## Stage 39 source acceptance: four divergent harbor aftermaths, three
## starting-household histories, delayed reconvergence, lifetime legacy.
## Godot execution still required; this script is not self-certifying.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(why: String) -> void:
	push_error("STAGE39 FAIL: " + why)
	quit(1)

func _has(available: Array, wanted: String) -> bool:
	for evt in available:
		if str(evt.get("id","")) == wanted:
			return true
	return false

func _verify() -> void:
	var control := LifeState.new()
	control.new_game("Stage39 Annals","working")
	var ids: Dictionary = {}
	var added := 0
	for evt in control.events.get("events",[]):
		if not str(evt.get("id","")).begins_with("later_"):
			continue
		added += 1
		var eid: String = str(evt.get("id",""))
		if ids.has(eid) or evt.get("arc","") != "life" or evt.get("choices",[]).size() != 3:
			_fail("Authored continuation IDs, routes or three genuine choices are invalid: "+eid)
			return
		ids[eid] = true
	if added != 16:
		_fail("Expected 16 newly authored, distinct lifetime stories.")
		return
	# Exactly the existing working-class background may access its own
	# early-life wage/clinic history. Preview reads may not affect luck/cash.
	control.s["player"]["age"] = 24
	control.s["week"] = 105
	control.s["district"] = "home"
	var snapshot: String = JSON.stringify(control.s)
	var available: Array = control.available_events()
	if not _has(available,"later_worker_clinic") or \
			_has(available,"later_trader_crate") or \
			_has(available,"later_civil_page") or \
			_has(available,"later_after_split") or \
			JSON.stringify(control.s) != snapshot:
		_fail("Starting background or unresolved harbor advertised a false story or mutated the life.")
		return
	var first_cash: int = int(control.s["stats"]["money"])
	var first_focus: int = int(control.s["focus"])
	var first_seed: int = int(control.s["seed"])
	if not control.open_event("later_worker_clinic"):
		_fail("Actual worker-origin conversation could not open.")
		return
	var first: String = control.event_choice("records")
	if first.is_empty() or control.s["active_event"] != "" or \
			not control.s["seen_events"].has("later_worker_clinic") or \
			not bool(control.s["flags"].get("cont_later_worker_clinic_records",false)) or \
			int(control.s["stats"]["money"]) != first_cash or \
			int(control.s["focus"]) != first_focus-2 or \
			int(control.s["seed"]) != first_seed or \
			control.s["life"]["story_choices"].size() < 1:
		_fail("Choosing the worker-origin story failed saved, source-conserved one-way consequences.")
		return
	var after_first: String = JSON.stringify(control.s)
	if control.open_event("later_worker_clinic") or JSON.stringify(control.s) != after_first:
		_fail("Finished story replayed or edited a permanent past choice.")
		return
	var loaded := LifeState.new()
	if not loaded.s["seen_events"].has("later_worker_clinic") or \
			not bool(loaded.s["flags"].get("cont_later_worker_clinic_records",false)) or \
			int(loaded.s["stats"]["money"]) != first_cash:
		_fail("A recorded lifetime chapter did not survive real save/reload.")
		return
	loaded.s["player"]["age"] = 35
	loaded.s["week"] = 700
	loaded.s["district"] = "market"
	if not _has(loaded.available_events(),"later_worker_hours") or \
			_has(loaded.available_events(),"later_trader_claim"):
		_fail("Delayed worker consequence or other household's future was unlocked incorrectly.")
		return
	if not loaded.open_event("later_worker_hours"):
		_fail("Second-act dependent wage-history encounter missing.")
		return
	loaded.event_choice("settle")
	if not loaded.s["seen_events"].has("later_worker_hours"):
		_fail("The worker household's second act failed to persist.")
		return
	loaded.s["player"]["age"] = 57
	loaded.s["week"] = 1900
	loaded.s["district"] = "home"
	if not _has(loaded.available_events(),"later_worker_account"):
		_fail("A decades-later home reckoning was not connected to prior lived events.")
		return
	loaded.open_event("later_worker_account")
	loaded.event_choice("record")
	var legacy_cash_before: int = int(loaded.s["stats"]["money"])
	loaded._complete_life("the close of a tested finite life")
	var wage_voice := false
	for voice in loaded.s["life"]["legacy"].get("voices",[]):
		if str(voice.get("speaker","")) == "A family wage-book reader":
			wage_voice = true
	if not wage_voice or loaded.is_alive() or \
			int(loaded.s["stats"]["money"]) != legacy_cash_before or \
			not loaded.available_events().is_empty():
		_fail("The last-life archive erased specific earlier testimony or minted cash.")
		return
	# Other backgrounds have their own opening, not inherited jobs or
	# permanently forced career classes.
	for pair in [
		{"background":"trade","place":"market","story":"later_trader_crate"},
		{"background":"civil","place":"civic","story":"later_civil_page"}]:
		var life := LifeState.new()
		life.new_game("Stage39 Origins",str(pair["background"]))
		life.s["player"]["age"] = 24
		life.s["week"] = 105
		life.s["district"] = str(pair["place"])
		if not _has(life.available_events(),str(pair["story"])) or \
				_has(life.available_events(),"later_worker_clinic"):
			_fail("Another starting household cannot reach its distinct family history.")
			return
	# Harbor decisions do not collapse into one approved public verdict.
	var outcomes: Array = [
		{"id":"audited_continuation","place":"civic","event":"later_after_audit","choice":"claims"},
		{"id":"suspension","place":"market","event":"later_after_pause","choice":"mutual"},
		{"id":"rapid_completion","place":"harbor","event":"later_after_road","choice":"name"},
		{"id":"fractured_compromise","place":"home","event":"later_after_split","choice":"school"}]
	var all_outcome_events: Array = []
	for option in outcomes:
		all_outcome_events.append(str(option["event"]))
	for outcome in outcomes:
		var route := LifeState.new()
		route.new_game("Stage39 Aftermath", "working")
		route.s["player"]["age"] = 24
		route.s["week"] = 109
		route.s["district"] = str(outcome["place"])
		route.s["story"]["outcome"] = str(outcome["id"])
		var route_snapshot: String = JSON.stringify(route.s)
		var choices: Array = route.available_events()
		if not _has(choices,str(outcome["event"])) or JSON.stringify(route.s) != route_snapshot:
			_fail("A real harbor resolution did not open its matching aftermath without mutation.")
			return
		for other in all_outcome_events:
			if other != str(outcome["event"]) and _has(choices,other):
				_fail("A different harbor verdict's aftermath leaked into this life.")
				return
		var saved_outcome: String = str(route.s["story"]["outcome"])
		var money: int = int(route.s["stats"]["money"])
		if not route.open_event(str(outcome["event"])):
			_fail("The matching post-harbor conversation was not actionable.")
			return
		var note: String = route.event_choice(str(outcome["choice"]))
		var tag: String = "cont_"+str(outcome["event"])+"_"+str(outcome["choice"])
		if note.is_empty() or not bool(route.s["flags"].get(tag,false)) or \
				str(route.s["story"]["outcome"]) != saved_outcome or \
				int(route.s["stats"]["money"]) > money:
			_fail("Post-harbor decisions erased the voted resolution or minted unsupported cash.")
			return
		if str(outcome["id"]) == "fractured_compromise":
			route.s["player"]["age"] = 45
			route.s["week"] = 1200
			route.s["district"] = "home"
			if not _has(route.available_events(),"later_shared_roof"):
				_fail("Housing testimony was not conditionally awakened by a prior actual choice.")
				return
	# The personal final letter requires real old age; it is not
	# a surprise quest in youth and has no promise of an inherited estate.
	var old := LifeState.new()
	old.new_game("Stage39 Old Age","working")
	old.s["player"]["age"] = 76
	old.s["week"] = 3001
	old.s["district"] = "home"
	if not _has(old.available_events(),"later_final_letter"):
		_fail("Late-life reckoning could not occur in a finite lifetime.")
		return
	old.open_event("later_final_letter")
	old.event_choice("account")
	var old_money: int = int(old.s["stats"]["money"])
	old._complete_life("ordinary old age")
	var letter := false
	for voice in old.s["life"]["legacy"].get("voices",[]):
		if str(voice.get("speaker","")) == "A younger family member":
			letter = true
	if not letter or int(old.s["stats"]["money"]) != old_money:
		_fail("The late-life letter was not carried into contradictory legacy voices.")
		return
	print("STAGE39 PASS: 16 multi-decade stories, 48 choices, three household routes,")
	print("four diverging harbor verdicts, late-life delayed threads, permanence and no free cash.")
	quit(0)
