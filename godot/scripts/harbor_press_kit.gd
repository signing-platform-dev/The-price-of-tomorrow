extends MarketKit
class_name HarborPressKit
## Fifth and sixth walkable districts: original authored physical places,
## not substitutes for the canonical economy, press, or Harbor File.
var hub_id := "harbor"

func construct() -> void:
	entrances.clear()
	interiors.clear()
	var port: bool = hub_id == "harbor"
	var left: Dictionary = {
		"id":"union_archive" if port else "newsroom",
		"name":"Workers' Records Hall" if port else "Independent Newsroom",
		"site":Vector3(-14,0,-14),"room_x":72.0,"front":1.0,
		"plaster":Color("#a7aaa3") if port else Color("#a99a87"),
		"trim":Color("#526c72") if port else Color("#6c6655"),
		"action":"harbor" if port else "status"}
	var right: Dictionary = {
		"id":"route_office" if port else "print_room",
		"name":"Corridor Survey Office" if port else "Press and Corrections Desk",
		"site":Vector3(14,0,-14),"room_x":100.0,"front":1.0,
		"plaster":Color("#c8b899") if port else Color("#9cae9f"),
		"trim":Color("#5a6665") if port else Color("#556e67"),
		"action":"harbor" if port else "status"}
	for site in [left,right]:
		_make_facade(site,true)
		_make_interior(site)
	var far_left: Dictionary = {
		"id":"freight_yard" if port else "street_readers",
		"name":"Freight Yard · Authorized Workers" if port else "Neighborhood Readers",
		"site":Vector3(-14,0,14),"room_x":0.0,"front":-1.0,
		"plaster":Color("#9f9c87") if port else Color("#c2af92"),
		"trim":Color("#536267") if port else Color("#766457")}
	var far_right: Dictionary = {
		"id":"quay" if port else "old_press",
		"name":"Quay Operations · Restricted" if port else "Old Printing Works",
		"site":Vector3(14,0,14),"room_x":0.0,"front":-1.0,
		"plaster":Color("#a6b0a7") if port else Color("#9f9a91"),
		"trim":Color("#5a777b") if port else Color("#62665b")}
	_make_facade(far_left,false)
	_make_facade(far_right,false)
	if port:
		_build_harbor()
	else:
		_build_press()

func _build_harbor() -> void:
	# Physically separate union archives and the survey office. The cranes
	# stand on CLOSED rear building rooftops; never on navigation paths.
	for x in [-14.0,14.0]:
		_block("Working crane mast",Vector3(x,8.0,14.0),
			Vector3(0.42,10.8,0.42),Color("#4c6568"))
		_block("Real crane upper beam",Vector3(x-1.4,13.4,14.0),
			Vector3(5.0,0.35,0.38),Color("#b1a07d"))
		_block("Suspended hook cable",Vector3(x-3.2,11.15,14.0),
			Vector3(0.06,4.4,0.06),Color("#555b55"))
		_block("Freight counterweight",Vector3(x+0.85,12.65,14.0),
			Vector3(1.0,0.95,0.80),Color("#536a70"))
		for n in range(3):
			_block("Sealed freight container",Vector3(x-2.4+float(n)*2.2,5.4,14.2),
				Vector3(1.9,0.73,3.7),
				Color("#827d69") if n%2==0 else Color("#587477"))
	for row in range(3):
		_block("Historical route markers",Vector3(-1.5+float(row)*1.5,0.08,-7.0),
			Vector3(0.65,0.04,1.0),Color("#d5bc8c"))
	# An archival document desk is INSIDE the workers' records room.
	var point := Vector3(73.6,0.0,0.0)
	entrances.append({"kind":"harbor_archive","space":"union_archive",
		"label":"Read real harbor documents","position":point})
	_marker(point,Color("#c8c0a3"))
	_block("Archive's bound volumes",Vector3(72.0,1.47,-2.45),
		Vector3(1.55,0.18,0.54),Color("#bcb7a6"))
	_sign("WAGES ARE NOT ONLY NUMBERS",Vector3(72.0,2.25,-4.25),24)
	_sign("SURVEY ≠ CONSENT",Vector3(100.0,2.25,-4.25),28)
	_sign("HARBOR WORKS  /  ACCESS HAS A PRICE",Vector3(0,2.40,-6.0),32)

func _build_press() -> void:
	# A small precariously funded press, not an infinite free printing
	# station. Article actions must use the existing street_action ledger.
	for x in [-14.0,14.0]:
		_block("Rooftop radio mast",Vector3(x,7.2,14.0),
			Vector3(0.12,5.0,0.12),Color("#657873"))
		for h in [6.2,7.5,8.7]:
			_block("Rooftop mast crossbar",Vector3(x,h,14.0),
				Vector3(1.4,0.06,0.08),Color("#bca886"))
	_block("Community bulletin wall",Vector3(0.0,1.25,-9.3),
		Vector3(2.8,1.65,0.16),Color("#a69a7e"))
	_sign("CORRECTIONS REMAIN VISIBLE",Vector3(0.0,2.30,-9.25),26)
	for n in range(4):
		_block("Old stacked paper crates",Vector3(-15.0+float(n)*0.77,5.3,14.0),
			Vector3(0.63,0.42,0.80),Color("#dbc8aa"))
	var point := Vector3(73.6,0.0,0.0)
	entrances.append({"kind":"press_desk","space":"newsroom",
		"label":"Work on an actual press lead","position":point})
	_marker(point,Color("#e5bc88"))
	_block("Proof sheets",Vector3(72.0,1.47,-2.45),
		Vector3(1.3,0.08,0.90),Color("#e4d5b4"))
	_block("Editorial corrections ledger",Vector3(100.0,1.46,-2.45),
		Vector3(1.2,0.12,0.61),Color("#d0c5ac"))
	_sign("VERIFY BEFORE PUBLISHING",Vector3(72.0,2.25,-4.25),26)
	_sign("CORRECTIONS HAVE A COST",Vector3(100.0,2.25,-4.25),25)
	_sign("INDEPENDENT PRESS  /  PUBLIC RECORD",Vector3(0,2.40,-6.0),32)
