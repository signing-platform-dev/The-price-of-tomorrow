extends RefCounted
class_name StallWorkforce
## Stage 32 — a real one-worker employer, not passive income.
## The worker has an identity, a wage, an enforceable unpaid claim and the
## ability to leave after repeated missed wages. No random customers,
## simulated employee revenue or untracked finance changes are created.
const CANDIDATES := {
	"esi":{"name":"Esi Agyeman","base_wage":65,
		"service_bonus":1,"spoilage_multiplier":0.33,
		"perspective":"Supporting family makes reliable wages more important than promises of future success."},
	"kwame":{"name":"Kwame Asante","base_wage":82,
		"service_bonus":2,"spoilage_multiplier":0.50,
		"perspective":"Learning the trade matters, but he will not work indefinitely for unpaid wages."}
}
const MAX_HISTORY := 32
const MISSED_WAGES_QUIT := 2
const SHIFT_ACTIONS := {"assign_counter":"counter","assign_stockcare":"stockcare","assign_rest":"rest"}
const REST_REQUEST_STRAIN := 6
const OVERWORK_EXIT_STRAIN := 9
const ACTIONS := ["hire_esi","hire_kwame","end_contract","settle_wage_arrears",
	"assign_counter","assign_stockcare","assign_rest"]

static func initial() -> Dictionary:
	return {"active":false,"id":"","name":"","base_wage":0,
		"hire_week":0,"last_hired_week":0,"last_paid_week":0,
		"arrears":0,"missed_weeks":0,"lifetime_paid":0,
		"lifetime_separation_paid":0,"last_due":0,
		"quit_count":0,"termination_reason":"","history":[],
		"work_mode":"counter","strain":0,"last_assignment_week":0,
		"last_counter_sale_week":0,"counter_weeks":0,
		"stockcare_weeks":0,"rest_weeks":0,"overwork_exits":0}

static func migrate(street: Dictionary) -> void:
	if not street.has("stall_workforce") or not street["stall_workforce"] is Dictionary:
		street["stall_workforce"] = initial()
	var work: Dictionary = street["stall_workforce"]
	var defaults: Dictionary = initial()
	for key in defaults:
		if not work.has(key):
			work[key] = defaults[key]
	for key in ["base_wage","hire_week","last_hired_week","last_paid_week",
			"arrears","missed_weeks","lifetime_paid","lifetime_separation_paid",
			"last_due","quit_count","strain","last_assignment_week",
			"last_counter_sale_week","counter_weeks","stockcare_weeks",
			"rest_weeks","overwork_exits"]:
		if not (work[key] is int or work[key] is float):
			work[key] = 0
		work[key] = maxi(0,int(work[key]))
	if not work["history"] is Array:
		work["history"] = []
	if not ["counter","stockcare","rest"].has(str(work.get("work_mode","counter"))):
		work["work_mode"] = "rest"
	if not str(work["id"]).is_empty() and not CANDIDATES.has(str(work["id"])):
		# A damaged historic personnel record is not proof of a real hire.
		work["active"] = false
		work["termination_reason"] = "Unverified historic worker identity."
	if bool(work["active"]) and (str(work["id"]).is_empty() or int(work["base_wage"]) <= 0):
		work["active"] = false
		work["termination_reason"] = "Historic wage terms could not be verified."

static func record(state: LifeState) -> Dictionary:
	var street: Dictionary = state.s["street"]
	migrate(street)
	return street["stall_workforce"]

static func _note(work: Dictionary, week: int, message: String) -> void:
	work["history"].push_front({"week":week,"text":message})
	if work["history"].size() > MAX_HISTORY:
		work["history"].resize(MAX_HISTORY)

static func can_work(state: LifeState) -> bool:
	var worker: Dictionary = record(state)
	return bool(worker.get("active",false)) and \
		bool(StallEconomy.record(state).get("active",false)) and \
		int(worker.get("arrears",0)) == 0 and \
		int(worker.get("strain",0)) < REST_REQUEST_STRAIN

static func customer_service_bonus(state: LifeState) -> int:
	var worker: Dictionary = record(state)
	if not can_work(state) or str(worker.get("work_mode","counter")) != "counter":
		return 0
	var skills: Dictionary = CANDIDATES.get(str(worker.get("id","")),{})
	return int(skills.get("service_bonus",0))

static func spoilage_multiplier(state: LifeState) -> float:
	var worker: Dictionary = record(state)
	if not can_work(state) or str(worker.get("work_mode","counter")) != "stockcare":
		return 1.0
	var skills: Dictionary = CANDIDATES.get(str(worker.get("id","")),{})
	return float(skills.get("spoilage_multiplier",1.0))

static func note_actual_counter_sale(state: LifeState, sold_units: int) -> void:
	if sold_units > 0 and customer_service_bonus(state) > 0:
		var worker: Dictionary = record(state)
		worker["last_counter_sale_week"] = int(state.s["week"])

static func wage_due(state: LifeState) -> int:
	var work: Dictionary = record(state)
	if not bool(work["active"]):
		return 0
	return maxi(1,roundi(float(work["base_wage"])*float(state.s["economy"]["price_index"])))

static func separation_due(state: LifeState) -> int:
	return maxi(1,ceili(float(wage_due(state))*0.5))

static func availability(state: LifeState, action: String) -> String:
	if state == null or not state.is_alive():
		return "This finite life has ended."
	if not ACTIONS.has(action):
		return "Unknown worker-contract decision."
	if str(state.s.get("active_event","")) != "":
		return "Resolve the ongoing story before changing employment."
	if str(state.s.get("district","")) != "market":
		return "Visit the physical market stall first."
	if int(state.s.get("focus",0)) < 1:
		return "One remaining time unit is required."
	var stall: Dictionary = StallEconomy.record(state)
	var work: Dictionary = record(state)
	var cash: int = int(state.s["stats"]["money"])
	if action.begins_with("hire_"):
		var candidate_id: String = action.trim_prefix("hire_")
		if not CANDIDATES.has(candidate_id):
			return "This applicant has not been interviewed."
		if bool(work["active"]):
			return "Your stall already employs one assistant."
		# Labor debts take precedence even after a separate rent eviction.
		# Workers' unpaid claims cannot be hidden behind a lost lease.
		if int(work["arrears"]) > 0:
			return "Settle the prior worker's outstanding wages before hiring anyone."
		if not bool(stall.get("active",false)):
			return "A real leased stall is needed before hiring staff."
		if int(work["last_hired_week"]) == int(state.s["week"]):
			return "You have already hired somebody this week."
	elif SHIFT_ACTIONS.has(action):
		if not bool(work.get("active",false)) or not bool(stall.get("active",false)):
			return "There is no current on-site employee to schedule."
		if int(work.get("last_assignment_week",0)) == int(state.s["week"]):
			return "This employee has already had one formal schedule change this week."
		var desired: String = str(SHIFT_ACTIONS[action])
		if str(work.get("work_mode","counter")) == desired:
			return "This working schedule is already posted."
		if desired != "rest" and int(work.get("arrears",0)) > 0:
			return "%s refuses reassignment while NC %d in wages remains unpaid." % [
				str(work.get("name","Worker")),int(work.get("arrears",0))]
		if desired != "rest" and int(work.get("strain",0)) >= REST_REQUEST_STRAIN:
			return "%s refuses another work shift without sufficient rest." % str(work.get("name","Worker"))
		if desired == "stockcare" and int(work.get("last_counter_sale_week",0)) == int(state.s["week"]):
			return "This worker already served buyers today; relabeling that week as stockcare cannot erase their work."
	elif action == "end_contract":
		if not bool(work["active"]):
			return "There is no employee contract to end."
		var exit_cost: int = int(work["arrears"])+separation_due(state)
		if cash < exit_cost:
			return "You need NC %d for outstanding wages and the worker's documented exit payment." % exit_cost
	elif action == "settle_wage_arrears":
		if int(work["arrears"]) <= 0:
			return "No wages remain outstanding."
		if cash < int(work["arrears"]):
			return "NC %d is required to settle documented unpaid wages." % int(work["arrears"])
	return ""

static func signature(state: LifeState) -> String:
	if state == null:
		return ""
	return JSON.stringify({"week":state.s.get("week",0),"district":state.s.get("district",""),
		"event":state.s.get("active_event",""),"focus":state.s.get("focus",0),
		"alive":state.is_alive(),"money":state.s["stats"].get("money",0),
		"price_index":state.s["economy"].get("price_index",1.0),
		"stall":StallEconomy.record(state).duplicate(true),
		"worker":record(state).duplicate(true)})

static func quote(state: LifeState, action: String) -> Dictionary:
	var message: String = availability(state,action)
	var work: Dictionary = record(state)
	var id: String = action.trim_prefix("hire_") if action.begins_with("hire_") else str(work.get("id",""))
	var terms: Dictionary = CANDIDATES.get(id,{})
	var index: float = float(state.s["economy"]["price_index"])
	var contract_wage: int = maxi(1,roundi(float(int(terms.get("base_wage",0)))*index)) if not terms.is_empty() else 0
	var upfront: int = int(work["arrears"])+separation_due(state) if action == "end_contract" else (
		int(work["arrears"]) if action == "settle_wage_arrears" else 0)
	return {"action":action,"allowed":message == "","reason":message,
		"signature":signature(state),"candidate":id,
		"candidate_name":str(terms.get("name",work.get("name",""))),
		"candidate_perspective":str(terms.get("perspective","")),
		"shift_now":str(work.get("work_mode","counter")),
		"shift_requested":str(SHIFT_ACTIONS.get(action,"")),
		"strain":int(work.get("strain",0)),
		"rest_requested":int(work.get("strain",0)) >= REST_REQUEST_STRAIN,
		"candidate_service_bonus":int(terms.get("service_bonus",0)),
		"candidate_stockcare_spoilage_multiplier":float(terms.get("spoilage_multiplier",1.0)),
		"weekly_wage_estimate":contract_wage if action.begins_with("hire_") else wage_due(state),
		"upfront_cash":upfront,"arrears":int(work["arrears"]),
		"separation_cost":separation_due(state) if action == "end_contract" else 0,
		"money":int(state.s["stats"]["money"]),"focus":int(state.s["focus"]),
		"basic":int(state.s["street"]["inventory"]["basic"]),
		"quality":int(state.s["street"]["inventory"]["quality"]),
		"week":int(state.s["week"]),"worker_active":bool(work["active"]),
		"no_guaranteed_sales":true,"cash_due_before_supplier":true}

static func execute(state: LifeState, action: String) -> String:
	var reason: String = availability(state,action)
	if reason != "":
		return reason
	var work: Dictionary = record(state)
	var week: int = int(state.s["week"])
	var message := ""
	if action.begins_with("hire_"):
		var id: String = action.trim_prefix("hire_")
		var candidate: Dictionary = CANDIDATES[id]
		work["active"] = true
		work["id"] = id
		work["name"] = str(candidate["name"])
		work["base_wage"] = int(candidate["base_wage"])
		work["hire_week"] = week
		work["last_hired_week"] = week
		work["last_paid_week"] = week
		work["missed_weeks"] = 0
		work["work_mode"] = "counter"
		work["strain"] = 0
		work["last_assignment_week"] = 0
		work["last_counter_sale_week"] = 0
		work["termination_reason"] = ""
		message = "%s accepted a documented NC %d base weekly wage. The first inflation-indexed wage falls due NEXT week after household expenses and stall rent, before supplier settlement. The worker has obligations and may leave if not paid." % [
			str(work["name"]),int(work["base_wage"])]
	elif SHIFT_ACTIONS.has(action):
		var role: String = str(SHIFT_ACTIONS[action])
		work["work_mode"] = role
		work["last_assignment_week"] = week
		message = "%s accepted %s duty. This used a real management time unit, not cash. COUNTER can influence authentic buyers; STOCKCARE protects real owned goods; PAID REST protects the person while yielding no commercial bonus. Wages are still owed." % [
			str(work.get("name","Employee")),role.to_upper()]
	elif action == "settle_wage_arrears":
		var cleared: int = int(work["arrears"])
		state.s["stats"]["money"] = int(state.s["stats"]["money"])-cleared
		state._ledger("Unpaid stall worker wages settled",-cleared)
		work["lifetime_paid"] = int(work["lifetime_paid"])+cleared
		work["arrears"] = 0
		work["missed_weeks"] = 0
		message = "NC %d in actual unpaid wages was paid to the worker. No inventory, sales or completed shift was created." % cleared
	elif action == "end_contract":
		var arrears_paid: int = int(work["arrears"])
		var notice: int = separation_due(state)
		if arrears_paid > 0:
			state.s["stats"]["money"] = int(state.s["stats"]["money"])-arrears_paid
			state._ledger("Unpaid stall worker wages settled",-arrears_paid)
			work["lifetime_paid"] = int(work["lifetime_paid"])+arrears_paid
		state.s["stats"]["money"] = int(state.s["stats"]["money"])-notice
		state._ledger("Stall assistant separation payment",-notice)
		work["lifetime_separation_paid"] = int(work["lifetime_separation_paid"])+notice
		work["arrears"] = 0
		work["active"] = false
		work["termination_reason"] = "Contract ended by shopkeeper with settlement."
		message = "%s's employment ended with NC %d notice compensation and NC %d outstanding wages paid. Their future time and work are not yours to command." % [
			str(work["name"]),notice,arrears_paid]
	state.s["focus"] = int(state.s["focus"])-1
	_note(work,week,message)
	state._remember(message,"career")
	state.save_game()
	return message

static func charge_week(state: LifeState) -> String:
	var work: Dictionary = record(state)
	var week: int = int(state.s["week"])
	if not bool(work["active"]) or int(work["last_paid_week"]) >= week:
		return ""
	var amount: int = wage_due(state)
	var total: int = amount+int(work["arrears"])
	var cash: int = int(state.s["stats"]["money"])
	work["last_paid_week"] = week
	work["last_due"] = amount
	var message := ""
	if cash >= total:
		state.s["stats"]["money"] = cash-total
		state._ledger("Stall worker payroll and arrears",-total)
		work["lifetime_paid"] = int(work["lifetime_paid"])+total
		work["arrears"] = 0
		work["missed_weeks"] = 0
		message = "%s received NC %d actual payroll (including any prior wage debt); no passive profit was created." % [
			str(work["name"]),total]
	else:
		work["arrears"] = total
		work["missed_weeks"] = int(work["missed_weeks"])+1
		message = "%s's NC %d wages could not be fully paid; NC %d in documented salary remains owing." % [
			str(work["name"]),amount,total]
		if int(work["missed_weeks"]) >= MISSED_WAGES_QUIT:
			work["active"] = false
			work["quit_count"] = int(work["quit_count"])+1
			work["termination_reason"] = "Worker withdrew labour after repeated missed wages."
			message += " They chose to leave the job. The player's wage debt did NOT disappear."
			state._effects({"stress":2,"trust":-1})
	if bool(work["active"]) and int(work.get("arrears",0)) > 0:
		# Withheld unpaid labour cannot also exhaust someone through
		# fictional work. Actual wage claims remain untouched.
		message += " They are withholding work: no customer help, stock care, or additional shift exhaustion."
	elif bool(work["active"]):
		var role: String = str(work.get("work_mode","counter"))
		if role == "rest":
			work["strain"] = maxi(0,int(work["strain"])-3)
			work["rest_weeks"] = int(work["rest_weeks"])+1
			message += " Paid rest reduced accumulated exhaustion; no shop benefits were generated."
		else:
			work["strain"] = int(work["strain"])+(2 if role == "counter" else 1)
			var week_key: String = "counter_weeks" if role == "counter" else "stockcare_weeks"
			work[week_key] = int(work.get(week_key,0))+1
			if int(work["strain"]) >= REST_REQUEST_STRAIN:
				message += " %s requested rest and may withhold labour until recovered." % str(work["name"])
			if int(work["strain"]) >= OVERWORK_EXIT_STRAIN:
				work["active"] = false
				work["quit_count"] = int(work["quit_count"])+1
				work["overwork_exits"] = int(work["overwork_exits"])+1
				work["termination_reason"] = "Worker ended an unsafe sustained rota; recorded wage claims remain."
				message += " They withdrew their labour permanently after repeated rest requests were ignored."
				state._effects({"stress":1,"trust":-1})
	if not bool(StallEconomy.record(state).get("active",false)) and bool(work["active"]):
		work["active"] = false
		work["termination_reason"] = "The market stall closed; recorded wage claims remain."
		message += " The stall closed and the contract ended; any wage claim remains."
	_note(work,week,message)
	state._remember(message,"finance")
	return message

static func snapshot(state: LifeState) -> Dictionary:
	var work: Dictionary = record(state)
	return {"active":bool(work["active"]),"id":str(work["id"]),
		"name":str(work["name"]),"base_wage":int(work["base_wage"]),
		"estimated_next_wage":wage_due(state),
		"arrears":int(work["arrears"]),"last_due":int(work["last_due"]),
		"missed_weeks":int(work["missed_weeks"]),
		"lifetime_paid":int(work["lifetime_paid"]),
		"lifetime_separation_paid":int(work["lifetime_separation_paid"]),
		"quit_count":int(work["quit_count"]),
		"termination_reason":str(work["termination_reason"]),
		"hire_week":int(work["hire_week"]),
		"last_paid_week":int(work["last_paid_week"]),
		"work_mode":str(work.get("work_mode","counter")),
		"strain":int(work.get("strain",0)),
		"rest_requested":int(work.get("strain",0)) >= REST_REQUEST_STRAIN,
		"service_bonus":customer_service_bonus(state),
		"spoilage_multiplier":spoilage_multiplier(state),
		"last_assignment_week":int(work.get("last_assignment_week",0)),
		"overwork_exits":int(work.get("overwork_exits",0)),
		"rest_weeks":int(work.get("rest_weeks",0)),
		"has_no_automatic_income":true}
