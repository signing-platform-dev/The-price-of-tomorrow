extends RefCounted
class_name CharacterFaceActing
## Deterministic, reversible geometry animation of existing *actual*
## procedural adult faces. No inferred emotions, false spoken words,
## AI face synthesis, new licensed assets, or NPC decision side effects.
const BLINK_SECONDS := 0.16

var art: CharacterArt
var eyes: Array[MeshInstance3D] = []
var brows: Array[MeshInstance3D] = []
var mouth: MeshInstance3D
var originals: Array[Dictionary] = []
var running := false
var elapsed := 0.0
var blink_period := 4.3
var blink_offset := 0.0
var blinks := 0
var expressive_frames := 0

func begin(actor_art: CharacterArt) -> bool:
	end()
	if actor_art == null or not actor_art.visible or \
			not actor_art.rig_ready() or actor_art.head == null:
		return false
	art = actor_art
	for child in art.head.get_children():
		if not (child is MeshInstance3D):
			continue
		var mesh: MeshInstance3D = child
		if str(mesh.name).begins_with("Eye"):
			eyes.append(mesh)
		elif str(mesh.name).begins_with("Brow"):
			brows.append(mesh)
		elif mesh.name == "Mouth":
			mouth = mesh
	if eyes.size() != 2 or brows.size() != 2 or mouth == null:
		end()
		return false
	for component in art.head.get_children():
		if component is MeshInstance3D and \
				(str(component.name).begins_with("Eye") or \
				str(component.name).begins_with("Brow") or \
				str(component.name) == "Mouth"):
			originals.append({"node":component,
				"scale":component.scale,
				"rotation":component.rotation,
				"position":component.position})
	# A stable, per-character blink offset makes neighboring citizens less
	# synchronized, with no global RNG or modification to the life seed.
	var stable: int = posmod(art.identity.hash(),1000)
	blink_period = 3.85+float(stable % 5)*0.26
	blink_offset = float(stable % 11)*0.22
	running = true
	return true

func advance(delta: float, cue: String, intensity: float,
		reduced_motion: bool = false) -> void:
	if not running or art == null or not is_instance_valid(art) or \
			not art.visible:
		end()
		return
	elapsed += clampf(delta,0.0,0.2)
	_restore_parts()
	if reduced_motion:
		return
	var strength: float = clampf(intensity,0.0,1.0)
	var phase: float = fposmod(elapsed+blink_offset,blink_period)
	var blinking: bool = phase < BLINK_SECONDS
	if blinking:
		blinks += 1
	for eye in eyes:
		# Close the two real mesh eyes, not the whole head or animation rig.
		var base: Vector3 = _base_scale(eye)
		eye.scale.y = base.y*(0.10 if blinking else 1.0)
	var brow_delta := 0.0
	var mouth_delta := 0.0
	match cue:
		"considering":
			brow_delta = -0.055*strength
			mouth_delta = 0.70*strength
		"guarded":
			brow_delta = 0.065*strength
			mouth_delta = 0.20*strength
		"acknowledging":
			brow_delta = -0.025*strength
			mouth_delta = 0.38*strength
		_:
			# Neutral attention is NOT a fake happy/angry expression.
			pass
	if strength > 0.0:
		expressive_frames += 1
	for brow in brows:
		var side: float = -1.0 if brow.position.x < 0.0 else 1.0
		brow.rotation.z = _base_rotation(brow).z+brow_delta*side
	if mouth != null:
		var old: Vector3 = _base_scale(mouth)
		mouth.scale = Vector3(old.x*(1.0-0.1*strength),
			old.y*(1.0+mouth_delta),old.z)

func _base_scale(part: MeshInstance3D) -> Vector3:
	for entry in originals:
		if entry["node"] == part:
			return entry["scale"]
	return part.scale

func _base_rotation(part: MeshInstance3D) -> Vector3:
	for entry in originals:
		if entry["node"] == part:
			return entry["rotation"]
	return part.rotation

func _restore_parts() -> void:
	for entry in originals:
		var part: Variant = entry["node"]
		if part is Node3D and is_instance_valid(part):
			part.scale = entry["scale"]
			part.rotation = entry["rotation"]
			part.position = entry["position"]

func end() -> void:
	_restore_parts()
	art = null
	eyes.clear()
	brows.clear()
	mouth = null
	originals.clear()
	running = false
	elapsed = 0.0

func diagnostics() -> Dictionary:
	return {"running":running,"real_eye_meshes":eyes.size(),
		"real_brow_meshes":brows.size(),"has_mouth_mesh":mouth != null,
		"blink_observed_frames":blinks,"expression_frames":expressive_frames,
		"face_meshes_restored_on_exit":not running,
		"alters_life_simulation":false}
