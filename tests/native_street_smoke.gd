extends SceneTree

func _initialize() -> void:
	var LifeScript = load("res://godot/scripts/life_state.gd")
	var life = LifeScript.new()
	life.new_game("Native Test", "working")
	assert(int(life.s["schema_version"]) == 7, "Native save schema must be seven")
	assert(life.street_availability("buy_basic") != "", "Market purchase must be location-gated")
	life.travel("market")
	life.s["stats"]["money"] = 1500
	var result = life.street_action("buy_basic")
	assert(int(life.s["street"]["inventory"]["basic"]) == 8, "Inventory purchase must persist")
	assert(result != "", "Career action requires feedback")
	life.street_action("sell")
	assert(int(life.s["street"]["units_sold"]) > 0, "Sale must deduct actual inventory")
	life.travel("press")
	life.s["focus"] = 5
	life.street_action("source")
	life.street_action("verify")
	life.street_action("publish_verified")
	assert(int(life.s["street"]["press"]["publications"]) == 1, "Verified publication must persist")
	life._complete_life("old age")
	assert(life.street_availability("source") != "", "The deceased cannot publish")
	print("NATIVE_STAGE5B_OK")
	quit(0)
