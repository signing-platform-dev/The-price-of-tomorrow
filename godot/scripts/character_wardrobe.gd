extends Node
class_name CharacterWardrobe
## Stage 12: deterministic costume accents on an actual moving Skeleton3D,
## not a claim of fully tailored multi-material skinned garments.
## Palette presets and body decoration are original and use Godot primitives.
const STYLES := ["Everyday", "Office", "Trade", "Campus"]
const COATS := [
	Color("#527369"), Color("#536878"), Color("#94644c"), Color("#8c7060"),
	Color("#637d5d"), Color("#866878")
]
const ACCENTS := [
	Color("#e6c494"), Color("#d4dce2"), Color("#d5b390"),
	Color("#e6b891"), Color("#9ebd9e"), Color("#dec8c0")
]
const HAIR := Color("#2b2927")
const SKIN := Color("#92634c")

var identity := ""
var selected := "Everyday"
var selected_tint := Color.WHITE
var accent := Color.WHITE
var original_skin: Skeleton3D
var source_skin_meshes: Array[MeshInstance3D] = []
var true_garments: SkinnedOutfitLayers
var attachments: Array[BoneAttachment3D] = []
var built := false
var profile_changes := 0

func setup(source: Node3D, id: String, role: String = "resident",
		player_style: String = "") -> bool:
	if built or source == null:
		return false
	original_skin = _find_skeleton(source)
	if original_skin == null:
		return false
	identity = id
	selected = _role_style(role) if player_style == "" else player_style
	if not STYLES.has(selected):
		selected = "Everyday"
	_collect_skinned_meshes(source)
	if source_skin_meshes.is_empty():
		return false
	_make_attachment("Head", "CrownAccessory")
	_make_attachment("Spine2", "CostumeDetail")
	# Actual second, separately skinned mesh surfaces follow the imported
	# Quaternius source mesh's exact 4/8 bone influences. These are not
	# third-party professional clothing packs.
	true_garments = SkinnedOutfitLayers.new()
	true_garments.name = "SourceFittedGarmentShells"
	add_child(true_garments)
	true_garments.build(source_skin_meshes)
	built = true
	set_style(selected)
	return true

func _role_style(role: String) -> String:
	if role in ["civic","civic_job","accounts_job","supervisor"]:
		return "Office"
	if role in ["trade","work"]:
		return "Trade"
	if role in ["education"]:
		return "Campus"
	return "Everyday"

func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for child in node.get_children():
		var found := _find_skeleton(child)
		if found != null:
			return found
	return null

func _collect_skinned_meshes(node: Node) -> void:
	if node is MeshInstance3D:
		var part := node as MeshInstance3D
		if part.mesh != null:
			source_skin_meshes.append(part)
	for child in node.get_children():
		_collect_skinned_meshes(child)

func _make_attachment(bone: String, title: String) -> void:
	if original_skin.find_bone(bone) < 0:
		return
	var attach := BoneAttachment3D.new()
	attach.name = title
	attach.bone_name = bone
	original_skin.add_child(attach)
	attachments.append(attach)
	var cube := MeshInstance3D.new()
	cube.name = title + "Mesh"
	var shape := BoxMesh.new()
	# These units are in the Quaternius armature's small original bone frame.
	# Scaling is inherited from original_scene's 1.7m height normalization.
	shape.size = Vector3(0.007,0.006,0.003) if bone == "Spine2" else Vector3(0.014,0.003,0.008)
	cube.mesh = shape
	cube.position = Vector3(0,0.003,-0.009) if bone == "Spine2" else Vector3(0,0.008,0)
	attach.add_child(cube)

func _mat(color: Color) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.roughness = 0.88
	result.metallic = 0.0
	return result

func set_style(style: String) -> bool:
	if not built or not STYLES.has(style):
		return false
	selected = style
	var color_index: int = posmod(identity.hash(),COATS.size())
	var style_index: int = STYLES.find(style)
	selected_tint = COATS[(color_index+style_index) % COATS.size()]
	accent = ACCENTS[(color_index+style_index*2) % ACCENTS.size()]
	# Stage 13: original body mesh stays a skin-toned underlayer. The
	# source-weighted real garment shells receive separate jacket/trouser
	# palette materials; both deform with the same Skeleton3D clips.
	var skin_color: Color = CharacterArt.SKIN_TONES[
		posmod(identity.hash(),CharacterArt.SKIN_TONES.size())]
	for mesh in source_skin_meshes:
		mesh.material_override = _mat(skin_color)
	if true_garments != null:
		true_garments.colorize(selected_tint,selected_tint.darkened(0.30))
	for attach in attachments:
		if attach.get_child_count() == 0:
			continue
		var adornment := attach.get_child(0) as MeshInstance3D
		adornment.material_override = _mat(accent if style != "Everyday" else HAIR)
		if attach.name == "CrownAccessory":
			adornment.visible = style in ["Trade","Campus"]
		else:
			adornment.visible = style != "Everyday"
	profile_changes += 1
	return true

func next_style() -> String:
	if not built:
		return ""
	var current: int = STYLES.find(selected)
	set_style(STYLES[(current+1) % STYLES.size()])
	return selected

func info() -> Dictionary:
	return {"id":identity,"style":selected,"accent":accent.to_html(),
		"tint":selected_tint.to_html(),"attached_to_skeleton":attachments.size(),
		"source_skinned_meshes":source_skin_meshes.size(),
		"uses_real_bones":original_skin != null,"profile_changes":profile_changes,
		"fully_tailored_clothes":false,
		"separate_weighted_clothing":true_garments.diagnostics() if true_garments != null else {},
		"license":"original accessory geometry layered over CC0 Quaternius rig"}
