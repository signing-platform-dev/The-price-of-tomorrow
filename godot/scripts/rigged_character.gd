extends Node3D
class_name RiggedCharacter
## Stage 11: genuine Quaternius CC0 skinned/animated glTF character.
## Actual source mesh, 41-joint skin and eight source animation tracks are
## loaded from the committed 698,560-byte GLB, not simulated via pivot boxes.
## Source: UMRAM-Bilkent/supine-human-model, assets/human.glb (CC0).
## Detailed license/source hash: docs/3D_STAGE_11_RIGGED_ASSET_LICENSE.md.

const SOURCE := "res://godot/assets/quaternius_humanoid/human.glb"
const HEIGHT := 1.70

var original_scene: Node3D
var animated: AnimationPlayer
var current_state := ""
var current_clip := ""
var switches := 0
var bones := 0
var mesh_count := 0
var anim_names: Dictionary = {}
var ready_to_play := false
var model_scale := 1.0
# Optional new existing-citizen variance, independent of job/sex/ethnicity.
var individual_stature := false
var visual_height := HEIGHT
var axis_correction := 0.0
var costume: CharacterWardrobe
var character_id := "resident"
var wardrobe_role := "resident"
var requested_style := ""
var activity_seconds := 0.0
var activity_name := ""
var activity_count := 0

func configure(id: String, role: String = "resident", style: String = "") -> void:
	character_id = id
	wardrobe_role = role
	requested_style = style
	if costume != null:
		costume.set_style(style if style != "" else costume.selected)


func construct() -> bool:
	if ready_to_play:
		return true
	var pack: Resource = load(SOURCE)
	if not (pack is PackedScene):
		push_warning("CC0 character unavailable. Original procedural adult is still supported.")
		return false
	original_scene = (pack as PackedScene).instantiate() as Node3D
	if original_scene == null:
		return false
	original_scene.name = "QuaterniusSkinnedSource"
	add_child(original_scene)
	var inspector := {"height_min":INF,"height_max":-INF}
	_inspect(original_scene,inspector)
	if animated == null or bones < 35 or mesh_count < 1:
		original_scene.queue_free()
		original_scene = null
		return false
	var stature: float = float(inspector["height_max"])-float(inspector["height_min"])
	if is_nan(stature) or is_inf(stature) or stature <= 0.05:
		original_scene.queue_free()
		original_scene = null
		return false
	visual_height = HEIGHT
	if individual_stature:
		# ±5.6 cm across five stable identities, without changing the
		# actual collision/approach/navigation of an existing citizen.
		visual_height += float(posmod(character_id.hash(),5)-2)*0.028
	model_scale = clampf(visual_height/stature,0.00001,20.0)
	original_scene.scale = Vector3.ONE * model_scale
	original_scene.position.y = -float(inspector["height_min"])*model_scale
	# The CC0 mesh glTF faces +Z. Our original play scene faces -Z.
	# This visual correction never changes physics movement/navigation.
	axis_correction = PI
	original_scene.rotation.y = axis_correction
	var catalog: PackedStringArray = animated.get_animation_list()
	for key in catalog:
		var clip: String = str(key)
		var lower: String = clip.to_lower()
		for state in ["idle","walk","run","jump","working","death"]:
			if lower.contains(state) and not anim_names.has(state):
				anim_names[state] = clip
	if not anim_names.has("idle") or not anim_names.has("walk") or 			not anim_names.has("run"):
		original_scene.queue_free()
		original_scene = null
		return false
	for state in ["idle","walk","run","working"]:
		if not anim_names.has(state):
			continue
		var track: Animation = animated.get_animation(str(anim_names[state]))
		if track != null:
			track.loop_mode = Animation.LOOP_LINEAR
	ready_to_play = true
	costume = CharacterWardrobe.new()
	costume.name = "Wardrobe"
	add_child(costume)
	costume.setup(original_scene,character_id,wardrobe_role,requested_style)
	transition("idle")
	return true

func _inspect(node: Node, bounds: Dictionary) -> void:
	if node is AnimationPlayer and animated == null:
		animated = node as AnimationPlayer
	if node is Skeleton3D:
		bones = maxi(bones,(node as Skeleton3D).get_bone_count())
	if node is MeshInstance3D:
		var skin: MeshInstance3D = node as MeshInstance3D
		if skin.mesh != null:
			mesh_count += 1
			var box: AABB = skin.get_aabb()
			for corner in range(8):
				var pt: Vector3 = skin.to_global(box.get_endpoint(corner))
				var local_pt: Vector3 = to_local(pt)
				bounds["height_min"] = minf(float(bounds["height_min"]),local_pt.y)
				bounds["height_max"] = maxf(float(bounds["height_max"]),local_pt.y)
	for child in node.get_children():
		_inspect(child,bounds)

func transition(state: String) -> void:
	if not ready_to_play or animated == null:
		return
	var resolved: String = state if anim_names.has(state) else "idle"
	var clip: String = str(anim_names[resolved])
	if current_state == resolved and animated.is_playing():
		return
	var blend := 0.18 if current_clip != "" else 0.0
	animated.play(clip,blend,1.0)
	current_state = resolved
	current_clip = clip
	switches += 1

func locomotion(walking: bool, running: bool, reduced: bool = false) -> void:
	if activity_seconds > 0.0:
		return
	if reduced:
		transition("idle")
	else:
		transition("run" if walking and running else ("walk" if walking else "idle"))

func play_activity(activity: String, seconds: float = 1.3) -> bool:
	if not ready_to_play or not anim_names.has(activity):
		return false
	activity_seconds = clampf(seconds,0.08,5.0)
	activity_name = activity
	activity_count += 1
	transition(activity)
	return true

func advance_activity(delta: float) -> void:
	if activity_seconds <= 0.0:
		return
	activity_seconds = maxf(0.0,activity_seconds-maxf(0.0,delta))
	if activity_seconds <= 0.0:
		activity_name = ""
		transition("idle")

func _process(delta: float) -> void:
	advance_activity(delta)

func change_outfit(style: String) -> bool:
	return costume != null and costume.set_style(style)

func next_outfit() -> String:
	return costume.next_style() if costume != null else ""


func animation_info() -> Dictionary:
	return {"source":SOURCE,"license":"CC0-1.0","original_author":"Quaternius",
		"loaded":ready_to_play,"skeleton_bones":bones,
		"mesh_nodes":mesh_count,"clips":anim_names.duplicate(),
		"current":current_state,"active_clip":current_clip,
		"switches":switches,"model_scale":model_scale,
		"visual_height":visual_height,"identity_only_stature":individual_stature,
		"activity":activity_name,"activity_count":activity_count,
		"outfit":costume.info() if costume != null else {}}
