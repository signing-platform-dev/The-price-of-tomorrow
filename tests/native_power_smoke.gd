extends SceneTree

func _initialize() -> void:
	var LifeScript = load("res://godot/scripts/life_state.gd")
	var life = LifeScript.new()
	life.new_game("Stage 5C Native", "working")
	assert(int(life.s["schema_version"]) == 8)
	assert(life.power_rules.get("people",[]).size() == 9)
	assert(life.power_availability("ama","pledge") != "", "Promising should require physical access")
	life.travel(str(life.s["npcs"]["ama"]["district"]))
	var answer = life.power_action("ama","pledge")
	assert(answer.find("promise") >= 0)
	assert(life.s["power"]["obligations"].size() == 1)
	life.s["week"] = int(life.s["power"]["obligations"][0]["due"]) + 1
	life._process_power()
	assert(life.s["power"]["obligations"][0]["status"] == "broken", "Missed obligation must settle")
	life._process_power()
	assert(life.s["power"]["obligations"][0]["status"] == "broken", "No duplicate consequences")
	life._complete_life("old age")
	assert(life.power_availability("ama","pledge") != "")
	print("NATIVE_STAGE5C_OK")
	quit(0)
