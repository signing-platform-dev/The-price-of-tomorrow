extends Node3D
class_name DistrictDaypartLighting
## Stage 22: source-authored, physically rendered district lighting.
## Dayparts follow *existing* local shift index (Opening/Midday/Dusk), not
## the finite-life clock. No forced work, energy charge or fake NPC changes.
const LABELS := ["Opening","Midday","Dusk"]
const POLE_POSITIONS := [
	Vector3(-5.9,0.0,-21.5),Vector3(5.9,0.0,-21.5),
	Vector3(-5.9,0.0,21.5),Vector3(5.9,0.0,21.5)
]
const PROFILES := {
	"Opening":{"sun":Color("#ffe0b3"),"sun_energy":0.52,
		"sun_pitch":-26.0,"sun_yaw":-61.0,
		"sky":Color("#a1a9a3"),"ambient":Color("#e9ceb3"),
		"ambient_energy":0.55,"lamps":0.04,"windows":0.06},
	"Midday":{"sun":Color("#fff0d1"),"sun_energy":0.76,
		"sun_pitch":-53.0,"sun_yaw":-25.0,
		"sky":Color("#789893"),"ambient":Color("#d2d0b9"),
		"ambient_energy":0.48,"lamps":0.0,"windows":0.0},
	"Dusk":{"sun":Color("#ffc790"),"sun_energy":0.34,
		"sun_pitch":-12.5,"sun_yaw":68.0,
		"sky":Color("#586978"),"ambient":Color("#a9bed2"),
		"ambient_energy":0.43,"lamps":1.25,"windows":1.7}
}
var hub_id := "market"
var world_env: WorldEnvironment
var sunlight: DirectionalLight3D
var active_shift := 1
var quality := "Balanced"
var outdoor_lights: Array[OmniLight3D] = []
var indoor_lights: Array[OmniLight3D] = []
var lamp_caps: Array[MeshInstance3D] = []
var window_surfaces: Array[MeshInstance3D] = []
var lamp_material: StandardMaterial3D
var window_material: StandardMaterial3D
var last_daypart := ""

func construct(district: String, environment_node: WorldEnvironment,
		sun_node: DirectionalLight3D) -> void:
	hub_id = district
	world_env = environment_node
	sunlight = sun_node
	name = "SourceAuthoredDistrictDaypart"
	lamp_material = StandardMaterial3D.new()
	lamp_material.albedo_color = Color("#edcf9a")
	lamp_material.roughness = 0.58
	lamp_material.emission_enabled = true
	lamp_material.emission = Color("#ffe5ac")
	lamp_material.emission_energy_multiplier = 0.0
	window_material = StandardMaterial3D.new()
	window_material.albedo_color = Color("#d7bd9a")
	window_material.roughness = 0.54
	window_material.emission_enabled = true
	window_material.emission = Color("#ffe1a2")
	window_material.emission_energy_multiplier = 0.0
	_build_street_fixtures()
	_build_facade_glow()
	_build_interior_lights()
	sync(1,"Balanced")

func _mesh_block(title: String, pos: Vector3, dimensions: Vector3,
		color: Color, luminous: bool = false) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	var visual := MeshInstance3D.new()
	visual.name = title
	visual.mesh = mesh
	visual.position = pos
	if luminous:
		visual.material_override = lamp_material
	else:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.metallic = 0.17
		mat.roughness = 0.82
		visual.material_override = mat
	add_child(visual)
	return visual

func _build_street_fixtures() -> void:
	# On the exterior edge of the 42x42 navigation region, outside the
	# walkable polygon. The lamp poles cannot silently become new invisible
	# collision obstacles or invalidate pedestrian NavMesh and click walking.
	for index in range(POLE_POSITIONS.size()):
		var place: Vector3 = POLE_POSITIONS[index]
		_mesh_block("StreetPole_%d" % index,
			place+Vector3(0,1.95,0),Vector3(0.12,3.90,0.12),Color("#42535a"))
		_mesh_block("StreetCrossbar_%d" % index,
			place+Vector3(0.15,3.89,0),Vector3(0.43,0.10,0.12),Color("#3d5055"))
		var cap: MeshInstance3D = _mesh_block("StreetLampGlow_%d" % index,
			place+Vector3(0.34,3.80,0),Vector3(0.35,0.10,0.32),
			Color("#ffe2a7"),true)
		lamp_caps.append(cap)
		var bulb := OmniLight3D.new()
		bulb.name = "PhysicalStreetLamp_%d" % index
		bulb.position = place+Vector3(0.34,3.45,0)
		bulb.light_color = Color("#ffe0a6")
		bulb.omni_range = 10.5
		bulb.light_energy = 0.0
		bulb.shadow_enabled = false
		add_child(bulb)
		outdoor_lights.append(bulb)

func _build_facade_glow() -> void:
	# The existing four building fronts have *real* two-window plaster
	# surfaces at (+/-14,+/-14), z=front +/-4.5 (both public/private).
	# These fine panes are inset decorative surfaces; no new colliders.
	for x in [-14.0,14.0]:
		for z in [-14.0,14.0]:
			var face: float = 1.0 if z < 0 else -1.0
			var front_z: float = float(z)+face*4.5+face*0.30
			for offset in [-3.05,3.05]:
				var pane := BoxMesh.new()
				pane.size = Vector3(0.93,0.83,0.028)
				var visual := MeshInstance3D.new()
				visual.name = "WindowPaneGlow_%d" % window_surfaces.size()
				visual.position = Vector3(float(x)+offset,2.24,front_z)
				visual.mesh = pane
				visual.material_override = window_material
				add_child(visual)
				window_surfaces.append(visual)

func _build_interior_lights() -> void:
	for x in [74.0,102.0]:
		var warm := OmniLight3D.new()
		warm.name = "WorkingInteriorLight_%d" % indoor_lights.size()
		warm.position = Vector3(x,3.48,0)
		warm.light_color = Color("#ffdda7")
		warm.light_energy = 0.0
		warm.omni_range = 9.0
		warm.shadow_enabled = false
		add_child(warm)
		indoor_lights.append(warm)

func sync(shift_index: int, graphics_profile: String = "Balanced") -> void:
	active_shift = clampi(shift_index,0,LABELS.size()-1)
	quality = graphics_profile if ["Low","Balanced","High"].has(graphics_profile) else "Balanced"
	last_daypart = LABELS[active_shift]
	var data: Dictionary = PROFILES[last_daypart]
	if world_env != null and world_env.environment != null:
		world_env.environment.background_color = data["sky"]
		world_env.environment.ambient_light_color = data["ambient"]
		world_env.environment.ambient_light_energy = float(data["ambient_energy"])
	if sunlight != null:
		sunlight.light_color = data["sun"]
		sunlight.light_energy = float(data["sun_energy"])
		sunlight.rotation_degrees = Vector3(
			float(data["sun_pitch"]),float(data["sun_yaw"]),0.0)
		sunlight.shadow_enabled = quality == "High"
	# Low mode shows emissive art but uses no expensive local point lights.
	# There is no blinking/strobing. Switching dayparts is an instant,
	# stable static lighting preset compatible with reduced motion.
	lamp_material.emission_energy_multiplier = float(data["lamps"])
	window_material.emission_energy_multiplier = float(data["windows"])
	for pane in window_surfaces:
		pane.visible = active_shift == 2
	for lamp in outdoor_lights:
		lamp.light_energy = float(data["lamps"]) if quality != "Low" else 0.0
	for light in indoor_lights:
		light.light_energy = (0.77 if active_shift == 2 else 0.58) if quality != "Low" else 0.0

func info() -> Dictionary:
	var outside_total := 0.0
	for lamp in outdoor_lights:
		outside_total += lamp.light_energy
	return {"daypart":last_daypart,"index":active_shift,
		"hub":hub_id,"graphics":quality,
		"sun_energy":sunlight.light_energy if sunlight != null else -1.0,
		"ambient_energy":world_env.environment.ambient_light_energy if world_env != null else -1.0,
		"outdoor_fixture_count":outdoor_lights.size(),
		"interior_light_count":indoor_lights.size(),
		"facade_window_count":window_surfaces.size(),
		"total_outdoor_light_energy":outside_total,
		"emissive_lamps":lamp_material.emission_energy_multiplier,
		"emissive_windows":window_material.emission_energy_multiplier,
		"changes_game_time":false,"alters_economy":false}
