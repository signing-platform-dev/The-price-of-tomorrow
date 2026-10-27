extends SceneTree
## Stage 27: non-economic 3D footfall must never mutate the canonical life.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(message: String) -> void:
	push_error("STAGE27 FAIL: " + message)
	quit(1)

func _verify() -> void:
	var life := LifeState.new()
	life.new_game("Stage27 Footfall Test","working")
	life.travel("market")
	var before := JSON.stringify(life.s)
	var footfall := MarketFootfall.new()
	root.add_child(footfall)
	footfall.construct()
	if footfall.walkers.size() != 6 or footfall.visible_count() != 6:
		_fail("The bounded market crowd was not constructed.")
		return
	var first := footfall.walkers[0].position
	footfall.advance(2.0)
	if footfall.walkers[0].position == first:
		_fail("Market footfall did not visibly move.")
		return
	footfall.set_shift(2)
	if footfall.visible_count() != 3:
		_fail("Dusk footfall did not reduce to three visible walkers.")
		return
	footfall.set_reduced_motion(true)
	var frozen := footfall.walkers[0].position
	footfall.advance(3.0)
	if footfall.walkers[0].position != frozen:
		_fail("Reduced motion did not freeze background footfall.")
		return
	footfall.set_shift(0)
	footfall.set_reduced_motion(false)
	if footfall.visible_count() != 6:
		_fail("Opening shift did not restore ambient footfall.")
		return
	if JSON.stringify(life.s) != before:
		_fail("Ambient passersby changed money, time, seed, stock or save.")
		return
	print("STAGE27 PASS: cosmetic footfall, daypart, reduced motion, conserved canonical state.")
	quit(0)
