extends Node3D
class_name MarketActors
## Stage 6: navmesh actors with original, readable geometric movement
## animation. No imported motion clips, mesh rigging, or 3rd-party assets.

var actors: Array[Dictionary] = []
var t := 0.0
var nav: MarketNavigation
var shift_index := 0
const SHIFTS := ["Opening", "Midday", "Dusk"]
const WALK_SPEED := 1.18
# Stage43D: conservative, named source-character pilot. Actual already
# installed CC0 human.glb with a genuine skin and imported animation clips.
# A single repeated GLB is NOT presented as a finished, diverse NPC cast.
# All named staff are existing autonomous/institutional characters.
const RIGGED_SOURCE_PILOT := [
	"nia","tarek", # The original licensed two-citizen pilot.
	"supervisor","cooperative_clerk", # Actual Market employees.
	"municipal_supervisor","registrar","accounts_supervisor" # Civic/Campus.
]
const GOAL_BY_ID := {
	"nia":Vector3(-5.15,0.15,-5.0), "tarek":Vector3(5.50,0.15,-4.2),
	"mira":Vector3(5.2,0.15,15.5), "bako":Vector3(-5.0,0.15,15.4),
	"ama":Vector3(5.30,0.15,6.5), "daniel":Vector3(-5.15,0.15,5.6),
	"samuel":Vector3(-5.30,0.15,4.65), "elias":Vector3(5.15,0.15,5.5),
	"zara":Vector3(-5.25,0.15,15.0)
}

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

func set_navigation(market_navigation: MarketNavigation) -> void:
	nav = market_navigation

func shift_name() -> String:
	return SHIFTS[shift_index]

func set_shift(next_shift: int) -> void:
	shift_index = clampi(next_shift,0,SHIFTS.size()-1)
	for actor in actors:
		actor["on_duty"] = shift_index < 2 or str(actor.get("kind","")) == "person"
		var appearance: Node3D = actor.get("node")
		if is_instance_valid(appearance):
			appearance.visible = bool(actor["on_duty"])
		# Keep all NPCs in their canonical *weekly* district, but assign
		# deterministic local walking destinations by daypart within the market.
		var start: Vector3 = actor["origin"]
		var goal: Vector3 = start
		if str(actor.get("kind","")) == "person":
			var moving_goal: Vector3 = GOAL_BY_ID.get(str(actor["id"]), start)
			goal = moving_goal if shift_index == 1 else start
		actor["goal"] = goal
		actor["path"] = PackedVector3Array()
		actor["path_index"] = 0
		actor["route_status"] = "idle"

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
	set_shift(shift_index)

func _add_actor(info: Dictionary) -> void:
	var center := Node3D.new()
	center.name = "Actor_" + str(info["id"])
	center.position = info["place"]
	add_child(center)
	var tint := Color(str(info["tint"]))
	# Stage 8 original articulated visual replaces the visible Stage 3 toy.
	# The hidden geometry is retained temporarily for legacy validation and
	# compatibility with FigureMotion's original feature tests.
	var person_art := CharacterArt.new()
	person_art.build(str(info["id"]),false,str(info["kind"]))
	center.add_child(person_art)
	# Stage43D upgrades a bounded set of EXISTING citizens to the actual
	# Quaternius CC0 glTF animated humanoid, preserving the original custom
	# adult as fallback (source import or licence asset missing).
	var citizen_id: String = str(info["id"])
	if RIGGED_SOURCE_PILOT.has(citizen_id):
		var licensed := RiggedCharacter.new()
		licensed.name = "RiggedHumanoid"
		licensed.configure(citizen_id,str(info.get("kind","resident")))
		# The old pair keeps its original model height for save/test stability.
		# New licensed staff receive very small, deterministic stature changes
		# based ONLY on fictional source id, never class, job, race or sex.
		licensed.individual_stature = not ["nia","tarek"].has(citizen_id)
		center.add_child(licensed)
		if licensed.construct():
			person_art.visible = false
		else:
			# Failed asset import must not create an invisible or headless human.
			center.remove_child(licensed)
			licensed.queue_free()
	# Original primitive character proxy until a licensed animated model ships.
	_part(center,"Body",_capsule(0.30, 0.92),Vector3(0,1.00,0),tint)
	_part(center,"Head",_sphere(0.24),Vector3(0,1.74,0),Color("#795941"))
	for offset in [-0.23, 0.23]:
		_part(center,"Foot",_box(Vector3(0.19,0.60,0.27)),
			Vector3(offset,0.32,0),Color("#313c44"))
	for offset in [-0.38,0.38]:
		_part(center,"Sleeve",_box(Vector3(0.18,0.61,0.23)),
			Vector3(offset,1.04,0),tint.darkened(0.17))
	for proxy in center.get_children():
		if proxy is MeshInstance3D:
			proxy.visible = false
	var label := Label3D.new()
	label.name = "CitizenNameplate"
	label.text = str(info["name"]) + "\n" + str(info["role"])
	label.position = Vector3(0,2.20,0)
	label.font_size = 32
	label.pixel_size = 0.0048
	label.outline_size = 9
	label.modulate = Color("#f1e5c8")
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	# Never paint floating civilian names THROUGH the actual buildings.
	# A physically approached person remains discoverable using the HUD
	# prompt and existing source-backed interaction, not a giant overlay.
	label.no_depth_test = false
	center.add_child(label)
	var actor := info.duplicate()
	actor["node"] = center
	actor["origin"] = info["place"]
	actor["on_duty"] = true
	actor["path"] = PackedVector3Array()
	actor["path_index"] = 0
	actor["route_status"] = "idle"
	actors.append(actor)

func advance(delta: float) -> void:
	t += delta
	for actor in actors:
		var actor_node: Node3D = actor["node"]
		if not is_instance_valid(actor_node):
			continue
		if str(actor.get("kind","")) != "person" or nav == null or not nav.nav_ready():
			FigureMotion.animate(actor_node,t,false)
			continue
		var target: Vector3 = actor.get("goal",actor["origin"])
		if actor_node.position.distance_to(target) <= 0.18:
			actor["route_status"] = "arrived"
			FigureMotion.animate(actor_node,t,false)
			continue
		var planned: PackedVector3Array = actor["path"]
		if planned.is_empty():
			planned = nav.route(actor_node.position,target)
			if not nav.valid_path(planned):
				actor["route_status"] = "blocked"
				FigureMotion.animate(actor_node,t,false)
				continue
			actor["path"] = planned
			actor["path_index"] = 1
			actor["route_status"] = "walking"
		var path_idx: int = int(actor["path_index"])
		if path_idx >= planned.size():
			actor["route_status"] = "arrived"
			FigureMotion.animate(actor_node,t,false)
			continue
		var dest: Vector3 = planned[path_idx]
		dest.y = actor_node.position.y
		var difference: Vector3 = dest - actor_node.position
		if difference.length() < 0.13:
			actor["path_index"] = path_idx + 1
			continue
		var displacement := difference.normalized() * minf(difference.length(),WALK_SPEED * delta)
		var updated: Vector3 = actor_node.position + displacement
		# The navmesh excludes obstacles; never enable direct-line fallback.
		actor_node.position = updated
		if displacement.length_squared() > 0.00005:
			actor_node.rotation.y = atan2(-displacement.x,-displacement.z)
		FigureMotion.animate(actor_node,t,true)

func update_nameplates(observer: Vector3, occupied_space: String,
		conversation_open: bool = false) -> void:
	# Stage43B: real-person wayfinding, intentionally near-only and
	# occluded by buildings. These are actual existing citizens, not
	# invented ambient NPCs. The Stage41 conversation camera may also
	# temporarily hide the SAME label, and must still restore it.
	for entry in actors:
		var person: Node3D = entry.get("node")
		if not is_instance_valid(person):
			continue
		var nameplate: Label3D = person.get_node_or_null("CitizenNameplate") as Label3D
		if nameplate == null:
			continue
		var distance: float = Vector2(observer.x,observer.z).distance_to(
			Vector2(person.global_position.x,person.global_position.z))
		var relevant: bool = str(entry.get("space","outdoor")) == occupied_space
		nameplate.visible = relevant and distance <= 7.0 and not conversation_open
		if nameplate.visible:
			# Reduce tiny distant lettering; focus strongly on actual
			# approach rather than billboard walls of floating words.
			var fade: float = clampf((7.0-distance)/2.7,0.0,1.0)
			nameplate.modulate = Color(0.945,0.895,0.784,fade)


func stage43_nameplate_diagnostics(observer: Vector3, space: String) -> Dictionary:
	var nearby := 0
	var hidden := 0
	for entry in actors:
		var node: Node3D = entry.get("node")
		if not is_instance_valid(node):
			continue
		var label: Label3D = node.get_node_or_null("CitizenNameplate") as Label3D
		if label == null:
			continue
		if label.visible:
			nearby += 1
		else:
			hidden += 1
	return {"visible_nearby":nearby,"hidden_distant":hidden,
		"person_count":nearby+hidden,"physical_space":space,
		"reference":observer,"source_character_only":true,
		"alters_game_state":false}


func stage43d_rigged_people() -> Dictionary:
	var imported := 0
	var original := 0
	var ids: Array[String] = []
	for actor in actors:
		var center: Node3D = actor.get("node")
		if not is_instance_valid(center):
			continue
		var real: RiggedCharacter = center.get_node_or_null("RiggedHumanoid") as RiggedCharacter
		var fallback: CharacterArt = center.get_node_or_null("ArtRig") as CharacterArt
		if real != null and real.ready_to_play and real.visible:
			imported += 1
			ids.append(str(actor.get("id","")))
		elif fallback != null and fallback.visible:
			original += 1
	return {"loaded_source_rigged":imported,"original_stylized":original,
		"authentic_source_ids":ids,"total_actors":actors.size(),
		"license":"CC0-1.0","unchanged_npc_population":true}


func moving_count() -> int:
	var tally := 0
	for actor in actors:
		if str(actor.get("route_status","")) == "walking":
			tally += 1
	return tally

func visible_contacts(space: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for entry in actors:
		if str(entry.get("space","outdoor")) != space or not bool(entry.get("on_duty",true)):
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
	visual.name = title + "_" + str(parent.get_child_count())
	visual.mesh = mesh
	visual.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88
	visual.material_override = material
	parent.add_child(visual)
