extends Node
class_name DeviceMetrics
## Performance samples are collected only when the PLAYER enables a
## diagnostic recording on their own PC. Never call these CI FPS figures.
const MAX_SAMPLES := 1200
const REPORT_FILE := "user://tpt_stage8_device_metrics.json"

var active := false
var current_hub := ""
var profile := ""
var samples: Array[Dictionary] = []
var started_ms := 0
var last_sample_at := 0.0

func begin(hub_id: String, graphics_profile: String) -> void:
	current_hub = hub_id
	profile = graphics_profile
	samples.clear()
	started_ms = Time.get_ticks_msec()
	last_sample_at = 0.0
	active = true

func record_sample(fps: float, frame_seconds: float, draw_calls: int) -> void:
	if not active or samples.size() >= MAX_SAMPLES:
		return
	if fps < 0.0 or frame_seconds < 0.0:
		return
	samples.append({"fps":fps,"process_ms":frame_seconds*1000.0,
		"draw_calls":maxi(draw_calls,0)})

func sample_once() -> void:
	if not active or samples.size() >= MAX_SAMPLES:
		return
	record_sample(Performance.get_monitor(Performance.TIME_FPS),
		Performance.get_monitor(Performance.TIME_PROCESS),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))

func _sorted_fps() -> Array[float]:
	var fps_samples: Array[float] = []
	for item in samples:
		fps_samples.append(float(item["fps"]))
	fps_samples.sort()
	return fps_samples

func summary() -> Dictionary:
	var fps_values := _sorted_fps()
	var count := fps_values.size()
	var p10 := 0.0
	var median := 0.0
	var average := 0.0
	var mean_draws := 0.0
	if count > 0:
		p10 = fps_values[clampi(floori(float(count-1)*0.10),0,count-1)]
		median = fps_values[clampi(floori(float(count-1)*0.50),0,count-1)]
		for sample in samples:
			average += float(sample["fps"])
			mean_draws += float(sample["draw_calls"])
		average /= float(count)
		mean_draws /= float(count)
	return {"system":"The Price of Tomorrow — device self-measurement",
		"location":current_hub,"quality_profile":profile,"sample_count":count,
		"average_fps":average,"p10_fps":p10,"median_fps":median,
		"mean_draw_calls":mean_draws,
		"duration_seconds":maxf(0.0,float(Time.get_ticks_msec()-started_ms)/1000.0),
		"platform":OS.get_name(),"renderer":str(ProjectSettings.get_setting(
			"rendering/renderer/rendering_method","unknown")),
		"note":"This report measures the executing device, not every supported device."}

func finish_and_save() -> Dictionary:
	if not active:
		return {}
	var result: Dictionary = summary()
	active = false
	result["report_file"] = REPORT_FILE
	var fp := FileAccess.open(REPORT_FILE,FileAccess.WRITE)
	if fp == null:
		result["save_error"] = "Cannot write performance report."
		return result
	fp.store_string(JSON.stringify(result,"  "))
	fp.close()
	return result

func is_report_valid(report: Dictionary) -> bool:
	return int(report.get("sample_count",0)) >= 4 and 			float(report.get("average_fps",0.0)) > 0.0
