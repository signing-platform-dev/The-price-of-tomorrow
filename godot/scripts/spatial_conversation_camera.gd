extends RefCounted
class_name SpatialConversationCamera
## Stage 41: frame an ACTUAL physically approached person in the live 3D
## world, not a portrait image or invented cutscene.
## The economy, dialogue choices and NPC identity remain canonical.

const MAX_CONTACT_DISTANCE := 2.85
const LATERAL_FRAME_OFFSET := 1.65
const VERTICAL_FRAME_OFFSET := 0.82

var subject: Node3D
var subject_id := ""
var opened_count := 0
var last_distance := 0.0
var original_actor_yaw := 0.0
var active := false
var hidden_nameplates: Array[Dictionary] = []

func begin(actor: Dictionary, avatar: CharacterBody3D,
		district: String, space: String) -> bool:
	end()
	if avatar == null or not avatar.is_inside_tree() or \
			str(actor.get("kind","")) != "actor" or \
			str(actor.get("space","outdoor")) != space:
		return false
	var possible: Variant = actor.get("node")
	if not (possible is Node3D) or not is_instance_valid(possible):
		return false
	var person: Node3D = possible
	if not person.is_inside_tree() or not person.visible:
		return false
	var difference: Vector3 = avatar.global_position-person.global_position
	last_distance = Vector2(difference.x,difference.z).length()
	if last_distance > MAX_CONTACT_DISTANCE:
		return false
	# Source is the same actual SceneTree entity clicked/approached, not
	# a name guessed from an NPC description or scripted screen location.
	subject = person
	subject_id = str(actor.get("id",""))
	original_actor_yaw = subject.rotation.y
	subject.rotation.y = atan2(-difference.x,-difference.z)
	# A world-space nameplate may correctly help navigation at a distance,
	# but becomes a gigantic overlaid word across a real close-up face.
	# Temporarily hide ONLY this person's real labels, then restore
	# their original visibility on closing. No other citizen is altered.
	for child in subject.get_children():
		if child is Label3D:
			hidden_nameplates.append({
				"node":child,"was_visible":child.visible})
			child.visible = false
	active = true
	opened_count += 1
	return true

func framed_local_target(avatar: CharacterBody3D, pivot: Node3D) -> Vector3:
	if not active or not is_instance_valid(subject) or \
			avatar == null or pivot == null or pivot.get_parent() == null:
		return avatar.position+Vector3(0,0.45,0) if avatar != null else Vector3.ZERO
	var a: Vector3 = avatar.global_position
	var b: Vector3 = subject.global_position
	var middle: Vector3 = a.lerp(b,0.53)+Vector3(0,VERTICAL_FRAME_OFFSET,0)
	# Dialogue occupies the RIGHT of the screen; shifting its camera
	# target toward screen-right puts both real humans in visible LEFT.
	var lateral: Vector3 = pivot.global_transform.basis.x*LATERAL_FRAME_OFFSET
	return (pivot.get_parent() as Node3D).to_local(middle+lateral)

func end() -> void:
	for entry in hidden_nameplates:
		var label: Variant = entry.get("node")
		if label is Label3D and is_instance_valid(label):
			label.visible = bool(entry.get("was_visible",true))
	hidden_nameplates.clear()
	if active and is_instance_valid(subject):
		subject.rotation.y = original_actor_yaw
	subject = null
	active = false
	subject_id = ""
	last_distance = 0.0

func diagnostics() -> Dictionary:
	return {"active":active,"subject_id":subject_id,
		"opened_count":opened_count,"last_distance":last_distance,
		"has_real_subject":active and is_instance_valid(subject),
		"read_only_life_state":true}
