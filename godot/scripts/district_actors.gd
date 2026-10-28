extends MarketActors
class_name DistrictActors
## Jobs/learning and lawful petition access in new explorable districts.
## Cast presence still reads the canonical week-by-week NPC district.
var hub_id := "civic"

const LOCAL_VISIT_POINTS := {
	"daniel":Vector3(-5.4,0.15,-5.2),
	"elias":Vector3(5.3,0.15,5.0),
	"samuel":Vector3(-5.2,0.15,5.4),
	"zara":Vector3(5.2,0.15,5.5),
	"ama":Vector3(5.2,0.15,-5.1),
	"mira":Vector3(-5.4,0.15,6.8),
	"bako":Vector3(-5.2,0.15,6.0),
	"nia":Vector3(5.2,0.15,-5.3),
	"tarek":Vector3(-5.5,0.15,7.2)
}

func refresh(state: LifeState) -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	actors.clear()
	if hub_id == "civic":
		_add_actor({"id":"petition_clerk","name":"Petitions clerk",
			"role":"Signatures & filings","kind":"civic",
			"space":"registry","place":Vector3(74.0,0.15,-0.85),"tint":"#607e87"})
		_add_actor({"id":"municipal_supervisor","name":"Municipal liaison supervisor",
			"role":"Employment & civic office","kind":"civic_job",
			"space":"assembly","place":Vector3(102.0,0.15,-0.85),"tint":"#807b71"})
	elif hub_id == "campus":
		_add_actor({"id":"registrar","name":"Evening course registrar",
			"role":"Education & training","kind":"education",
			"space":"classroom","place":Vector3(74.0,0.15,-0.85),"tint":"#657b66"})
		_add_actor({"id":"accounts_supervisor","name":"Accounts office supervisor",
			"role":"Employment & bookkeeping","kind":"accounts_job",
			"space":"accounts","place":Vector3(102.0,0.15,-0.85),"tint":"#927b66"})
	var people: Dictionary = {}
	for person in state.world.get("cast", []):
		people[str(person.get("id",""))] = person
	for id in LOCAL_VISIT_POINTS:
		if not state.s.get("npcs",{}).has(id) or 				str(state.s["npcs"][id].get("district","")) != hub_id:
			continue
		var person: Dictionary = people.get(id,{})
		if person.is_empty():
			continue
		_add_actor({"id":id,"name":str(person["name"]),"role":str(person["role"]),
			"kind":"person","space":"outdoor","place":LOCAL_VISIT_POINTS[id],
			"tint":"#80766d","npc_id":id})
	set_shift(shift_index)
