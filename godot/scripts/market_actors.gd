extends Node3D
class_name MarketActors
## Stage 3: original low-poly 3D actors whose presence follows the canonical
## LifeState NPC district schedule. Their visual idling is cosmetic; life events
## and relationship outcomes remain exclusively owned by LifeState.

var actors: Array[Dictionary] = []
var t := 0.0

const STAFF := [
	{"id":"vendor", "name":"Stall trader", "role":"Trading desk", "kind":"trade",
		"space":"outdoor", "place":Vector3(-5.1, 0.15, -9.2), "tint":"#a16d50"},
	{"id":"supervisor", "name":"Market shift supervisor", "role":"Employment", "kind":"work",
		"space":"outdoor", "place":Vector3(5.25, 0.15, -9.1), "tint":"#617a82"},
	{"id":"cooperative_clerk", "name":"Cooperative clerk", "role":"Wholesale counter", "kind":"trade",
		"space":"cooperative", "place":Vector3(74.4, 0.15, -0.20), "tint":"#69816a"}
]

const MARKET_VISITS := {
	"nia":Vector3(-5.25,0.15,-14.0),
	"tarek":Vector3(5.30,0.15,-13.0),
	"mira":Vector3(5.15,0.15,9.2),
	"bako":Vector3(-4.85,0.15,9.3),
	"ama":Vector3(5.2,0.15,13.8),
	"daniel":Vector3(-5.2,0.15,13.5),
	"samuel":Vector3(-5.0,0.15,11.2),
	"elias":Vector3(5.0,0.15,11.0),
	"zara":Vector3(-5.1,0.15,13.9)
}

func refresh(state: LifeState) -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	actors.clear()
	for definition in STAFF:
		_add_actor(definition)
	var cast_by_id: Dictionary = {}
	for person in state.world.get("cast", []):
		cast_by_id[str(person.get("id",""))] = person
	for id in MARKET_VISITS:
		if not state.s.get("npcs", {}).has(id):
			continue
		if str(state.s["npcs"][id].get("district","")) != "market":
			continue
		var person: Dictionary = cast_by_id.get(id, {})
		if person.is_empty():
			continue
		_add_actor({"id":id,"name":str(person["name"]),"role":str(person["role"]),
			"kind":"person","space":"outdoor","place":MARKET_VISITS[id],
			"tint":"#8f826c", "npc_id":id})

func _add_actor(info: Dictionary) -> void:
	var center := Node3D.new()
	center.name = "Actor_" + str(info["id"])
	center.position = info["place"]
	add_child(center)
	var tint := Color(str(info["tint"]))
	# Original primitive character proxy until a licensed animated model ships.
	_part(center,"Body",_capsule(0.30, 0.92),Vector3(0,1.00,0),tint)
	_part(center,"Head",_sphere(0.24),Vector3(0,1.74,0),Color("#795941"))
	for offset in [-0.23, 0.23]:
		_part(center,"Foot",_box(Vector3(0.19,0.60,0.27)),
			Vector3(offset,0.32,0),Color("#313c44"))
	for offset in [-0.38,0.38]:
		_part(center,"Sleeve",_box(Vector3(0.18,0.61,0.23)),
			Vector3(offset,1.04,0),tint.darkened(0.17))
	var label := Label3D.new()
	label.text = str(info["name"]) + "\n" + str(info["role"])
	label.position = Vector3(0,2.32,0)
	label.font_size = 28
	label.pixel_size = 0.005
	label.modulate = Color("#fff1d8")
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	center.add_child(label)
	var actor := info.duplicate()
	actor["node"] = center
	actor["origin"] = info["place"]
	actors.append(actor)

func advance(delta: float) -> void:
	t += delta
	for index in range(actors.size()):
		var actor: Dictionary = actors[index]
		var actor_node: Node3D = actor["node"]
		if not is_instance_valid(actor_node):
			continue
		# A short, collision-free local pacing/idle path, not fake city-wide AI.
		var origin: Vector3 = actor["origin"]
		var pace: float = 0.09 if str(actor["kind"]) != "person" else 0.30
		var phase := t * 0.8 + float(index) * 1.62
		actor_node.position = origin + Vector3(sin(phase)*pace, 0, sin(phase * 0.6)*pace)
		actor_node.rotation.y = sin(phase * 0.35) * 0.30

func visible_contacts(space: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for entry in actors:
		if str(entry.get("space","outdoor")) != space:
			continue
		if not is_instance_valid(entry.get("node")):
			continue
		var copy: Dictionary = entry.duplicate()
		copy["position"] = (entry["node"] as Node3D).position
		copy["kind"] = "actor"
		copy["actor_kind"] = entry["kind"]
		copy["label"] = "Speak to " + str(entry["name"])
		result.append(copy)
	return result

func npc_visible(id: String) -> bool:
	for actor in actors:
		if str(actor.get("npc_id","")) == id:
			return true
	return false

func _box(size: Vector3) -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = size
	return mesh

func _sphere(radius: float) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	return mesh

func _capsule(radius: float, height: float) -> CapsuleMesh:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	return mesh

func _part(parent: Node3D, title: String, mesh: Mesh, pos: Vector3, color: Color) -> void:
	var visual := MeshInstance3D.new()
	visual.name = title
	visual.mesh = mesh
	visual.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88
	visual.material_override = material
	parent.add_child(visual)
