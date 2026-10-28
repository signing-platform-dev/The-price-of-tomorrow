extends RefCounted
class_name HouseholdHousing
## Stage 38: honest recurring household choices alongside existing family costs.
## A baseline shared household is already paid in LifeState.end_week.
## Alternative homes can cost actual money, raise owed rent or consume time.
## No passive income, no free cash, no new RNG roll, no morality score.

const MOVE_SETUP_BASE := 90
const PRIVATE_RENT_PREMIUM_BASE := 45
const FAMILY_SHARED_RELIEF_BASE := 25
const EVICTION_AFTER_MISSED_WEEKS := 2

static func initial() -> Dictionary:
	return {"mode":"shared","arrears":0,"missed_weeks":0,
		"last_changed_week":0,"last_charged_week":0,"evictions":0,
		"lifetime_setup":0,"lifetime_premium_paid":0,
		"family_attention_weeks":0,"care_last_week":0,"care_due_last_week":0,
		"missed_care_cycles":0,"family_invitation_withdrawn":0,
		"family_blocked_until_week":0,"history":[]}

static func migrate(saved: Dictionary) -> void:
	if not saved.has("household_housing") or not saved["household_housing"] is Dictionary:
		saved["household_housing"] = initial()
	var record: Dictionary = saved["household_housing"]
	var defaults: Dictionary = initial()
	for key in defaults:
		if not record.has(key):
			record[key] = defaults[key]
	if not ["shared","private","family"].has(str(record.get("mode",""))):
		# Never invent occupancy or refund money from a broken old save.
		record["mode"] = "shared"
	if not record["history"] is Array:
		record["history"] = []
	for field in ["arrears","missed_weeks","last_changed_week","last_charged_week",
		"evictions","lifetime_setup","lifetime_premium_paid","family_attention_weeks",
		"care_last_week","care_due_last_week","missed_care_cycles","family_invitation_withdrawn",
		"family_blocked_until_week"]:
		if not record[field] is int and not record[field] is float:
			record[field] = defaults[field]
		record[field] = maxi(0,int(record[field]))

static func record(state: LifeState) -> Dictionary:
	return state.s.get("household_housing",initial())

static func _inflated(state: LifeState, amount: int) -> int:
	return maxi(1,roundi(float(amount)*float(state.s["economy"]["price_index"])))

static func weekly_premium(state: LifeState) -> int:
	if str(record(state).get("mode","shared")) != "private":
		return 0
	return _inflated(state,PRIVATE_RENT_PREMIUM_BASE)

static func weekly_relief(state: LifeState) -> int:
	if str(record(state).get("mode","shared")) != "family":
		return 0
	return _inflated(state,FAMILY_SHARED_RELIEF_BASE)

static func household_cost(state: LifeState, base: int) -> int:
	# The existing mandatory home/living bill is charged exactly once.
	# Co-housing shares a *portion* of that bill, it never pays the player.
	return maxi(1,base-weekly_relief(state))

static func availability(state: LifeState, action: String) -> String:
	if state == null or not state.is_alive():
		return "This life has ended."
	var s: Dictionary = state.s
	if str(s.get("active_event","")) != "":
		return "Finish the current conversation first."
	if str(s.get("district","")) != "home":
		return "Housing decisions require returning home."
	if int(s.get("focus",0)) < 1:
		return "Changing housing obligations costs one finite time unit."
	var housing: Dictionary = record(state)
	var mode: String = str(housing.get("mode","shared"))
	if action == "move_private":
		if mode == "private":
			return "You already rent this independent room."
		if int(housing.get("arrears",0)) > 0:
			return "Outstanding rent debt must be settled before leasing another independent room."
		if int(s["stats"].get("money",0)) < _inflated(state,MOVE_SETUP_BASE):
			return "The non-refundable private-room setup payment is not affordable."
	elif action == "share_family":
		if int(housing.get("family_blocked_until_week",0)) > int(s["week"]):
			return "After a broken sharing agreement, the relatives will reconsider only in Week %d or later." % int(housing["family_blocked_until_week"])
		if mode == "family":
			return "You are already sharing household responsibilities with relatives."
		if int(s["stats"].get("family",0)) < 1:
			return "No relative has agreed to share their home under the present relationship."
	elif action == "provide_care":
		if mode != "family":
			return "Caregiving under this agreement requires living with relatives."
		if int(housing.get("care_last_week",0)) > int(housing.get("care_due_last_week",0)):
			return "You have already contributed this four-week cycle. Your family can ask again after its next obligation."
	elif action == "return_shared":
		if mode == "shared":
			return "You already live in an ordinary shared household."
	elif action == "settle_arrears":
		var due: int = int(housing.get("arrears",0))
		if due <= 0:
			return "There is no outstanding private-room debt."
		if int(s["stats"].get("money",0)) < due:
			return "You need NC %d actual liquid cash to settle the unpaid rent." % due
	else:
		return "Unknown housing action."
	return ""

static func quote(state: LifeState, action: String) -> Dictionary:
	if state == null:
		return {"action":action,"allowed":false,"reason":"No living character."}
	var restriction: String = availability(state,action)
	var housing: Dictionary = record(state)
	var now_cost: int = _inflated(state,MOVE_SETUP_BASE) if action == "move_private" else (
		int(housing.get("arrears",0)) if action == "settle_arrears" else 0)
	return {"action":action,"allowed":restriction == "","reason":restriction,
		"week":int(state.s["week"]),"cash_due_now":now_cost,
		"weekly_private_premium":_inflated(state,PRIVATE_RENT_PREMIUM_BASE),
		"weekly_family_relief":_inflated(state,FAMILY_SHARED_RELIEF_BASE),
		"arrears":int(housing.get("arrears",0)),
		"mode":str(housing.get("mode","shared")),
		"one_time_unit":1,"no_guaranteed_income":true}

static func _note(housing: Dictionary, week: int, result: String) -> void:
	housing["history"].push_front({"week":week,"text":result})
	if housing["history"].size() > 20:
		housing["history"].resize(20)

static func _mira_memory(state: LifeState, reason: String, relation_delta: int) -> void:
	# A family contract is not only a household statistic. One named
	# character remembers what the player actually did; this is a
	# relationship, NOT a generic morality meter or free social currency.
	if not state.s.get("npcs",{}).has("mira"):
		return
	var mira: Dictionary = state.s["npcs"]["mira"]
	if not mira.get("memories",[]) is Array:
		mira["memories"] = []
	mira["memories"].push_front({"week":int(state.s["week"]),"approach":"shared_housing",
		"text":reason})
	if mira["memories"].size() > 24:
		mira["memories"].resize(24)
	var relations: Dictionary = state.s.get("relations",{})
	relations["mira"] = clampi(int(relations.get("mira",0))+relation_delta,-20,20)

static func execute(state: LifeState, action: String) -> String:
	var forbidden: String = availability(state,action)
	if forbidden != "":
		return forbidden
	var housing: Dictionary = record(state)
	var week: int = int(state.s["week"])
	var result := ""
	if action == "move_private":
		var fee: int = _inflated(state,MOVE_SETUP_BASE)
		state.s["stats"]["money"] = int(state.s["stats"]["money"])-fee
		state._ledger("Private-room relocation setup", -fee)
		housing["lifetime_setup"] = int(housing["lifetime_setup"])+fee
		housing["mode"] = "private"
		housing["missed_weeks"] = 0
		result = "You paid NC %d to arrange an independent room. Each future week adds inflation-indexed NC %d rent beyond ordinary living expenses. Unpaid rent can cost you the room." % [
			fee,_inflated(state,PRIVATE_RENT_PREMIUM_BASE)]
	elif action == "share_family":
		_mira_memory(state,"The player moved in under a shared household agreement; nobody promised unconditional help.",0)
		housing["mode"] = "family"
		housing["missed_weeks"] = 0
		housing["missed_care_cycles"] = 0
		# A relative offers shelter conditionally, rather than a permanently free subsidy.
		housing["care_due_last_week"] = week - (week % 4)
		result = "You accepted relatives' shared roof. Their contributions lower ordinary living costs, but you must CHOOSE whether to give one of your finite time units to family care before the next fourth-week reckoning. Refusing twice may end their offer. Old private rent debt remains owed."
	elif action == "provide_care":
		_mira_memory(state,"They voluntarily gave up a work or study opportunity to help at home.",1)
		housing["care_last_week"] = week
		housing["family_attention_weeks"] = int(housing["family_attention_weeks"])+1
		result = "You chose to give one of this week's limited opportunities to the relatives sharing their roof. They noticed the practical help; you cannot also spend that hour working or studying. The next reckoning will recognise it."
	elif action == "return_shared":
		housing["mode"] = "shared"
		housing["missed_weeks"] = 0
		result = "You moved back into an ordinary shared arrangement. It does not refund prior relocation costs or erase unpaid rent."
	elif action == "settle_arrears":
		var due: int = int(housing["arrears"])
		state.s["stats"]["money"] = int(state.s["stats"]["money"])-due
		state._ledger("Overdue private-room rent settled",-due)
		housing["lifetime_premium_paid"] = int(housing["lifetime_premium_paid"])+due
		housing["arrears"] = 0
		housing["missed_weeks"] = 0
		result = "You paid NC %d of actually outstanding rent. No ownership, income or inventory was created." % due
	state.s["focus"] = int(state.s["focus"])-1
	housing["last_changed_week"] = week
	_note(housing,week,result)
	state._remember(result,"family")
	state.save_game()
	return result

static func charge_week(state: LifeState) -> String:
	var housing: Dictionary = record(state)
	var week: int = int(state.s["week"])
	if int(housing.get("last_charged_week",0)) >= week:
		return ""
	housing["last_charged_week"] = week
	var mode: String = str(housing.get("mode","shared"))
	if mode == "family":
		if week % 4 != 0:
			return ""
		var previous_cycle: int = int(housing.get("care_due_last_week",0))
		var cared: bool = int(housing.get("care_last_week",0)) > previous_cycle
		housing["care_due_last_week"] = week
		if cared:
			housing["missed_care_cycles"] = 0
			var acknowledged := "A relative recalls the time you CHOSE to spend on household care. There is no automatic reward or new cash; the roof remains shared."
			_note(housing,week,acknowledged)
			state._remember(acknowledged,"family")
			return acknowledged
		# The relative has genuine autonomy: they can revoke the living
		# arrangement rather than guaranteeing lifelong free housing.
		housing["missed_care_cycles"] = int(housing["missed_care_cycles"])+1
		state._effects({"family":-1,"stress":1})
		_mira_memory(state,"A pledged four-week household responsibility went unmet; the family had to cover the work.",-1)
		var neglected := "You gave no time to the relatives carrying the shared household work. They are dissatisfied; no time was automatically taken from your next week."
		if int(housing["missed_care_cycles"]) >= 2:
			housing["mode"] = "shared"
			housing["family_invitation_withdrawn"] = int(housing["family_invitation_withdrawn"])+1
			housing["family_blocked_until_week"] = week+12
			_mira_memory(state,"After two consecutive missed obligations, the family withdrew shelter without erasing earlier debts.",-2)
			neglected += " After repeated neglect, the relatives withdrew their offer of shared accommodation. Your previous private-room debts remain owed."
		_note(housing,week,neglected)
		state._remember(neglected,"family")
		return neglected
	if mode != "private":
		return ""
	var new_rent: int = _inflated(state,PRIVATE_RENT_PREMIUM_BASE)
	var money: int = int(state.s["stats"]["money"])
	if money >= new_rent:
		state.s["stats"]["money"] = money-new_rent
		state._ledger("Private-room weekly premium",-new_rent)
		housing["lifetime_premium_paid"] = int(housing["lifetime_premium_paid"])+new_rent
		housing["missed_weeks"] = 0
		var result := "Paid NC %d independent-room rent in Week %d. Older arrears, if any, are still owed." % [new_rent,week]
		_note(housing,week,result)
		return result
	housing["arrears"] = int(housing["arrears"])+new_rent
	housing["missed_weeks"] = int(housing["missed_weeks"])+1
	var overdue := "NC %d private-room rent remains unpaid; total documented arrears NC %d." % [
		new_rent,int(housing["arrears"])]
	if int(housing["missed_weeks"]) >= EVICTION_AFTER_MISSED_WEEKS:
		housing["mode"] = "shared"
		housing["evictions"] = int(housing["evictions"])+1
		housing["missed_weeks"] = 0
		state._effects({"stress":2,"trust":-1})
		overdue += " After repeated nonpayment the tenancy ended. Unpaid debt survives; you returned to shared accommodation."
	_note(housing,week,overdue)
	state._remember(overdue,"family")
	return overdue
