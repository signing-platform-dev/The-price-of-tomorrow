extends Node3D
class_name CityView

# Procedural PROTOTYPE city: everything is generated in-engine, no outside assets.
# This is a small explorable-camera visual shell, not a claim of a finished 3D city.
var palette := [Color("#4d695b"),Color("#677b65"),Color("#8b8a71"),Color("#516967"),Color("#a28a6d")]

func _ready() -> void:
	_make_block(Vector3(0, -0.65, 0), Vector3(32, 1.2, 25), Color("#344d43"))
	_make_block(Vector3(0, -0.025, 0), Vector3(3.4, 0.08, 25), Color("#6d7568"))
	_make_block(Vector3(0, -0.015, 0), Vector3(31, 0.08, 3.3), Color("#6d7568"))
	for a in range(-12, 13, 4):
		for b in range(-9, 10, 4):
			if abs(a) < 3 or abs(b) < 3:
				continue
			var h: float = 1.9 + float(abs((a * 3 + b * 7) % 7)) * 0.58
			var p: Color = palette[absi(a+b) % palette.size()]
			_make_block(Vector3(float(a), h*0.5, float(b)), Vector3(2.5, h, 2.4), p)
			_make_block(Vector3(float(a), h+0.1, float(b)), Vector3(2.85,0.15,2.75), Color("#263c32"))
	for t in range(-12,13,4):
		_make_block(Vector3(float(t),0.09,-2.2),Vector3(.12,.02,.46),Color("#d5c7a1"))
		_make_block(Vector3(-2.2,0.09,float(t)),Vector3(.46,.02,.12),Color("#d5c7a1"))
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-55,-35,0)
	sun.light_color=Color("#e9d7b0")
	sun.light_energy=1.2
	add_child(sun)
	var ambient := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("#263d36")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("#b8bdae")
	env.ambient_light_energy=0.7
	ambient.environment=env
	add_child(ambient)
	var camera := Camera3D.new()
	camera.position=Vector3(19,22,22)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=31.0
	add_child(camera)
	camera.look_at(Vector3(0,0,0),Vector3.UP)
	camera.current=true

func _make_block(pos: Vector3, scale: Vector3, color: Color) -> void:
	var mesh := BoxMesh.new()
	mesh.size=scale
	var part := MeshInstance3D.new()
	part.mesh=mesh
	part.position=pos
	var material := StandardMaterial3D.new()
	material.albedo_color=color
	material.roughness=1.0
	part.material_override=material
	add_child(part)
