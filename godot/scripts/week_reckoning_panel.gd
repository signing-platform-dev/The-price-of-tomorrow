extends Control
class_name WeekReckoningPanel
## Stage 19: actual 3D, mouse+keyboard+gamepad-accessible week decision gate.
## Full-screen backdrop prevents clicking actions behind a confirmation.
signal confirmed
signal dismissed

var mode := ""
var forecast_data: Dictionary = {}
var heading: Label
var explanation: Label
var details: VBoxContainer
var confirm_button: Button
var cancel_button: Button
var close_button: Button
var surface: PanelContainer

func construct() -> void:
	name = "WeekReckoningOverlay"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var veil := ColorRect.new()
	veil.name = "ModalClickGuard"
	veil.color = Color(0.02,0.05,0.05,0.84)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(veil)
	surface = PanelContainer.new()
	surface.name = "WeekDecisionCard"
	surface.anchor_left = 0.19
	surface.anchor_right = 0.81
	surface.anchor_top = 0.12
	surface.anchor_bottom = 0.87
	surface.offset_left = 0
	surface.offset_right = 0
	surface.offset_top = 0
	surface.offset_bottom = 0
	surface.mouse_filter = Control.MOUSE_FILTER_STOP
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#152a2c")
	style.border_color = Color("#dfbb7d")
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	style.set_content_margin_all(22)
	surface.add_theme_stylebox_override("panel",style)
	add_child(surface)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation",12)
	surface.add_child(column)
	var marker := Label.new()
	marker.text = "LIFE DECISION  /  CONSEQUENCES"
	marker.add_theme_color_override("font_color",Color("#f3d9a1"))
	marker.add_theme_font_size_override("font_size",13)
	column.add_child(marker)
	heading = Label.new()
	heading.name = "WeekReckoningHeading"
	heading.add_theme_font_size_override("font_size",26)
	heading.add_theme_color_override("font_color",Color("#fff5e1"))
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(heading)
	explanation = Label.new()
	explanation.add_theme_font_size_override("font_size",15)
	explanation.add_theme_color_override("font_color",Color("#d5e3dc"))
	explanation.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(explanation)
	var scroll := ScrollContainer.new()
	scroll.name = "ConsequenceDetailsScroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	details = VBoxContainer.new()
	details.add_theme_constant_override("separation",10)
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(details)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation",10)
	column.add_child(actions)
	cancel_button = Button.new()
	cancel_button.name = "KeepLivingThisWeek"
	cancel_button.text = "Not yet · keep this week"
	cancel_button.custom_minimum_size = Vector2(0,54)
	cancel_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cancel_button.pressed.connect(dismiss)
	actions.add_child(cancel_button)
	confirm_button = Button.new()
	confirm_button.name = "CommitNextWeek"
	confirm_button.text = "Accept and begin next week"
	confirm_button.custom_minimum_size = Vector2(0,54)
	confirm_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	confirm_button.pressed.connect(_confirm)
	actions.add_child(confirm_button)
	close_button = Button.new()
	close_button.name = "CloseActualSettlement"
	close_button.text = "Return to the world"
	close_button.custom_minimum_size = Vector2(0,54)
	close_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	close_button.pressed.connect(dismiss)
	actions.add_child(close_button)

func _add_line(text_value: String, emphasis: bool = false) -> void:
	var line := Label.new()
	line.text = text_value
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.add_theme_font_size_override("font_size",18 if emphasis else 15)
	line.add_theme_color_override("font_color",Color("#f2d19b") if emphasis else Color("#e9efeb"))
	line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.add_child(line)

func _clear_lines() -> void:
	for child in details.get_children():
		details.remove_child(child)
		child.queue_free()

func show_forecast(data: Dictionary) -> void:
	if not bool(data.get("allowed",false)):
		return
	forecast_data = data.duplicate(true)
	mode = "preview"
	heading.text = "Before Week %d begins" % int(data["week_after"])
	explanation.text = "This decision advances your only life. You cannot reclaim the passing week by closing this panel."
	_clear_lines()
	_add_line("CURRENT  •  Week %d  •  Age %d  •  NC %d  •  Time %d" % [
		int(data["week_before"]),int(data["age_before"]),int(data["cash_before"]),int(data["focus_before"])],true)
	_add_line("Estimated next household bill: NC %d." % int(data["estimated_household_cost"]),true)
	if str(data.get("housing_mode","shared")) == "private":
		_add_line("PRIVATE ROOM: next additional rent approximately NC %d AFTER regular household costs, with NC %d older arrears. Two missed premium-rent weeks can end the tenancy; that debt survives." % [
			int(data.get("estimated_private_housing_rent",0)),
			int(data.get("housing_arrears_before",0))],true)
	elif str(data.get("housing_mode","shared")) == "family":
		_add_line("RELATIVES' SHARED ROOF: living costs are shared, but caregiving is voluntary and costs one finite time at Home. After two missed four-week obligations, relatives may withdraw their offer; old rent debts survive.",true)
		if bool(data.get("housing_care_due_next",false)):
			_add_line("FAMILY CARE RECKONING NEXT WEEK: %s. Previously missed cycles: %d. No action automatically takes your time." % [
				"Care already given" if bool(data.get("housing_care_given_this_cycle",false)) else "Care not yet provided",
				int(data.get("housing_missed_care_cycles_before",0))],true)
	elif int(data.get("housing_arrears_before",0)) > 0:
		_add_line("OLDER PRIVATE RENT: NC %d still owed even though the private lease has ended." % int(data["housing_arrears_before"]),true)
	if bool(data.get("stall_active",false)):
		_add_line("ACTIVE MARKET STALL: next rent about NC %d, plus NC %d unpaid arrears. Estimate of total stall payment NC %d, separate from household bills. Missing two rent weeks can end tenancy." % [
			int(data.get("estimated_stall_rent",0)),int(data.get("stall_arrears_before",0)),
			int(data.get("estimated_stall_payment_including_arrears",0))],true)
	if bool(data.get("worker_active",false)):
		_add_line("REAL WORKER PAYROLL: %s is owed approximately NC %d this coming week, plus NC %d previously unpaid salary. Payroll follows household and stall rent BEFORE an outstanding supplier balance. Two consecutively missed wage weeks can make this person leave; the debt survives." % [
			str(data.get("worker_name","")),int(data.get("expected_payroll_before_supplier",0)),
			int(data.get("wage_arrears_before",0))],true)
		_add_line("ACTUAL ROTA %s: worker fatigue %d / %d; next real customer assistance %+d; stockcare spoilage rate factor %.2f. Paid rest yields NO sales boost or inventory protection." % [
			str(data.get("worker_role","counter")).to_upper(),int(data.get("worker_strain",0)),
			StallWorkforce.REST_REQUEST_STRAIN,int(data.get("worker_service_bonus",0)),
			float(data.get("worker_stockcare_multiplier",1.0))])
		if bool(data.get("worker_requests_rest",false)):
			_add_line("THE WORKER HAS ASKED TO REST. They can refuse service and eventually leave rather than perform unsafe indefinite shifts. Owed wages cannot be erased.",true)
	elif int(data.get("wage_arrears_before",0)) > 0:
		_add_line("FORMER WORKER STILL OWED: NC %d unpaid wage debt. Leaving a job does not cancel an employee's claim." % int(data["wage_arrears_before"]),true)
	if int(data.get("buyer_unanswered_count",0)) > 0:
		_add_line("%d REAL PAID CUSTOMER CONCERN(S) REMAIN OPEN. A buyer's question is NOT a proven defect, fine or guaranteed refund." % int(data.get("buyer_unanswered_count",0)),true)
		if bool(data.get("buyer_relationship_warning_next",false)):
			_add_line("WEEKLY SOCIAL RISK: unresolved paid buyer ticket #%d will reach two weeks without a response. Trust can decline once; the buyer's original question remains visible and can still be remedied." % int(data.get("buyer_oldest_claim_id",0)),true)
	if bool(data.get("supplier_historic_dispute",false)):
		_add_line("SUPPLIER RECORD UNDER REVIEW: An incomplete historic contract remains preserved, with NO invented charge or delivery. Its unknown obligation cannot be estimated and new forward orders are paused.",true)
	if bool(data.get("supplier_due_next",false)):
		if int(data.get("supplier_balance_due",0)) == 0:
			_add_line("FORWARD ORDER FULLY PREPAID: %d %s bundles are scheduled for delivery next week. No second supplier charge is due. The prior payment is unavailable for household or stall bills." % [
				int(data.get("supplier_units_due",0)),str(data.get("supplier_type_due",""))],true)
		else:
			_add_line("FORWARD ORDER DUE NEXT WEEK: %d %s goods need NC %d remaining payment, after household and stall obligations. If unpaid, no goods arrive and the NC %d prior deposit is lost." % [
				int(data.get("supplier_units_due",0)),str(data.get("supplier_type_due","")),
				int(data.get("supplier_balance_due",0)),int(data.get("supplier_deposit_at_risk",0))],true)
	_add_line("Cash after that bill ALONE: NC %d (not a final balance)." % int(data["estimated_cash_after_household_only"]))
	if int(data["debt_before"]) > 0:
		_add_line("Outstanding debt NC %d; estimated additional interest NC %d (added to debt, not deducted from cash immediately)." % [
			int(data["debt_before"]),int(data["estimated_interest_added_to_debt"])])
	if int(data["dependent_count"]) > 0:
		_add_line("The household projection includes %d dependant(s)." % int(data["dependent_count"]))
	if int(data["pending_petitions"]) > 0:
		_add_line("%d filed civic petition(s) still await scheduled outcomes." % int(data["pending_petitions"]))
	if int(data["age_after"]) > int(data["age_before"]):
		_add_line("Life milestone: your age will become %d." % int(data["age_after"]),true)
	if bool(data["possible_inflation_update"]):
		_add_line("Economic cycle boundary: inflation may change BEFORE your bill. This estimate can differ.")
	_add_line("Uncertain: jobs, businesses, NPC initiatives, relationships, delayed consequences, petitions, inflation and chance events.")
	_add_line("Estimates are guidance only. No future social or financial outcome is guaranteed.")
	_set_mode_buttons()
	visible = true
	cancel_button.grab_focus()

func show_receipt(data: Dictionary) -> void:
	_clear_lines()
	mode = "result"
	forecast_data.clear()
	if not bool(data.get("advanced",false)):
		heading.text = "Week not advanced"
		explanation.text = str(data.get("message","No changes were made."))
	else:
		heading.text = "Week %d · consequences recorded" % int(data["week_after"])
		explanation.text = "This is the committed outcome, taken from your actual saved life — not a forecast."
		_add_line("Actual household bill: NC %d" % int(data["actual_household_cost"]),true)
		if int(data.get("actual_private_housing_paid",0)) > 0 or int(data.get("actual_housing_arrears_change",0)) != 0 or int(data.get("actual_housing_evictions_change",0)) > 0:
			_add_line("SEPARATE HOME RENT: NC %d paid; housing debt changed by NC %+d. Current housing: %s." % [
				int(data.get("actual_private_housing_paid",0)),
				int(data.get("actual_housing_arrears_change",0)),
				str(data.get("housing_mode_after","shared")).to_upper()],true)
			if int(data.get("actual_housing_evictions_change",0)) > 0:
				_add_line("Private room tenancy ended after repeated missed rent. The original debt still exists.",true)
		if int(data.get("actual_family_care_missed_cycle_change",0)) > 0:
			_add_line("RELATIVES' RESPONSE: this care obligation went unmet and family trust declined. No time was secretly deducted.",true)
		if int(data.get("actual_family_invitation_withdrawals",0)) > 0:
			_add_line("Relatives withdrew the offer of shared accommodation after repeated neglected responsibilities. Existing rent debts remain owed.",true)
		if int(data.get("actual_payroll_paid",0)) > 0 or int(data.get("actual_unpaid_wage_change",0)) != 0 or int(data.get("worker_departures",0)) > 0:
			_add_line("REAL EMPLOYEE PAYROLL: NC %d paid; documented unpaid salary change %+d. Worker departures this week: %d. Payroll was accounted before supplier settlement." % [
				int(data.get("actual_payroll_paid",0)),int(data.get("actual_unpaid_wage_change",0)),int(data.get("worker_departures",0))],true)
		if not str(data.get("worker_role_after","")).is_empty() and (bool(data.get("worker_active_after",false)) or int(data.get("worker_departures",0)) > 0):
			_add_line("Recorded worker rota %s; fatigue now %d. Contract: %s. This outcome cannot be undone by hiding the panel." % [
				str(data.get("worker_role_after","")).to_upper(),
				int(data.get("worker_strain_after",0)),
				"ACTIVE" if bool(data.get("worker_active_after",false)) else "ENDED"],true)
		if bool(data.get("stall_active",false)) or int(data.get("actual_stall_rent_paid",0)) > 0 or \
				int(data.get("actual_stall_arrears_change",0)) != 0:
			_add_line("Actual separate stall rent/arrears paid: NC %d. Change in unpaid arrears %+d. Lease now %s." % [
				int(data.get("actual_stall_rent_paid",0)),int(data.get("actual_stall_arrears_change",0)),
				"ACTIVE" if bool(data.get("stall_still_active",false)) else "CLOSED"])
			if int(data.get("actual_stall_evictions_change",0)) > 0:
				_add_line("Stall tenancy ended after repeated unpaid rent. Goods remain owned; arrears remain owed.",true)
		if int(data.get("supplier_delivered_change",0)) > 0 or int(data.get("supplier_defaulted_change",0)) > 0:
			_add_line("SUPPLIER SETTLEMENT: " + str(data.get("supplier_settlement_note","")),true)
		_add_line("Cash: NC %d → NC %d  (net change %+d)" % [
			int(data["cash_before"]),int(data["cash_after"]),int(data["cash_change"])])
		_add_line("Debt: NC %d → NC %d  (net change %+d)" % [
			int(data["debt_before"]),int(data["debt_after"]),int(data["debt_change"])])
		_add_line("Age %d  •  Time restored to %d" % [
			int(data["age_after"]),int(data["focus_after"])])
		if not bool(data["player_alive"]):
			_add_line("Your finite life has ended. The legacy and ending are recorded.",true)
		_add_line(str(data["message"]))
		_add_line("Net cash change may include other effects. Household bills alone do not explain every financial outcome.")
	_set_mode_buttons()
	visible = true
	close_button.grab_focus()

func _set_mode_buttons() -> void:
	cancel_button.visible = mode == "preview"
	confirm_button.visible = mode == "preview"
	close_button.visible = mode == "result"

func _confirm() -> void:
	if visible and mode == "preview":
		# Immediately disarm, even when a controller double-presses.
		confirm_button.disabled = true
		confirmed.emit()

func dismiss() -> void:
	visible = false
	mode = ""
	forecast_data.clear()
	confirm_button.disabled = false
	dismissed.emit()
