extends Node
class_name PlaytestSession
## Stage 17: explicit OPT-IN local diagnostic summary for actual humans.
## Stores ONLY duration, anonymous broad action counts and sampled FPS.
## Does not identify people, include player names/dialogue/finances, or
## send HTTP requests. User can inspect and delete JSON in user://.
const OPEN_FILE := "user://tpt_stage17_session_open.json"
const REPORT_FILE := "user://tpt_stage17_playtest_report.json"
const MAX_FPS := 1200
const MAX_ACTIVE_SECONDS := 7200.0

var active := false
var elapsed := 0.0
var hub := ""
var graphics_profile := "Balanced"
var fps_samples: Array[float] = []
var actions: Dictionary = {}
var week_changes := 0
var sample_elapsed := 0.0

func _category(action: String) -> String:
	if ["buy_basic","buy_quality","sell","join_coop"].has(action):
		return "market"
	if action.contains("shift") or action.contains("job") or action == "work":
		return "employment"
	if ["listen","request","challenge"].has(action):
		return "conversation"
	if ["petition","canvass"].has(action):
		return "civic"
	if action.contains("learn") or action.contains("study") or action.contains("class"):
		return "learning"
	return "other"

func start(location: String, quality: String) -> void:
	active = true
	elapsed = 0.0
	hub = location
	graphics_profile = quality
	fps_samples.clear()
	actions = {}
	week_changes = 0
	sample_elapsed = 0.0
	_save_open()

func restore() -> void:
	if not FileAccess.file_exists(OPEN_FILE):
		return
	var decoded: Variant = JSON.parse_string(FileAccess.get_file_as_string(OPEN_FILE))
	if not decoded is Dictionary or not bool(decoded.get("opt_in",false)):
		return
	var record: Dictionary = decoded
	active = true
	elapsed = clampf(float(record.get("active_seconds",0.0)),0.0,MAX_ACTIVE_SECONDS)
	hub = str(record.get("start_hub",""))
	graphics_profile = str(record.get("start_quality","Balanced"))
	week_changes = maxi(0,int(record.get("weeks_advanced",0)))
	actions = record.get("action_counts",{}).duplicate(true)
	fps_samples.clear()
	for number in record.get("fps",[]):
		if fps_samples.size() >= MAX_FPS:
			break
		fps_samples.append(maxf(0.0,float(number)))
	sample_elapsed = 0.0

func _save_open() -> void:
	if not active:
		return
	var data := {"schema":1,"opt_in":true,
		"active_seconds":elapsed,"start_hub":hub,
		"start_quality":graphics_profile,"weeks_advanced":week_changes,
		"action_counts":actions.duplicate(true),"fps":fps_samples.duplicate()}
	var file := FileAccess.open(OPEN_FILE,FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(data))
		file.close()

func tick(delta: float, observed_fps: float) -> void:
	if not active:
		return
	elapsed = minf(MAX_ACTIVE_SECONDS,elapsed+maxf(0.0,delta))
	sample_elapsed += maxf(0.0,delta)
	if sample_elapsed >= 1.0:
		sample_elapsed = 0.0
		if fps_samples.size() < MAX_FPS and observed_fps > 0.0:
			fps_samples.append(observed_fps)
		if int(elapsed) % 5 == 0:
			_save_open()

func record_action(action: String, before: Dictionary, after: Dictionary) -> void:
	if not active:
		return
	# Only canonical source-of-truth resource changes count.
	var committed := int(after.get("time",0)) < int(before.get("time",0)) or \
			int(after.get("cash",0)) != int(before.get("cash",0)) or \
			int(after.get("orders",0)) != int(before.get("orders",0)) or \
			int(after.get("units_sold",0)) != int(before.get("units_sold",0)) or \
			int(after.get("network",0)) != int(before.get("network",0))
	if not committed:
		return
	var kind := _category(action)
	actions[kind] = int(actions.get(kind,0)) + 1
	_save_open()

func record_week(before_week: int, after_week: int) -> void:
	if not active or after_week != before_week+1:
		return
	week_changes += 1
	_save_open()

func _distribution() -> Dictionary:
	var sorted := fps_samples.duplicate()
	sorted.sort()
	if sorted.is_empty():
		return {"p10":0.0,"median":0.0,"samples":0}
	var count := sorted.size()
	return {"p10":sorted[clampi(floori((count-1)*0.10),0,count-1)],
		"median":sorted[clampi(floori((count-1)*0.5),0,count-1)],
		"samples":count}

func report() -> Dictionary:
	var stats: Dictionary = _distribution()
	return {"schema":1,"source":"local opt-in Stage17 Godot process",
		"scope":"aggregated technical test only, not an objective gameplay-quality score",
		"active_seconds":elapsed,
		"start_hub":hub,"start_quality":graphics_profile,
		"weeks_advanced":week_changes,
		"action_counts":actions.duplicate(true),
		"fps_p10":stats["p10"],"fps_median":stats["median"],
		"fps_sample_count":stats["samples"],
		"has_human_engagement_review":false,
		"no_player_name_or_story_transcript":true}

func finish() -> Dictionary:
	if not active:
		return {}
	var answer: Dictionary = report()
	active = false
	var file := FileAccess.open(REPORT_FILE,FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(answer,"  "))
		file.close()
	if FileAccess.file_exists(OPEN_FILE):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(OPEN_FILE))
	return answer

func status_text() -> String:
	if not active:
		return "Playtest log: OFF [F7]"
	var count := 0
	for value in actions.values():
		count += int(value)
	return "Playtest recording: %dm / %d actions [F7]" % [
		floori(elapsed/60.0),count]
