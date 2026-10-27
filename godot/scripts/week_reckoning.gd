extends RefCounted
class_name WeekReckoning
## Stage 19: read-only estimates before a one-way household/week transition.
## No RNG consumption, save mutation or synthetic "morality" prediction.
## Reuses the canonical LifeState economy configuration and bonds.

static func preview(state: LifeState) -> Dictionary:
	if state == null or not state.is_alive():
		return {"allowed":false,"reason":"This life has ended."}
	if str(state.s.get("active_event","")) != "":
		return {"allowed":false,"reason":"Resolve the current conversation first."}
	var before_week: int = int(state.s.get("week",1))
	var coming_week: int = before_week + 1
	var economy: Dictionary = state.s.get("economy",{})
	var rules: Dictionary = state.config.get("economy",{})
	var life_data: Dictionary = state.s.get("life",{})
	var bonds: Dictionary = life_data.get("bonds",{})
	var dependents: int = maxi(0,int(bonds.get("dependents",0)))
	var debt: int = maxi(0,int(state.s.get("stats",{}).get("debt",0)))
	var cash: int = int(state.s.get("stats",{}).get("money",0))
	var base_living: int = int(rules.get("living_cost",125))
	var dependent_living: int = int(state.lifetime.get("dependent_cost",18))
	var inflation: float = float(economy.get("annual_inflation",0.1))
	var price_index: float = float(economy.get("price_index",1.0))
	var forecast_index: float = price_index*pow(1.0+inflation,1.0/52.0)
	var estimated_expenses: int = roundi(float(base_living+dependent_living*dependents)*forecast_index)
	var household_housing: Dictionary = HouseholdHousing.record(state)
	var housing_mode: String = str(household_housing.get("mode","shared"))
	var estimated_private_rent: int = roundi(float(HouseholdHousing.PRIVATE_RENT_PREMIUM_BASE)*forecast_index) if housing_mode == "private" else 0
	if housing_mode == "family":
		estimated_expenses = maxi(1,estimated_expenses-roundi(float(HouseholdHousing.FAMILY_SHARED_RELIEF_BASE)*forecast_index))

	var interest: int = maxi(1,ceili(float(debt)*float(rules.get("debt_weekly_interest",0.011)))) if debt > 0 else 0
	var cycle_weeks: int = maxi(1,int(rules.get("economic_cycle_weeks",13)))
	var price_may_change: bool = coming_week % cycle_weeks == 0
	var current_age: int = int(state.s.get("player",{}).get("age",22))
	var next_age: int = 22 + int((coming_week-1)/52)
	var civic: Dictionary = state.s.get("street",{}).get("civic",{})
	var pending: Array = civic.get("pending",[])
	var stall: Dictionary = StallEconomy.record(state)
	var stall_active: bool = bool(stall.get("active",false))
	var tentative_stall_rent: int = StallEconomy.weekly_rent(forecast_index) if stall_active else 0
	var due_stall: int = tentative_stall_rent+int(stall.get("arrears",0)) if stall_active else 0
	var employee: Dictionary = StallWorkforce.record(state)
	var staff_active: bool = bool(employee.get("active",false))
	var staff_wage: int = maxi(1,roundi(float(int(employee.get("base_wage",0)))*forecast_index)) if staff_active else 0
	var staff_arrears: int = int(employee.get("arrears",0))
	var buyer_book: Dictionary = MarketCustomerReceipts.snapshot(state)
	var oldest_buyer: Dictionary = buyer_book.get("oldest_unresolved",{})
	var buyer_due: bool = not oldest_buyer.is_empty() and not bool(oldest_buyer.get("warned",false)) and \
		coming_week >= int(oldest_buyer.get("week_opened",0))+2
	var supplier_book: Dictionary = MarketSupplierCommitment.record(state)
	var supplier_pending: Dictionary = supplier_book.get("pending",{})
	var supplier_due_next: bool = not supplier_pending.is_empty() and int(supplier_pending.get("due_week",0)) <= coming_week
	# Old saves can carry an overdue contract. Settlement processes any order
	# with due_week <= the newly committed week, so preview must warn too.
	return {
		"allowed":true,"week_before":before_week,"week_after":coming_week,
		"age_before":current_age,"age_after":next_age,
		"cash_before":cash,"debt_before":debt,"focus_before":int(state.s.get("focus",0)),
		"estimated_household_cost":estimated_expenses,
		"housing_mode":housing_mode,
		"estimated_private_housing_rent":estimated_private_rent,
		"housing_arrears_before":int(household_housing.get("arrears",0)),
		"housing_missed_weeks_before":int(household_housing.get("missed_weeks",0)),
		"housing_lifetime_paid_before":int(household_housing.get("lifetime_premium_paid",0)),
		"housing_evictions_before":int(household_housing.get("evictions",0)),
		"housing_attention_before":int(household_housing.get("family_attention_weeks",0)),
		"housing_care_due_next":housing_mode == "family" and coming_week % 4 == 0,
		"housing_care_given_this_cycle":int(household_housing.get("care_last_week",0)) > int(household_housing.get("care_due_last_week",0)),
		"housing_missed_care_cycles_before":int(household_housing.get("missed_care_cycles",0)),
		"family_invitations_withdrawn_before":int(household_housing.get("family_invitation_withdrawn",0)),

		"stall_active":stall_active,
		"worker_active":staff_active,
		"worker_name":str(employee.get("name","")) if staff_active else "",
		"worker_role":str(employee.get("work_mode","counter")) if staff_active else "",
		"worker_strain":int(employee.get("strain",0)),
		"worker_requests_rest":staff_active and int(employee.get("strain",0)) >= StallWorkforce.REST_REQUEST_STRAIN,
		"worker_service_bonus":StallWorkforce.customer_service_bonus(state),
		"worker_stockcare_multiplier":StallWorkforce.spoilage_multiplier(state),
		"buyer_unanswered_count":int(buyer_book.get("unresolved_claims",0)),
		"buyer_oldest_claim_id":int(oldest_buyer.get("id",0)),
		"buyer_relationship_warning_next":buyer_due,
		"buyer_remarks_are_not_proven":true,
		"expected_payroll_before_supplier":staff_wage,
		"wage_arrears_before":staff_arrears,
		"estimated_worker_payment":staff_wage+staff_arrears if staff_active else 0,
		"worker_lifetime_paid_before":int(employee.get("lifetime_paid",0)),
		"worker_quit_count_before":int(employee.get("quit_count",0)),
		"supplier_due_next":supplier_due_next,
		"supplier_historic_dispute":not supplier_book.get("quarantined_pending",{}).is_empty(),
		"supplier_balance_due":int(supplier_pending.get("balance",0)) if supplier_due_next else 0,
		"supplier_units_due":int(supplier_pending.get("units",0)) if supplier_due_next else 0,
		"supplier_type_due":str(supplier_pending.get("quality","")) if supplier_due_next else "",
		"supplier_deposit_at_risk":int(supplier_pending.get("deposit",0)) if supplier_due_next else 0,
		"supplier_delivered_before":int(supplier_book.get("delivered",0)),
		"supplier_defaulted_before":int(supplier_book.get("defaulted",0)),
		"estimated_stall_rent":tentative_stall_rent,
		"estimated_stall_payment_including_arrears":due_stall,
		"stall_arrears_before":int(stall.get("arrears",0)),
		"stall_lifetime_rent_before":int(stall.get("lifetime_rent",0)),
		"stall_missed_weeks_before":int(stall.get("missed_weeks",0)),
		"stall_evictions_before":int(stall.get("evictions",0)),
		"estimated_cash_after_household_only":cash-estimated_expenses,
		"estimated_interest_added_to_debt":interest,
		"dependent_count":dependents,"pending_petitions":pending.size(),
		"possible_inflation_update":price_may_change,
		"forecast_is_guarantee":false,
		"notice":"Household costs will be charged. Prices, wages, NPC choices, petitions, obligations and chance events may change the final outcome."
	}

static func receipt(before: Dictionary, state: LifeState, outcome: String) -> Dictionary:
	var after_week: int = int(state.s.get("week",0))
	if not bool(before.get("allowed",false)) or after_week != int(before.get("week_before",-1))+1:
		return {"advanced":false,"message":outcome}
	var after_cash: int = int(state.s["stats"]["money"])
	var after_debt: int = int(state.s["stats"]["debt"])
	var after_age: int = int(state.s["player"]["age"])
	var actual_expense: int = int(state.s["economy"].get("weekly_household_cost",0))
	var current_housing: Dictionary = HouseholdHousing.record(state)
	var current_stall: Dictionary = StallEconomy.record(state)
	var supplier_book: Dictionary = MarketSupplierCommitment.record(state)
	var current_worker: Dictionary = StallWorkforce.record(state)
	return {
		"advanced":true,"week_after":after_week,"age_after":after_age,
		"cash_before":int(before["cash_before"]),"cash_after":after_cash,
		"cash_change":after_cash-int(before["cash_before"]),
		"debt_before":int(before["debt_before"]),"debt_after":after_debt,
		"debt_change":after_debt-int(before["debt_before"]),
		"actual_household_cost":actual_expense,
		"housing_mode_after":str(current_housing.get("mode","shared")),
		"actual_private_housing_paid":int(current_housing.get("lifetime_premium_paid",0))-int(before.get("housing_lifetime_paid_before",0)),
		"actual_housing_arrears_change":int(current_housing.get("arrears",0))-int(before.get("housing_arrears_before",0)),
		"actual_housing_evictions_change":int(current_housing.get("evictions",0))-int(before.get("housing_evictions_before",0)),
		"actual_family_attention_spent":int(current_housing.get("family_attention_weeks",0))-int(before.get("housing_attention_before",0)),
		"actual_family_care_missed_cycle_change":int(current_housing.get("missed_care_cycles",0))-int(before.get("housing_missed_care_cycles_before",0)),
		"actual_family_invitation_withdrawals":int(current_housing.get("family_invitation_withdrawn",0))-int(before.get("family_invitations_withdrawn_before",0)),

		"actual_payroll_paid":int(current_worker.get("lifetime_paid",0))-int(before.get("worker_lifetime_paid_before",0)),
		"actual_unpaid_wage_change":int(current_worker.get("arrears",0))-int(before.get("wage_arrears_before",0)),
		"worker_departures":int(current_worker.get("quit_count",0))-int(before.get("worker_quit_count_before",0)),
		"worker_role_after":str(current_worker.get("work_mode","counter")),
		"worker_strain_after":int(current_worker.get("strain",0)),
		"worker_active_after":bool(current_worker.get("active",false)),
		"supplier_delivered_change":int(supplier_book.get("delivered",0))-int(before.get("supplier_delivered_before",0)),
		"supplier_defaulted_change":int(supplier_book.get("defaulted",0))-int(before.get("supplier_defaulted_before",0)),
		"supplier_settlement_note":str(supplier_book.get("history",[])[0].get("text","")) if (int(supplier_book.get("delivered",0)) > int(before.get("supplier_delivered_before",0)) or int(supplier_book.get("defaulted",0)) > int(before.get("supplier_defaulted_before",0))) and not supplier_book.get("history",[]).is_empty() else "",
		"actual_stall_rent_paid":int(current_stall.get("lifetime_rent",0))-int(before.get("stall_lifetime_rent_before",0)),
		"actual_stall_arrears_change":int(current_stall.get("arrears",0))-int(before.get("stall_arrears_before",0)),
		"actual_stall_evictions_change":int(current_stall.get("evictions",0))-int(before.get("stall_evictions_before",0)),
		"stall_still_active":bool(current_stall.get("active",false)),
		"focus_after":int(state.s.get("focus",0)),
		"player_alive":state.is_alive(),"message":outcome,
		"ledger_is_not_identical_to_household_only":true
	}
