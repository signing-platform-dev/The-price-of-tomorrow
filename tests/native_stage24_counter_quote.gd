extends SceneTree
## Stage 24: native actual Godot market quote UI, physical vendor,
## guarded confirmation, exact canonical settlement and non-RNG previews.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(why: String) -> void:
	push_error("STAGE24 FAIL: "+why)
	quit(1)

func _visit(world: Node3D, id: String, space: String) -> bool:
	if world.current_space != space:
		return false
	for actor in world.market_people.visible_contacts(space):
		if str(actor.get("id","")) == id:
			var p: Vector3 = actor["position"]
			world.explorer.position = Vector3(p.x,0.21,p.z)
			world.explorer.velocity = Vector3.ZERO
			world.call("_sync_camera")
			world.call("_update_proximity")
			world.call("_activate_closest")
			return world.dialogue.visible and str(world.selected_actor.get("id","")) == id
	return false

func _verify() -> void:
	var seed := LifeState.new()
	seed.new_game("STAGE24-PRIVATE-NATIVE-TEST","working")
	seed.travel("market")
	var scene: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if scene == null:
		_fail("Actual playable Godot market scene missing.")
		return
	var world: Node3D = scene.instantiate()
	root.add_child(world)
	for i in range(7):
		await physics_frame
	if not _visit(world,"vendor","outdoor"):
		_fail("Cannot physically meet outdoor trader.")
		return
	var panel: TradeDecisionPanel = world.trade_panel
	if panel == null or panel.visible:
		_fail("Stage24 physical counter decision must exist, initially hidden.")
		return
	var before: String = JSON.stringify(world.life.s)
	var quote: Dictionary = TradeCounterQuote.preview(world.life,"buy_basic")
	if not bool(quote.get("allowed",false)) or int(quote.get("cash_cost",-1)) != 180 or \
			int(quote.get("time_cost",-1)) != 1 or \
			int(quote.get("units_to_receive",-1)) != 8:
		_fail("Canonical exact initial purchase forecast differs from true fixed price.")
		return
	if before != JSON.stringify(world.life.s):
		_fail("A read-only quote unexpectedly advanced RNG, life, cash or inventory.")
		return
	world.call("_request_trade_action","buy_basic")
	if not panel.visible or panel.mode != "preview" or \
			not panel.confirm_button.visible or not panel.cancel_button.visible or \
			panel.close_button.visible:
		_fail("Real game didn't render the trade confirm/cancel gate.")
		return
	# No player economic mutations before actual commitment.
	if before != JSON.stringify(world.life.s):
		_fail("Opening quote consumed the finite-life time budget.")
		return
	# Cancellation must leave stock, money, focus and source RNG identical.
	panel.cancel_button.pressed.emit()
	if panel.visible or before != JSON.stringify(world.life.s):
		_fail("Rejecting quote changed the economy or left modal open.")
		return
	world.call("_request_trade_action","buy_basic")
	# Stale quote: economic terms genuinely change from elsewhere. Never
	# execute old NC180 quote at an undisclosed inflated price.
	world.life.s["economy"]["price_index"] = 1.15
	var old_cash: int = int(world.life.s["stats"]["money"])
	var old_focus: int = int(world.life.s["focus"])
	var old_stock: int = int(world.life.s["street"]["inventory"]["basic"])
	panel.confirm_button.pressed.emit()
	if panel.visible or int(world.life.s["stats"]["money"]) != old_cash or \
			int(world.life.s["focus"]) != old_focus or \
			int(world.life.s["street"]["inventory"]["basic"]) != old_stock:
		_fail("A stale price quote was silently executed.")
		return
	# Re-open at the actual new supplier price and settle exactly once.
	world.call("_request_trade_action","buy_basic")
	if not panel.visible or int(panel.preview_data.get("cash_cost",-1)) != 207:
		_fail("Fresh quote failed to use the true 1.15 inflation index.")
		return
	panel.confirm_button.pressed.emit()
	if not panel.visible or panel.mode != "receipt" or \
			not panel.close_button.visible or panel.confirm_button.visible:
		_fail("Actual purchase did not show a settled financial receipt.")
		return
	var actual_stock: int = int(world.life.s["street"]["inventory"]["basic"])
	if actual_stock != old_stock+8 or int(world.life.s["stats"]["money"]) != old_cash-207 or \
			int(world.life.s["focus"]) != old_focus-1 or \
			int(world.stage23_diagnostics().get("visible_basic",-1)) != 8 or \
			not panel.heading.text.contains("outcome"):
		_fail("Commit did not execute exactly one canonical NC207 cash / 1 time / 8 goods purchase.")
		return
	var settled: String = JSON.stringify(world.life.s)
	panel.confirm_button.pressed.emit() # hidden preview button, must remain inert
	world.call("_confirm_trade_action")
	if settled != JSON.stringify(world.life.s):
		_fail("Double confirmation transacted a second time or altered RNG.")
		return
	panel.close_button.pressed.emit()
	if panel.visible or not world.dialogue.visible:
		_fail("Actual receipt did not return to the authentic vendor dialogue.")
		return
	# Actual sell draw is uncertain. Preview must not use the RNG or promise
	# a receipt; confirmed sale is the only permitted stochastic operation.
	var before_sale: String = JSON.stringify(world.life.s)
	var preview_sale: Dictionary = TradeCounterQuote.preview(world.life,"sell")
	if not bool(preview_sale.get("allowed",false)) or \
			int(preview_sale.get("possible_units_high",-1)) != 6 or \
			not str(preview_sale.get("price","")).contains("Variable"):
		_fail("Uncertain actual demand is represented as guaranteed income.")
		return
	world.call("_request_trade_action","sell")
	if not panel.visible or before_sale != JSON.stringify(world.life.s):
		_fail("Real pre-sale screen secretly ran economic randomness.")
		return
	panel.confirm_button.pressed.emit()
	var settled_sale: String = JSON.stringify(world.life.s)
	if panel.mode != "receipt" or int(world.life.s["street"]["units_sold"]) < 1 or \
			int(world.stage23_diagnostics().get("owned_basic",-1)) >= actual_stock or \
			not panel.message.text.contains("actual"):
		_fail("Only a true once-committed sale may generate receipts and remove goods.")
		return
	world.call("_confirm_trade_action")
	if settled_sale != JSON.stringify(world.life.s):
		_fail("An old post-sale quote was replayable.")
		return
	panel.close_button.pressed.emit()
	# Deliberately change venue: vendor may not perform cooperative action.
	world.call("_request_trade_action","join_coop")
	if panel.visible:
		_fail("Outdoor seller fraudulently offered indoor coop agreement.")
		return
	world.call("_close_actor_dialogue")
	if not world.call("enter_room","cooperative") or \
			not _visit(world,"cooperative_clerk","cooperative"):
		_fail("Cannot reach genuine cooperative clerk inside physically walkable room.")
		return
	var inside_quote: Dictionary = TradeCounterQuote.preview(world.life,"join_coop")
	if not bool(inside_quote.get("allowed",false)) or \
			int(inside_quote.get("time_cost",-1)) != 2:
		_fail("Indoor coop quote doesn't enforce true canonical cost or time.")
		return
	world.call("_request_trade_action","join_coop")
	if not panel.visible:
		_fail("Indoor clerk doesn't show the same authentic trade counter.")
		return
	# Cannot act at physical counter from outdoors after room transition.
	world.call("leave_room")
	if panel.visible or world.selected_actor.size() != 0:
		_fail("Leaving a physical room failed to cancel the pending quote.")
		return
	# Re-enter, actually join, and verify real purchase discount.
	if not world.call("enter_room","cooperative") or \
			not _visit(world,"cooperative_clerk","cooperative"):
		_fail("Cooperative counter unavailable on return.")
		return
	world.call("_request_trade_action","join_coop")
	var coop_cash: int = int(world.life.s["stats"]["money"])
	var coop_focus: int = int(world.life.s["focus"])
	panel.confirm_button.pressed.emit()
	if int(world.life.s["focus"]) != coop_focus-2 or \
			int(world.life.s["stats"]["money"]) >= coop_cash or \
			int(world.life.s["street"]["cooperative_until"]) <= int(world.life.s["week"]):
		_fail("Canonical cooperative agreement not committed with actual fees.")
		return
	panel.close_button.pressed.emit()
	var discount_quote: Dictionary = TradeCounterQuote.preview(world.life,"buy_quality")
	var raw_price: int = roundi(270.0*float(world.life.s["economy"]["price_index"]))
	if not bool(discount_quote.get("discounted",false)) or \
			int(discount_quote.get("cash_cost",-1)) != roundi(float(raw_price)*0.88):
		_fail("Signed coop members weren't quoted the real active discount.")
		return
	# Behind any irreversible week transition, trade UI must be disarmed.
	world.call("_request_trade_action","buy_quality")
	if not panel.visible:
		_fail("Genuine indoor quality supplier could not show final quote.")
		return
	world.call("_request_week_advance")
	if panel.visible or not world.week_reckoning_panel.visible:
		_fail("Week advance didn't cancel a live financial trade proposal.")
		return
	if world.call("_request_trade_action","buy_quality") != null:
		pass # void; ensure the modal remains solely the week panel.
	if panel.visible:
		_fail("Player can transact behind the irreversible week confirmation.")
		return
	world.week_reckoning_panel.dismiss()
	world.free()
	print("STAGE24 PASS: read-only exact quote, cancel, stale terms rejected,")
	print("single paid purchase/uncertain sale, receipts, role gate, coop discount,")
	print("room/week modal block and canonical finite-life integrity.")
	quit(0)
