extends RefCounted
class_name FigureMotion
## Stage 6: readable locomotion and idle posing for ORIGINAL geometric
## placeholder characters. No imported rig, animation pack, or motion capture.

static func animate(figure: Node3D, elapsed: float, walking: bool, speed: float = 1.0) -> void:
	if figure == null:
		return
	# The real CC0 skinned humanoid has actual imported keyframed
	# locomotion clips. Do not restart AnimationPlayer on every frame.
	var licensed: RiggedCharacter = figure.get_node_or_null("RiggedHumanoid")
	if licensed != null:
		licensed.locomotion(walking,speed > 1.1)
	# Keep the original real-source Black adult's imported bone animation
	# synchronized with existing NPC route/walk scheduler. No copied NPC.
	var black: SourceBlackAdultRig = figure.get_node_or_null("BlackAdultRig") as SourceBlackAdultRig
	if black != null:
		black.locomotion(walking,speed > 1.1)
	var art_rig: Node = figure.get_node_or_null("ArtRig")
	if art_rig != null and art_rig.has_method("pose"):
		art_rig.call("pose",elapsed,walking,speed)
	var swing: float = sin(elapsed * 10.2 * speed) * (0.50 if walking else 0.0)
	var breathe: float = sin(elapsed * 2.1) * 0.023
	var leg_number := 0
	var arm_number := 0
	for child in figure.get_children():
		if not (child is MeshInstance3D):
			continue
		var item: MeshInstance3D = child
		if str(item.name).begins_with("Leg") or str(item.name).begins_with("Foot"):
			item.rotation.x = swing if leg_number % 2 == 0 else -swing
			leg_number += 1
		elif str(item.name).begins_with("Arm") or str(item.name).begins_with("Sleeve"):
			item.rotation.x = -swing * 0.75 if arm_number % 2 == 0 else swing * 0.75
			arm_number += 1
		elif str(item.name).begins_with("Head"):
			item.rotation.y = sin(elapsed * 1.6) * (0.07 if walking else 0.035)
		elif str(item.name).begins_with("Torso") or str(item.name).begins_with("Body"):
			item.rotation.z = sin(elapsed * 4.0 * speed) * (0.035 if walking else 0.012)
			item.scale.y = 1.0 + breathe

static func has_movable_parts(figure: Node3D) -> bool:
	var found := 0
	for child in figure.get_children():
		if child is MeshInstance3D and (str(child.name).begins_with("Leg") or
				str(child.name).begins_with("Foot") or str(child.name).begins_with("Arm") or
				str(child.name).begins_with("Sleeve")):
			found += 1
	return found >= 4
