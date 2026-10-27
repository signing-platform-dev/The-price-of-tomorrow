extends Control
class_name TradeDecisionPanel
## Stage 24: genuine two-step trade at the physically visited counter.
signal confirmed
var mode := ""
var preview_data: Dictionary = {}
var heading: Label
var message: Label
var details: VBoxContainer
var confirm_button: Button
var cancel_button: Button
var close_button: Button

func construct() -> void:
	name = "PhysicalTradeDecisionOverlay"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var scrim := ColorRect.new()
	scrim.name = "TradeClickGuard"
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.025,0.045,0.048,0.88)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(scrim)
	var card := PanelContainer.new()
	card.name = "TradeCounterDecisionCard"
	card.anchor_left = 0.22
	card.anchor_right = 0.78
	card.anchor_top = 0.15
	card.anchor_bottom = 0.84
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#173331")
	style.border_color = Color("#dcc286")
	style.set_border_width_all(2)
	style.set_corner_radius_all(13)
	style.set_content_margin_all(23)
	card.add_theme_stylebox_override("panel",style)
	add_child(card)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation",10)
	card.add_child(column)
	var eyebrow := Label.new()
	eyebrow.text = "AT THE COUNTER  /  DECIDE BEFORE YOU COMMIT"
	eyebrow.add_theme_color_override("font_color",Color("#e7c885"))
	column.add_child(eyebrow)
	heading = Label.new()
	heading.name = "MarketQuoteHeading"
	heading.add_theme_font_size_override("font_size",26)
	heading.add_theme_color_override("font_color",Color("#fff0d4"))
	column.add_child(heading)
	message = Label.new()
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.add_theme_color_override("font_color",Color("#dce8dc"))
	column.add_child(message)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	details = VBoxContainer.new()
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.add_theme_constant_override("separation",8)
	scroll.add_child(details)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation",9)
	column.add_child(buttons)
	cancel_button = Button.new()
	cancel_button.name = "NoTradeWithoutConsent"
	cancel_button.text = "Not yet · keep my options"
	cancel_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cancel_button.custom_minimum_size = Vector2(0,52)
	cancel_button.pressed.connect(dismiss)
	buttons.add_child(cancel_button)
	confirm_button = Button.new()
	confirm_button.name = "ExecuteCanonicalCounterTrade"
	confirm_button.text = "Commit this trade"
	confirm_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	confirm_button.custom_minimum_size = Vector2(0,52)
	confirm_button.pressed.connect(_confirm)
	buttons.add_child(confirm_button)
	close_button = Button.new()
	close_button.name = "CloseActualTradingReceipt"
	close_button.text = "Return to counter"
	close_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	close_button.custom_minimum_size = Vector2(0,52)
	close_button.pressed.connect(dismiss)
	buttons.add_child(close_button)

func _line(text_value: String, strong: bool = false) -> void:
	var line := Label.new()
	line.text = text_value
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.add_theme_font_size_override("font_size",18 if strong else 16)
	line.add_theme_color_override("font_color",Color("#f4d79f") if strong else Color("#e9efec"))
	line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.add_child(line)

func _clear() -> void:
	for child in details.get_children():
		details.remove_child(child)
		child.queue_free()

func _buttons() -> void:
	cancel_button.visible = mode == "preview"
	confirm_button.visible = mode == "preview"
	close_button.visible = mode == "receipt"

func show_preview(quote: Dictionary) -> void:
	if not bool(quote.get("allowed",false)):
		return
	preview_data = quote.duplicate(true)
	mode = "preview"
	visible = true
	confirm_button.disabled = false
	heading.text = "Before you trade · Week %d" % int(quote["week"])
	message.text = "This is an estimate of immediate trade terms at a real market counter, not a forecast of future profit."
	_clear()
	_line("You hold NC %d and %d weekly time unit(s)." % [
		int(quote["cash"]),int(quote["focus"])],true)
	_line("Actual owned inventory: %d basic and %d quality bundles." % [
		int(quote["basic"]),int(quote["quality"])])
	if str(quote["action"]).begins_with("buy_"):
		_line("This purchase: 8 genuine bundles for NC %d and %d time unit." % [
			int(quote["cash_cost"]),int(quote["time_cost"])],true)
		_line("Cash after THIS purchase only: NC %d; this excludes future household bills." % [
			int(quote["cash_after_purchase_only"])])
		if bool(quote["discounted"]):
			_line("The current cooperative buying agreement reduces this purchase price.")
		_line("Stock may remain unsold or spoil. The purchase does NOT guarantee customers, profit or a sale.")
	elif str(quote["action"]) == "sell":
		_line("This selling attempt consumes 1 time unit.",true)
		_line("Posted prices: %s · %.0f%% of ordinary receipts per SOLD unit; demand shift %+d." % [
			str(quote.get("posted_pricing","standard")).to_upper(),
			100.0*float(quote.get("posted_price_factor",1.0)),
			int(quote.get("posted_demand_shift",0))],true)
		if int(quote.get("worker_service_bonus",0)) > 0:
			_line("PAID COUNTER ASSISTANT: %+d potentially interested buyers through real staff service. This does not guarantee those customers actually buy." % int(quote["worker_service_bonus"]),true)
		elif bool(quote.get("worker_withholding_labor",false)):
			_line("No employee customer bonus: rest, other duties, unpaid wage claims or a worker's right to refuse an unsafe rota.",true)
		_line("Current climate implies %d–%d interested customers with owned stock limits and the original uncertain RNG; actual proceeds are UNKNOWN." % [
			int(quote.get("possible_units_low",0)),int(quote.get("possible_units_high",0))])
		_line("Your real stall display priority governs which owned bundles are allocated first. High posted prices can lose customers; a discount earns less per unit.")
		_line("No price, volume or profit can be promised before the economic draw.")
	else:
		_line("Cooperative membership: pay NC %d and 2 time units now." % int(quote["cash_cost"]),true)
		_line("The agreement runs through Week %d and can lower future bundle-purchase costs." % int(quote["cooperative_week_end"]))
		_line("Joining carries future social expectations; no wage or stock appears automatically.")
	_line("Economic phase: %s · Price index %.2f · Credit terms: %s." % [
		str(quote["phase"]),float(quote["price_index"]),str(quote["credit_terms"])])
	_line("Future rent, household costs, inflation and other people's choices are not settled by this quote.")
	_buttons()
	cancel_button.grab_focus()

func show_receipt(data: Dictionary) -> void:
	preview_data.clear()
	mode = "receipt"
	visible = true
	heading.text = "Trade outcome · Week %d" % int(data.get("week_after",0))
	message.text = "Actual effects below came from the original finite-life simulation. This is not a predicted receipt."
	_clear()
	_line("Cash NC %d → NC %d (%+d)" % [
		int(data["cash_before"]),int(data["cash_after"]),int(data["cash_delta"])],true)
	_line("Time %d → %d (%+d)" % [
		int(data["focus_before"]),int(data["focus_after"]),int(data["focus_delta"])])
	_line("Basic stock %d → %d  ·  Quality stock %d → %d" % [
		int(data["basic_before"]),int(data["basic_after"]),
		int(data["quality_before"]),int(data["quality_after"])])
	if str(data.get("action","")) == "sell":
		_line("ACTUAL SALE: %d owned bundles sold · NC %d receipts at %s posted prices. This is turnover, NOT business profit." % [
			int(data.get("this_sale_units",0)),int(data.get("this_sale_receipts",0)),
			str(data.get("posted_pricing_on_sale","standard")).to_upper()],true)
		var ticket: Dictionary = data.get("customer_ticket",{})
		if not ticket.is_empty():
			_line("SOURCE-BACKED CUSTOMER TICKET #%d: %d basic + %d quality bundles. Exactly NC %d was received. This is a sale record, not a promise of future spending." % [
				int(ticket.get("id",0)),int(ticket.get("basic",0)),
				int(ticket.get("quality",0)),int(ticket.get("cash_received",0))],true)
		var claim: Dictionary = data.get("customer_open_claim",{})
		if not claim.is_empty():
			_line("A buyer has raised a QUESTION about paid ticket #%d (%s). This is not proof of fault; the physical stall desk records outstanding claims." % [
				int(claim.get("id",0)),str(claim.get("kind",""))],true)
	_line("What actually happened: "+str(data["response"]))
	_line("Unsold stock, next household settlement and future citizen demand remain uncertain.")
	_buttons()
	close_button.grab_focus()

func _confirm() -> void:
	if visible and mode == "preview" and not confirm_button.disabled:
		confirm_button.disabled = true
		confirmed.emit()

func dismiss() -> void:
	visible = false
	mode = ""
	preview_data.clear()
	confirm_button.disabled = false
