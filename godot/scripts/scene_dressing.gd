extends Node3D
class_name SceneDressing
## Stage 6 visual direction in original geometry: human-scale street
## dressing with repeatable warm mineral / deep-teal / brass palette.
## It remains a design study, NOT photorealistic or licensed commercial art.

const PALETTE := {
	"masonry":Color("#c8a17b"),
	"clay":Color("#ac6f54"),
	"shade":Color("#315d5c"),
	"gold":Color("#ecc98c"),
	"stone":Color("#ddd2b6"),
	"foliage":Color("#52735b"),
	"iron":Color("#4c5b57"),
	"fabric":Color("#a8c1aa")
}

var details := 0
var hub := "market"
var material_cache: Dictionary = {}
var box_cache: Dictionary = {}
var roofline: DistrictRoofline
var facade_detail: DistrictFacadeDetail

func dress(district: String) -> void:
	hub = district
	_build_pedestrian_edge()
	_build_entry_landmarks()
	# Separate cosmetic children obey the existing Low/Balanced/High
	# graphics-quality visibility switch for the whole SceneDressing.
	roofline = DistrictRoofline.new()
	roofline.name = "DistrictSpecificRoofSilhouettes"
	add_child(roofline)
	roofline.build(district)
	# Stage43's optional facade layer is parented to the existing quality-
	# controlled SceneDressing: Low profile hides all its nonblocking art.
	facade_detail = DistrictFacadeDetail.new()
	facade_detail.name = "HumanScaleFacadeWeathering"
	add_child(facade_detail)
	facade_detail.build(district)
	if district == "market":
		_market_character()
	elif district == "civic":
		_civic_character()
	elif district == "home":
		_home_character()
	elif district == "harbor":
		_harbor_character()
	elif district == "press":
		_press_character()
	else:
		_academic_character()

func _mat(color: Color, metal: bool = false) -> StandardMaterial3D:
	var id := color.to_html() + ("_metal" if metal else "_chalk")
	if material_cache.has(id):
		return material_cache[id]
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.40 if metal else 0.86
	m.metallic = 0.55 if metal else 0.02
	material_cache[id] = m
	return m

func _cube(title: String, pos: Vector3, dim: Vector3, col: Color, metallic: bool = false) -> void:
	var id := str(dim)
	var cube: BoxMesh
	if box_cache.has(id):
		cube = box_cache[id]
	else:
		cube = BoxMesh.new()
		cube.size = dim
		box_cache[id] = cube
	var mesh := MeshInstance3D.new()
	mesh.name = title
	if title == "Street Marker Post":
		# Godot may auto-rename repeated mesh nodes. Use a precise semantic
		# marker instead of an unreliable text-name match at camera time.
		mesh.set_meta("safe_conversation_decor",true)
	mesh.mesh = cube
	mesh.position = pos
	mesh.material_override = _mat(col, metallic)
	add_child(mesh)
	details += 1

func _rounded(title: String, pos: Vector3, radius: float, col: Color) -> void:
	var mesh := MeshInstance3D.new()
	mesh.name = title
	if title == "Street Marker Globe":
		mesh.set_meta("safe_conversation_decor",true)
	var ball := SphereMesh.new()
	ball.radius = radius
	ball.height = radius * 2.0
	mesh.mesh = ball
	mesh.position = pos
	mesh.material_override = _mat(col)
	add_child(mesh)
	details += 1

func _sign(text_value: String, pos: Vector3, color: Color, size: int = 32) -> void:
	var label := Label3D.new()
	label.name = "DirectionalSign"
	label.text = text_value
	label.position = pos
	label.modulate = color
	label.font_size = size
	label.pixel_size = 0.005
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	add_child(label)
	details += 1

func _build_pedestrian_edge() -> void:
	# Painted kerbs, corner planting and low-cost railing are physically
	# nonblocking, keeping the Stage 4 authored navmesh unchanged.
	for side in [-1.0,1.0]:
		for index in range(8):
			var z := -19.0 + float(index) * 5.45
			_cube("Warm kerbstone",Vector3(side*5.05,0.12,z),
				Vector3(0.13,0.22,3.0),PALETTE["stone"])
			if index % 2 == 0:
				_cube("Street Marker Base",Vector3(side*5.6,0.04,z),
					Vector3(0.72,0.08,0.72),PALETTE["gold"])
				_cube("Street Marker Post",Vector3(side*5.6,1.0,z),
					Vector3(0.10,2.0,0.10),PALETTE["iron"],true)
				_rounded("Street Marker Globe",Vector3(side*5.6,2.04,z),
					0.21,PALETTE["gold"])
	for x in [-18.0,18.0]:
		for z in [-4.5,4.5]:
			_cube("Street-edge planter",Vector3(x,0.26,z),
				Vector3(0.78,0.52,0.78),PALETTE["clay"])
			_rounded("Street-edge shrub",Vector3(x,0.82,z),0.48,PALETTE["foliage"])

func _build_entry_landmarks() -> void:
	for side in [-1.0,1.0]:
		var x: float = float(side) * 14.0
		for z in [-14.0,14.0]:
			# Exterior decorative parapet above existing Stage 2/5 roof height.
			_cube("Parapet",Vector3(x,5.08,z),Vector3(10.2,0.32,9.35),PALETTE["shade"])
			for dx in [-4.8,-2.4,0.0,2.4,4.8]:
				_cube("Roof finial",Vector3(x+dx,5.42,z-4.35),
					Vector3(0.14,0.48,0.16),PALETTE["gold"])
			# Ornament and graphic wall bands; no third-party wall textures.
			for dx in [-3.6,3.6]:
				_cube("Facade relief",Vector3(x+dx,3.15,z-4.69),
					Vector3(0.40,0.86,0.10),PALETTE["stone"])
				_cube("Facade relief cap",Vector3(x+dx,3.67,z-4.70),
					Vector3(0.58,0.12,0.11),PALETTE["gold"])

func _market_character() -> void:
	_sign("OLD MARKET  |  COOPERATIVES  •  WORK",Vector3(0,2.9,-6.3),PALETTE["gold"],42)
	# Repeated sculptural fabric strips express trade canopies without images.
	for x in [-8.2,8.2]:
		for z in [-8.3,8.3]:
			for i in range(6):
				var px: float = float(x) - 1.28 + float(i)*0.51
				_cube("Woven canopy stripe",Vector3(px,2.37,z),
					Vector3(0.24,0.035,2.04),
					PALETTE["shade"] if i%2==0 else PALETTE["gold"])
			for a in [-1.0,1.0]:
				_cube("Goods shelf rail",Vector3(x+a*0.86,0.86,z-0.74),
					Vector3(0.09,0.92,0.10),PALETTE["iron"])
	# Decorative product stacks (not inventory objects): intentionally
	# located on existing stalls and nonblocking for the player path.
	for x in [-8.2,8.2]:
		for z in [-8.3,8.3]:
			for n in range(3):
				_cube("Bundled woven goods",Vector3(x-0.65+float(n)*0.62,1.13,z),
					Vector3(0.40,0.22,0.45),
					PALETTE["clay"] if n==1 else PALETTE["stone"])
	_sign("PUBLIC TRANSPORT  ↔  SHARED ROUTES",Vector3(0,2.0,13.0),
		PALETTE["stone"],28)

func _civic_character() -> void:
	_sign("CIVIC SQUARE  |  VOICE • PROCESS • POWER",
		Vector3(0,3.1,-6.3),PALETTE["gold"],38)
	# A repeatable patterned civic plaza floor reminiscent of stone inlay.
	for x in [-3.5,3.5]:
		for k in range(8):
			_cube("Public square inlay",
				Vector3(x,0.076,-8.0+float(k)*2.15),
				Vector3(0.22,0.03,1.5),PALETTE["gold"])
	_cube("Assembly mast",Vector3(0,3.75,-8.8),
		Vector3(0.14,7.5,0.14),PALETTE["iron"],true)
	_cube("Assembly mast finial",Vector3(0,7.54,-8.8),
		Vector3(0.36,0.20,0.36),PALETTE["gold"])
	_sign("LOCAL VOICES  •  PUBLIC RECORDS",Vector3(0,1.7,15.1),
		PALETTE["stone"],29)

func _academic_character() -> void:
	_sign("LEARNING CENTRE  |  KNOWLEDGE HAS A COST",
		Vector3(0,3.0,-6.3),PALETTE["gold"],35)
	# Shaded study court, textbook blocks and warm signal ribbons.
	for side in [-1.0,1.0]:
		var x: float = float(side) * 6.05
		_cube("Study shade pergola",Vector3(x,2.52,16.1),
			Vector3(2.7,0.12,4.0),PALETTE["shade"])
		for z in [14.65,17.6]:
			_cube("Study shade post",Vector3(x+side*1.13,1.24,z),
				Vector3(0.12,2.48,0.12),PALETTE["iron"])
	for j in range(5):
		_cube("Library book stack",Vector3(-7.15+float(j)*0.54,1.0,-6.9),
			Vector3(0.40,0.11,0.65),
			PALETTE["clay"] if j%2==0 else PALETTE["gold"])
	_sign("EVENING CLASSES  •  PAID TUITION",Vector3(0,1.8,12.7),
		PALETTE["stone"],29)


func _home_character() -> void:
	# Warm, lived-in residential infrastructure; ornamental meshes have
	# no collision or fake contract/payment triggers. No imported artwork.
	_sign("YOUR NEIGHBORHOOD  |  ROOTS • RENT • CARE",
		Vector3(0,2.85,-6.3),PALETTE["gold"],35)
	for side in [-1.0,1.0]:
		var x: float = side*6.65
		for z in [-12.0,-5.5,5.5,12.0]:
			_cube("Home fence post",Vector3(x,0.60,z),
				Vector3(0.10,1.2,0.10),PALETTE["iron"])
			_cube("Dried garden vessel",Vector3(x+side*0.36,0.35,z+0.45),
				Vector3(0.55,0.70,0.52),PALETTE["clay"])
		for z in [-8.0,-4.0,4.0,8.0]:
			_cube("Courtyard low fence",Vector3(x,0.85,z),
				Vector3(0.12,0.05,3.2),PALETTE["shade"])
	for i in range(4):
		_cube("Public textile drying strip",
			Vector3(-1.5+float(i),1.6,15.1),
			Vector3(0.57,0.65,0.03),
			PALETTE["stone"] if i%2==0 else PALETTE["fabric"])
	_sign("HOUSEHOLD ACCOUNTS  •  RESPONSIBILITIES",
		Vector3(-14.0,2.55,-9.1),PALETTE["stone"],29)
	_sign("NEIGHBORHOOD HOUSING RECORDS",
		Vector3(14.0,2.55,-9.1),PALETTE["stone"],29)


func _harbor_character() -> void:
	# Crane silhouettes belong to the physical kit. These are original
	# non-colliding environmental details, not a copyrighted port model.
	_sign("HARBOR WORKS  |  LABOR • LAND • EVIDENCE",
		Vector3(0,2.85,-6.3),PALETTE["gold"],34)
	for i in range(5):
		var x: float = -18.3+float(i)*1.7
		_cube("Documented survey stripe",Vector3(x,0.081,-7.6),
			Vector3(0.48,0.025,1.65),
			PALETTE["stone"] if i%2==0 else PALETTE["gold"])
	for side in [-1.0,1.0]:
		_cube("Harbor weather vane",Vector3(side*14.0,8.0,-14.0),
			Vector3(0.12,4.0,0.12),PALETTE["iron"],true)
		_cube("Harbor wind pennant",Vector3(side*14.0+1.0,9.6,-14.0),
			Vector3(2.0,0.12,0.08),PALETTE["clay"])
	_sign("COMPENSATION IS NOT AUTOMATIC",
		Vector3(-14.0,2.60,-9.1),PALETTE["stone"],29)


func _press_character() -> void:
	_sign("INDEPENDENT PRESS  |  EVIDENCE • CORRECTION",
		Vector3(0,2.85,-6.3),PALETTE["gold"],31)
	for side in [-1.0,1.0]:
		for i in range(4):
			_cube("Paper courier bundle",Vector3(side*14.0-2.6+float(i)*0.55,
				5.35,14.0),Vector3(0.42,0.25,0.62),
				PALETTE["stone"] if i%2==0 else PALETTE["clay"])
	_sign("EVERY SOURCE CAN BE WRONG",
		Vector3(-14.0,2.55,-9.1),PALETTE["stone"],29)
	_sign("A CORRECTION IS NOT FORGETTING",
		Vector3(14.0,2.55,-9.1),PALETTE["stone"],26)
