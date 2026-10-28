extends RefCounted
class_name ConversationPerformance
## Visual-only, deterministic posture for actual live 3D people.
## A requested gesture illustrates the subject's response to being addressed;
## it does NOT determine assent, emotion, morality or dialogue outcomes.
const GESTURE_SECONDS := 1.35
const CUES := ["listening","considering","guarded","acknowledging","neutral"]

var subject: Node3D
var art: CharacterArt
var rig: RiggedCharacter
var face := CharacterFaceActing.new()
var saved_rotations: Dictionary = {}
var active := false
var elapsed := 0.0
var reaction_remaining := 0.0
var cue := "listening"
var reaction_count := 0
var tick_count := 0

func begin(actor: Dictionary) -> bool:
	end()
	var candidate: Variant = actor.get("node")
	if not (candidate is Node3D) or not is_instance_valid(candidate):
		return false
	subject = candidate
	if not subject.is_inside_tree() or not subject.visible:
		subject = null
		return false
	art = subject.get_node_or_null("ArtRig") as CharacterArt
	rig = subject.get_node_or_null("RiggedHumanoid") as RiggedCharacter
	if (art == null or not art.rig_ready()) and (rig == null or not rig.ready_to_play):
		subject = null
		return false
	# The procedural adult rig is normally hidden for the two already
	# CC0-skinned citizens. Only animate what is genuinely visible.
	if art != null and art.visible:
		face.begin(art)
		for pair in [
			["head",art.head],["left_arm",art.left_arm],
			["right_arm",art.right_arm],["chest",art.chest]]:
			var joint: Node3D = pair[1]
			saved_rotations[pair[0]] = joint.rotation
	if rig != null and rig.visible:
		saved_rotations["rig"] = rig.rotation
	active = true
	elapsed = 0.0
	reaction_remaining = 0.0
	cue = "listening"
	return true

func react(action: String, action_executed: bool) -> void:
	if not active or not action_executed:
		return
	# A question, challenge or request is a BODY-LANGUAGE category,
	# not a claim that the citizen accepted it or changed a moral score.
	match action:
		"listen":
			cue = "acknowledging"
		"request":
			cue = "considering"
		"challenge":
			cue = "guarded"
		_:
			cue = "neutral"
	reaction_remaining = GESTURE_SECONDS
	reaction_count += 1

func advance(delta: float, reduced_motion: bool = false) -> void:
	if not active:
		return
	if not is_instance_valid(subject) or not subject.is_inside_tree() or \
			not subject.visible:
		end()
		return
	tick_count += 1
	elapsed += clampf(delta,0.0,0.2)
	reaction_remaining = maxf(0.0,reaction_remaining-maxf(0.0,delta))
	if reaction_remaining <= 0.0:
		cue = "listening"
	if reduced_motion:
		face.advance(delta,cue,0.0,true)
		_reset_visual_pose()
		return
	var response: float = clampf(reaction_remaining/0.24,0.0,1.0)
	response = minf(response,clampf(
		(GESTURE_SECONDS-reaction_remaining)/0.18,0.0,1.0))
	face.advance(delta,cue,response)
	var sway: float = sin(elapsed*1.9)
	var nod: float = 0.018*sin(elapsed*2.4)
	var left: float = 0.0
	var right: float = 0.0
	var tilt: float = 0.0
	var head_pitch: float = nod
	if cue == "acknowledging":
		head_pitch -= 0.15*response*(0.65+0.35*sin(elapsed*9.0))
		right = -0.28*response
	elif cue == "considering":
		head_pitch += 0.08*response
		left = -0.20*response
		right = -0.14*response
		tilt = -0.045*response
	elif cue == "guarded":
		head_pitch += 0.06*response
		left = 0.25*response
		right = 0.19*response
		tilt = 0.035*response
	if art != null and art.visible and not saved_rotations.is_empty():
		art.head.rotation = saved_rotations["head"] + \
			Vector3(head_pitch,0.042*sway,0)
		art.left_arm.rotation = saved_rotations["left_arm"] + \
			Vector3(left,0,-0.035)
		art.right_arm.rotation = saved_rotations["right_arm"] + \
			Vector3(right,0,0.035)
		art.chest.rotation = saved_rotations["chest"] + \
			Vector3(0,0,tilt+0.012*sway)
	if rig != null and rig.visible and saved_rotations.has("rig"):
		# Genuine pre-existing CC0 rig keeps its imported idle animation.
		# Only the outer visual root leans very slightly; no fabricated
		# skeleton keyframes or voice/lip synchronization are claimed.
		rig.rotation = saved_rotations["rig"] + Vector3(
			0,0,tilt+0.014*sway)

func _reset_visual_pose() -> void:
	if art != null and is_instance_valid(art) and saved_rotations.has("head"):
		art.head.rotation = saved_rotations["head"]
		art.left_arm.rotation = saved_rotations["left_arm"]
		art.right_arm.rotation = saved_rotations["right_arm"]
		art.chest.rotation = saved_rotations["chest"]
	if rig != null and is_instance_valid(rig) and saved_rotations.has("rig"):
		rig.rotation = saved_rotations["rig"]

func end() -> void:
	face.end()
	_reset_visual_pose()
	subject = null
	art = null
	rig = null
	saved_rotations.clear()
	active = false
	cue = "listening"
	reaction_remaining = 0.0
	elapsed = 0.0

func diagnostics() -> Dictionary:
	return {"active":active,"cue":cue,"reaction_count":reaction_count,
		"tick_count":tick_count,
		"physical_subject":active and is_instance_valid(subject),
		"has_visible_procedural_art":art != null and art.visible,
		"has_visible_cc0_rig":rig != null and rig.visible,
		"face":face.diagnostics(),
		"purely_visual":true}
