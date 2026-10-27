extends SceneTree
## Stage 32 — actual employer contract, wages, arrears, consent and staff.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(message: String) -> void:
	push_error("STAGE32 FAIL: "+message)
	quit(1)

func _desk(world: Node3D) -> void:
	world.explorer.position = Vector3(-6.30,0.20,-7.25)
	world.explorer.velocity = Vector3.ZERO
	world.call("_sync_camera")
	world.call("_update_proximity")

func _verify() -> void:
	var life := LifeState.new()
	life.new_game("STAGE32-WORKER","working")
	life.travel("market")
	life.s["stats"]["money"] = 3200
	var before: String = JSON.stringify(life.s)
	var denied: Dictionary = life.workforce_quote("hire_esi")
	if bool(denied.get("allowed",true)) or \
			JSON.stringify(life.s) != before or \
			not life.workforce_action("hire_esi").contains("leased stall"):
		_fail("Staff hired without physical leased stall or changed resources on preview.")
		return
	life.stall_action("lease")
	var offered: Dictionary = life.workforce_quote("hire_esi")
	var untouched: String = JSON.stringify(life.s)
	if not bool(offered.get("allowed",false)) or \
			int(offered.get("weekly_wage_estimate",0)) != 65 or \
			str(offered.get("candidate_name","")) != "Esi Agyeman" or \
			JSON.stringify(life.s) != untouched:
		_fail("Hiring quote is absent, inaccurate, or changes actual economy.")
		return
	var pre_cash: int = int(life.s["stats"]["money"])
	var pre_focus: int = int(life.s["focus"])
	var pre_seed: int = int(life.s["seed"])
	var signed: String = life.workforce_action("hire_esi")
	var hired: Dictionary = StallWorkforce.snapshot(life)
	if not signed.contains("accepted") or not bool(hired.get("active",false)) or \
			int(life.s["stats"]["money"]) != pre_cash or \
			int(life.s["focus"]) != pre_focus-1 or \
			int(life.s["seed"]) != pre_seed or \
			int(hired.get("arrears",-1)) != 0 or \
			not life.workforce_action("hire_kwame").contains("already employs"):
		_fail("Worker contract did not use exactly one finite time unit or allowed second hire.")
		return
	var after_hire: String = JSON.stringify(life.s)
	if bool(life.stall_quote("close").get("allowed",true)) or \
			not life.stall_action("close").contains("employee contract") or \
			JSON.stringify(life.s) != after_hire:
		_fail("Voluntary market closure bypassed real employee wages and fair separation.")
		return
	if not StallWorkforce.charge_week(life).is_empty() or JSON.stringify(life.s) != after_hire:
		_fail("Employee received an invented payroll in the hiring week.")
		return
	life.save_game()
	var reloaded := LifeState.new()
	if not bool(StallWorkforce.snapshot(reloaded).get("active",false)) or \
			str(StallWorkforce.snapshot(reloaded).get("id","")) != "esi":
		_fail("Real employee identity/wage liability vanished after save/load.")
		return
	var week_terms: Dictionary = WeekReckoning.preview(life)
	var week_snapshot: String = JSON.stringify(life.s)
	if not bool(week_terms.get("worker_active",false)) or \
			int(week_terms.get("estimated_worker_payment",-1)) != 65 or \
			JSON.stringify(life.s) != week_snapshot:
		_fail("Irreversible next-week bill hid a genuine wage obligation.")
		return
	life.end_week()
	var paid: Dictionary = StallWorkforce.snapshot(life)
	var actual: int = int(week_terms.get("expected_payroll_before_supplier",0))
	var posted_wages := 0
	for line in life.s["finance"]["ledger"]:
		if str(line.get("text","")) == "Stall worker payroll and arrears":
			posted_wages += int(line.get("amount",0))
	if int(paid.get("lifetime_paid",-1)) != actual or \
			int(paid.get("arrears",-1)) != 0 or \
			posted_wages != -actual or \
			not bool(paid.get("active",false)):
		_fail("Inflation-indexed payroll was not actually paid and ledgered after rent.")
		return
	var paid_once: String = JSON.stringify(life.s)
	if not StallWorkforce.charge_week(life).is_empty() or JSON.stringify(life.s) != paid_once:
		_fail("Resuming weekly settlement paid the same salary twice.")
		return
	# Real people receive wages before cooperative debts are settled.
	# Source supplier bundles must NEVER materialize when the shop has
	# prioritized worker pay and can no longer afford its final balance.
	var employer_priority := LifeState.new()
	employer_priority.new_game("STAGE32-PAYROLL-FIRST","working")
	employer_priority.travel("market")
	employer_priority.s["stats"]["money"] = 4000
	employer_priority.stall_action("lease")
	employer_priority.street_action("join_coop")
	employer_priority.workforce_action("hire_esi")
	employer_priority.forward_order_action("reserve_basic")
	var due_contract: Dictionary = MarketSupplierCommitment.record(employer_priority).get("pending",{})
	var due_week: int = int(due_contract.get("due_week",0))
	if due_week != 3 or int(due_contract.get("balance",0)) <= 65:
		_fail("Payroll-versus-supplier fixture did not create an actual deferred purchase.")
		return
	employer_priority.end_week()
	var payroll_before: int = int(StallWorkforce.snapshot(employer_priority).get("lifetime_paid",0))
	employer_priority.s["stats"]["money"] = 250
	var forecast: Dictionary = WeekReckoning.preview(employer_priority)
	if not bool(forecast.get("supplier_due_next",false)) or \
			not bool(forecast.get("worker_active",false)):
		_fail("Next-week forecast hid competing true payroll and supplier obligations.")
		return
	employer_priority.end_week()
	var compensated: Dictionary = StallWorkforce.snapshot(employer_priority)
	var deferred: Dictionary = MarketSupplierCommitment.record(employer_priority)
	if int(compensated.get("lifetime_paid",0)) <= payroll_before or \
			int(compensated.get("arrears",1)) != 0 or \
			int(deferred.get("defaulted",0)) != 1 or \
			int(employer_priority.s["street"]["inventory"]["basic"]) != 0 or \
			int(MarketStockCost.snapshot(employer_priority)["known_owned_units"]) != 0:
		_fail("Supplier was paid from money owed to a real employee or stock appeared without payment.")
		return

	# Worker can refuse labour through a real resignation when the shop
	# misses 2 consecutive salaries. The employer cannot erase wage debt.
	var unpaid := LifeState.new()
	unpaid.s = life.s.duplicate(true)
	unpaid.s["stats"]["money"] = 0
	unpaid.end_week()
	var first: Dictionary = StallWorkforce.snapshot(unpaid)
	if int(first.get("arrears",0)) <= 0 or not bool(first.get("active",false)):
		_fail("First missing wages were forgiven rather than entered as debt.")
		return
	unpaid.s["stats"]["money"] = 0
	unpaid.end_week()
	var quit: Dictionary = StallWorkforce.snapshot(unpaid)
	if bool(quit.get("active",true)) or \
			int(quit.get("arrears",0)) <= int(first["arrears"]) or \
			int(quit.get("quit_count",0)) != 1:
		_fail("Worker lost agency after repeated missed pay or wage claim disappeared.")
		return
	# A worker's unpaid wage claim survives even this protagonist's final
	# week, and no fictional estate payout is invented on death.
	var deceased := LifeState.new()
	deceased.s = unpaid.s.duplicate(true)
	var debt_before_death: int = int(StallWorkforce.snapshot(deceased)["arrears"])
	var cash_before_death: int = int(deceased.s["stats"]["money"])
	deceased._complete_life("unpaid shop labour contract")
	var worker_legacy: Dictionary = deceased.s["life"]["legacy"].get("outstanding_worker_wages",{})
	var claimant_voice := false
	for entry in deceased.s["life"]["legacy"].get("voices",[]):
		if str(entry.get("speaker","")) == "The market assistant's account":
			claimant_voice = true
	if int(worker_legacy.get("wages_unpaid",-1)) != debt_before_death or \
			not claimant_voice or bool(deceased.is_alive()) or \
			int(deceased.s["stats"]["money"]) != cash_before_death:
		_fail("Worker's real unpaid wages vanished or fictitious estate salary was transferred.")
		return
	unpaid.s["focus"] = 5
	var refused_hire: String = unpaid.workforce_action("hire_kwame")
	if not refused_hire.contains("outstanding wages"):
		_fail("Employer could replace unpaid staff without first settling their claims.")
		return
	unpaid.s["stats"]["money"] = int(quit["arrears"])
	var prior_arrears_cash: int = int(unpaid.s["stats"]["money"])
	var settlement: String = unpaid.workforce_action("settle_wage_arrears")
	if not settlement.contains("paid to the worker") or \
			int(unpaid.s["stats"]["money"]) != prior_arrears_cash-int(quit["arrears"]) or \
			int(StallWorkforce.snapshot(unpaid)["arrears"]) != 0:
		_fail("Paying old worker wages did not reduce real cash and wage claims once.")
		return
	# Voluntary separation pays the full documented notice compensation;
	# people cannot be released from their wage claims for free.
	var end_case := LifeState.new()
	end_case.new_game("STAGE32-FAIR-EXIT","working")
	end_case.travel("market")
	end_case.s["stats"]["money"] = 3000
	end_case.stall_action("lease")
	end_case.workforce_action("hire_kwame")
	var separation_terms: Dictionary = end_case.workforce_quote("end_contract")
	var exit_cash: int = int(end_case.s["stats"]["money"])
	var separation_cost: int = int(separation_terms.get("separation_cost",0))
	end_case.workforce_action("end_contract")
	if separation_cost <= 0 or \
			int(end_case.s["stats"]["money"]) != exit_cash-separation_cost or \
			bool(StallWorkforce.snapshot(end_case).get("active",true)) or \
			int(StallWorkforce.snapshot(end_case)["lifetime_separation_paid"]) != separation_cost:
		_fail("Voluntary contract termination erased fair separation cost.")
		return
	# An old save must not sprout a paid assistant or imaginary wage arrears.
	var legacy := LifeState.new()
	legacy.s = life.s.duplicate(true)
	legacy.s["street"].erase("stall_workforce")
	var old_cash: int = int(legacy.s["stats"]["money"])
	var old_seed: int = int(legacy.s["seed"])
	legacy._migrate_street()
	if bool(StallWorkforce.snapshot(legacy).get("active",true)) or \
			int(StallWorkforce.snapshot(legacy).get("arrears",-1)) != 0 or \
			int(legacy.s["stats"]["money"]) != old_cash or \
			int(legacy.s["seed"]) != old_seed:
		_fail("Worker migration minted a contract or disturbed an old finite life.")
		return
	# The real 3D market hires an employee only through the physical kiosk.
	# Make a clean saved world fixture so older tests' saves cannot make
	# the kiosk appear leased before this specific native acceptance.
	var physical_fixture := LifeState.new()
	physical_fixture.new_game("STAGE32-3D","working")
	physical_fixture.travel("market")
	physical_fixture.s["stats"]["money"] = 3000
	physical_fixture.save_game()
	var scene: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if scene == null:
		_fail("Missing actual 3D market.")
		return
	var world: Node3D = scene.instantiate()
	root.add_child(world)
	for i in range(8):
		await physics_frame
	var no_worker: Dictionary = world.stage32_diagnostics()
	if not bool(no_worker.get("physical_counter",false)) or \
			bool(no_worker.get("presence",{}).get("visible",true)):
		_fail("Physical staffing office or no-employee state not installed.")
		return
	var world_cash: int = int(world.life.s["stats"]["money"])
	world.call("_open_stall_desk")
	if world.stall_panel.visible or int(world.life.s["stats"]["money"]) != world_cash:
		_fail("An unvisited kiosk hired a remotely visible employee.")
		return
	_desk(world)
	world.life.s["stats"]["money"] = 3000
	world.call("_open_stall_desk")
	var panel: StallLedgerPanel = world.stall_panel
	panel.call("_choose","lease")
	panel.confirm_button.pressed.emit()
	panel.close_button.pressed.emit()
	world.call("_open_stall_desk")
	var frozen: String = JSON.stringify(world.life.s)
	panel.call("_choose","hire_kwame")
	if panel.mode != "preview" or JSON.stringify(world.life.s) != frozen:
		_fail("Physical hiring preview deducted actual money or time.")
		return
	panel.back_button.pressed.emit()
	if JSON.stringify(world.life.s) != frozen or panel.mode != "dashboard":
		_fail("Rejecting a signed hiring decision used resources.")
		return
	panel.call("_choose","hire_kwame")
	world.explorer.position = Vector3(0,0.2,4.0)
	panel.confirm_button.pressed.emit()
	if panel.visible or JSON.stringify(world.life.s) != frozen:
		_fail("Shopkeeper could hire after leaving the real physical kiosk.")
		return
	_desk(world)
	world.call("_open_stall_desk")
	panel.call("_choose","hire_kwame")
	var original_focus: int = int(world.life.s["focus"])
	var original_cash: int = int(world.life.s["stats"]["money"])
	panel.confirm_button.pressed.emit()
	var actual_presence: Dictionary = world.stage32_diagnostics().get("presence",{})
	if panel.mode != "receipt" or \
			not bool(actual_presence.get("visible",false)) or \
			not str(actual_presence.get("label","")).contains("Kwame Asante") or \
			int(world.life.s["focus"]) != original_focus-1 or \
			int(world.life.s["stats"]["money"]) != original_cash:
		_fail("Real hired employee was not present in the actual 3D owned-stall world.")
		return
	var signed_once: String = JSON.stringify(world.life.s)
	panel.confirm_button.pressed.emit()
	world.call("_confirm_stall_action")
	if JSON.stringify(world.life.s) != signed_once:
		_fail("A stale hiring receipt created duplicate employee contracts.")
		return
	world.free()
	print("STAGE32 PASS: genuine physical worker contracts, protected wages and real exit.")
	print("Exact payroll before supplier, no phantom income, persistent unpaid wage claims.")
	quit(0)
