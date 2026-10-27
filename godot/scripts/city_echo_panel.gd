extends PanelContainer
class_name CityEchoPanel
## Small opt-in read-only panel. Independent city/NPC actions do not
## become a quest or give the protagonist free reputation.
signal dismissed

var title: Label
var facts: Label
var subtext: Label

func construct() -> void:
	name = "CityEchoesPanel"
	anchor_left = 0.0
	anchor_right = 0.0
	anchor_top = 0.0
	anchor_bottom = 0.0
	offset_left = 18
	offset_right = 548
	offset_top = 185
	offset_bottom = 516
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0.06,0.14,0.16,0.97)
	back.border_color = Color("#c4b38a")
	back.set_border_width_all(2)
	back.set_corner_radius_all(12)
	back.content_margin_left = 16.0
	back.content_margin_right = 16.0
	back.content_margin_top = 14.0
	back.content_margin_bottom = 14.0
	add_theme_stylebox_override("panel",back)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation",9)
	add_child(column)
	var row := HBoxContainer.new()
	column.add_child(row)
	title = Label.new()
	title.text = "CITY ECHOES"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size",20)
	title.add_theme_color_override("font_color",Color("#f2dcab"))
	row.add_child(title)
	var close := Button.new()
	close.text = "Close [F4]"
	close.pressed.connect(func(): dismissed.emit())
	row.add_child(close)
	subtext = Label.new()
	subtext.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtext.text = "People act between meetings. Observed change does not mean they acted because of you."
	subtext.add_theme_font_size_override("font_size",12)
	subtext.add_theme_color_override("font_color",Color("#cbd8d0"))
	column.add_child(subtext)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(482,230)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(scroll)
	facts = Label.new()
	facts.name = "CanonicalSocialEvents"
	facts.custom_minimum_size = Vector2(478,225)
	facts.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	facts.add_theme_font_size_override("font_size",13)
	facts.add_theme_color_override("font_color",Color("#f3e8d2"))
	scroll.add_child(facts)

func update_entries(aftermath: SocialAftermath) -> void:
	if aftermath == null:
		facts.text = "No social history is available."
		return
	facts.text = aftermath.readable_lines(4)
