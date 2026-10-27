extends Control
class_name StallLedgerPanel
## 3D player-facing, cash-and-week consequence gate. No automatic trade.
signal committed

var mode := ""
var pending: Dictionary = {}
var heading: Label
var caption: Label
var ledger: VBoxContainer
var choices: VBoxContainer
var confirm_button: Button
var back_button: Button
var close_button: Button

func construct() -> void:
	name = "PhysicalMarketStallDesk"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var scrim := ColorRect.new()
	scrim.name = "StallFinancialDecisionGuard"
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.015,0.035,0.033,0.86)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(scrim)
	var card := PanelContainer.new()
	card.name = "StallTenancyCard"
	card.anchor_left = 0.20
	card.anchor_right = 0.80
	card.anchor_top = 0.10
	card.anchor_bottom = 0.88
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#142c29")
	style.border_color = Color("#dfc185")
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.set_content_margin_all(22)
	card.add_theme_stylebox_override("panel",style)
	add_child(card)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation",9)
	card.add_child(column)
	var eyebrow := Label.new()
	eyebrow.text = "OLD MARKET  /  PHYSICAL STALL TENANCY"
	eyebrow.add_theme_color_override("font_color",Color("#dfbc7f"))
	column.add_child(eyebrow)
	heading = Label.new()
	heading.add_theme_font_size_override("font_size",24)
	heading.add_theme_color_override("font_color",Color("#f7ecd4"))
	column.add_child(heading)
	caption = Label.new()
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.add_theme_color_override("font_color",Color("#d9e7dc"))
	column.add_child(caption)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(scroll)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation",9)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(body)
	ledger = VBoxContainer.new()
	ledger.add_theme_constant_override("separation",8)
	body.add_child(ledger)
	choices = VBoxContainer.new()
	choices.add_theme_constant_override("separation",9)
	body.add_child(choices)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation",10)
	column.add_child(buttons)
	back_button = Button.new()
	back_button.name = "RejectStallLeaseOrSale"
	back_button.text = "Not yet · return to counter"
	back_button.custom_minimum_size = Vector2(0,52)
	back_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back_button.pressed.connect(_back)
	buttons.add_child(back_button)
	confirm_button = Button.new()
	confirm_button.name = "CommitStallFinancialDecision"
	confirm_button.text = "Accept this obligation"
	confirm_button.custom_minimum_size = Vector2(0,52)
	confirm_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	confirm_button.pressed.connect(_confirm)
	buttons.add_child(confirm_button)
	close_button = Button.new()
	close_button.name = "CloseStallDesk"
	close_button.text = "Return to walking"
	close_button.custom_minimum_size = Vector2(0,52)
	close_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	close_button.pressed.connect(dismiss)
	buttons.add_child(close_button)

func _erase(box: VBoxContainer) -> void:
	for node in box.get_children():
		box.remove_child(node)
		node.queue_free()

func _line(txt: String, emphasis: bool = false) -> void:
	var label := Label.new()
	label.text = txt
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color",
		Color("#f2d6a5") if emphasis else Color("#deebe2"))
	label.add_theme_font_size_override("font_size",18 if emphasis else 16)
	ledger.add_child(label)

func _option(name_value: String, action: String, enabled: bool) -> void:
	var button := Button.new()
	button.name = "StallOption_" + action
	button.text = name_value
	button.disabled = not enabled
	button.custom_minimum_size = Vector2(0,45)
	button.pressed.connect(_choose.bind(action))
	choices.add_child(button)

func _buttons() -> void:
	back_button.visible = mode == "preview"
	confirm_button.visible = mode == "preview"
	close_button.visible = mode != "preview"

func show_dashboard(life: LifeState, outcome: String = "") -> void:
	pending.clear()
	mode = "dashboard"
	visible = true
	heading.text = "Your stall, your obligations"
	caption.text = "Lease a permanent position, sell owned goods, or leave. Rent can outlast slow sales; no profits are guaranteed."
	_erase(ledger)
	_erase(choices)
	var stall: Dictionary = StallEconomy.record(life)
	var index: float = float(life.s["economy"]["price_index"])
	_line("Week %d  •  Cash NC %d  •  Time %d" % [
		int(life.s["week"]),int(life.s["stats"]["money"]),int(life.s["focus"])],true)
	_line("Stall: %s  •  Registered in Week %d" % [
		"ACTIVE" if bool(stall["active"]) else "NOT LEASED",
		int(stall["start_week"])])
	_line("Index-linked rent due next week if active: about NC %d (may change)." %
		StallEconomy.weekly_rent(index),true)
	_line("Unpaid arrears: NC %d  •  Missed billing weeks: %d / %d" % [
		int(stall["arrears"]),int(stall["missed_weeks"]),
		StallEconomy.EVICTION_MISSED_WEEKS])
	_line("Registered rent actually paid: NC %d  •  Evictions: %d" % [
		int(stall["lifetime_rent"]),int(stall["evictions"])])
	_line("Display priority: %s (changes cost one time unit, at most once per week)." % \
		("QUALITY FIRST" if str(stall.get("display_priority","basic")) == "quality" else "EVERYDAY FIRST"))
	_line("Owned stock: %d everyday, %d quality bundles." % [
		int(life.s["street"]["inventory"]["basic"]),
		int(life.s["street"]["inventory"]["quality"])])
	if outcome != "":
		_line("RECORDED OUTCOME: "+outcome,true)
	_line("Recurring payments are not included in household bills. A second missed rent week can terminate occupancy. Owned goods remain yours.")
	_line("A leased stall can attract at most one extra interested customer per selling attempt, not guarantee receipts.")

	var books: Dictionary = StallEconomy.market_books(life)
	var totals: Dictionary = books["totals"]
	_line("MARKET CASH BOOK  •  Weeks %d–%d (recorded entries)" % [
		int(books["from_week"]),int(books["to_week"])],true)
	_line("Actual sales +NC %d  •  stock purchased NC %d" % [
		int(totals["sales"]),-int(totals["purchases"])])
	_line("Registration NC %d  •  paid rent NC %d  •  cooperative dues NC %d" % [
		-int(totals["registration"]),-int(totals["rent"]),
		-int(totals["cooperative"])])
	_line("Recorded supplier deposits/balances paid: NC %d. These are actual cash outflows, not guaranteed inventory or sales." % -int(totals.get("supplier",0)))
	_line("ACTUALLY PAID EMPLOYEE COMPENSATION: NC %d. Weekly wages, cleared wage debt and genuine separation compensation are expenses, not merchandise costs." % -int(totals.get("payroll",0)))
	if int(books.get("unpaid_worker_wages",0)) > 0:
		_line("UNPAID LABOUR CLAIM: NC %d still owed to a real employee or former employee; this is NOT included in cash already paid." % int(books["unpaid_worker_wages"]),true)
	if bool(books.get("supplier_contract_pending",false)):
		_line("UNPAID FORWARD OBLIGATION: NC %d due Week %d for %s stock; this amount is NOT yet in paid cash totals. Delivery can default after household/rent bills." % [
			int(books.get("unpaid_supplier_balance",0)),int(books.get("supplier_due_week",0)),
			str(books.get("supplier_order_quality",""))],true)
	_line("Recorded market cash movement: NC %+d. This is NOT profit or total household balance." % 		int(books["market_cash_movement"]),true)
	_line("Held goods: %d everyday, %d quality. Unpaid rent NC %d is still owed, not a paid cash entry." % [
		int(books["owned_basic"]),int(books["owned_quality"]),
		int(books["unpaid_arrears"])])
	if bool(books["ledger_capped"]):
		_line("Older transactions may be absent: the canonical financial ledger retains at most 80 entries.")
	for entry in books["entries"]:
		_line("W%d  %s  NC %+d" % [
			int(entry["week"]),str(entry["name"]),int(entry["amount"])])
	for operation in ["lease","sell_stall","display_quality","display_basic","close","settle"]:
		var data: Dictionary = StallEconomy.quote(life,operation)
		var title: String = ""
		match operation:
			"lease":
				title = "Lease stall · NC %d registration + first rent · 1 time" % int(data["initial_payment"])
			"sell_stall":
				title = "Sell from your own stall · uncertain demand · 1 time"
			"display_quality":
				title = "Merchandise QUALITY bundles first · 1 time"
			"display_basic":
				title = "Merchandise EVERYDAY bundles first · 1 time"
			"close":
				title = "End tenancy · prevent future rent · 1 time"
			"settle":
				title = "Settle NC %d arrears · 1 time" % int(data["arrears"])
		if not bool(data["allowed"]):
			title += " — " + str(data["reason"])
		_option(title,operation,bool(data["allowed"]))
	_buttons()
	close_button.grab_focus()

func _choose(action: String) -> void:
	if mode != "dashboard":
		return
	var state: LifeState = get_meta("canonical_life") as LifeState
	if state == null:
		return
	var quote: Dictionary = StallEconomy.quote(state,action)
	if not bool(quote["allowed"]):
		show_dashboard(state,str(quote["reason"]))
		return
	pending = quote.duplicate(true)
	mode = "preview"
	heading.text = "Before you commit: " + action.replace("_"," ")
	caption.text = "This decision has real irreversible economic consequences. You can cancel at no cost."
	_erase(ledger)
	_erase(choices)
	_line("Current funds NC %d  •  Time %d  •  Week %d" % [
		int(quote["money"]),int(quote["focus"]),int(quote["week"])],true)
	if action == "lease":
		_line("Registration NC %d + FIRST week rent NC %d = NC %d NOW." % [
			int(quote["registration"]),int(quote["rent"]),
			int(quote["initial_payment"])],true)
		_line("Each later committed week bills inflation-indexed rent; two missed payments can end the tenancy.")
	elif action == "sell_stall":
		_line("One real selling attempt costs one time unit, and may attract at most one extra customer under an ACTIVE lease.")
		_line("Demand, cash receipts and next week's rent are uncertain. Your goods may remain unsold.")
	elif action == "display_quality" or action == "display_basic":
		_line("Rearranging your actual owned goods costs ONE finite time unit, with no cash debit.",true)
		_line("The next real selling attempt serves %s bundles first, only while the lease is active." % \
			("QUALITY" if action == "display_quality" else "EVERYDAY"))
		_line("Total customer demand and its random roll are unchanged. This can leave other goods unsold and exposed to spoilage. Only one layout change per week.")
	elif action == "close":
		_line("Ending the tenancy costs one time unit; it prevents the next rent bill.")
		_line("No registration or unused rent is refunded; outstanding arrears remain payable.")
	else:
		_line("Pay NC %d REAL outstanding arrears and spend one time unit." % int(quote["arrears"]),true)
		_line("Clearing arrears does not grant a new lease or any free stock.")
	_buttons()
	confirm_button.disabled = false
	back_button.grab_focus()

func show_receipt(life: LifeState, before: Dictionary, outcome: String) -> void:
	pending.clear()
	mode = "receipt"
	visible = true
	heading.text = "Actual stall decision recorded"
	caption.text = "The real finite-life economy was changed only by your deliberate commitment."
	_erase(ledger)
	_erase(choices)
	_line("Cash NC %d → NC %d" % [int(before.get("money",0)),
		int(life.s["stats"]["money"])],true)
	_line("Time %d → %d  •  Week %d" % [
		int(before.get("focus",0)),int(life.s["focus"]),int(life.s["week"])])
	_line("Stock %d / %d → %d / %d" % [
		int(before.get("basic",0)),int(before.get("quality",0)),
		int(life.s["street"]["inventory"]["basic"]),
		int(life.s["street"]["inventory"]["quality"])])
	_line("Actual result: "+outcome)
	_line("Future market conditions, business income and recurring rent remain uncertain.")
	_buttons()
	close_button.grab_focus()

func _back() -> void:
	if mode == "preview":
		var state: LifeState = get_meta("canonical_life") as LifeState
		if state != null:
			show_dashboard(state)
		else:
			dismiss()

func _confirm() -> void:
	if visible and mode == "preview" and not confirm_button.disabled:
		confirm_button.disabled = true
		committed.emit()

func dismiss() -> void:
	visible = false
	mode = ""
	pending.clear()
	confirm_button.disabled = false
