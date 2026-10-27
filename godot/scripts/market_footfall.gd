extends Node3D
class_name MarketFootfall
## Stage 27: purely visual, deterministic market passersby.
## No LifeState writes, transactions, inventory, customer-demand rolls or contact IDs.
const COUNT := 6
const PERIOD := 18.0
var walkers: Array[Node3D] = []
var elapsed := 0.0
var shift := 0
var reduced_motion := false

func construct() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	walkers.clear()
	elapsed = 0.0
	for i in range(COUNT):
		var actor := Node3D.new()
		actor.name = "BackgroundPasserby_%d" % i
		var body := MeshInstance3D.new()
		var capsule := CapsuleMesh.new()
		capsule.radius = 0.24
		capsule.height = 1.35
		body.mesh = capsule
		body.position.y = 1.05
		var material := StandardMaterial3D.new()
		material.albedo_color = Color.from_hsv(fmod(float(i) * 0.17 + 0.07,1.0),0.28,0.53)
		body.material_override = material
		actor.add_child(body)
		var head := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.20
		sphere.height = 0.40
		head.mesh = sphere
		head.position.y = 1.84
		var skin := StandardMaterial3D.new()
		skin.albedo_color = Color("#86644f") if i % 2 == 0 else Color("#b08b69")
		head.material_override = skin
		actor.add_child(head)
		add_child(actor)
		walkers.append(actor)
	set_shift(0)

func set_shift(value: int) -> void:
	shift = clampi(value,0,2)
	for i in range(walkers.size()):
		walkers[i].visible = i < (3 if shift == 2 else COUNT)
	_update_positions()

func set_reduced_motion(value: bool) -> void:
	reduced_motion = value
	_update_positions()

func advance(delta: float) -> void:
	if not reduced_motion:
		elapsed += maxf(0.0,delta)
	_update_positions()

func _update_positions() -> void:
	for i in range(walkers.size()):
		var actor := walkers[i]
		# Two unobstructed longitudinal pavement lanes; deterministic phase
		# offsets produce continuous background footfall, not economic buyers.
		var lane := -3.8 if i % 2 == 0 else 3.8
		var phase := fmod(elapsed / PERIOD + float(i) / float(COUNT),1.0)
		var z := -15.0 + 30.0 * phase
		actor.position = Vector3(lane,0.15,z)
		actor.rotation.y = PI if i % 2 == 0 else 0.0

func visible_count() -> int:
	var total := 0
	for walker in walkers:
		if walker.visible:
			total += 1
	return total
