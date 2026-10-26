extends SceneTree
## Stage 8 finite-life economy soak: four simulated years with the SAME
## source-of-truth LifeState, preserving stories/careers/NPC/world signals.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(detail: String) -> void:
	push_error("STAGE8 LIFE SOAK FAIL: " + detail)
	quit(1)

func _verify() -> void:
	var life := LifeState.new()
	life.new_game("Extended-Life QA", "working")
	life.travel("market")
	var start_week: int = int(life.s["week"])
	var successful_weeks := 0
	var earliest_end := -1
	var floor_price := float(life.s["economy"]["price_index"])
	for i in range(208):
		if not life.is_alive():
			earliest_end = int(life.s["week"])
			break
		if str(life.s.get("active_event","")) != "":
			_fail("The simulation is blocked by an unresolvable conversation after " + str(i) + " weeks.")
			return
		var before: int = int(life.s["week"])
		var reply := life.end_week()
		if not reply.begins_with("Week ") or int(life.s["week"]) != before + 1:
			_fail("Weekly economy stopped advancing at week " + str(before))
			return
		successful_weeks += 1
		var inflation_price := float(life.s["economy"]["price_index"])
		if is_nan(inflation_price) or is_inf(inflation_price) or inflation_price < floor_price:
			_fail("Economic price index became invalid or silently deflated outside rules.")
			return
		floor_price = inflation_price
		var market: Dictionary = life.s.get("city",{}).get("market_society",{})
		if not ["ordinary","tight"].has(str(market.get("credit_terms",""))):
			_fail("Autonomous NPC negotiations yielded invalid market policy.")
			return
		if market.get("signals",[]).size() > 20:
			_fail("Autonomous decision ledger exceeded the cap.")
			return
		if int(market.get("last_week",0)) != int(life.s["week"]):
			_fail("NPC-to-NPC life simulation missed a week.")
			return
		if int(life.s["focus"]) != int(life.s["max_focus"]):
			_fail("Career and household weekly time was not reset.")
			return
		if i % 26 == 0:
			# Re-enter a real district across simulated economic cycles,
			# while respecting the canonical state and saved transactions.
			life.travel_with_cost("market",true) if str(life.s["district"]) != "market" else ""
	if successful_weeks < 52:
		_fail("A full game year could not be simulated.")
		return
	if earliest_end < 0 and int(life.s["player"]["age"]) < 25:
		_fail("The player did not age through four simulated years.")
		return
	var saved := LifeState.new()
	if int(saved.s["week"]) != int(life.s["week"]) or 			saved.s["player"]["age"] != life.s["player"]["age"] or 			saved.s["stats"]["money"] != life.s["stats"]["money"]:
		_fail("Multi-year time/cash and age state failed save/reload.")
		return
	if str(saved.s["city"]["market_society"]["credit_terms"]) != 			str(life.s["city"]["market_society"]["credit_terms"]):
		_fail("NPC society memory was lost across the multi-year save.")
		return
	print("STAGE8 LIFE SOAK PASS: %d weeks, age %d, %d signals, persisted economy." % [
		successful_weeks,int(saved.s["player"]["age"]),
		saved.s["city"]["market_society"]["signals"].size()])
	quit(0)
