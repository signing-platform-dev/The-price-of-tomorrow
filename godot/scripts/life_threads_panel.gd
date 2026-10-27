extends PanelContainer
class_name LifeThreadsPanel
## Stage 14: optional decision-thread journal with real consequences.
## Hidden by default; deliberately does not block the playable 3D world.
signal selected(track_id: String)
signal dismissed

var title_label: Label
var details_label: Label
var cost_label: Label
var notes_label: Label
var latest_label: Label

func construct() -> void:
	name = "LivingChoicesPanel"
	anchor_left = 0.0
	anchor_right = 0.0
	anchor_top = 0.0
	anchor_bottom = 0.0
	offset_left = 18
	offset_right = 510
	offset_top = 185
	offset_bottom = 570
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07,0.135,0.14,0.97)
	style.border_color = Color("#dabd85")
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	style.content_margin_left = 16.0
	style.content_margin_right = 16.0
	style.content_margin_top = 12.0
	style.content_margin_bottom = 12.0
	add_theme_stylebox_override("panel",style)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation",7)
	add_child(column)
	var heading := HBoxContainer.new()
	column.add_child(heading)
	title_label = Label.new()
	title_label.add_theme_font_size_override("font_size",19)
	title_label.add_theme_color_override("font_color",Color("#f2dca5"))
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.text = "LIFE THREADS"
	heading.add_child(title_label)
	var close := Button.new()
	close.text = "Close [F2]"
	close.pressed.connect(func(): dismissed.emit())
	heading.add_child(close)
	var help := Label.new()
	help.text = "Observe the price of your choices; no quest rewards or moral meter."
	help.add_theme_font_size_override("font_size",12)
	help.add_theme_color_override("font_color",Color("#bed1c8"))
	column.add_child(help)
	var tracks := HBoxContainer.new()
	tracks.add_theme_constant_override("separation",5)
	column.add_child(tracks)
	for data in [["livelihood","Livelihood"],["civic","Civic"],["neighbors","People"]]:
		var track: String = data[0]
		var choose := Button.new()
		choose.text = data[1]
		choose.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		choose.pressed.connect(_choose_track.bind(track))
		tracks.add_child(choose)
	var separator := HSeparator.new()
	column.add_child(separator)
	details_label = Label.new()
	details_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details_label.custom_minimum_size = Vector2(450,78)
	details_label.add_theme_font_size_override("font_size",14)
	column.add_child(details_label)
	cost_label = Label.new()
	cost_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cost_label.add_theme_font_size_override("font_size",12)
	cost_label.add_theme_color_override("font_color",Color("#e9cd90"))
	cost_label.custom_minimum_size = Vector2(450,30)
	column.add_child(cost_label)
	latest_label = Label.new()
	latest_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	latest_label.add_theme_font_size_override("font_size",12)
	latest_label.custom_minimum_size = Vector2(450,40)
	column.add_child(latest_label)
	var label := Label.new()
	label.text = "RECENT DECISIONS"
	label.add_theme_color_override("font_color",Color("#dfb982"))
	label.add_theme_font_size_override("font_size",12)
	column.add_child(label)
	notes_label = Label.new()
	notes_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notes_label.add_theme_font_size_override("font_size",11)
	notes_label.add_theme_color_override("font_color",Color("#cbdcd8"))
	column.add_child(notes_label)

func show_report(data: Dictionary) -> void:
	var raw_title: String = str(data.get("title","Choose a life thread"))
	title_label.text = "LIFE THREAD • " + raw_title.split(":")[0]
	details_label.text = str(data.get("body",""))
	cost_label.text = str(data.get("last_cost",""))
	latest_label.text = str(data.get("latest",""))
	var entries: Array = data.get("entries",[])
	var bounded: Array[String] = []
	for i in range(mini(entries.size(),3)):
		bounded.append(str(entries[i]).substr(0,155))
	notes_label.text = "\n".join(bounded) if not bounded.is_empty() else 		"Nothing recorded yet; the ordinary economy runs independently."

func _choose_track(track_id: String) -> void:
	selected.emit(track_id)
