extends Control

# Godot's 3D city + readable panels are an engine-native foundation.
# Opening milestone is a vertical slice, NOT the 8–12h final release.
const Ink := Color("#f2f1e8")
const Muted := Color("#a0b1a6")
const Mint := Color("#bad6bd")
const PanelTone := Color("#1b2922")
const Background := Color("#111915")
const Line := Color("#405447")
const Gold := Color("#d7c39b")

var life: LifeState
var content: VBoxContainer
var stat_row: HBoxContainer
var notice: Label
var current_tab := "city"
var input_field: LineEdit
var origin_list: OptionButton

func _ready() -> void:
	life = LifeState.new()
	# Restore the actual simulation tab selected by a physical 3D interaction.
	var from_3d: Dictionary = life.s.get("exploration", {})
	var resume_tab: String = str(from_3d.get("requested_tab", ""))
	if ["city", "street", "economy", "people", "harbor", "power"].has(resume_tab):
		current_tab = resume_tab
		from_3d.erase("requested_tab")
		life.s["exploration"] = from_3d
		life.save_game()
	_build_root()
	_render()

func _box_color(color: Color, border: Color = Line) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	style.set_content_margin_all(12)
	return style

func _label(text: String, size: int = 15, color: Color = Ink) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_color_override("font_color",color)
	label.add_theme_font_size_override("font_size",size)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label

func _button(text: String, handler: Callable, disabled: bool = false) -> Button:
	var button := Button.new()
	button.text = text
	button.add_theme_color_override("font_color",Ink)
	button.add_theme_color_override("font_hover_color",Mint)
	button.add_theme_font_size_override("font_size",13)
	button.add_theme_stylebox_override("normal",_box_color(Color("#293a30")))
	button.add_theme_stylebox_override("hover",_box_color(Color("#364c3a"),Mint))
	button.add_theme_stylebox_override("pressed",_box_color(Color("#48654e")))
	button.add_theme_stylebox_override("disabled",_box_color(Color("#1a2520"),Color("#25382b")))
	button.custom_minimum_size=Vector2(0,43)
	button.disabled=disabled
	button.pressed.connect(handler)
	return button

func _clear(node: Node) -> void:
	for child in node.get_children():
		child.queue_free()
		child.get_parent().remove_child(child)

func _build_root() -> void:
	var bg := ColorRect.new()
	bg.color=Background
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var scroller := ScrollContainer.new()
	scroller.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroller.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroller)
	var outer := VBoxContainer.new()
	outer.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	outer.add_theme_constant_override("separation",14)
	outer.custom_minimum_size=Vector2(900,0)
	scroller.add_child(outer)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation",24)
	outer.add_child(header)
	header.add_child(_label("THE PRICE OF TOMORROW",22,Mint))
	header.add_child(_label("STAGE 5D · THE BREATHING CITY",12,Gold))
	var spacer := Control.new()
	spacer.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	header.add_child(_button("New life",_new_life_panel))
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation",8)
	outer.add_child(tabs)
	for item in [{"id":"city","text":"Explore"},{"id":"status","text":"Your life"},{"id":"harbor","text":"Harbor File"},{"id":"chronicle","text":"Life Chronicle"},{"id":"street","text":"Street work"},{"id":"economy","text":"Economy"},{"id":"people","text":"People"},{"id":"power","text":"Power & Promises"},{"id":"record","text":"Life record"}]:
		tabs.add_child(_button(item["text"],_select_tab.bind(item["id"])))
	stat_row=HBoxContainer.new()
	stat_row.add_theme_constant_override("separation",22)
	outer.add_child(stat_row)
	var separation := HSeparator.new()
	outer.add_child(separation)
	content=VBoxContainer.new()
	content.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation",14)
	outer.add_child(content)
	notice=_label("One lifetime. Not one destiny.",12,Gold)
	outer.add_child(notice)

func _select_tab(id: String) -> void:
	current_tab=id
	_render()

func _render() -> void:
	_clear(stat_row)
	_clear(content)
	var st: Dictionary=life.s["stats"]
	for line in ["AGE %d" % life.s["player"]["age"],"WEEK %d" % life.s["week"],"NC %d CASH" % st["money"],
		"NC %d DEBT" % st["debt"],"ENERGY %d/10" % st["energy"],"TIME %d/5" % life.s["focus"],"HEALTH %d" % st["health"]]:
		stat_row.add_child(_label(line,13,Mint))
	if not life.is_alive():
		_show_legacy()
		return
	if current_tab=="city":
		_show_city()
	elif current_tab=="status":
		_show_status()
	elif current_tab=="economy":
		_show_economy()
	elif current_tab=="harbor":
		_show_harbor()
	elif current_tab=="chronicle":
		_show_chronicle()
	elif current_tab=="street":
		_show_street()
	elif current_tab=="people":
		_show_people()
	elif current_tab=="power":
		_show_power()
	else:
		_show_record()

func _show_harbor() -> void:
	content.add_child(_label("THE HARBOR FILE · A CITY DIVIDED", 30, Gold))
	content.add_child(_label("A road can be necessary. Its price can still be wrong. Weeks 3–77.", 16, Ink))
	var chapter: Dictionary = life.current_harbor_chapter()
	if not chapter.is_empty():
		content.add_child(_label("CHAPTER %d: %s" % [chapter["number"], chapter["title"]], 22, Mint))
		content.add_child(_label(str(chapter["theme"]), 16, Gold))
		content.add_child(_label(str(chapter["description"]), 14, Ink))
	var outcome: Dictionary = life.s["story"].get("last_resolution", {})
	if not outcome.is_empty():
		content.add_child(_label("ASSEMBLY RESOLUTION: " + str(outcome["title"]), 24, Gold))
		content.add_child(_label(str(outcome["news"]), 15, Ink))
		content.add_child(_label(str(outcome["aftermath"]), 15, Muted))
	content.add_child(_label("YOUR DECISIONS", 20, Gold))
	for decision in life.s["story"].get("choices", []):
		content.add_child(_label("WEEK %d · %s — %s" % [decision["week"], decision["title"], decision["action"]], 13, Ink))
	content.add_child(_label("ARCHIVE · DOCUMENTS ARE NOT VERDICTS", 20, Gold))
	for document in life.harbor_documents():
		content.add_child(_label(str(document["title"]) + " · " + str(document["source"]), 16, Mint))
		content.add_child(_label(str(document["body"]), 13, Muted))
	content.add_child(_label("To investigate a live story, use Explore and travel to its district.", 13, Gold))

func _show_chronicle() -> void:
	content.add_child(_label("THE LIFE CHRONICLE · NOT A QUEST CHECKLIST",27,Gold))
	content.add_child(_label("You can leave a moment unanswered. Another life may follow another path. These are public opportunities, not a moral score.",15,Muted))
	var entries: Array = []
	var coming: Array = []
	for evt in life.events.get("events",[]):
		if evt.get("arc","") != "life" or life.s["seen_events"].has(evt.get("id","")):
			continue
		# Chronicle should never advertise histories belonging to another
		# background or a harbor resolution that did not happen.
		var backgrounds: Array = evt.get("backgrounds",[])
		if not backgrounds.is_empty() and not backgrounds.has(str(life.s["player"]["background_id"])):
			continue
		var outcomes: Array = evt.get("harbor_outcomes",[])
		if not outcomes.is_empty() and not outcomes.has(str(life.s["story"].get("outcome",""))):
			continue
		var has_precedent: bool = true
		for prerequisite in evt.get("requires_seen",[]):
			if not life.s["seen_events"].has(prerequisite):
				has_precedent = false
		if not has_precedent:
			continue
		var age: int = int(life.s["player"]["age"])
		if age >= int(evt.get("age_min",0)) and age <= int(evt.get("age_max",120)):
			# Some stories are conditional. Only advertise real available ones.
			var old_district: Variant = life.s["district"]
			life.s["district"] = evt["location"]
			var eligible := false
			for candidate in life.available_events():
				if candidate["id"] == evt["id"]:
					eligible = true
			life.s["district"] = old_district
			if eligible:
				entries.append(evt)
		elif age < int(evt.get("age_min",0)) and int(evt["age_min"]) - age <= 5:
			coming.append(evt)
	content.add_child(_label("OPEN CONVERSATIONS · " + str(entries.size()),19,Mint))
	for evt in entries:
		content.add_child(_label(str(evt["title"]) + " / " + str(evt["act"]) + " / " + str(evt["age_min"]) + "–" + str(evt["age_max"]),19,Gold))
		content.add_child(_label(str(evt["body"]).substr(0,200) + "…",14,Muted))
		content.add_child(_button("Travel to " + str(evt["location"]), _travel.bind(evt["location"])))
	content.add_child(_label("LATER YEARS / PARTIAL RECORD",19,Mint))
	for evt in coming.slice(0,5):
		content.add_child(_label("Age " + str(evt["age_min"]) + "+ / " + str(evt["thread"]),13,Muted))
	content.add_child(_label("PREVIOUS PERSONAL CHOICES",19,Mint))
	for entry in life.s["life"].get("story_choices",[]):
		content.add_child(_label("Age " + str(entry["age"]) + ": " + str(entry["title"]) + " — " + str(entry["action"]),14,Ink))

func _show_city() -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",18)
	content.add_child(row)
	var left := VBoxContainer.new()
	left.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio=1.35
	left.add_theme_constant_override("separation",12)
	row.add_child(left)
	left.add_child(_label("MAVIRA / REPUBLIC OF NAMERA · PROVISIONAL WORLD",12,Gold))
	var view := SubViewportContainer.new()
	view.custom_minimum_size=Vector2(600,370)
	view.stretch=true
	view.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	left.add_child(view)
	var sub := SubViewport.new()
	sub.size=Vector2i(720,450)
	sub.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	view.add_child(sub)
	var city := Node3D.new()
	city.set_script(load("res://godot/scripts/city_view.gd"))
	sub.add_child(city)
	left.add_child(_label("Procedural city with market stalls and shared road forms. Original, fictional district blockout—not a replica of a specific city.",12,Muted))
	left.add_child(_button("ENTER 3D WORLD · EXPLORE OLD MARKET", _enter_3d_market))
	left.add_child(_button("ENTER 3D WORLD · CIVIC SQUARE", _enter_3d_district.bind("civic")))
	left.add_child(_button("ENTER 3D WORLD · LEARNING CENTRE", _enter_3d_district.bind("campus")))
	left.add_child(_button("ENTER 3D WORLD · HOME & FAMILY", _enter_3d_district.bind("home")))
	left.add_child(_button("ENTER 3D WORLD · HARBOR WORKS", _enter_3d_district.bind("harbor")))
	left.add_child(_button("ENTER 3D WORLD · INDEPENDENT NEWSROOM", _enter_3d_district.bind("press")))
	left.add_child(_label("First playable 3D neighborhood: character movement, camera and contextual interactions.",12,Muted))
	left.add_child(_label("TRAVEL — walking costs time and energy; shared transport costs fare and time",12,Gold))
	var districts := GridContainer.new()
	districts.columns=2
	left.add_child(districts)
	for district in life.world.get("districts", []):
		var selected: bool=district["id"]==life.s["district"]
		districts.add_child(_button(("● " if selected else "↗ ")+district["label"],_travel.bind(district["id"])))
		districts.add_child(_button("Bus / shared ride → " + district["label"],_travel_ride.bind(district["id"])))
	var right := VBoxContainer.new()
	right.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation",12)
	row.add_child(right)
	var location := life.location()
	right.add_child(_label(location.get("label","Unknown place"),27,Ink))
	right.add_child(_label(location.get("flavor",""),14,Muted))
	var encounter: Dictionary = life.city_encounter()
	if not encounter.is_empty():
		right.add_child(_label("STREET VOICES · " + str(encounter["voice"]), 11, Gold))
		right.add_child(_label(str(encounter["title"]), 22, Mint))
		right.add_child(_label(str(encounter["body"]), 13, Ink))
		for response in encounter.get("choices", []):
			var locked: bool = int(life.s["focus"]) < 1 or not life.can_afford(response.get("requirements", {}))
			right.add_child(_button(str(response["label"]) + " · 1 time",_city_choice.bind(str(encounter["id"]),str(response["id"])),locked))
	var current_event := life.active_event()
	if not current_event.is_empty():
		_show_event(right,current_event)
		return
	for evt in life.available_events():
		right.add_child(_label("AN UNREPEATABLE MOMENT",11,Gold))
		right.add_child(_button("STORY: "+evt["title"],_open_event.bind(evt["id"])))
	right.add_child(_label("YOUR POSSIBILITIES",12,Gold))
	for action in life.available_actions():
		var insufficient: bool=int(life.s["focus"])<int(action["cost"]) or \
			(not life.can_afford(action.get("requirements",{}))) or \
			(int(life.s["stats"]["energy"]) <= 0 and action["id"]!="rest")
		right.add_child(_button(action["label"]+" · "+str(action["cost"])+" time",_action.bind(action["id"]),insufficient))
	right.add_child(_button("END WEEK →",_end_week))

func _enter_3d_market() -> void:
	if not life.is_alive():
		return
	if str(life.s.get("district", "")) != "market":
		var outcome: String = life.travel_with_cost("market")
		if not outcome.begins_with("Journey completed"):
			notice.text = "Cannot enter 3D Old Market: " + outcome
			return
	life.save_game()
	var issue: Error = get_tree().change_scene_to_file("res://godot/scenes/free_roam.tscn")
	if issue != OK:
		notice.text = "The 3D scene did not load. Your existing life is still saved."

func _enter_3d_district(id: String) -> void:
	# Enter via ordinary travel rules: civic and campus are *not* free
	# teleports. Existing life, active conversation and debt remain intact.
	if not life.is_alive() or not ["civic","campus","home","harbor","press"].has(id):
		return
	var routes := {
		"civic":"res://godot/scenes/civic_roam.tscn",
		"campus":"res://godot/scenes/campus_roam.tscn",
		"home":"res://godot/scenes/home_roam.tscn",
		"harbor":"res://godot/scenes/harbor_roam.tscn",
		"press":"res://godot/scenes/press_roam.tscn"}
	var route: String = str(routes[id])
	if str(life.s.get("district","")) != id:
		var outcome: String = life.travel_with_cost(id,true)
		if not outcome.begins_with("Journey completed"):
			notice.text = "Cannot enter 3D neighborhood: " + outcome
			return
	life.save_game()
	var issue: Error = get_tree().change_scene_to_file(route)
	if issue != OK:
		notice.text = "The district scene did not load; your existing life is saved."

func _show_event(parent: VBoxContainer, evt: Dictionary) -> void:
	parent.add_child(_label("DECISION / "+evt["title"],18,Gold))
	parent.add_child(_label(evt["body"],14,Ink))
	parent.add_child(_label("YOUR CHOICE WILL NOT BE REPEATED",11,Gold))
	for choice in evt["choices"]:
		parent.add_child(_button(choice["text"]+"\n"+choice["hint"],_event_choice.bind(choice["id"]),
			not life.can_afford(choice.get("requirements",{})) or int(life.s["focus"]) < int(choice.get("cost",0))))
	parent.add_child(_button("Leave unresolved — return later", _leave_event))

func _leave_event() -> void:
	life.leave_event()
	_render()

func _show_status() -> void:
	var st: Dictionary=life.s["stats"]
	content.add_child(_label("A LIFE IN PROGRESS",24,Mint))
	content.add_child(_label("Your role is not chosen from a fixed class. What you do repeatedly may become who you are.",14,Muted))
	for item in ["Player: "+life.s["player"]["name"],"Money: NC "+str(st["money"]),"Debt: NC "+str(st["debt"]),
		"Education: "+str(st["education"]),"Trust: "+str(st["trust"]),"Family: "+str(st["family"]),
		"Public influence: "+str(st["influence"]),"Connections: "+str(st["network"]),
		"Enterprise experience: "+str(st["enterprise_experience"]),"Employment experience: "+str(st["career_experience"]),
		"Journalism experience: "+str(st["press_experience"]),"Civic experience: "+str(st["civic_experience"]),"Health: "+str(st["health"]),"Stress: "+str(st["stress"]),"Life phase: "+str(life.s["life_phase"])]:
		content.add_child(_label(item,15))
	content.add_child(_label("A HOME WITH A PRICE",20,Gold))
	var house: Dictionary = HouseholdHousing.record(life)
	var living_mode: String = str(house.get("mode","shared"))
	content.add_child(_label("Present home: %s · unpaid private rent NC %d · forced moves %d." % [
		living_mode.to_upper(),int(house.get("arrears",0)),int(house.get("evictions",0))],15,Ink))
	content.add_child(_label("Regular household costs already include your ordinary roof. Independent rent is extra. Relatives help with costs but expect you to CHOOSE caregiving before every fourth-week reckoning; after repeated neglect they can withdraw the offer.",14,Muted))
	if living_mode == "family":
		var cared_this_cycle: bool = int(house.get("care_last_week",0)) > int(house.get("care_due_last_week",0))
		content.add_child(_label("Family care this cycle: %s · missed cycles: %d. Care costs one genuine time opportunity, and is NEVER taken automatically." % [
			"ALREADY GIVEN" if cared_this_cycle else "NOT YET GIVEN",
			int(house.get("missed_care_cycles",0))],15,Gold))
	if life.s["district"] == "home":
		for housing_choice in [
			{"id":"move_private","text":"Rent independent room · pay relocation fee and weekly premium"},
			{"id":"share_family","text":"Share a relative's roof · lower running costs, caregiving time"},
			{"id":"provide_care","text":"Offer this cycle\'s family care · spend 1 finite time now"},
			{"id":"return_shared","text":"Return to an ordinary shared home"},
			{"id":"settle_arrears","text":"Settle actual outstanding housing rent"}]:
			var offer: Dictionary = life.housing_quote(str(housing_choice["id"]))
			var description: String = str(housing_choice["text"])
			if not bool(offer.get("allowed",false)):
				description += " — " + str(offer.get("reason","Unavailable"))
			elif int(offer.get("cash_due_now",0)) > 0:
				description += " · NC %d today, 1 time" % int(offer["cash_due_now"])
			content.add_child(_button(description,_housing_action.bind(str(housing_choice["id"])),
				not bool(offer.get("allowed",false))))
	else:
		content.add_child(_label("Return home before making a housing decision.",14,Muted))
	content.add_child(_label("TIME, FAMILY, AND IRREVERSIBLE YEARS", 20, Gold))
	var bonds: Dictionary = life.s["life"]["bonds"]
	content.add_child(_label("Partner: " + str(bonds["partner"]) + " · Dependents: " + str(bonds["dependents"]) + " · Care given: " + str(bonds["care_weeks"]), 15, Ink))
	if life.s["district"] == "home":
		for choice in [{"key":"guardian", "label":"Become guardian · NC 220"}, {"key":"care", "label":"Make time to care · NC 45"}, {"key":"school", "label":"Support schooling · NC 145"}]:
			content.add_child(_button(choice["label"],_life_action.bind(choice["key"])))
	else:
		content.add_child(_label("Go home to care for your household.", 14, Muted))
	if str(bonds["partner"]) != "":
		content.add_child(_button("End the partnership", _life_action.bind("separate")))
	content.add_child(_label("TIME ADVANCES · You may miss opportunities, appointments, or entire chapters.", 15, Gold))
	content.add_child(_button("Pass a season (13 weeks)", _advance_life.bind(13,false)))
	content.add_child(_button("Pass up to a year (52 weeks)", _advance_life.bind(52,false)))
	content.add_child(_button("Work through a season (13 weeks) · requires job location", _advance_life.bind(13,true)))
	content.add_child(_button("Work through up to a year (52 weeks)", _advance_life.bind(52,true)))

func _housing_action(kind: String) -> void:
	var outcome: String = life.housing_action(kind)
	_render()
	notice.text = outcome

func _life_action(kind: String) -> void:
	var result := life.end_partnership() if kind == "separate" else life.family_choice(kind)
	_render()
	notice.text = result

func _commit(id: String) -> void:
	var result := life.commit_partner(id)
	_render()
	notice.text = result

func _advance_life(weeks: int, work_routine: bool) -> void:
	var result := life.advance_weeks(weeks, work_routine)
	_render()
	notice.text = result

func _show_legacy() -> void:
	var legacy: Dictionary = life.s["life"].get("legacy", {})
	content.add_child(_label("THE LEGACY · NOT A VERDICT", 32, Gold))
	content.add_child(_label(str(legacy.get("name", "Someone")) + " — age " + str(legacy.get("age", "?")), 28, Mint))
	content.add_child(_label("A finite life ended after " + str(legacy.get("cause", "an unknown event")) + ". The world did not stop.", 16))
	content.add_child(_label("Final net liquidity NC " + str(legacy.get("net_cash", 0)) + " · People in your care: " + str(legacy.get("dependents", 0)), 15, Muted))
	for voice in legacy.get("voices", []):
		content.add_child(_label(str(voice.get("speaker", "A voice")), 18, Gold))
		content.add_child(_label(str(voice.get("text", "")), 15, Ink))
	content.add_child(_label("There is no moral score for a human life. You may begin another; this one cannot be revised.", 15, Muted))
	content.add_child(_button("Begin another life", _new_life_panel))

func _show_economy() -> void:
	content.add_child(_label("THE ECONOMY OF ONE LIFE", 24, Mint))
	var eco: Dictionary = life.s["economy"]
	var finance: Dictionary = life.s["finance"]
	content.add_child(_label("Annual inflation: %.1f%% · Price index: %.3f · Climate: %s" % [100.0 * float(eco["annual_inflation"]), float(eco["price_index"]), str(eco["phase"])], 15))
	content.add_child(_label("Household expenses this week: NC %d · Credit limit NC %d" % [int(eco["weekly_household_cost"]), life.credit_limit()], 14))
	content.add_child(_label("Employment · Every shift consumes time and energy", 19, Gold))
	var employed: String = str(finance.get("job_id", ""))
	for job in life.job_options():
		content.add_child(_label(str(job["name"]) + " · NC " + str(job["wage"]) + "/shift · " + str(job["place"]), 15, Ink))
		content.add_child(_label(job["description"], 13, Muted))
		if employed == job["id"]:
			content.add_child(_button("Work shift (" + str(job["time"]) + " time)", _economy_action.bind("shift", str(job["id"])),
				int(life.s["focus"]) < int(job["time"]) or int(life.s["stats"]["energy"]) < int(job["energy"]) or str(life.s["district"]) != str(job["place"])))
		else:
			content.add_child(_button("Apply for " + str(job["name"]), _economy_action.bind("apply", str(job["id"])),
				int(life.s["focus"]) < 1 or not life.can_afford(job.get("requirements", {}))))
	if employed != "":
		content.add_child(_button("Resign from current position", _economy_action.bind("resign", "")))
	content.add_child(_label("Businesses · Revenue is uncertain; expenses recur", 19, Gold))
	for enterprise in life.business_options():
		var id: String = str(enterprise["id"])
		var owned: bool = finance["businesses"].has(id)
		content.add_child(_label(str(enterprise["name"]) + " · Startup NC " + str(enterprise["startup"]), 15, Ink))
		content.add_child(_label(enterprise["description"], 13, Muted))
		if owned:
			content.add_child(_button("Manage this week", _economy_action.bind("manage", id),
				finance["weekly_business_managed"].has(id) or int(life.s["focus"]) < 1))
			content.add_child(_button("Close enterprise", _economy_action.bind("close", id), int(life.s["focus"]) < 1))
		else:
			var requirements: Dictionary = enterprise.get("requirements", {}).duplicate()
			requirements["money"] = enterprise["startup"]
			content.add_child(_button("Open enterprise", _economy_action.bind("open", id),
				str(life.s["district"]) != str(enterprise["place"]) or int(life.s["focus"]) < 2 or not life.can_afford(requirements)))
	content.add_child(_label("Credit and repayment", 19, Gold))
	var credit: int = life.credit_limit()
	for amount in [250, 500]:
		content.add_child(_button("Borrow NC %d" % amount, _economy_action.bind("borrow", str(amount)), credit < amount))
	for amount in [100, 250]:
		content.add_child(_button("Repay NC %d" % amount, _economy_action.bind("repay", str(amount)),
			int(life.s["stats"]["money"]) < amount or int(life.s["stats"]["debt"]) < amount))
	content.add_child(_label("Recent accounting", 19, Gold))
	for line in finance["ledger"].slice(0, mini(14, finance["ledger"].size())):
		content.add_child(_label("Week %s / %s / NC %s" % [str(line["week"]), str(line["text"]), str(line["amount"])], 13))

func _show_street() -> void:
	content.add_child(_label("STREET-LEVEL LIVELIHOODS · ONE FINITE LIFE", 25, Gold))
	content.add_child(_label("Market stock, verified journalism and civic petitions all cost time. You can try every practice but cannot recover the opportunities you abandoned.", 14, Muted))
	var st: Dictionary = life.s["street"]
	content.add_child(_label("Market · ordinary %d / quality %d / sold %d" % [int(st["inventory"]["basic"]),int(st["inventory"]["quality"]),int(st["units_sold"])],18,Mint))
	content.add_child(_label("Press · raw %d / verified %d / published %d / corrections %d" % [int(st["press"]["raw"]),int(st["press"]["verified"]),int(st["press"]["publications"]),int(st["press"]["corrections_due"])],16,Ink))
	content.add_child(_label("Civic · %d supporters / %d petitions / %d pending" % [int(st["civic"]["supporters"]),int(st["civic"]["petitions"]),st["civic"]["pending"].size()],16,Ink))
	for district in ["market","press","civic"]:
		content.add_child(_label(district.to_upper() + " / required location",17,Gold))
		for practice in (["buy_basic","buy_quality","sell","join_coop"] if district == "market" else (["source","verify","publish_verified","publish_early","correct"] if district == "press" else ["canvass","petition"])):
			var forbidden := life.street_availability(practice)
			content.add_child(_button(practice.capitalize().replace("_"," ") + (" · " + forbidden if forbidden != "" else ""),_street_action.bind(practice),forbidden != ""))
		if str(life.s["district"]) != district:
			content.add_child(_button("Travel to " + district,_travel.bind(district)))
	content.add_child(_label("What remains of your efforts:",19,Mint))
	for record in st["history"].slice(0,10):
		content.add_child(_label("WEEK %s — %s" % [str(record["week"]),str(record["text"])],13,Muted))

func _street_action(op: String) -> void:
	var result := life.street_action(op)
	_render()
	notice.text = result

func _show_people() -> void:
	content.add_child(_label("OTHERS HAVE THEIR OWN LIVES", 24, Mint))
	content.add_child(_label("Find characters at their current districts. They move and make institutional decisions every few weeks.", 14, Muted))
	for character in life.world.get("cast", []):
		var id: String = str(character["id"])
		var npc: Dictionary = life.s["npcs"].get(id, {})
		content.add_child(_label(str(character["name"]) + " / " + str(character["role"]) + " / relationship " + str(life.s["relations"].get(id, 0)), 18, Gold))
		content.add_child(_label(character["stance"], 13))
		content.add_child(_label("Located at " + str(npc.get("district", "unknown")), 13, Muted))
		if str(npc.get("district", "")) == str(life.s["district"]):
			var spoken: bool = int(npc.get("contact_week", 0)) == int(life.s["week"])
			for choice in [{"id":"listen","text":"Listen"}, {"id":"request","text":"Request a favor"}, {"id":"challenge","text":"Challenge their position"}]:
				content.add_child(_button(choice["text"], _talk.bind(id, choice["id"]), spoken or int(life.s["focus"]) < 1))
			if str(life.s["life"]["bonds"]["partner"]) == "" and life.lifetime.get("partnerable_ids", []).has(id) and int(life.s["player"]["age"]) >= 23 and int(life.s["relations"].get(id,0)) >= 4:
				content.add_child(_button("Discuss a shared future", _commit.bind(id), int(life.s["focus"]) < 2))
		else:
			content.add_child(_button("Travel to their district", _travel.bind(str(npc.get("district", "home")))))
	content.add_child(_label("What the city is reporting", 19, Gold))
	for message in life.s.get("news", []).slice(0, mini(10, life.s.get("news", []).size())):
		content.add_child(_label("WEEK %s — %s" % [str(message["week"]), str(message["text"])], 13))

func _economy_action(command: String, id: String) -> void:
	var result := ""
	match command:
		"apply": result = life.apply_job(id)
		"shift": result = life.work_shift()
		"resign": result = life.resign_job()
		"open": result = life.start_business(id)
		"manage": result = life.manage_business(id)
		"close": result = life.close_business(id)
		"borrow": result = life.borrow(int(id))
		"repay": result = life.repay(int(id))
	_render()
	notice.text = result

func _talk(id: String, approach: String) -> void:
	var response := life.talk_to_npc(id, approach)
	_render()
	notice.text = response

func _show_power() -> void:
	content.add_child(_label("POWER, PROMISES AND THE PRICE OF ACCESS",26,Gold))
	content.add_child(_label("Promises create deadlines. Favors create obligations. The people around you have independent aims.",14,Muted))
	var open_count: int = 0
	for obligation in life.s["power"]["obligations"]:
		if obligation["status"] == "open":
			open_count += 1
			content.add_child(_label("DUE WEEK %d · %s · NC %d · %s" % [int(obligation["due"]),str(obligation["npc"]),int(obligation["amount"]),str(obligation["kind"])],14,Gold))
	content.add_child(_label("Outstanding promises or favors: %d" % open_count,16,Mint))
	for person in life.power_rules.get("people", []):
		var id: String = str(person["id"])
		var found: Dictionary = {}
		for entry in life.world.get("cast",[]):
			if str(entry["id"]) == id:
				found = entry
				break
		content.add_child(_label(str(found.get("name",id)) + " / " + str(found.get("role","Citizen")) + " / relation " + str(life.s["relations"].get(id,0)),20,Gold))
		content.add_child(_label(str(person["position"]),13))
		var district: String = str(life.s["npcs"].get(id,{}).get("district","home"))
		if district != str(life.s["district"]):
			content.add_child(_button("Go to " + district, _travel.bind(district)))
		else:
			var obligation: Dictionary = life._power_due(id)
			var options: Array = ["listen","pledge","ask","question"] if obligation.is_empty() else (["fulfill","renegotiate","withdraw"] if obligation.get("kind","") == "pledge" else ["settle","withdraw"])
			for option in options:
				var reason: String = life.power_availability(id,str(option))
				content.add_child(_button(str(option).capitalize() + (" · " + reason if reason != "" else ""),_power_action.bind(id,str(option)),reason != ""))
	content.add_child(_label("PUBLIC RELATIONSHIPS · AGREEMENTS MAY CHANGE",18,Mint))
	for edge in life.power_rules.get("links",[]):
		var pair: Array = [str(edge["a"]),str(edge["b"])]
		pair.sort()
		var key: String = ":".join(pair)
		content.add_child(_label(str(edge["a"]) + " ↔ " + str(edge["b"]) + " · " + str(life.s["power"]["links"].get(key,0)) + " · " + str(edge["note"]),12,Muted))

func _power_action(id: String, action: String) -> void:
	var response: String = life.power_action(id,action)
	_render()
	notice.text = response

func _show_record() -> void:
	content.add_child(_label("WHAT YOUR LIFE REMEMBERS",24,Mint))
	content.add_child(_label("No morality meter. A record of choices, not a verdict.",14,Muted))
	for entry in life.s.get("log", []):
		content.add_child(_label("WEEK %s — %s" % [str(entry.get("week",0)),entry.get("text", "")],13))

func _travel(id: String) -> void:
	var result: String = life.travel_with_cost(id)
	_render()
	notice.text = result

func _travel_ride(id: String) -> void:
	var result: String = life.travel_with_cost(id, true)
	_render()
	notice.text = result

func _city_choice(encounter_id: String, response_id: String) -> void:
	var result: String = life.city_choice(encounter_id, response_id)
	_render()
	notice.text = result

func _action(id: String) -> void:
	notice.text=life.take_action(id)
	_render()

func _open_event(id: String) -> void:
	if life.open_event(id):
		_render()

func _event_choice(id: String) -> void:
	var outcome := life.event_choice(id)
	_render()
	notice.text=outcome

func _end_week() -> void:
	var result := life.end_week()
	_render()
	notice.text=result

func _new_life_panel() -> void:
	var dialog := ConfirmationDialog.new()
	dialog.title="Begin a different life"
	dialog.ok_button_text="Begin life"
	dialog.min_size=Vector2i(430,280)
	add_child(dialog)
	var group := VBoxContainer.new()
	group.add_theme_constant_override("separation",12)
	dialog.add_child(group)
	group.add_child(_label("Your earlier save will be replaced.",12,Gold))
	input_field=LineEdit.new()
	input_field.placeholder_text="Character name"
	input_field.text="Amani"
	group.add_child(input_field)
	origin_list=OptionButton.new()
	for b in life.world.get("backgrounds", []):
		origin_list.add_item(b["label"])
	group.add_child(origin_list)
	dialog.confirmed.connect(func():
		var origin: Dictionary=life.world["backgrounds"][origin_list.selected]
		life.new_game(input_field.text,origin["id"])
		current_tab="city"
		_render()
	)
	dialog.popup_centered()
