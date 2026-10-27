extends Control
class_name SupplierDeskPanel
## Stage 28 physical cooperative forward-order desk. A quote is not a trade.
signal confirmed
var mode := ""
var proposal: Dictionary = {}
var title_label: Label
var summary: Label
var details: VBoxContainer
var option_buttons: VBoxContainer
var confirm_button: Button
var back_button: Button

func construct() -> void:
	name = "ForwardStockContractDecision"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var backdrop := ColorRect.new()
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.018,0.038,0.037,0.88)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(backdrop)
	var card := PanelContainer.new()
	card.anchor_left = 0.17
	card.anchor_right = 0.83
	card.anchor_top = 0.09
	card.anchor_bottom = 0.91
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#18302d")
	style.border_color = Color("#dbb977")
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.set_content_margin_all(22)
	card.add_theme_stylebox_override("panel",style)
	add_child(card)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation",10)
	card.add_child(column)
	var eyebrow := Label.new()
	eyebrow.text = "COOPERATIVE CLERK / FORWARD STOCK COMMITMENT"
	eyebrow.add_theme_color_override("font_color",Color("#e0c384"))
	column.add_child(eyebrow)
	title_label = Label.new()
	title_label.add_theme_font_size_override("font_size",25)
	title_label.add_theme_color_override("font_color",Color("#fff0d5"))
	column.add_child(title_label)
	summary = Label.new()
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary.add_theme_color_override("font_color",Color("#e7efe8"))
	column.add_child(summary)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation",8)
	scroll.add_child(content)
	details = VBoxContainer.new()
	details.add_theme_constant_override("separation",8)
	content.add_child(details)
	option_buttons = VBoxContainer.new()
	option_buttons.add_theme_constant_override("separation",7)
	content.add_child(option_buttons)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",12)
	column.add_child(row)
	back_button = Button.new()
	back_button.text = "Return without changing order"
	back_button.custom_minimum_size = Vector2(0,52)
	back_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back_button.pressed.connect(dismiss)
	row.add_child(back_button)
	confirm_button = Button.new()
	confirm_button.text = "Commit irreversible terms"
	confirm_button.custom_minimum_size = Vector2(0,52)
	confirm_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	confirm_button.pressed.connect(_confirm)
	row.add_child(confirm_button)

func _erase(box: VBoxContainer) -> void:
	for child in box.get_children():
		box.remove_child(child)
		child.queue_free()

func _line(text_value: String, strong: bool = false) -> void:
	var label := Label.new()
	label.text = text_value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size",18 if strong else 16)
	label.add_theme_color_override("font_color",Color("#ffda99") if strong else Color("#ebf1eb"))
	details.add_child(label)

func _mode(value: String) -> void:
	mode = value
	confirm_button.visible = mode == "preview"
	back_button.text = "No, keep my options" if mode == "preview" else "Return to cooperative clerk"

func show_dashboard(life: LifeState) -> void:
	proposal.clear()
	visible = true
	_mode("dashboard")
	title_label.text = "Your stock commitments · Week %d" % int(life.s["week"])
	summary.text = "Choose when to pay. Keeping cash for household bills risks default at delivery; paying the balance early protects delivery but ties up money now."
	_erase(details)
	_erase(option_buttons)
	var book: Dictionary = MarketSupplierCommitment.record(life)
	var pending: Dictionary = book.get("pending",{})
	_line("Cash NC %d · Time %d · Cooperative through Week %d." % [
		int(life.s["stats"]["money"]),int(life.s["focus"]),
		int(life.s["street"]["cooperative_until"])],true)
	if not book.get("quarantined_pending",{}).is_empty():
		_line("HISTORIC SUPPLIER ACCOUNT REQUIRES REVIEW. A damaged saved contract was preserved separately. Its unknown terms have NOT been paid, cancelled or converted into inventory. New forward orders are paused.",true)
	elif pending.is_empty():
		_line("No outstanding supplier contract. You may reserve ONE batch of 8 bundles.")
	else:
		_line("ACTIVE ORDER #%d · %d %s bundles · Week %d due · NC %d balance outstanding." % [
			int(pending["id"]),int(pending["units"]),str(pending["quality"]),
			int(pending["due_week"]),int(pending["balance"])],true)
		if int(pending.get("extension_count",0)) > 0:
			_line("A one-time supplier amendment moved delivery here; NC %d extension fee already spent. No second extension can be purchased." % int(pending.get("extension_fee_paid",0)))
		if int(pending.get("balance",0)) == 0:
			_line("FULLY PREPAID in Week %d. Cash is already committed. Goods arrive in Week %d; this binding order cannot be cancelled." % [
				int(pending.get("prepaid_week",0)),int(pending["due_week"])],true)
		else:
			_line("NC %d deposit spent; cancelling now forfeits it. You may pay the remaining NC %d early, or keep cash for household bills and risk non-delivery." % [
				int(pending["deposit"]),int(pending["balance"])])
	var credit_terms: String = MarketSupplierCommitment._credit_terms(life)
	var minimum_trust: int = MarketSupplierCommitment._extension_min_trust(life)
	_line("LOCAL CREDIT CONDITIONS: %s · one-week extension needs trust %d. NPC lenders and contractors affect these terms; they can change before you sign." % [
		credit_terms.to_upper(),minimum_trust],credit_terms == "tight")
	_line("Previously delivered: %d · Defaults: %d · Cancelled: %d." % [
		int(book["delivered"]),int(book["defaulted"]),int(book["cancelled"])])
	if int(life.s["week"]) < int(book.get("blocked_until_week",0)):
		_line("COOPERATIVE CONTRACT SUSPENSION: New forward orders unavailable until Week %d after the unpaid settlement." % int(book["blocked_until_week"]),true)
	var recorded: Array = book.get("history",[])
	if not recorded.is_empty():
		_line("RECENT DOCUMENTED SUPPLIER ACCOUNT EVENTS (latest first)",true)
		for index in range(mini(recorded.size(),4)):
			if not recorded[index] is Dictionary:
				continue
			var entry: Dictionary = recorded[index]
			_line("Week %d: %s" % [int(entry.get("week",0)),str(entry.get("text",""))])
	for op in ["reserve_basic","reserve_quality","prepay_balance","extend_order","cancel_order"]:
		var data: Dictionary = MarketSupplierCommitment.quote(life,op)
		var button := Button.new()
		var label_text := ""
		match op:
			"reserve_basic":
				label_text = "Reserve 8 everyday bundles · NC %d now + NC %d Week %d" % [
					int(data["deposit"]),int(data["balance"]),int(data["due_week"])]
			"reserve_quality":
				label_text = "Reserve 8 quality bundles · NC %d now + NC %d Week %d" % [
					int(data["deposit"]),int(data["balance"]),int(data["due_week"])]
			"prepay_balance":
				label_text = "Pay remaining NC %d EARLY · 1 time; order becomes binding" % int(data["balance"])
			"extend_order":
				label_text = "Request ONE extra week · pay NC %d now · 1 time" % int(data.get("extension_fee",0))
			"cancel_order":
				label_text = "Cancel and forfeit deposit · 1 time"
		button.text = label_text + (" — " + str(data["reason"]) if not bool(data["allowed"]) else "")
		button.disabled = not bool(data["allowed"])
		button.custom_minimum_size = Vector2(0,49)
		button.pressed.connect(_select.bind(life,op))
		option_buttons.add_child(button)
	back_button.grab_focus()

## Read-only, non-binding cash-only stress view. Kept in UI rather than
## the economic model to avoid circular GDScript dependencies:
## WeekReckoning already reads MarketSupplierCommitment, not vice versa.
static func liquidity_snapshot(life: LifeState, payment_now: int, action: String = "") -> Dictionary:
	if life == null:
		return {"available":false}
	var current_cash: int = int(life.s["stats"].get("money",0))
	var cash_payment: int = maxi(0,payment_now)
	var weekly: Dictionary = WeekReckoning.preview(life)
	if not bool(weekly.get("allowed",false)):
		return {"available":false,"cash_before":current_cash,
			"paid_today":cash_payment,"cash_after_payment":current_cash-cash_payment}
	var household: int = int(weekly.get("estimated_household_cost",0))
	var stall: int = int(weekly.get("estimated_stall_payment_including_arrears",0))
	# A real hired person is paid AFTER the stall and BEFORE any stock supplier.
	# Ignoring wages here falsely overstates the cash available to settle goods.
	var payroll: int = int(weekly.get("estimated_worker_payment",0))
	var original_supplier_due: int = int(weekly.get("supplier_balance_due",0))
	var next_supplier_due: int = original_supplier_due
	# A full prepayment, actual cancellation, or paid extension clears or
	# defers the currently scheduled NEXT-WEEK supplier balance. These are
	# illustrative post-decision terms, not mutations of canonical state.
	if ["prepay_balance","extend_order","cancel_order"].has(action):
		next_supplier_due = 0
	var remainder: int = current_cash-cash_payment-household-stall-payroll-next_supplier_due
	return {"available":true,"cash_before":current_cash,"paid_today":cash_payment,
		"cash_after_payment":current_cash-cash_payment,
		"next_household_estimate":household,
		"next_stall_payment_estimate":stall,
		"next_worker_payroll_estimate":payroll,
		"original_supplier_due":original_supplier_due,
		"next_supplier_balance_due":next_supplier_due,
		"supplier_liability_changed_by_action":original_supplier_due != next_supplier_due,
		"next_week_cash_only_buffer":remainder,
		"estimate_not_guaranteed":true,"future_income_not_included":true}

func _select(life: LifeState, action: String) -> void:
	var quote: Dictionary = MarketSupplierCommitment.quote(life,action)
	if not bool(quote.get("allowed",false)):
		show_dashboard(life)
		return
	proposal = quote.duplicate(true)
	visible = true
	_mode("preview")
	title_label.text = "Confirm forward obligation · Week %d" % int(quote["week"])
	summary.text = "Nothing has been deducted yet. The chosen payment timing has real, irreversible opportunity costs."
	_erase(details)
	_erase(option_buttons)
	_line("Your cash NC %d · Remaining time %d. This decision costs 1 time unit." % [
		int(quote["cash"]),int(quote["focus"])],true)
	if str(action) != "cancel_order":
		var liquidity: Dictionary = liquidity_snapshot(life,int(quote.get("cash_due_now",0)),str(action))
		if bool(liquidity.get("available",false)):
			_line("ILLUSTRATIVE CASH BUFFER (not guaranteed earnings): pay NC %d now → NC %d remains; next week's household NC %d + existing stall NC %d + real employee payroll NC %d + supplier balance due NC %d → NC %+d cash-only buffer with NO other income or expense." % [
				int(liquidity.get("paid_today",0)),
				int(liquidity.get("cash_after_payment",0)),
				int(liquidity.get("next_household_estimate",0)),
				int(liquidity.get("next_stall_payment_estimate",0)),
				int(liquidity.get("next_worker_payroll_estimate",0)),
				int(liquidity.get("next_supplier_balance_due",0)),
				int(liquidity.get("next_week_cash_only_buffer",0))],
				int(liquidity.get("next_week_cash_only_buffer",0)) < 0)
			_line("Employee pay has priority over the supplier. The actual settlement can still differ as wages, sales, chance events, inflation and rent change.")
	if str(action) == "cancel_order":
		_line("CANCEL ORDER: permanently surrender NC %d paid deposit; no stock or refund is received." % int(quote["deposit"]),true)
		_line("Any unpaid NC %d future balance is cancelled." % int(quote["balance"]))
	elif str(action) == "extend_order":
		_line("ONE-WEEK EXTENSION: Pay NC %d NONREFUNDABLE fee now, plus one time unit." % int(quote["extension_fee"]),true)
		_line("Current local credit: %s. The cooperative requires trust %d for this negotiation. Changing market conditions invalidate this quote." % [
			str(quote["credit_terms"]).to_upper(),int(quote["extension_trust_required"])],true)
		_line("Order #%d moves from Week %d to Week %d. The NC %d unpaid purchase balance is STILL due after that week\u0027s household and stall bills." % [
			int(quote["pending"].get("id",0)),int(quote["due_week"]),int(quote["new_due_week"]),int(quote["balance"])],true)
		_line("Extending leaves NC %d cash now, cannot be repeated, and does not guarantee stock sales or a future ability to pay." % [
			int(quote["cash"])-int(quote["extension_fee"])])
	elif str(action) == "prepay_balance":
		_line("PAY NC %d NOW to clear the entire remaining balance for order #%d." % [
			int(quote["cash_due_now"]),int(quote["pending"].get("id",0))],true)
		_line("You will have NC %d left BEFORE household expenses and any stall rent. This decision also uses one time unit." % [
			int(quote["cash"])-int(quote["cash_due_now"])],true)
		_line("The agreement becomes binding: you cannot cancel or recover prepaid money. No bundles arrive until Week %d." % int(quote["due_week"]))
		_line("Unlike leaving a balance to the future, the supplier will not charge it again at delivery. You may still need to borrow for household essentials.")
	else:
		_line("Pay NC %d NONREFUNDABLE deposit today for 8 %s bundles." % [
			int(quote["deposit"]),str(quote["quality"])],true)
		_line("Locked total purchase price: NC %d. Remaining NC %d due in Week %d." % [
			int(quote["total"]),int(quote["balance"]),int(quote["due_week"])],true)
		_line("The balance is assessed AFTER that week's household and market-stall bills. If insufficient, the whole order fails: NO delivery and NO deposit refund.")
		_line("This agreement does not guarantee customers, sales, margins, or preservation of delivered stock.")
	back_button.grab_focus()

func show_receipt(life: LifeState, original: Dictionary, result: String) -> void:
	proposal.clear()
	visible = true
	_mode("receipt")
	title_label.text = "Committed · Week %d" % int(life.s["week"])
	summary.text = "Only the canonical finite-life economy was changed. This is a receipt, not a forecast."
	_erase(details)
	_erase(option_buttons)
	_line(result,true)
	_line("Current cash NC %d · Time %d · Basic stock %d · Quality stock %d." % [
		int(life.s["stats"]["money"]),int(life.s["focus"]),
		int(life.s["street"]["inventory"]["basic"]),
		int(life.s["street"]["inventory"]["quality"])])
	var pending: Dictionary = MarketSupplierCommitment.record(life).get("pending",{})
	if not pending.is_empty():
		if int(pending.get("balance",0)) == 0:
			_line("PAID IN FULL: 8 bundles remain with the cooperative until Week %d. No future supplier balance is due; cancellation is unavailable." % int(pending["due_week"]),true)
		else:
			_line("Remaining obligation: NC %d due in Week %d. Your NC %d deposit has already left cash." % [
				int(pending["balance"]),int(pending["due_week"]),int(pending["deposit"])])
	back_button.grab_focus()

func _confirm() -> void:
	if visible and mode == "preview" and not confirm_button.disabled:
		confirm_button.disabled = true
		confirmed.emit()

func dismiss() -> void:
	visible = false
	_mode("")
	proposal.clear()
	confirm_button.disabled = false
