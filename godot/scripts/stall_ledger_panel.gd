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
	_line("POSTED PRICES: %s. Per-unit revenue factor %.0f%%; %+d interested buyers versus normal using the SAME uncertain customer draw." % [
		str(stall.get("pricing","standard")).to_upper(),100.0*StallEconomy.price_factor(life),
		StallEconomy.demand_shift(life)],true)
	_line("Only an active lease can change pricing; choosing a posture costs 1 time unit, at most once each week. Higher prices deter customers; discounts earn less per bundle.")
	_line("Owned stock: %d everyday, %d quality bundles." % [
		int(life.s["street"]["inventory"]["basic"]),
		int(life.s["street"]["inventory"]["quality"])])
	var costs: Dictionary = MarketStockCost.snapshot(life)
	_line("COSTED INVENTORY: NC %d of verified paid acquisition costs across %d owned bundles; %d older bundles have UNKNOWN cost." % [
		int(costs.get("known_owned_cost",0)),int(costs.get("known_owned_units",0)),
		int(costs.get("unknown_owned_units",0))],true)
	_line("KNOWN COST OF GOODS ALREADY SOLD: NC %d. Costed stock is not spendable cash or guaranteed sale value." % int(costs.get("lifetime_known_cost_sold",0)))
	_line("VERIFIED SPOILAGE WRITE-OFF: NC %d known paid stock cost; %d unpriced historic bundles lost." % [
		int(costs.get("lifetime_known_cost_spoiled",0)),int(costs.get("lifetime_unknown_units_spoiled",0))])
	if int(costs.get("unexplained_adjustment_units",0)) > 0:
		_line("UNEXPLAINED STOCK DISCREPANCY: %d historical bundles, NC %d verified acquisition costs were adjusted out of physical count WITHOUT declaring cash receipts, a sale or proven spoilage." % [
			int(costs.get("unexplained_adjustment_units",0)),
			int(costs.get("unexplained_adjustment_cost",0))],true)
	var last_sale: Dictionary = costs.get("last_sale",{})
	if not last_sale.is_empty():
		if bool(last_sale.get("cost_complete",false)):
			_line("ACTUAL LAST SALE: NC %d cash receipts less NC %d verified merchandise cost = NC %+d GROSS CONTRIBUTION, not business profit." % [
				int(last_sale.get("receipts",0)),int(last_sale.get("known_cost",0)),
				int(last_sale.get("gross_margin",0))],true)
		else:
			_line("ACTUAL LAST SALE: NC %d receipts; %d items had unknown historic costs. Gross margin CANNOT be verified." % [
				int(last_sale.get("receipts",0)),int(last_sale.get("unknown_units",0))],true)
	if not bool(costs.get("physical_count_agrees_with_basis",true)):
		_line("WARNING: %d stock quantities are unreconciled with the recorded lots. A physical stocktake identifies those goods WITHOUT making up costs." % int(costs.get("unreconciled_quantity",0)),true)
	var last_audit: int = int(stall.get("last_stocktake_week",0))
	_line("Formal counted inventory: %s; one audit per week, using one real time unit." % [
		"Week %d" % last_audit if last_audit > 0 else "not yet recorded"])
	var customers: Dictionary = MarketCustomerReceipts.snapshot(life)
	var paid_ticket: Dictionary = customers.get("last_real_ticket",{})
	if not paid_ticket.is_empty():
		_line("ACTUAL BUYER RECEIPT #%d (Week %d): %d legitimately SOLD bundles for NC %d paid, NOT a forecast or profit." % [
			int(paid_ticket.get("id",0)),int(paid_ticket.get("week",0)),
			int(paid_ticket.get("units",0)),int(paid_ticket.get("cash_received",0))],true)
	else:
		_line("No actual recorded buyer receipt. Unsold inventory and future customer demand remain uncertain.")
	_line("Actual after-sales settlement: NC %d in historical cash refunds; %d replacement goods issued (NC %d verified stock cost, %d unknown-cost parcels). This is NOT a reduction to the original documented gross sales ticket." % [
		int(customers.get("real_refund_cash_paid",0)),
		int(customers.get("actual_replacements",0)),
		int(customers.get("verified_replacement_cost",0)),
		int(customers.get("unpriced_replacement_units",0))])
	var buyer_issue: Dictionary = customers.get("oldest_unresolved",{})
	if not buyer_issue.is_empty():
		_line("UNRESOLVED CUSTOMER CONCERN #%d: one %s bundle, original paid share NC %d. Status %s; %d other open/contested matters in the register. Allegation NOT proven." % [
			int(buyer_issue.get("id",0)),str(buyer_issue.get("kind","")),
			int(buyer_issue.get("paid_for_unit",0)),str(buyer_issue.get("status","open")),
			maxi(0,int(customers.get("unresolved_claims",0))-1)],true)
	var worker: Dictionary = StallWorkforce.snapshot(life)
	if bool(worker.get("active",false)):
		_line("EMPLOYER: %s · next payroll approximately NC %d, owed NC %d from unpaid weeks. Workers receive NO invented wage from anticipated sales." % [
			str(worker.get("name","")),int(worker.get("estimated_next_wage",0)),
			int(worker.get("arrears",0))],true)
		_line("ACTUAL ROTA: %s · accumulated work strain %d / %d · available counter bonus %+d buyers · stockcare spoilage multiplier %.2f. Employment does not guarantee sales." % [
			str(worker.get("work_mode","counter")).to_upper(),
			int(worker.get("strain",0)),StallWorkforce.REST_REQUEST_STRAIN,
			int(worker.get("service_bonus",0)),float(worker.get("spoilage_multiplier",1.0))],true)
		if bool(worker.get("rest_requested",false)):
			_line("EMPLOYEE'S REQUEST: REST needed. Working shifts cannot be imposed until recovery; persistent disregard may end employment.",true)
		elif int(worker.get("arrears",0)) > 0:
			_line("EMPLOYEE IS WITHHOLDING WORK until actual wage debt is cleared. Their contract remains a human obligation.",true)
	elif int(worker.get("arrears",0)) > 0:
		_line("FORMER EMPLOYEE CLAIM: NC %d unpaid wages remain owing after the contract ended." % int(worker.get("arrears",0)),true)
	else:
		_line("No assistant currently employed. Hiring creates a REAL recurring wage obligation after household and rent bills.")
	if not str(worker.get("termination_reason","")).is_empty():
		_line("Employment register: "+str(worker["termination_reason"]))
	if outcome != "":
		_line("RECORDED OUTCOME: "+outcome,true)
	_line("Recurring payments are not included in household bills. A second missed rent week can terminate occupancy. Owned goods remain yours.")
	_line("A leased stall can attract at most one extra interested customer per selling attempt, not guarantee receipts.")
	# Stage 37: the actual 8-week cash statement shares the SAME saved
	# finance ledger as receipts, payroll and rent. Reads never write state.
	var books: Dictionary = StallEconomy.market_books(life)
	var totals: Dictionary = books["totals"]
	_line("MARKET CASH BOOK · recorded Weeks %d–%d (NOT a complete profit and loss statement)" % [
		int(books["from_week"]),int(books["to_week"])],true)
	_line("ACTUAL SALES RECEIVED: NC %+d · OWNED STOCK PAID: NC %d · BUYER REFUNDS PAID: NC %d." % [
		int(totals["sales"]),-int(totals["purchases"]),
		-int(totals["customer_refunds"])])
	_line("PAID STALL REGISTRATION: NC %d · PAID RENT/ARREARS: NC %d · PAID COOPERATIVE DUES: NC %d." % [
		-int(totals["registration"]),-int(totals["rent"]),
		-int(totals["cooperative"])])
	_line("PAID FORWARD SUPPLIER DEPOSITS, BALANCES & EXTENSIONS: NC %d. No delivery or future revenue is assumed." %
		-int(totals["supplier"]))
	_line("ACTUAL EMPLOYEE WAGES, WAGE-ARREARS SETTLEMENTS & SEPARATION PAY: NC %d. Unpaid promises are not recorded as cash." %
		-int(totals["payroll"]))
	_line("RECORDED MARKET CASH MOVEMENT: NC %+d. This is NOT profit, verified margin or total household cash." %
		int(books["market_cash_movement"]),true)
	if int(books["unpaid_worker_wages"]) > 0:
		_line("OUTSTANDING WORKER WAGES: NC %d still owed, excluded from paid outflows." %
			int(books["unpaid_worker_wages"]),true)
	if bool(books["supplier_contract_pending"]):
		_line("OUTSTANDING SUPPLIER BALANCE: NC %d due Week %d for %s goods; not yet paid and no delivery promised." % [
			int(books["unpaid_supplier_balance"]),int(books["supplier_due_week"]),
			str(books["supplier_order_quality"])],true)
	_line("Held goods: %d everyday and %d quality bundles; unpaid rent NC %d is NOT recorded as paid cash." % [
		int(books["owned_basic"]),int(books["owned_quality"]),
		int(books["unpaid_arrears"])])
	if bool(books["ledger_capped"]):
		_line("RECORD LIMIT: the financial ledger only retains up to 80 transactions. Older movements may be missing.",true)
	for row in books["entries"]:
		_line("W%d  %s  NC %+d" % [
			int(row["week"]),str(row["name"]),int(row["amount"])])

	for operation in ["lease","sell_stall","display_quality","display_basic","price_value","price_standard","price_premium","stocktake","close","settle"]:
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
			"price_value":
				title = "Post VALUE pricing · 88% receipts per unit, +1 interested buyer · 1 time"
			"price_standard":
				title = "Post STANDARD pricing · normal receipts and demand · 1 time"
			"price_premium":
				title = "Post PREMIUM pricing · 122% receipts per unit, −2 interested buyers · 1 time"
			"stocktake":
				title = "Count actual owned stock and record known vs unknown costs · 1 time"
			"close":
				title = "End tenancy · prevent future rent · 1 time"
			"settle":
				title = "Settle NC %d arrears · 1 time" % int(data["arrears"])
		if not bool(data["allowed"]):
			title += " — " + str(data["reason"])
		_option(title,operation,bool(data["allowed"]))
	for action in StallWorkforce.ACTIONS:
		var offer: Dictionary = StallWorkforce.quote(life,action)
		var title: String = ""
		match action:
			"hire_esi":
				title = "Interview and hire Esi Agyeman · NC 65 base weekly wage · 1 time"
			"hire_kwame":
				title = "Interview and hire Kwame Asante · NC 82 base weekly wage · 1 time"
			"end_contract":
				title = "End assistant's employment fairly · pay wages + NC %d separation · 1 time" % int(offer["separation_cost"])
			"settle_wage_arrears":
				title = "Pay NC %d actual outstanding employee wages · 1 time" % int(offer["arrears"])
			"assign_counter":
				title = "Assign COUNTER work: real customer assistance, possible overwork · 1 time"
			"assign_stockcare":
				title = "Assign STOCKCARE: protect owned inventory, give up buyer bonus · 1 time"
			"assign_rest":
				title = "Grant PAID REST: restore worker health but lose active assistance · 1 time"
		if not bool(offer.get("allowed",false)):
			title += " — "+str(offer.get("reason",""))
		_option(title,action,bool(offer.get("allowed",false)))
	for action in MarketCustomerReceipts.REMEDY_ACTIONS:
		var response: Dictionary = MarketCustomerReceipts.quote(life,action)
		var title := ""
		match action:
			"refund_customer":
				title = "REFUND buyer: return NC %d actual paid share · 1 time" % int(response.get("refunded_now",0))
			"replace_customer":
				title = "REPLACE one buyer item with genuinely OWNED goods · 1 time"
			"contest_customer":
				title = "CONTEST buyer's concern on record, no court verdict · 1 time"
		if not bool(response.get("allowed",false)):
			title += " — "+str(response.get("reason",""))
		_option(title,action,bool(response.get("allowed",false)))
	_buttons()
	close_button.grab_focus()

func _choose(action: String) -> void:
	if mode != "dashboard":
		return
	var state: LifeState = get_meta("canonical_life") as LifeState
	if state == null:
		return
	var quote: Dictionary = MarketCustomerReceipts.quote(state,action) if MarketCustomerReceipts.REMEDY_ACTIONS.has(action) else (
		StallWorkforce.quote(state,action) if StallWorkforce.ACTIONS.has(action) else StallEconomy.quote(state,action))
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
	if MarketCustomerReceipts.REMEDY_ACTIONS.has(action):
		var claim: Dictionary = quote.get("claim",{})
		_line("REAL BUYER CASE #%d: a concern about one paid %s item. No defect has yet been conclusively established." % [
			int(claim.get("id",0)),str(claim.get("kind",""))],true)
		_line("Original receipt share for that particular item: NC %d. This figure came from the ACTUAL paid ticket, not a quoted resale value." % int(quote.get("paid_unit_share",0)))
		if action == "refund_customer":
			_line("REFUND: NC %d really leaves your current cash immediately. Original defective goods are NOT restored to sellable inventory." % int(quote.get("refunded_now",0)),true)
		elif action == "replace_customer":
			_line("REPLACEMENT: one %s parcel leaves the actual owned inventory and its paid FIFO cost is expensed without a second sale or refund." % str(claim.get("kind","")),true)
		else:
			_line("CONTEST: record your disagreement, lose one unit of public trust, and leave the buyer claim unresolved for possible later remedy. This is NOT a ruling against the customer.",true)
		_line("This action uses ONE finite time unit. Cancel/Back does nothing; physical consent is required.")
	elif StallWorkforce.ACTIONS.has(action):
		_line("EMPLOYMENT AGREEMENT: an assistant is a person with their own needs and wage claim, not passive income.",true)
		_line("Your immediate cash: NC %d. This action uses exactly ONE finite time unit." % int(quote["money"]))
		if StallWorkforce.SHIFT_ACTIONS.has(action):
			_line("WORK ROTA: %s → %s, one finite management time unit, exactly one revision per week." % [
				str(quote.get("shift_now","")).to_upper(),
				str(quote.get("shift_requested","")).to_upper()],true)
			_line("COUNTER: Esi may add one interested buyer, Kwame two. STOCKCARE: Esi can reduce physical spoilage to one-third, Kwame to half, with no new inventory or stochastic draw.")
			_line("REST: fully PAID weekly wages remain due, but counter help and merchandise protection STOP while resting. Overworking a real employee creates fatigue, refusal, and eventually a voluntary exit.")
			_line("Current worker strain %d; rest request threshold %d. The worker's assignment is not an unconditional order." % [
				int(quote.get("strain",0)),StallWorkforce.REST_REQUEST_STRAIN])
		elif action.begins_with("hire_"):
			_line("%s asks NC %d estimated per week (indexed with actual inflation). First payroll is DUE NEXT week after household costs and rent, before supplier contracts." % [
				str(quote.get("candidate_name","")),int(quote.get("weekly_wage_estimate",0))],true)
			_line(str(quote.get("candidate_perspective","")))
			_line("Tradeoff: Esi assists %+d buyers and limits ordinary spoilage to %.0f%%; Kwame assists %+d buyers but prevents less waste (%.0f%% of ordinary spoilage)." % [
				int(StallWorkforce.CANDIDATES["esi"]["service_bonus"]),
				100.0*float(StallWorkforce.CANDIDATES["esi"]["spoilage_multiplier"]),
				int(StallWorkforce.CANDIDATES["kwame"]["service_bonus"]),
				100.0*float(StallWorkforce.CANDIDATES["kwame"]["spoilage_multiplier"])])
			_line("Hiring does not guarantee customers or profit; future shifts, strain, fair pay and real demand decide how help works.")
		elif action == "end_contract":
			_line("END AGREEMENT: NC %d of outstanding wages plus NC %d separation compensation paid NOW; no automatic refund or future employee service." % [
				int(quote.get("arrears",0)),int(quote.get("separation_cost",0))],true)
		else:
			_line("REAL BACK PAY: NC %d will leave your cash now and settle the documented worker wage claim. It will not create sales or erase memories of nonpayment." % int(quote.get("arrears",0)),true)
	elif action == "lease":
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
	elif StallEconomy.PRICE_ACTIONS.has(action):
		var next_terms: Dictionary = quote.get("requested_pricing_terms",{})
		_line("Change posted prices to %s at the licensed stall. This costs exactly ONE time unit and no direct cash fee." % str(quote.get("requested_pricing","")).to_upper(),true)
		_line("Same stochastic demand draw: %+d interested customers compared with normal, capped at the original sale limit; receipt value %.0f%% of normal for real bundles actually sold." % [
			int(next_terms.get("customer_demand_delta",0)),float(next_terms.get("sales_receipt_factor",1.0))*100.0],true)
		_line("A premium could earn more per sold bundle but leave more inventory unsold; a discount can attract buyers yet reduce money received. This is NOT a promised margin, profit or sale.")
		_line("Only one pricing change per week; a future eviction ends the posted-price benefit.")
	elif action == "stocktake":
		var basis: Dictionary = quote.get("stock_basis",{})
		_line("FORMAL STOCKTAKE: spend ONE time unit counting actual owned parcels. No goods, cash or prices change.",true)
		_line("Costed stock: %d units with NC %d verified PAID acquisition costs; %d units have unknown historic cost." % [
			int(basis.get("known_owned_units",0)),int(basis.get("known_owned_cost",0)),
			int(basis.get("unknown_owned_units",0))])
		_line("Quantity differences are recorded as uncertain, not invented sales, purchases, profits or refunds. The snapshot is kept in your finite-life business records.")
		_line("Only one formal count per week; this is not a guarantee that future stock will be available to sell.")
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
	if MarketCustomerReceipts.REMEDY_ACTIONS.has(str(before.get("action",""))):
		var remedy: Dictionary = MarketCustomerReceipts.snapshot(life).get("last_remedy",{})
		_line("SOURCE CUSTOMER SERVICE: case #%d | actual cash refund NC %d | real replacement goods %d | verified written-off stock cost NC %d | unpriced historic items %d. No second sale was recorded." % [
			int(remedy.get("ticket_id",0)),int(remedy.get("cash_paid",0)),
			int(remedy.get("stock_given",0)),int(remedy.get("known_stock_cost",0)),
			int(remedy.get("unknown_cost_units",0))],true)
	if str(before.get("action","")) == "stocktake":
		var audit: Dictionary = StallEconomy.record(life).get("last_stocktake",{})
		_line("SAVED AUDIT WEEK %d: %d basic + %d quality parcels counted, NC %d in verified PAID costs, %d historically uncosted. Cash remains unchanged." % [
			int(audit.get("week",0)),int(audit.get("basic",0)),int(audit.get("quality",0)),
			int(audit.get("verified_cost",0)),int(audit.get("unknown_units",0))],true)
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
