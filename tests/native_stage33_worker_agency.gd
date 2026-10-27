extends SceneTree
## Stage 33: named worker agency, finite rotas, real RNG service and stockcare.
func _initialize() -> void:
	call_deferred("_verify")

func _fail(text_value: String) -> void:
	push_error("STAGE33 FAIL: "+text_value)
	quit(1)

func _at_desk(world: Node3D) -> void:
	world.explorer.position = Vector3(-6.30,0.20,-7.25)
	world.explorer.velocity = Vector3.ZERO
	world.call("_sync_camera")
	world.call("_update_proximity")

func _employer(name_value: String, candidate: String) -> LifeState:
	var life := LifeState.new()
	life.new_game(name_value,"working")
	life.travel("market")
	life.s["stats"]["money"] = 12000
	life.stall_action("lease")
	life.workforce_action("hire_"+candidate)
	return life

func _verify() -> void:
	# Real individuals command different weekly wages and distinct abilities.
	var esi: LifeState = _employer("STAGE33-ESI","esi")
	var kwame: LifeState = _employer("STAGE33-KWAME","kwame")
	if StallWorkforce.customer_service_bonus(esi) != 1 or \
			StallWorkforce.customer_service_bonus(kwame) != 2 or \
			absf(StallWorkforce.spoilage_multiplier(esi)-1.0) > 0.00001 or \
			int(StallWorkforce.snapshot(esi)["estimated_next_wage"]) != 65 or \
			int(StallWorkforce.snapshot(kwame)["estimated_next_wage"]) != 82:
		_fail("The employee identity does not affect true source wage and counter skills.")
		return
	# The same original two RNG draws determine customers and cash. A real
	# counter worker adds potential interested buyers, but never makes
	# imaginary goods or a third random draw.
	esi.s["street"]["inventory"]["basic"] = 20
	MarketStockCost.prepare(esi)
	var sales_staff := LifeState.new()
	sales_staff.s = esi.s.duplicate(true)
	var sales_unstaffed := LifeState.new()
	sales_unstaffed.s = esi.s.duplicate(true)
	sales_unstaffed.s["street"]["stall_workforce"]["work_mode"] = "rest"
	var sales_oracle := LifeState.new()
	sales_oracle.s = esi.s.duplicate(true)
	var roll_customers: float = sales_oracle._roll()
	sales_oracle._roll()
	var expected_base: int = clampi(int(floor(3.0+roll_customers*4.0))+1,1,7)
	var expected_staff: int = clampi(expected_base+1,1,7)
	var money_staff_before: int = int(sales_staff.s["stats"]["money"])
	var money_alone_before: int = int(sales_unstaffed.s["stats"]["money"])
	var stock_before: int = int(sales_staff.s["street"]["inventory"]["basic"])
	sales_staff.stall_action("sell_stall")
	sales_unstaffed.stall_action("sell_stall")
	var staff_sold: int = stock_before-int(sales_staff.s["street"]["inventory"]["basic"])
	var alone_sold: int = stock_before-int(sales_unstaffed.s["street"]["inventory"]["basic"])
	if staff_sold != expected_staff or alone_sold != expected_base or \
			staff_sold < alone_sold or staff_sold > alone_sold+1 or \
			int(sales_staff.s["seed"]) != int(sales_unstaffed.s["seed"]) or \
			int(sales_staff.s["seed"]) != int(sales_oracle.s["seed"]) or \
			int(sales_staff.s["stats"]["money"]) <= money_staff_before or \
			int(sales_unstaffed.s["stats"]["money"]) <= money_alone_before or \
			int(StallWorkforce.record(sales_staff).get("last_counter_sale_week",0)) != int(sales_staff.s["week"]):
		_fail("Paid staff introduced new RNG/customer income or failed to serve genuinely owned parcels.")
		return
	# Preview is free, the new role is physically consented, and a worker
	# already used at the counter cannot be relabeled as an inventory
	# keeper afterward to obtain two benefits in the same week.
	var no_dual: Dictionary = sales_staff.workforce_quote("assign_stockcare")
	var no_dual_before: String = JSON.stringify(sales_staff.s)
	if bool(no_dual.get("allowed",true)) or \
			not str(no_dual.get("reason","")).contains("served buyers") or \
			JSON.stringify(sales_staff.s) != no_dual_before:
		_fail("An actual counter shift can be retroactively changed into stockcare.")
		return
	# The vendor modal can never replay a quote after a genuine employee
	# scheduling change; no hypothetical sale RNG is used in the quote.
	var quoted := TradeCounterQuote.preview(esi,"sell")
	var frozen: String = JSON.stringify(esi.s)
	var care_offer: Dictionary = esi.workforce_quote("assign_stockcare")
	if not bool(care_offer.get("allowed",false)) or \
			str(care_offer.get("shift_requested","")) != "stockcare" or \
			JSON.stringify(esi.s) != frozen:
		_fail("Stockcare shift quote is missing or mutated financial state.")
		return
	var cash_before: int = int(esi.s["stats"]["money"])
	var focus_before: int = int(esi.s["focus"])
	var rng_before: int = int(esi.s["seed"])
	var role_receipt: String = esi.workforce_action("assign_stockcare")
	if not role_receipt.contains("STOCKCARE") or \
			int(esi.s["stats"]["money"]) != cash_before or \
			int(esi.s["focus"]) != focus_before-1 or \
			int(esi.s["seed"]) != rng_before or \
			StallWorkforce.customer_service_bonus(esi) != 0 or \
			absf(StallWorkforce.spoilage_multiplier(esi)-0.33) > 0.0001 or \
			str(quoted.get("signature","")) == str(TradeCounterQuote.preview(esi,"sell").get("signature","")):
		_fail("Changing a real employee rota invented cash or failed vendor quote invalidation.")
		return
	var assigned_snapshot: String = JSON.stringify(esi.s)
	if bool(esi.workforce_quote("assign_rest").get("allowed",true)) or \
			esi.workforce_action("assign_rest").contains("accepted") or \
			JSON.stringify(esi.s) != assigned_snapshot:
		_fail("Staff scheduling can be repeatedly rewritten in one finite week.")
		return
	# Esi protects goods while Kwame is more valuable to customer service.
	# This is existing 12% physical loss, not an invented saved-sale event.
	var care := LifeState.new()
	care.s = esi.s.duplicate(true)
	var plain := LifeState.new()
	plain.s = esi.s.duplicate(true)
	plain.s["street"]["stall_workforce"]["work_mode"] = "counter"
	for life in [care,plain]:
		life.s["street"]["inventory"]["basic"] = 64
		MarketStockCost.prepare(life)
		life.s["week"] = 3
		life.s["focus"] = 5
	var original_seed: int = int(care.s["seed"])
	care.end_week()
	plain.end_week()
	var care_owned: int = int(care.s["street"]["inventory"]["basic"])
	var plain_owned: int = int(plain.s["street"]["inventory"]["basic"])
	if care_owned != 62 or plain_owned != 57 or \
			care_owned-plain_owned != 5 or \
			int(care.s["seed"]) != int(plain.s["seed"]) or \
			int(original_seed) == 0 or \
			int(MarketStockCost.snapshot(care)["last_waste"].get("units",-1)) != 2 or \
			int(MarketStockCost.snapshot(plain)["last_waste"].get("units",-1)) != 7:
		_fail("Paid stockcare did not prevent genuine source spoilage without changing RNG or adding goods.")
		return
	# Model worker decisions over multiple finite weeks. Counter labour
	# slowly exhausts a person, who may refuse and later leave.
	var exhausted: LifeState = _employer("STAGE33-WORKER-EXHAUSTION","esi")
	exhausted.s["stats"]["money"] = 10000
	for i in range(3):
		exhausted.end_week()
	var worker_snapshot: Dictionary = StallWorkforce.snapshot(exhausted)
	if int(worker_snapshot.get("strain",-1)) != 6 or \
			not bool(worker_snapshot.get("rest_requested",false)) or \
			StallWorkforce.customer_service_bonus(exhausted) != 0 or \
			bool(exhausted.workforce_quote("assign_stockcare").get("allowed",true)):
		_fail("Assistant does not have an enforceable right to refuse exhausted service.")
		return
	var rest_offer: Dictionary = exhausted.workforce_quote("assign_rest")
	if not bool(rest_offer.get("allowed",false)):
		_fail("Worker's requested paid rest cannot be offered.")
		return
	var no_change: String = JSON.stringify(exhausted.s)
	exhausted.workforce_action("assign_rest")
	if int(StallWorkforce.snapshot(exhausted)["strain"]) != 6 or \
			StallWorkforce.customer_service_bonus(exhausted) != 0 or \
			JSON.stringify(exhausted.s) == no_change:
		_fail("Paid-rest choice did not use a time unit or falsely provided customer service.")
		return
	var paid_before_rest: int = int(StallWorkforce.snapshot(exhausted)["lifetime_paid"])
	exhausted.end_week()
	if int(StallWorkforce.snapshot(exhausted)["strain"]) != 3 or \
			int(StallWorkforce.snapshot(exhausted)["lifetime_paid"]) <= paid_before_rest or \
			str(StallWorkforce.snapshot(exhausted)["work_mode"]) != "rest":
		_fail("A real paid rest week did not reduce actual worker strain and still honor payroll.")
		return
	# A shopkeeper who ignores the same rest request instead eventually
	# loses their employee, even when all wages have actually been paid.
	var neglected: LifeState = _employer("STAGE33-IGNORED-REST","kwame")
	neglected.s["stats"]["money"] = 10000
	for i in range(5):
		neglected.end_week()
	var departure: Dictionary = StallWorkforce.snapshot(neglected)
	if bool(departure.get("active",true)) or \
			int(departure.get("overwork_exits",-1)) != 1 or \
			int(departure.get("arrears",-1)) != 0 or \
			not str(departure.get("termination_reason","")).contains("unsafe") or \
			StallWorkforce.customer_service_bonus(neglected) != 0:
		_fail("Worker could not resign from unpaid physical limits, or departure erased a wage claim.")
		return
	# Real missing salaries lead to WITHHELD labor immediately; paying
	# documented back wages later restores consent if worker has rested.
	var arrears_worker: LifeState = _employer("STAGE33-WITHHELD","esi")
	arrears_worker.s["stats"]["money"] = 0
	arrears_worker.end_week()
	if not bool(StallWorkforce.snapshot(arrears_worker).get("active",false)) or \
			int(StallWorkforce.snapshot(arrears_worker).get("arrears",0)) <= 0 or \
			StallWorkforce.customer_service_bonus(arrears_worker) != 0:
		_fail("Unpaid worker was still compelled to supply a free sales bonus.")
		return
	# A manager cannot force a still-unpaid person onto another
	# productive rota merely by changing the name of their assignment.
	var withheld_snapshot: String = JSON.stringify(arrears_worker.s)
	var coerced_offer: Dictionary = arrears_worker.workforce_quote("assign_stockcare")
	var coerced_outcome: String = arrears_worker.workforce_action("assign_stockcare")
	if bool(coerced_offer.get("allowed",true)) or \
			not str(coerced_offer.get("reason","")).contains("unpaid") or \
			not coerced_outcome.contains("refuses") or \
			JSON.stringify(arrears_worker.s) != withheld_snapshot:
		_fail("Unpaid worker was forced into stockcare despite documented wage arrears.")
		return
	arrears_worker.s["stats"]["money"] = int(StallWorkforce.snapshot(arrears_worker)["arrears"])
	arrears_worker.s["focus"] = 5
	arrears_worker.workforce_action("settle_wage_arrears")
	if int(StallWorkforce.snapshot(arrears_worker)["arrears"]) != 0 or \
			StallWorkforce.customer_service_bonus(arrears_worker) <= 0:
		_fail("Worker pay settlement failed to remove the documented strike without inventing clients.")
		return
	# Actual employee payroll is senior to supplier settlement. The
	# cooperative's cash pressure preview must disclose those salaries
	# instead of overstating the money left for stock delivery.
	var payroll_supplier: LifeState = _employer("STAGE33-PAYROLL-SUPPLIER","esi")
	payroll_supplier.street_action("join_coop")
	payroll_supplier.forward_order_action("reserve_basic")
	payroll_supplier.end_week()
	var before_supplier_view: String = JSON.stringify(payroll_supplier.s)
	var canonical_view: Dictionary = WeekReckoning.preview(payroll_supplier)
	var supplier_cash_only: Dictionary = SupplierDeskPanel.liquidity_snapshot(payroll_supplier,0,"")
	var supplier_remaining: int = int(canonical_view.get("supplier_balance_due",0))
	var due_payroll: int = int(canonical_view.get("estimated_worker_payment",0))
	var expected_available: int = int(payroll_supplier.s["stats"]["money"]) - \
		int(canonical_view.get("estimated_household_cost",0)) - \
		int(canonical_view.get("estimated_stall_payment_including_arrears",0)) - \
		due_payroll - supplier_remaining
	var paid_ahead: Dictionary = SupplierDeskPanel.liquidity_snapshot(
		payroll_supplier,supplier_remaining,"prepay_balance")
	if not bool(supplier_cash_only.get("available",false)) or \
			not bool(canonical_view.get("supplier_due_next",false)) or \
			due_payroll < 65 or \
			int(supplier_cash_only.get("next_worker_payroll_estimate",-1)) != due_payroll or \
			int(supplier_cash_only.get("next_supplier_balance_due",-1)) != supplier_remaining or \
			int(supplier_cash_only.get("next_week_cash_only_buffer",0)) != expected_available or \
			int(paid_ahead.get("next_worker_payroll_estimate",-1)) != due_payroll or \
			int(paid_ahead.get("next_supplier_balance_due",-1)) != 0 or \
			int(paid_ahead.get("next_week_cash_only_buffer",0)) != expected_available or \
			JSON.stringify(payroll_supplier.s) != before_supplier_view:
		_fail("Supplier quote omitted real priority payroll, paid twice or mutated income without consent.")
		return
	# A Stage 32 saved employment contract without new Stage 33 role
	# keys must retain the employee, salary, cash, and real ownership.
	var legacy_worker: LifeState = _employer("STAGE33-LEGACY-EMPLOYEE","kwame")
	var worker_record: Dictionary = StallWorkforce.record(legacy_worker)
	for field in ["work_mode","strain","last_assignment_week",
			"last_counter_sale_week","counter_weeks","stockcare_weeks",
			"rest_weeks","overwork_exits"]:
		worker_record.erase(field)
	var legacy_cash: int = int(legacy_worker.s["stats"]["money"])
	var legacy_seed: int = int(legacy_worker.s["seed"])
	StallWorkforce.migrate(legacy_worker.s["street"])
	if not bool(StallWorkforce.snapshot(legacy_worker).get("active",false)) or \
			str(StallWorkforce.snapshot(legacy_worker).get("work_mode","")) != "counter" or \
			int(StallWorkforce.snapshot(legacy_worker).get("strain",-1)) != 0 or \
			int(legacy_worker.s["stats"]["money"]) != legacy_cash or \
			int(legacy_worker.s["seed"]) != legacy_seed:
		_fail("Stage 33 migration erased a real Stage 32 employee or introduced imaginary wages.")
		return
	# Physical scene: a posted rota, an actual visible colleague and
	# an absent person on paid rest, without virtual remote assignment.
	var fixture := LifeState.new()
	fixture.new_game("STAGE33-PHYSICAL-WORK","working")
	fixture.travel("market")
	fixture.s["stats"]["money"] = 6500
	fixture.save_game()
	var scene: PackedScene = load("res://godot/scenes/free_roam.tscn")
	if scene == null:
		_fail("No physical Old Market 3D scene.")
		return
	var world: Node3D = scene.instantiate()
	root.add_child(world)
	for i in range(8):
		await physics_frame
	_at_desk(world)
	world.call("_open_stall_desk")
	var panel: StallLedgerPanel = world.stall_panel
	panel.call("_choose","lease")
	panel.confirm_button.pressed.emit()
	panel.close_button.pressed.emit()
	world.call("_open_stall_desk")
	panel.call("_choose","hire_esi")
	panel.confirm_button.pressed.emit()
	var person_before: Dictionary = world.stage33_diagnostics()
	if panel.mode != "receipt" or \
			not bool(person_before.get("physical_presence",{}).get("working_on_floor",false)) or \
			int(person_before.get("counter_customer_bonus",-1)) != 1:
		_fail("A hired worker was not genuinely serving the leased 3D market counter.")
		return
	panel.close_button.pressed.emit()
	world.call("_open_stall_desk")
	var staged: String = JSON.stringify(world.life.s)
	panel.call("_choose","assign_rest")
	if panel.mode != "preview" or staged != JSON.stringify(world.life.s):
		_fail("Physical rota quote altered saved worker before consent.")
		return
	panel.back_button.pressed.emit()
	if panel.mode != "dashboard" or JSON.stringify(world.life.s) != staged:
		_fail("Rejecting paid rest changed wages, time or the staff rota.")
		return
	panel.call("_choose","assign_rest")
	var focus_before_role: int = int(world.life.s["focus"])
	var cash_before_role: int = int(world.life.s["stats"]["money"])
	panel.confirm_button.pressed.emit()
	var resting: Dictionary = world.stage33_diagnostics()
	if panel.mode != "receipt" or \
			int(world.life.s["focus"]) != focus_before_role-1 or \
			int(world.life.s["stats"]["money"]) != cash_before_role or \
			str(resting.get("actual_worker",{}).get("work_mode","")) != "rest" or \
			bool(resting.get("physical_presence",{}).get("working_on_floor",true)) or \
			not str(resting.get("physical_presence",{}).get("label","")).contains("PAID REST") or \
			int(resting.get("counter_customer_bonus",99)) != 0:
		_fail("Real 3D worker did not disappear from counter duty on paid rest.")
		return
	var paid_rest_state: String = JSON.stringify(world.life.s)
	panel.confirm_button.pressed.emit()
	world.call("_confirm_stall_action")
	if JSON.stringify(world.life.s) != paid_rest_state:
		_fail("Repeated physical rota confirmation changed the employee twice.")
		return
	world.free()
	print("STAGE33 PASS: distinct worker skills; actual counter customers and stockcare.")
	print("Original RNG preserved; saved paid rest, refused unsafe work, unpaid wage strike.")
	print("3D physical consent/worker visibility and no phantom money or goods verified.")
	quit(0)
