extends MarketKit
class_name DistrictKit
## Original stylized civic and learning hubs. Shares physically walkable,
## persistent furnished interiors with Stage 2 MarketKit, not fake menus.
var hub_id := "civic"

func construct() -> void:
	entrances.clear()
	interiors.clear()
	var civic := hub_id == "civic"
	var a: Dictionary = {
		"id":"registry" if civic else "classroom",
		"name":"Municipal Registry" if civic else "Evening Classroom",
		"site":Vector3(-14,0,-14),"room_x":72.0,"front":1.0,
		"plaster":Color("#c8c8b8") if civic else Color("#d5b889"),
		"trim":Color("#587e83") if civic else Color("#738a68"),
		"action":"power" if civic else "status"
	}
	var b: Dictionary = {
		"id":"assembly" if civic else "accounts",
		"name":"Civic Assembly" if civic else "Learning Centre Accounts",
		"site":Vector3(14,0,-14),"room_x":100.0,"front":1.0,
		"plaster":Color("#9caeb1") if civic else Color("#bda17f"),
		"trim":Color("#476075") if civic else Color("#715f52"),
		"action":"power" if civic else "economy"
	}
	for building in [a,b]:
		_make_facade(building,true)
		_make_interior(building)
	_make_facade({
		"id":"community_hall" if civic else "library",
		"name":"Neighborhood Hall" if civic else "Campus Library",
		"site":Vector3(-14,0,14),"room_x":0.0,"front":-1.0,
		"plaster":Color("#a7b6a0") if civic else Color("#bcbd9c"),
		"trim":Color("#536d5c")
	},false)
	_make_facade({
		"id":"civic_annex" if civic else "student_housing",
		"name":"Public Records Annex" if civic else "Student Housing",
		"site":Vector3(14,0,14),"room_x":0.0,"front":-1.0,
		"plaster":Color("#b8a58d") if civic else Color("#b6aa91"),
		"trim":Color("#806c5a")
	},false)
	_landmarks()

func _landmarks() -> void:
	var civic := hub_id == "civic"
	# Distinct functional silhouettes, raised signposts, trees, public
	# seating and surfaces. No real government seals/photographs copied.
	for x in [-7.4,7.4]:
		for z in [-15.5,15.5]:
			_block("Pedestrian Bench",Vector3(x,0.36,z),
				Vector3(1.45,0.21,0.58),Color("#a37e56"),true)
			_block("Planter",Vector3(x+1.2,0.28,z),
				Vector3(0.75,0.56,0.72),Color("#9a836b"),true)
			_ball("Shrub",Vector3(x+1.2,0.84,z),0.55,
				Color("#567d5d"))
	for x in [-2.0,2.0]:
		_block("Paving Stripes",Vector3(x,0.062,6.75),
			Vector3(0.3,0.02,7),Color("#ddd0a7"))
	if civic:
		_block("Public Rostrum",Vector3(0,0.28,-14.1),
			Vector3(3.6,0.56,2.5),Color("#7a8677"),true)
		for h in [0.63,0.95]:
			_block("Rostrum Face",Vector3(0,h,-15.15),
				Vector3(2.4,0.20,0.30),Color("#d2c6ad"))
		_sign("CIVIC SQUARE — PUBLIC NOTICE",Vector3(0,2.25,-14.0),36)
		_block("Public Noticeboard",Vector3(0,1.1,14.7),
			Vector3(3.4,2.2,0.18),Color("#d4b587"),true)
		_sign("HEARINGS • PETITIONS",Vector3(0,2.18,14.7),32)
	else:
		_block("Campus Signpost",Vector3(0,1.55,-14.8),
			Vector3(0.20,3.10,0.20),Color("#59756c"))
		_block("Study Signs",Vector3(0,3.0,-14.8),
			Vector3(3.6,0.80,0.18),Color("#e5d1a0"))
		_sign("LEARNING CENTRE",Vector3(0,3.12,-14.6),45)
		for x in [-2.1,2.1]:
			_block("Courtyard Table",Vector3(x,0.62,14.5),
				Vector3(2.0,0.12,1.15),Color("#ae9371"),true)
			_block("Outdoor Reading Bench",Vector3(x,0.33,16.10),
				Vector3(1.7,0.20,0.55),Color("#637e6b"),true)
		_sign("EVENING CLASSES • OPEN STUDY",Vector3(0,2.45,14.5),28)
