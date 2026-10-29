extends Node3D
class_name CharacterArt
## Stage 8: original stylized adult character art with a true articulated
## hierarchy (shoulders/hips/head). All mesh geometry is generated in Godot.
## This is NOT imported motion capture, a skinned character, or AAA art.

const SKIN_TONES := [
	Color("#573d31"), Color("#754b38"), Color("#93674c"),
	Color("#ad7f5b"), Color("#c39573"), Color("#dbad83")
]
const HAIR_TONES := [
	Color("#201d20"), Color("#342a26"), Color("#4a3830"), Color("#292b2c")
]
const CLOTHING := [
	Color("#315e66"), Color("#6f553f"), Color("#476e59"),
	Color("#7c5b68"), Color("#6c747a"), Color("#a77a51")
]
const TROUSERS := Color("#283f48")
const SHOES := Color("#2b2f32")

var identity := ""
var is_player := false
var style := "resident"
var chest: Node3D
var head: Node3D
var left_arm: Node3D
var right_arm: Node3D
var left_leg: Node3D
var right_leg: Node3D
var parts := 0
var skin: Color
var coat: Color
var hair: Color
var started := false
var facial_detail_count := 0
var tailoring_detail_count := 0
var sculpt_entries: Array[Dictionary] = []
var sculpt_enabled := false
var sculpt_profile := 0

func build(id: String, player: bool = false, role: String = "resident") -> void:
	if started:
		return
	started = true
	name = "ArtRig"
	identity = id
	is_player = player
	style = role
	# Reproducible design choices, not a claim about any fictional character's
	# ethnic identity. Production model sheets will eventually take precedence.
	var tone_index: int = posmod(id.hash(), SKIN_TONES.size())
	var coat_index: int = posmod(floori(float(id.hash()) / 7.0), CLOTHING.size())
	var hair_index: int = posmod(floori(float(id.hash()) / 17.0), HAIR_TONES.size())
	skin = SKIN_TONES[tone_index]
	coat = CLOTHING[coat_index] if not player else Color("#426b64")
	hair = HAIR_TONES[hair_index]
	_make_person()

func _material(tint: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.roughness = 0.84
	return m

func _mesh(parent: Node3D, title: String, shape: Mesh, pos: Vector3,
		tint: Color, scale_value: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var visual := MeshInstance3D.new()
	visual.name = title
	visual.mesh = shape
	visual.position = pos
	visual.scale = scale_value
	visual.material_override = _material(tint)
	parent.add_child(visual)
	parts += 1
	return visual

func _sphere(radius: float) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = radius
	m.height = radius * 2.0
	m.radial_segments = 12
	m.rings = 6
	return m

func _cylinder(a: float, b: float, length: float) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = a
	mesh.bottom_radius = b
	mesh.height = length
	mesh.radial_segments = 10
	mesh.rings = 1
	return mesh

func _box(size: Vector3) -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = size
	return mesh

func _pivot(title: String, location: Vector3) -> Node3D:
	var node := Node3D.new()
	node.name = title
	node.position = location
	add_child(node)
	return node

func _make_person() -> void:
	chest = _pivot("ChestPivot",Vector3(0,0.95,0))
	_mesh(chest,"Coat",_cylinder(0.265,0.235,0.67),Vector3.ZERO,coat)
	_mesh(chest,"UnderShirt",_box(Vector3(0.19,0.20,0.034)),
		Vector3(0,0.195,-0.254),Color("#ebdac6"))
	_mesh(chest,"JacketHem",_cylinder(0.245,0.255,0.06),
		Vector3(0,-0.32,0),coat.darkened(0.17))
	_mesh(chest,"Neck",_cylinder(0.11,0.115,0.14),
		Vector3(0,0.40,0),skin)
	# Stylized two-part belt and formal collar communicate adult clothing.
	_mesh(chest,"Belt",_box(Vector3(0.44,0.055,0.13)),
		Vector3(0,-0.275,-0.245),Color("#352f2d"))
	_mesh(chest,"CollarLeft",_box(Vector3(0.125,0.11,0.06)),
		Vector3(-0.125,0.265,-0.227),Color("#ddd3bb"))
	_mesh(chest,"CollarRight",_box(Vector3(0.125,0.11,0.06)),
		Vector3(0.125,0.265,-0.227),Color("#ddd3bb"))
	head = _pivot("HeadPivot",Vector3(0,1.53,0))
	_mesh(head,"Face",_sphere(0.235),Vector3(0,0.045,0),skin,
		Vector3(0.94,1.05,0.90))
	_mesh(head,"Nose",_sphere(0.068),Vector3(0,-0.005,-0.203),
		skin.lightened(0.035),Vector3(0.65,0.77,0.79))
	for eye_x in [-0.083,0.083]:
		var side: String = "Left" if eye_x < 0.0 else "Right"
		# Explicitly unique stable node identifiers. Godot otherwise
		# renames duplicate "Eye"/"Brow" nodes into generated names.
		_mesh(head,"Eye"+side,_sphere(0.023),
			Vector3(eye_x,0.075,-0.208),
			Color("#1f2526"),Vector3(0.80,0.69,0.64))
		_mesh(head,"Brow"+side,_box(Vector3(0.078,0.018,0.030)),
			Vector3(eye_x,0.13,-0.201),hair)
		_mesh(head,"UpperEyelid"+side,_box(Vector3(0.088,0.011,0.012)),
			Vector3(eye_x,0.100,-0.213),skin.darkened(0.13))
	for ear_x in [-0.232,0.232]:
		var ear_side: String = "Left" if ear_x < 0.0 else "Right"
		_mesh(head,"Ear"+ear_side,_sphere(0.060),
			Vector3(ear_x,0.035,-0.015),
			skin,Vector3(0.66,0.99,0.70))
	_mesh(head,"LowerLip",_box(Vector3(0.114,0.014,0.018)),
		Vector3(0,-0.112,-0.211),skin.darkened(0.15))
	_mesh(head,"Mouth",_box(Vector3(0.105,0.012,0.016)),
		Vector3(0,-0.095,-0.212),Color("#593e3e"))
	_mesh(head,"HairCrown",_sphere(0.240),Vector3(0,0.194,0.015),
		hair,Vector3(0.98,0.45,0.91))
	# No stereotype or fixed character class: silhouette is independent
	# of job. NPC color/coat variations come from stable fictional identity.
	if posmod(identity.hash(), 3) == 0:
		_mesh(head,"ShortHairSide",_box(Vector3(0.43,0.080,0.19)),
			Vector3(0,0.17,0.02),hair)
	else:
		_mesh(head,"CloseHairTexture",_sphere(0.188),
			Vector3(0,0.18,0.052),hair,Vector3(1.08,0.37,1.05))
	left_arm = _pivot("ArmLeftPivot",Vector3(-0.32,1.21,0))
	right_arm = _pivot("ArmRightPivot",Vector3(0.32,1.21,0))
	for arm in [left_arm,right_arm]:
		_mesh(arm,"Sleeve",_cylinder(0.102,0.093,0.42),
			Vector3(0,-0.21,0),coat)
		_mesh(arm,"Cuff",_cylinder(0.087,0.085,0.07),
			Vector3(0,-0.445,0),coat.darkened(0.18))
		_mesh(arm,"Hand",_sphere(0.084),
			Vector3(0,-0.52,0),skin,Vector3(0.86,1.14,0.83))
	left_leg = _pivot("LegLeftPivot",Vector3(-0.14,0.67,0))
	right_leg = _pivot("LegRightPivot",Vector3(0.14,0.67,0))
	for leg in [left_leg,right_leg]:
		_mesh(leg,"Trouser",_cylinder(0.120,0.107,0.53),
			Vector3(0,-0.25,0),TROUSERS)
		_mesh(leg,"Cuff",_cylinder(0.112,0.113,0.07),
			Vector3(0,-0.535,0),TROUSERS.lightened(0.08))
		_mesh(leg,"Shoe",_box(Vector3(0.235,0.105,0.36)),
			Vector3(0,-0.615,-0.075),SHOES)
	if style in ["supervisor","civic_job","accounts_job","civic"]:
		_mesh(chest,"OfficeBadge",_box(Vector3(0.105,0.12,0.035)),
			Vector3(0.177,0.125,-0.255),Color("#dec99a"))
	elif style in ["trade","work"]:
		_mesh(chest,"UtilityPocket",_box(Vector3(0.15,0.13,0.047)),
			Vector3(-0.15,-0.11,-0.248),Color("#bba583"))
	elif style == "education":
		_mesh(chest,"LearningSatchel",_box(Vector3(0.19,0.28,0.20)),
			Vector3(0.25,-0.19,0.19),Color("#876646"))
	_refine_human_silhouette()
	_apply_anatomical_sculpt()


func _apply_anatomical_sculpt() -> void:
	# Replace only the six very primitive parent meshes. Preserve the
	# original animated pivots, eyebrow/eyelid/mouth nodes, clothing details,
	# body proportions, and references used in all prior native tests.
	sculpt_profile = posmod(identity.hash(),3)
	for config in [
		[head,"Face","skull"],
		[chest,"Coat","torso"],
		[left_arm,"Sleeve","sleeve"],
		[right_arm,"Sleeve","sleeve"],
		[left_leg,"Trouser","trouser"],
		[right_leg,"Trouser","trouser"]]:
		var parent: Node3D = config[0]
		var child: MeshInstance3D = parent.get_node_or_null(str(config[1])) as MeshInstance3D
		var anatomical: ArrayMesh = CharacterBodySculpt.mesh_for(str(config[2]),sculpt_profile)
		if child == null or anatomical == null:
			push_error("Stage43C missing real adult geometry: "+str(config[2]))
			continue
		sculpt_entries.append({"node":child,"original":child.mesh,
			"smooth":anatomical,"part":str(config[2])})
	set_sculpt_enabled(true)


func set_sculpt_enabled(enabled: bool) -> void:
	if sculpt_entries.size() != 6:
		return
	sculpt_enabled = enabled
	for entry in sculpt_entries:
		var item: MeshInstance3D = entry["node"]
		if is_instance_valid(item):
			item.mesh = entry["smooth"] if enabled else entry["original"]


func stage43c_sculpt_info() -> Dictionary:
	return {"source_id":identity,"anatomical_shapes":sculpt_entries.size(),
		"active":sculpt_enabled,"variation":sculpt_profile,
		"old_animation_pivots_preserved":rig_ready(),
		"original_mesh_reversible":true,"changes_life":false,
		"mesh_cache":CharacterBodySculpt.info()}


func _refine_human_silhouette() -> void:
	# Small restrained details, not separate floating faces or an
	# imported/hypothetical photorealistic person. All parts are children
	# of the EXISTING pose/face hierarchy and move with genuine speech
	# and walking. Never touch the Stage41 eye/brow/lip nodes.
	var complexion_shadow: Color = skin.darkened(0.105)
	var warm_highlight: Color = skin.lightened(0.055)
	var textile_shadow: Color = coat.darkened(0.13)
	for side in [-1.0,1.0]:
		var axis: String = "Left" if side < 0.0 else "Right"
		_mesh(head,"TempleContour"+axis,_sphere(0.061),
			Vector3(side*0.182,0.055,-0.098),complexion_shadow,
			Vector3(0.42,1.35,0.50))
		_mesh(head,"Cheekbone"+axis,_sphere(0.066),
			Vector3(side*0.134,-0.040,-0.161),warm_highlight,
			Vector3(1.0,0.35,0.35))
		_mesh(head,"HairTemple"+axis,_sphere(0.078),
			Vector3(side*0.180,0.143,-0.052),hair,
			Vector3(0.72,0.70,0.62))
		facial_detail_count += 3
	# A narrow nasal bridge, and lower jaw transition: no larger toy
	# spherical eyeballs, cartoon lashes, bright cosmetic makeup or beard.
	_mesh(head,"NoseBridge",_box(Vector3(0.059,0.105,0.036)),
		Vector3(0,0.032,-0.215),warm_highlight.darkened(0.055))
	_mesh(head,"ChinTransition",_sphere(0.094),
		Vector3(0,-0.159,-0.116),complexion_shadow,
		Vector3(1.08,0.38,0.35))
	facial_detail_count += 2
	# Light seams and tailored silhouette break the cylindrical torso.
	# All remain below the neck and within the existing body envelope.
	for side in [-1.0,1.0]:
		var axis: String = "Left" if side < 0.0 else "Right"
		_mesh(chest,"JacketLapels"+axis,_box(Vector3(0.088,0.32,0.035)),
			Vector3(side*0.108,0.112,-0.263),textile_shadow)
		_mesh(chest,"SideSeam"+axis,_box(Vector3(0.025,0.43,0.025)),
			Vector3(side*0.254,-0.055,0.005),coat.darkened(0.22))
		_mesh(chest,"ShoulderFold"+axis,_box(Vector3(0.110,0.042,0.17)),
			Vector3(side*0.253,0.273,0.01),coat.lightened(0.05))
		tailoring_detail_count += 3
	_mesh(chest,"JacketFastener",_sphere(0.022),
		Vector3(0,0.015,-0.265),Color("#a9a296"),
		Vector3(0.65,0.65,0.36))
	tailoring_detail_count += 1
	for leg in [left_leg,right_leg]:
		_mesh(leg,"FootSole",_box(Vector3(0.235,0.028,0.365)),
			Vector3(0,-0.677,-0.077),Color("#262a2a"))
		tailoring_detail_count += 1


func stage43_human_detail_diagnostics() -> Dictionary:
	return {"identity":identity,"real_existing_head":head != null,
		"facial_details":facial_detail_count,
		"tailored_details":tailoring_detail_count,
		"all_anchored_to_animation":true,"affects_npc_agency":false,
		"changes_game_state":false,"professional_scan":false}


func pose(elapsed: float, walking: bool, speed: float = 1.0) -> void:
	if not started:
		return
	var phase: float = elapsed * 9.5 * speed
	var amount: float = 0.49 if walking else 0.0
	left_leg.rotation.x = sin(phase) * amount
	right_leg.rotation.x = -sin(phase) * amount
	left_arm.rotation.x = -sin(phase) * amount * 0.75
	right_arm.rotation.x = sin(phase) * amount * 0.75
	# Bounded shoulder swing, subtle head orientation and torso breathing.
	left_arm.rotation.z = -0.06
	right_arm.rotation.z = 0.06
	chest.position.y = 0.95 + sin(elapsed*2.0)*0.009 + 			(absf(sin(phase)) * 0.025 if walking else 0.0)
	head.rotation.y = sin(elapsed*1.7)*0.043
	head.rotation.x = sin(elapsed*1.23)*0.018

func rig_ready() -> bool:
	return started and parts >= 27 and is_instance_valid(left_arm) and 			is_instance_valid(right_arm) and is_instance_valid(head)
