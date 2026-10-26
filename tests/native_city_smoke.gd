extends SceneTree
# Stage 5D smoke: native travel fare/time, authored vignettes, irreversible outcomes.
func _initialize() -> void:
	var life := LifeState.new()
	life.new_game("Native Citizen", "working")
	assert(int(life.s["schema_version"]) == 8, "Native schema should be eight")
	assert(life.city_rules.get("encounters", []).size() == 12)
	var first := life.city_encounter()
	assert(first.get("id", "") == "home_ward")
	var response := life.city_choice("home_ward", "accompany")
	assert(response.length() > 20)
	assert(int(life.s["focus"]) == 4)
	assert(life.s["city"]["seen"].has("home_ward"))
	var again := life.city_choice("home_ward", "accompany")
	assert(again == "Conversation unavailable.")
	var trip := life.travel_with_cost("market", false)
	assert(trip.begins_with("Journey completed:"))
	assert(str(life.s["district"]) == "market")
	assert(int(life.s["focus"]) == 2)
	life.s["focus"] = 0
	var blocked := life.travel_with_cost("harbor", false)
	assert(blocked == "Not enough time to make this journey.")
	assert(str(life.s["district"]) == "market")
	life.s["focus"] = 5
	life.s["stats"]["money"] = 0
	var unaffordable := life.travel_with_cost("harbor", true)
	assert(unaffordable == "You cannot afford the transport fare.")
	life.s["stats"]["money"] = 250
	var fare := life.travel_with_cost("harbor", true)
	assert(fare.begins_with("Journey completed:"))
	assert(int(life.s["city"]["journeys"].size()) == 2)
	life.s["week"] = 10
	life._resolve_city()
	assert(life.s["city"]["replies"].size() == 1)
	life._resolve_city()
	assert(life.s["city"]["replies"].size() == 1)
	print("NATIVE CITY SMOKE PASS")
	quit()
