extends MarketKit
class_name HomeKit
## Stage 40: a modest walkable neighborhood, not a free house/estate.
## Uses the proven native collision/door/real-room kit. Housing contracts
## always go through HouseholdHousing and its actual saved money/time.
func construct() -> void:
	entrances.clear()
	interiors.clear()
	var household: Dictionary = {
		"id":"household","name":"Your Household",
		"site":Vector3(-14,0,-14),"room_x":72.0,"front":1.0,
		"plaster":Color("#a9957f"),"trim":Color("#506e65"),"action":"status"}
	var rented: Dictionary = {
		"id":"rental_office","name":"Neighborhood Housing Records",
		"site":Vector3(14,0,-14),"room_x":100.0,"front":1.0,
		"plaster":Color("#b4a28b"),"trim":Color("#657277"),"action":"status"}
	for site in [household,rented]:
		_make_facade(site,true)
		_make_interior(site)
	_make_facade({"id":"neighbors","name":"Neighbors' Homes",
		"site":Vector3(-14,0,14),"room_x":0.0,"front":-1.0,
		"plaster":Color("#b5a68a"),"trim":Color("#5b776a")},false)
	_make_facade({"id":"courtyard","name":"Shared Courtyard",
		"site":Vector3(14,0,14),"room_x":0.0,"front":-1.0,
		"plaster":Color("#a9ad9c"),"trim":Color("#55757c")},false)
	# Housing actions require actually walking inside, not touching a
	# transparent game menu anywhere in the city.
	var desk := Vector3(73.8,0.0,0.15)
	entrances.append({"kind":"housing_desk","space":"household",
		"label":"Examine your household obligations","position":desk})
	_marker(desk,Color("#dcba85"))
	_block("Household financial envelope",Vector3(72.0,1.44,-2.45),
		Vector3(0.67,0.10,0.43),Color("#ead6b1"))
	_block("Household cooking shelf",Vector3(69.3,1.20,0.4),
		Vector3(0.88,0.18,1.20),Color("#896b52"),true)
	_block("Shared water jug",Vector3(69.3,1.57,0.4),
		Vector3(0.46,0.62,0.43),Color("#9e8d72"))
	_block("Rental files",Vector3(100.0,1.44,-2.45),
		Vector3(1.4,0.12,0.72),Color("#e9d5ac"))
	_sign("A HOME HAS TERMS",Vector3(72.0,2.24,-4.23),26)
	_sign("RENT & RECEIPTS",Vector3(100.0,2.24,-4.23),26)
	# Courtyard furniture deliberately avoids the central route.
	for x in [-7.4,7.4]:
		for z in [-15.5,15.5]:
			_block("Courtyard bench",Vector3(x,0.34,z),
				Vector3(1.40,0.22,0.53),Color("#987d60"),true)
			_block("Planter",Vector3(x+1.2,0.3,z),
				Vector3(0.73,0.60,0.67),Color("#a38e73"),true)
			_ball("Courtyard shrub",Vector3(x+1.2,0.83,z),
				0.50,Color("#547862"))
	_block("Drying rack frame",Vector3(0.0,1.18,15.2),
		Vector3(2.9,0.10,0.10),Color("#8a7865"))
	for x in [-1.3,1.3]:
		_block("Drying rack upright",Vector3(x,0.66,15.2),
			Vector3(0.10,1.32,0.10),Color("#8a7865"))
	_sign("SHARED COURTYARD",Vector3(0,2.2,15.2),31)
