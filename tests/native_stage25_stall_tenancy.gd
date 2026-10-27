extends SceneTree
## Stage 25 native acceptance: real Godot market/lease marker, weekly rent,
## arrears, eviction and informed consent without false income or free trade.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(why: String) -> void:
	push_error("STAGE25 FAIL: "+why)
	quit(1)

func _at_desk(world: Node3D) -> void:
	world.explorer.position = Vector3(-6.30,0.20,-7.25)
	world.explorer.velocity = Vector3.ZERO
	world.call("_sync_camera")
	world.call("_update_proximity")

func _verify() -> void:
	var initial := LifeState.new()
	initial.new_game("Stage25 Stall Occupancy Test","working")
	initial.travel("market")
	var scene: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if scene == null:
		_fail("Real Godot market scene is unavailable.")
		return
	var world: Node3D = scene.instantiate()
	root.add_child(world)
	for i in range(8):
		await physics_frame
	var desk: StallLedgerPanel = world.stall_panel
	var permit: StallOccupancySign = world.stall_sign
	if desk == null or permit == null or not permit.status.text.contains("AVAILABLE"):
		_fail("Native public stall and source-bound physical notice missing.")
		return
	if not world.stage25_diagnostics().get("stall",{}).has("arrears") or \
			int(StallEconomy.record(world.life)["arrears"]) != 0:
		_fail("New saved lives do not migrate canonical stall obligations.")
		return
	_at_desk(world)
	if str(world.closest.get("kind","")) != "stall_desk":
		_fail("Lease obligations unavailable at real physical marker.")
		return
	var before: String = JSON.stringify(world.life.s)
	world.call("_activate_closest")
	if not desk.visible or desk.mode != "dashboard":
		_fail("E/A on physical marker did not show financial overview.")
		return
	var preview: Dictionary = StallEconomy.quote(world.life,"lease")
	if not bool(preview["allowed"]) or int(preview["registration"]) != 90 or \
			int(preview["rent"]) != 42 or int(preview["initial_payment"]) != 132:
		_fail("Initial indexed lease price or rent is incorrect.")
		return
	desk.call("_choose","lease")
	if desk.mode != "preview" or before != JSON.stringify(world.life.s):
		_fail("Lease quote charged rent without player consent.")
		return
	desk.back_button.pressed.emit()
	if desk.mode != "dashboard" or before != JSON.stringify(world.life.s):
		_fail("Cancelling lease quote spent money, time or touched RNG.")
		return
	desk.call("_choose","lease")
	# Stale price invalidation works before charging actual lease.
	world.life.s["economy"]["price_index"] = 1.25
	var quote_cash: int = int(world.life.s["stats"]["money"])
	var quote_focus: int = int(world.life.s["focus"])
	desk.confirm_button.pressed.emit()
	if desk.visible or int(world.life.s["stats"]["money"]) != quote_cash or \
			int(world.life.s["focus"]) != quote_focus or \
			bool(StallEconomy.record(world.life)["active"]):
		_fail("Stale inflation-indexed lease quote was charged.")
		return
	world.call("_open_stall_desk")
	if not desk.visible or desk.mode != "dashboard":
		_fail("Cannot return to real kiosk after rejecting a stale quote.")
		return
	desk.call("_choose","lease")
	var fresh: Dictionary = desk.pending.duplicate(true)
	if int(fresh.get("initial_payment",-1)) != 166:
		_fail("Fresh indexed registration and first rent cost should be NC166.")
		return
	desk.confirm_button.pressed.emit()
	var current: Dictionary = StallEconomy.record(world.life)
	if desk.mode != "receipt" or not bool(current["active"]) or \
			int(current["paid_weeks"]) != 1 or int(current["lifetime_rent"]) != 53 or \
			int(world.life.s["stats"]["money"]) != quote_cash-166 or \
			int(world.life.s["focus"]) != quote_focus-1 or \
			not permit.status.text.contains("LEASE ACTIVE") or \
			permit.lit_material.emission_energy_multiplier <= 0.0:
		_fail("Canonical actual paid occupancy, focus, 3D sign or receipt incorrect.")
		return
	var after_lease: String = JSON.stringify(world.life.s)
	desk.confirm_button.pressed.emit()
	world.call("_confirm_stall_action")
	if after_lease != JSON.stringify(world.life.s):
		_fail("Double confirmation fraudulently registered a second lease.")
		return
	desk.close_button.pressed.emit()
	var forecast: Dictionary = WeekReckoning.preview(world.life)
	if not bool(forecast.get("stall_active",false)) or \
			int(forecast.get("estimated_stall_rent",0)) < 53:
		_fail("Irreversible Week 19 forecast hides real optional rent obligation.")
		return
	if bool(world.life.stall_quote("lease")["allowed"]) or \
			not bool(world.life.stall_quote("close")["allowed"]):
		_fail("Already-leased stall should reject new registration and permit closing.")
		return
	# Rent billed at each actual canonical weekly settlement, not on
	# opening a physical inventory UI, working, or leaving the market.
	world.call("_request_week_advance")
	if not world.week_reckoning_panel.visible or \
			world.week_reckoning_panel.mode != "preview" or \
			int(world.life.s["week"]) != 1:
		_fail("Historical mandatory one-way weekly confirmation was bypassed.")
		return
	world.week_reckoning_panel.confirm_button.pressed.emit()
	if int(world.life.s["week"]) != 2 or \
			int(StallEconomy.record(world.life)["paid_weeks"]) != 2 or \
			int(StallEconomy.record(world.life)["last_charged_week"]) != 2 or \
			int(StallEconomy.record(world.life)["lifetime_rent"]) < 106:
		_fail("Actual authoritative weekly household settlement failed to charge indexed rent.")
		return
	if not world.week_reckoning_panel.details.get_child_count() > 0:
		_fail("Household receipt didn't retain detailed rent consequences.")
		return
	world.week_reckoning_panel.close_button.pressed.emit()
	var stable: String = JSON.stringify(world.life.s)
	StallEconomy.charge_week(world.life)
	if stable != JSON.stringify(world.life.s):
		_fail("Double weekly settlement charged rent twice.")
		return
	# The world does not guarantee profits or an occupied stand. If no
	# cash remains after household obligations, unpaid rent becomes arrears.
	world.life.s["stats"]["money"] = 0
	world.call("_advance_week")
	current = StallEconomy.record(world.life)
	if int(world.life.s["week"]) != 3 or \
			int(current["missed_weeks"]) != 1 or \
			int(current["arrears"]) <= 0 or not bool(current["active"]):
		_fail("A genuinely unpaid week didn't create binding stall arrears.")
		return
	var first_arrears: int = int(current["arrears"])
	world.call("_advance_week")
	current = StallEconomy.record(world.life)
	if int(world.life.s["week"]) != 4 or bool(current["active"]) or \
			int(current["missed_weeks"]) != 2 or \
			int(current["evictions"]) != 1 or int(current["arrears"]) <= first_arrears or \
			not permit.status.text.contains("AVAILABLE"):
		_fail("Two missed weekly rents didn't evict player with debt preserved.")
		return
	var saved := LifeState.new()
	var arrears: int = int(saved.s["street"]["market_stall"]["arrears"])
	if arrears != int(current["arrears"]) or int(saved.s["street"]["market_stall"]["evictions"]) != 1:
		_fail("Unpaid market obligation or eviction was not saved.")
		return
	var unpaid_notice: String = permit.details.text
	if not unpaid_notice.contains("ARREARS"):
		_fail("Real market tenancy sign concealed the unpaid rent.")
		return
	# After eviction, player retains OWNED goods, but must pay arrears
	# and enroll again to regain the modest customer-traffic advantage.
	if bool(world.life.stall_quote("lease")["allowed"]):
		_fail("Outstanding arrears can be circumvented by re-leasing.")
		return
	_at_desk(world)
	world.call("_open_stall_desk")
	world.life.s["stats"]["money"] = arrears+200
	desk.show_dashboard(world.life)
	desk.call("_choose","settle")
	if desk.mode != "preview" or int(desk.pending["arrears"]) != arrears:
		_fail("Physical settlement of actual rent debt unavailable.")
		return
	var cash_before: int = int(world.life.s["stats"]["money"])
	desk.confirm_button.pressed.emit()
	if int(world.life.s["stats"]["money"]) != cash_before-arrears or \
			int(StallEconomy.record(world.life)["arrears"]) != 0 or \
			bool(StallEconomy.record(world.life)["active"]):
		_fail("Arrears settlement didn't pay real NC or wrongly restored occupancy.")
		return
	desk.close_button.pressed.emit()
	world.call("_open_stall_desk")
	desk.call("_choose","lease")
	desk.confirm_button.pressed.emit()
	if not bool(StallEconomy.record(world.life)["active"]):
		_fail("Debt-free player cannot re-register at the real market stall.")
		return
	desk.close_button.pressed.emit()
	world.call("_open_stall_desk")
	desk.call("_choose","close")
	desk.confirm_button.pressed.emit()
	if bool(StallEconomy.record(world.life)["active"]) or \
			int(StallEconomy.record(world.life)["closed_week"]) != int(world.life.s["week"]):
		_fail("Voluntary termination didn't stop future rent.")
		return
	desk.close_button.pressed.emit()
	world.free()
	# Modern fields must be safely added to an old save with no stall data.
	var legacy := LifeState.new()
	legacy.s["street"].erase("market_stall")
	var legacy_money: int = int(legacy.s["stats"]["money"])
	legacy._migrate_street()
	if not legacy.s["street"].has("market_stall") or \
			int(legacy.s["street"]["market_stall"]["arrears"]) != 0 or \
			int(legacy.s["stats"]["money"]) != legacy_money:
		_fail("Legacy save migration modified historic money or lost tenancy data.")
		return
	print("STAGE25 PASS: real in-world stall permit, cancel/stale and double commit,")
	print("weekly indexed rent, actual household receipt, arrears, eviction,")
	print("durable debt, controlled re-lease, voluntary closure, legacy migration.")
	quit(0)
