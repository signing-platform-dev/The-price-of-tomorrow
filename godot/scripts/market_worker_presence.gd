extends Node3D
class_name MarketWorkerPresence
## Stage 32: one actual employee at the leased stall, not a permanent
## decorative crowd clone or autonomous revenue generator.
## Stage 33 will reflect workers' lawful boundaries in physical visibility.
var actor_art: CharacterArt
var caption: Label3D
var last_state: Dictionary = {}
var refreshes := 0

func construct() -> void:
	name = "HiredMarketAssistantPresence"
	position = Vector3(-8.80,0.16,-6.30)
	actor_art = CharacterArt.new()
	actor_art.name = "EmployedPersonBody"
	add_child(actor_art)
	actor_art.build("esi",false,"person")
	caption = Label3D.new()
	caption.name = "RealWorkerNameAndRole"
	caption.position = Vector3(0,2.18,0)
	caption.font_size = 35
	caption.pixel_size = 0.0058
	caption.outline_size = 6
	caption.modulate = Color("#ffedc8")
	caption.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	caption.no_depth_test = false
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(caption)
	visible = false

func sync_state(life: LifeState) -> void:
	if life == null or caption == null:
		return
	var labor: Dictionary = StallWorkforce.snapshot(life)
	var stall: Dictionary = StallEconomy.record(life)
	var eligible: bool = bool(labor.get("active",false)) and bool(stall.get("active",false))
	var duty: String = str(labor.get("work_mode","counter"))
	var working_now: bool = eligible and duty != "rest" and StallWorkforce.can_work(life)
	visible = eligible
	var id: String = str(labor.get("id",""))
	var name_text: String = str(labor.get("name",""))
	if eligible:
		if int(labor.get("arrears",0)) > 0:
			caption.text = name_text+"\nWITHHOLDING WORK · UNPAID NC %d" % int(labor["arrears"])
		elif bool(labor.get("rest_requested",false)) and duty != "rest":
			caption.text = name_text+"\nREST REQUESTED · NO SHOP BONUS"
		elif duty == "rest":
			caption.text = name_text+"\nPAID REST · NOT WORKING COUNTER"
		else:
			caption.text = name_text+"\nON DUTY · "+duty.to_upper()
		if actor_art != null and id != str(last_state.get("id","")):
			# Replace, don't append a second articulated model when a
			# different person signs a later contract.
			remove_child(actor_art)
			actor_art.queue_free()
			actor_art = CharacterArt.new()
			actor_art.name = "EmployedPersonBody"
			add_child(actor_art)
			actor_art.build(id,false,"person")
	else:
		caption.text = ""
	# Keep the player's awareness of the signed labour contract visible
	# on the nameboard, but hide the person on real paid rest/strike.
	if actor_art != null:
		actor_art.visible = working_now
	last_state = {"active":eligible,"working_on_floor":working_now,
		"id":id,"name":name_text,"work_mode":duty,
		"strain":int(labor.get("strain",0)),
		"arrears":int(labor.get("arrears",0)),
		"service_bonus":int(labor.get("service_bonus",0)),
		"no_passive_sales":true}
	refreshes += 1

func diagnostics() -> Dictionary:
	var report: Dictionary = last_state.duplicate(true)
	report["installed"] = actor_art != null and caption != null
	report["visible"] = visible
	report["label"] = caption.text if caption != null else ""
	report["collision_shapes"] = 0
	report["refreshes"] = refreshes
	return report
