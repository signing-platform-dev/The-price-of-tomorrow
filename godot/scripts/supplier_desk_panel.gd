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
	summary.text = "Reserve now, pay later. Unlike buying owned stock today, this agreement risks losing a nonrefundable deposit."
	_erase(details)
	_erase(option_buttons)
	var book: Dictionary = MarketSupplierCommitment.record(life)
	var pending: Dictionary = book.get("pending",{})
	_line("Cash NC %d · Time %d · Cooperative through Week %d." % [
		int(life.s["stats"]["money"]),int(life.s["focus"]),
		int(life.s["street"]["cooperative_until"])],true)
	if pending.is_empty():
		_line("No outstanding supplier contract. You may reserve ONE batch of 8 bundles.")
	else:
		_line("ACTIVE ORDER #%d · %d %s bundles · Week %d due · NC %d balance outstanding." % [
			int(pending["id"]),int(pending["units"]),str(pending["quality"]),
			int(pending["due_week"]),int(pending["balance"])],true)
		_line("NC %d deposit already spent. Cancelling forfeits it. Delivery requires full payment after the household bill and any stall rent." % int(pending["deposit"]))
	_line("Previously delivered: %d · Defaults: %d · Cancelled: %d." % [
		int(book["delivered"]),int(book["defaulted"]),int(book["cancelled"])])
	if int(life.s["week"]) < int(book.get("blocked_until_week",0)):
		_line("COOPERATIVE CONTRACT SUSPENSION: New forward orders unavailable until Week %d after the unpaid settlement." % int(book["blocked_until_week"]),true)
	for op in ["reserve_basic","reserve_quality","cancel_order"]:
		var data: Dictionary = MarketSupplierCommitment.quote(life,op)
		var button := Button.new()
		var label_text := "Reserve 8 everyday bundles" if op == "reserve_basic" else (
			"Reserve 8 quality bundles" if op == "reserve_quality" else "Cancel and forfeit deposit")
		if op != "cancel_order":
			label_text += " · NC %d now + NC %d Week %d" % [
				int(data["deposit"]),int(data["balance"]),int(data["due_week"])]
		button.text = label_text + (" — " + str(data["reason"]) if not bool(data["allowed"]) else "")
		button.disabled = not bool(data["allowed"])
		button.custom_minimum_size = Vector2(0,49)
		button.pressed.connect(_select.bind(life,op))
		option_buttons.add_child(button)
	back_button.grab_focus()

func _select(life: LifeState, action: String) -> void:
	var quote: Dictionary = MarketSupplierCommitment.quote(life,action)
	if not bool(quote.get("allowed",false)):
		show_dashboard(life)
		return
	proposal = quote.duplicate(true)
	visible = true
	_mode("preview")
	title_label.text = "Confirm forward obligation · Week %d" % int(quote["week"])
	summary.text = "No cash, time or inventory has changed. Confirm only if you accept the deposit loss and future payment risk."
	_erase(details)
	_erase(option_buttons)
	_line("Your cash NC %d · Remaining time %d. This decision costs 1 time unit." % [
		int(quote["cash"]),int(quote["focus"])],true)
	if str(action) == "cancel_order":
		_line("CANCEL ORDER: permanently surrender NC %d paid deposit; no stock or refund is received." % int(quote["deposit"]),true)
		_line("Any unpaid NC %d future balance is cancelled." % int(quote["balance"]))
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
